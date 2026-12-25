import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/providers/matched_media_provider.dart';
import 'package:shonenx/features/episode_metadata/providers/episode_metadata_providers.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/source_settings_provider.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

class EpisodesListState {
  final SourceInfo source;
  final List<UnifiedEpisode> episodes;

  EpisodesListState({required this.source, required this.episodes});
}

typedef SourceEpisodeArgs = ({
  String providerId,
  String sourceId,
  SourceType? sourceType,
  MediaType type,
});

class EpisodesListNotifier extends AsyncNotifier<EpisodesListState> {
  final MediaArgs arg;

  EpisodesListNotifier(this.arg);

  @override
  Future<EpisodesListState> build() async {
    final log = AppLogger.scope('EpisodesListProvider').child('fetch');
    final title = arg.mediaTitle;
    final buildRef = ref;

    final contentPrefs = ref.watch(
      contentPrefsProvider.select(
        (prefs) => (
          episodeMetadataProvider: prefs.episodeMetadataProvider,
          titlePreference: prefs.titlePreference,
        ),
      ),
    );
    final metadataService = ref.watch(episodeMetadataServiceProvider);

    try {
      final matchState = await ref.watch(matchedMediaProvider(arg).future);

      if (!buildRef.mounted) throw StateError('Episode request superseded');
      if (matchState.matchedMedia == null) {
        return EpisodesListState(
          source: matchState.sourceInfo,
          episodes: const [],
        );
      }

      if (ShonenXExtensionService.instance?.isDirectByIdNoMetadata(
            id: matchState.sourceInfo.id,
            name: matchState.sourceInfo.name,
            engineId: matchState.sourceInfo.engineId,
          ) ==
          true) {
        if (arg.type == MediaType.MOVIE) {
          return EpisodesListState(
            source: matchState.sourceInfo,
            episodes: [
              UnifiedEpisode(
                id: 'direct:movie:1',
                number: 1,
                season: 1,
                title: arg.mediaTitle,
              ),
            ],
          );
        }
        final media = arg.toMedia();
        var meta = await buildRef
            .read(anizipMetadataProvider)
            .fetchEpisodes(media: media);
        if (meta.isEmpty && buildRef.mounted) {
          meta = await buildRef
              .read(tenraiMetadataProvider)
              .fetchEpisodes(media: media);
        }
        if (meta.isEmpty && buildRef.mounted) {
          meta = await buildRef
              .read(kitsuMetadataProvider)
              .fetchEpisodes(media: media);
        }
        if (!buildRef.mounted) throw StateError('Episode request superseded');
        if (meta.isEmpty) {
          return EpisodesListState(
            source: matchState.sourceInfo,
            episodes: const [
              UnifiedEpisode(
                id: 'direct:ep:1',
                number: 1,
                season: 1,
                title: 'Episode 1',
              ),
            ],
          );
        }
        final episodes = meta
            .map(
              (m) => UnifiedEpisode(
                id: 'direct:ep:${m.number}',
                number: m.number,
                season: 1,
                title: m.title,
                description: m.description,
                thumbnailUrl: m.thumbnailUrl,
                airDate: m.airDate,
                isFiller: m.isFiller ?? false,
              ),
            )
            .toList()
          ..sort((a, b) => a.number.compareTo(b.number));
        return EpisodesListState(
          source: matchState.sourceInfo,
          episodes: episodes,
        );
      }

      final sourceEpisodesState = await buildRef.watch(
        sourceEpisodesProvider((
          providerId: matchState.matchedMedia!.id,
          sourceId: matchState.sourceInfo.id,
          sourceType: matchState.sourceInfo.type,
          type: arg.type,
        )).future,
      );

      if (!buildRef.mounted) throw StateError('Episode request superseded');
      if (!arg.type.usesAnimeSources || sourceEpisodesState.episodes.isEmpty) {
        return sourceEpisodesState;
      }

      try {
        final enrichedEpisodes = await metadataService.enrichEpisodes(
          media: arg.toMedia(),
          sourceEpisodes: sourceEpisodesState.episodes,
          mode: contentPrefs.episodeMetadataProvider,
          titlePreference: contentPrefs.titlePreference,
        );

        if (!buildRef.mounted) throw StateError('Episode request superseded');
        return EpisodesListState(
          source: sourceEpisodesState.source,
          episodes: enrichedEpisodes,
        );
      } catch (enrichErr, enrichSt) {
        if (!buildRef.mounted) rethrow;
        log.w('Episode enrichment failed, keeping raw source episodes', [
          enrichErr,
          enrichSt,
        ]);
        return sourceEpisodesState;
      }
    } catch (e, st) {
      if (buildRef.mounted) {
        log.e('Failed to fetch episodes for "$title"', [e, st]);
      }
      rethrow;
    }
  }

  Future<void> refreshEpisodes() async {
    final requestRef = ref;
    final matchState = await requestRef.read(matchedMediaProvider(arg).future);
    if (!requestRef.mounted) return;
    if (matchState.matchedMedia != null) {
      ref
          .read(
            sourceEpisodesProvider((
              providerId: matchState.matchedMedia!.id,
              sourceId: matchState.sourceInfo.id,
              sourceType: matchState.sourceInfo.type,
              type: arg.type,
            )).notifier,
          )
          .forceRefreshFetch();
    }
  }
}

final episodesListProvider = AsyncNotifierProvider.family
    .autoDispose<EpisodesListNotifier, EpisodesListState, MediaArgs>(
      EpisodesListNotifier.new,
      retry: (_, _) => null,
    );

class SourceEpisodesNotifier extends AsyncNotifier<EpisodesListState> {
  final SourceEpisodeArgs arg;
  SourceEpisodesNotifier(this.arg);

  bool _forceRefresh = false;

  @override
  Future<EpisodesListState> build() async {
    final log = AppLogger.scope('SourceEpisodesProvider').child('fetch');
    final buildRef = ref;
    final force = _forceRefresh;
    _forceRefresh = false;

    ref.watch(sourceSettingsProvider(arg.sourceId));

    try {
      final allSources = await buildRef.watch(
        arg.type.availableSourcesProvider.future,
      );
      if (!buildRef.mounted) throw StateError('Source request superseded');

      final sourceInfo = allSources
          .where(
            (s) =>
                s.id == arg.sourceId &&
                (arg.sourceType == null || s.type == arg.sourceType),
          )
          .firstOrNull;

      if (sourceInfo == null) {
        throw Exception('Source "${arg.sourceId}" not found');
      }

      if (ShonenXExtensionService.instance?.isDirectByIdNoMetadata(
            id: sourceInfo.id,
            name: sourceInfo.name,
            engineId: sourceInfo.engineId,
          ) ==
          true) {
        return EpisodesListState(source: sourceInfo, episodes: const []);
      }

      List<UnifiedEpisode> episodes = [];

      try {
        if (arg.type.usesAnimeSources) {
          final animeSource = buildRef.watch(animeSourceProvider(sourceInfo));
          log.i('Fetching episodes directly from ${sourceInfo.name}');
          episodes = await animeSource.getEpisodes(
            arg.providerId,
            forceRefresh: force,
          );
        } else {
          final readingSource = buildRef.watch(readingSourceProvider(sourceInfo));
          log.i('Fetching chapters directly from ${sourceInfo.name}');
          final chapters = await readingSource.getChapters(
            arg.providerId,
            forceRefresh: force,
          );
          episodes = chapters.map((c) => UnifiedEpisode.fromChapter(c)).toList();
        }
      } catch (error, stackTrace) {
        if (!buildRef.mounted) rethrow;
        Error.throwWithStackTrace(
          SourceRequestFailure.from(
            error,
            sourceName: sourceInfo.name,
            baseUrl: sourceInfo.baseUrl,
          ),
          stackTrace,
        );
      }

      if (!buildRef.mounted) throw StateError('Source request superseded');
      episodes = [...episodes]..sort((a, b) => a.number.compareTo(b.number));

      log.s(
        'Fetched ${episodes.length} episodes/chapters from ${sourceInfo.name}',
      );

      return EpisodesListState(source: sourceInfo, episodes: episodes);
    } catch (e, st) {
      if (buildRef.mounted) {
        log.e('Failed to fetch episodes for source ${arg.sourceId}', [e, st]);
      }
      rethrow;
    }
  }

  void forceRefreshFetch() {
    _forceRefresh = true;
    ref.invalidateSelf();
  }
}

final sourceEpisodesProvider = AsyncNotifierProvider.family
    .autoDispose<SourceEpisodesNotifier, EpisodesListState, SourceEpisodeArgs>(
      SourceEpisodesNotifier.new,
      retry: (_, _) => null,
    );
