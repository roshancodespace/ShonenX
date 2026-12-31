import 'package:shonenx/core/network/source_request_failure.dart';
import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/utils/provider_cache.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/providers/media_preference_provider.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/matchmaker/media_matcher.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

class MatchedMedia {
  final String id;
  final String title;

  const MatchedMedia({required this.id, required this.title});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MatchedMedia &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title;

  @override
  int get hashCode => Object.hash(id, title);
}

class MatchedMediaState {
  final SourceInfo sourceInfo;
  final MatchedMedia? matchedMedia;
  final bool isLoading;
  final String? error;

  const MatchedMediaState({
    required this.sourceInfo,
    this.matchedMedia,
    this.isLoading = false,
    this.error,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MatchedMediaState &&
          runtimeType == other.runtimeType &&
          sourceInfo == other.sourceInfo &&
          matchedMedia == other.matchedMedia &&
          isLoading == other.isLoading &&
          error == other.error;

  @override
  int get hashCode => Object.hash(sourceInfo, matchedMedia, isLoading, error);
}

final matchedMediaProvider = AsyncNotifierProvider.autoDispose
    .family<MediaMatchNotifier, MatchedMediaState, MediaArgs>(
      MediaMatchNotifier.new,
      retry: (_, _) => null,
    );

class MediaMatchNotifier extends AsyncNotifier<MatchedMediaState> {
  late final MediaArgs args;
  late final _log = AppLogger.scope(MediaMatchNotifier).child(args.mediaTitle);

  MediaMatchNotifier(this.args);

  @override
  Future<MatchedMediaState> build() async {
    final buildRef = ref;
    final prefs = await buildRef.watch(
      mediaPreferenceProvider(args).selectAsync(
        (prefs) => (
          sourceInfo: prefs.sourceInfo,
          matchedMediaId: prefs.matchedMediaId,
          matchedMediaTitle: prefs.matchedMediaTitle,
        ),
      ),
    );
    if (!buildRef.mounted) throw StateError('Match request superseded');

    if (args.sourceId != null && args.providerId != null) {
      final availableSources = await buildRef.read(
        args.type.playbackSourcesProvider.future,
      );

      if (!buildRef.mounted) throw StateError('Match request superseded');
      final sourceInfo = availableSources.where(
        (s) =>
            s.matchesKey(args.sourceId!) &&
            (args.origin?.engineId == null ||
                s.engineId == args.origin?.engineId),
      ).singleOrNull;
      if (sourceInfo != null &&
          sourceInfo == prefs.sourceInfo &&
          (prefs.matchedMediaId == null ||
              prefs.matchedMediaId == args.providerId)) {
        if (prefs.sourceInfo.key != sourceInfo.key ||
            prefs.matchedMediaId != args.providerId ||
            prefs.matchedMediaTitle != args.mediaTitle) {
          Future.microtask(() {
            if (!buildRef.mounted) return;
            buildRef
                .read(mediaPreferenceProvider(args).notifier)
                .syncDirectMatchToDb(
                  sourceInfo,
                  args.providerId!,
                  args.mediaTitle,
                );
          });
        }

        _log.i(
          'Direct source match: "${args.mediaTitle}" (${args.providerId}) on ${args.sourceId}',
        );

        retainProviderFor(buildRef, const Duration(minutes: 5));
        return MatchedMediaState(
          sourceInfo: sourceInfo,
          matchedMedia: MatchedMedia(
            id: args.providerId!,
            title: args.mediaTitle,
          ),
        );
      }
    }

    if (prefs.matchedMediaId != null && prefs.matchedMediaTitle != null) {
      _log.i(
        'Using saved match: "${prefs.matchedMediaTitle}" (${prefs.matchedMediaId}) on ${prefs.sourceInfo.name}',
      );
      retainProviderFor(buildRef, const Duration(minutes: 5));
      return MatchedMediaState(
        sourceInfo: prefs.sourceInfo,
        matchedMedia: MatchedMedia(
          id: prefs.matchedMediaId!,
          title: prefs.matchedMediaTitle!,
        ),
      );
    }

    final protocolType = switch (args.type) {
      MediaType.MOVIE => 'movie',
      MediaType.TV => 'series',
      MediaType.ANIME => 'anime',
      _ => args.type.id,
    };
    final hasVideoIdentity = args.externalIds?.get('imdb') != null ||
        args.externalIds?.tmdb != null;
    if ((prefs.sourceInfo.directById && hasVideoIdentity &&
            (args.type == MediaType.MOVIE || args.type == MediaType.TV)) ||
        ShonenXExtensionService.instance?.shouldUseDirectIdentity(
          id: prefs.sourceInfo.id,
          name: prefs.sourceInfo.name,
          engineId: prefs.sourceInfo.engineId,
          mediaProtocolType: protocolType,
        ) ==
        true) {
      _log.i(
        'Bypassing search match for direct-by-ID source ${prefs.sourceInfo.name}',
      );
      retainProviderFor(buildRef, const Duration(minutes: 5));
      return MatchedMediaState(
        sourceInfo: prefs.sourceInfo,
        matchedMedia: MatchedMedia(
          id: 'direct:${args.type.id}',
          title: args.mediaTitle,
        ),
      );
    }

    _log.i('Searching match on ${prefs.sourceInfo.name}...');
    final sourceImpl = args.type.usesAnimeSources
        ? buildRef.read(animeSourceProvider(prefs.sourceInfo))
        : buildRef.read(readingSourceProvider(prefs.sourceInfo));

    final UnifiedMedia? result;
    try {
      result = await MediaMatcher(
        sourceImpl,
        args.type,
      ).findBestMatch(args.toMedia().title);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        SourceRequestFailure.from(
          error,
          sourceName: prefs.sourceInfo.name,
          baseUrl: prefs.sourceInfo.baseUrl,
        ),
        stackTrace,
      );
    }

    if (!buildRef.mounted) throw StateError('Match request superseded');
    retainProviderFor(buildRef, const Duration(minutes: 5));
    if (result == null) {
      _log.w('No match found on ${prefs.sourceInfo.name}');
      return MatchedMediaState(sourceInfo: prefs.sourceInfo);
    }

    final match = result;
    _log.s(
      'Matched → "${match.title.getPreferedTitle}" (${match.id}) on ${prefs.sourceInfo.name}',
    );

    // Cache the match in Isar DB to bypass matchmaker on next launch
    Future.microtask(() {
      if (!buildRef.mounted) return;
      buildRef
          .read(mediaPreferenceProvider(args).notifier)
          .saveAutoMatch(
            match.id,
            match.title.getPreferedTitle,
            expectedSource: prefs.sourceInfo,
          );
    });

    return MatchedMediaState(
      sourceInfo: prefs.sourceInfo,
      matchedMedia: MatchedMedia(
        id: match.id,
        title: match.title.getPreferedTitle,
      ),
    );
  }
}
