import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/downloads/domain/download_repository.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/features/downloads/services/download_metadata_store.dart';
import 'package:shonenx/shared/models/media_identity.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/features/discovery/providers/episodes_provider.dart';
import 'package:shonenx/features/discovery/providers/matched_media_provider.dart';
import 'package:shonenx/features/discovery/providers/media_preference_provider.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

final continueHistoryResolverProvider = Provider(
  (ref) => ContinueHistoryResolver(ref),
);

class ContinueHistoryResolver {
  final Ref ref;

  const ContinueHistoryResolver(this.ref);

  Future<dynamic> resolve(HistoryEntry entry) async {
    final mediaType = MediaType.values.firstWhere(
      (e) => e.id == entry.mediaType,
      orElse: () => MediaType.ANIME,
    );

    final localPath = entry.itemId;
    if (localPath != null &&
        localPath.isNotEmpty &&
        (await File(localPath).exists() ||
            await Directory(localPath).exists())) {
      final itemTitle =
          entry.itemTitle ?? p.basenameWithoutExtension(localPath);
      final ep = UnifiedEpisode(
        id: localPath,
        number: entry.itemNumber,
        season: entry.season,
        scanlator: entry.scanlator,
        title: itemTitle,
      );
      final media = entry.toUnifiedMedia();
      if (mediaType.usesAnimeSources) {
        return PlayerModeOffline(
          filePath: localPath,
          title: itemTitle,
          media: media,
          episode: ep,
          startPosition: entry.progress > 0
              ? Duration(milliseconds: entry.progress)
              : null,
        );
      }
      return ReaderModeOffline(
        filePath: localPath,
        title: entry.mediaTitle,
        chapterTitle: itemTitle,
        media: media,
        episode: ep,
        sourceId: entry.sourceId,
        startPosition: entry.progress > 0 && entry.progress <= entry.total
            ? entry.progress
            : 1,
      );
    }

    final attempted = <String>{};
    DownloadPrefs? prefs;
    try {
      prefs = await ref.read(downloadPrefsProvider.future);
    } catch (_) {}
    final local = prefs == null || !ref.mounted
        ? null
        : await _downloadedMode(entry, mediaType, prefs.downloadPath);
    if (local != null &&
        prefs?.offlinePlaybackMode == OfflinePlaybackMode.preferLocal) {
      return local;
    }

    try {
      return await _resolvePrimary(entry, mediaType, attempted);
    } catch (error, stack) {
      if (!ref.mounted) rethrow;
      if (local != null) return local;
      final fallback = await _resolveAlternative(entry, mediaType, attempted);
      if (fallback != null) return fallback;
      Error.throwWithStackTrace(error, stack);
    }
  }

  Future<dynamic> _downloadedMode(
    HistoryEntry entry,
    MediaType mediaType,
    String rootPath,
  ) async {
    // Completed video resumes should still advance using the online episode list.
    final threshold = ref.read(trackingPrefsProvider).syncThreshold;
    if (mediaType.usesAnimeSources &&
        entry.total > 0 &&
        entry.progress >= entry.total * threshold) {
      return null;
    }
    final media = entry.toUnifiedMedia();
    try {
      final unfinished = await ref.read(downloadRepositoryProvider)
          .getUnfinishedTasks();
      if (!ref.mounted) return null;
      final match = await DownloadMetadataStore.findVerifiedDownloadedUnit(
        rootPath: rootPath,
        media: media,
        number: entry.itemNumber,
        season: entry.season,
        excludedPaths: unfinished.map((task) => task.savePath).toSet(),
      );
      if (match == null) return null;
      final sameUnit = entry.itemId != null && match.episodeId == entry.itemId &&
          (match.sourceId == null || match.sourceId == entry.sourceId);
      final episode = UnifiedEpisode(
        id: match.path,
        number: entry.itemNumber,
        season: entry.season,
        scanlator: entry.scanlator,
        title: match.title,
      );
      return mediaType.usesAnimeSources
          ? PlayerModeOffline(
              filePath: match.path,
              title: match.title,
              media: media,
              episode: episode,
              startPosition: sameUnit ? Duration(milliseconds: entry.progress) : null,
            )
          : ReaderModeOffline(
              filePath: match.path,
              title: entry.mediaTitle,
              chapterTitle: match.title,
              media: media,
              episode: episode,
              sourceId: entry.sourceId,
              startPosition: sameUnit && entry.progress > 0 && entry.progress <= entry.total
                  ? entry.progress
                  : 1,
            );
    } catch (_) {
      return null;
    }
  }

  Future<dynamic> _resolvePrimary(
    HistoryEntry entry,
    MediaType mediaType,
    Set<String> attempted,
  ) async {
    final mediaArgs = MediaArgs.fromMedia(entry.toUnifiedMedia());

    // 1. Fetch preferences
    final prefState = await ref.read(
      mediaPreferenceProvider(
        mediaArgs,
      ).future,
    );

    // 2. Determine Source and Provider ID
    SourceInfo? sourceInfo;
    String? providerId;

    if (prefState.hasExplicitSource && prefState.matchedMediaId != null) {
      sourceInfo = prefState.sourceInfo;
      providerId = prefState.matchedMediaId!;
    } else if (entry.sourceId != null && entry.providerId != null) {
      final availableSourcesInfo = await ref.read(
        mediaType.playbackSourcesProvider.future,
      );
      final origin = entry.toUnifiedMedia().detailsRef;
      final candidates = availableSourcesInfo.where((source) =>
          source.matchesKey(entry.sourceId!) &&
          (origin?.origin != MediaOrigin.extension ||
              origin?.provider != entry.sourceId ||
              origin?.engineId == null || source.engineId == origin?.engineId));
      sourceInfo = candidates.where((source) => source.name == entry.sourceName).singleOrNull ??
          candidates.singleOrNull;
      providerId = entry.providerId!;
    }

    if (sourceInfo == null || providerId == null) {
      final matchState = await ref.read(
        matchedMediaProvider(
          mediaArgs,
        ).future,
      );
      if (matchState.matchedMedia == null) {
        throw Exception('Could not resolve media source.');
      }
      sourceInfo = matchState.sourceInfo;
      providerId = matchState.matchedMedia!.id;
    }

    attempted.add(sourceInfo.key);
    // 3. Fetch episodes/chapters
    final EpisodesListState episodesState;
    if (sourceInfo.directById &&
        (providerId.startsWith('direct:') ||
            entry.itemId?.startsWith('direct:') == true)) {
      final provider = episodesListProvider(mediaArgs);
      final subscription = ref.listen(provider, (_, _) {});
      try {
        episodesState = await ref.read(provider.future);
      } finally {
        subscription.close();
      }
      sourceInfo = episodesState.source;
    } else {
      final provider = sourceEpisodesProvider((
        providerId: providerId,
        sourceKey: sourceInfo.key,
        type: mediaType,
      ));
      final subscription = ref.listen(provider, (_, _) {});
      try {
        episodesState = await ref.read(provider.future);
      } finally {
        subscription.close();
      }
    }

    return _modeFor(
      entry,
      mediaType,
      episodesState,
      providerId,
      sameSource: sourceInfo.matchesKey(entry.sourceId ?? '') &&
          (entry.sourceName == null || sourceInfo.name == entry.sourceName),
    );
  }

  Future<dynamic> _resolveAlternative(
    HistoryEntry entry,
    MediaType mediaType,
    Set<String> attempted,
  ) async {
    final media = entry.toUnifiedMedia();
    try {
      final sources = await ref.read(mediaType.playbackSourcesProvider.future);
      if (!ref.mounted) return null;
      final original = sources.where((source) =>
          source.matchesKey(entry.sourceId ?? '') &&
          (entry.sourceName == null || source.name == entry.sourceName)).singleOrNull;
      final candidates = [
        if (original != null) original,
        ...sources.where((source) => source != original),
      ];
      var attempts = 0;
      for (final source in candidates) {
        if (!ref.mounted || attempts >= 3) break;
        if (attempted.contains(source.key) ||
            source.directById || source.configurationRequired) continue;
        final isOriginal = source == original && entry.providerId != null;
        if (!isOriginal && (!source.canSearchType(mediaType) ||
            normalizedMediaIds(mediaType.id, media.externalIds.toMap()).isEmpty)) {
          continue;
        }
        attempts++;
        try {
          String? providerId = isOriginal ? entry.providerId : null;
          if (providerId == null) {
            final implementation = mediaType.usesAnimeSources
                ? ref.read(animeSourceProvider(source))
                : ref.read(readingSourceProvider(source));
            final results = await implementation.search(
              media.title.getPreferedTitle,
              mediaType,
            ).timeout(const Duration(seconds: 12));
            final matches = results.where((result) =>
                result.type == mediaType &&
                verifiedMediaIdsMatch(
                  mediaType.id,
                  media.externalIds.toMap(),
                  result.externalIds.toMap(),
                ));
            providerId = matches.singleOrNull?.id;
          }
          if (!ref.mounted || providerId == null) continue;
          final provider = sourceEpisodesProvider((
            providerId: providerId,
            sourceKey: source.key,
            type: mediaType,
          ));
          final subscription = ref.listen(provider, (_, _) {});
          try {
            final episodes = await ref.read(provider.future)
                .timeout(const Duration(seconds: 12));
            if (!ref.mounted) return null;
            return _modeFor(
              entry,
              mediaType,
              episodes,
              providerId,
              sameSource: isOriginal,
            );
          } finally {
            subscription.close();
          }
        } catch (_) {
          // A failed candidate must not change the saved source preference.
        }
      }
    } catch (_) {}
    return null;
  }

  dynamic _modeFor(
    HistoryEntry entry,
    MediaType mediaType,
    EpisodesListState episodesState,
    String providerId, {
    bool sameSource = true,
  }) {
    final sourceInfo = episodesState.source;
    var filtered = List<UnifiedEpisode>.from(episodesState.episodes);
    if (entry.season != null) {
      final bySeason = filtered.where((e) => e.season == entry.season).toList();
      filtered = bySeason;
    }
    if (entry.scanlator != null && entry.scanlator!.isNotEmpty) {
      final byScanlator = filtered
          .where((e) => e.scanlator == entry.scanlator)
          .toList();
      if (byScanlator.isNotEmpty || !sameSource) filtered = byScanlator;
    }

    UnifiedEpisode? targetEpisode =
        (sameSource && entry.itemId != null && entry.itemId!.isNotEmpty
            ? filtered.firstWhereOrNull((e) => e.id == entry.itemId)
            : null) ??
        filtered.where((e) => e.number == entry.itemNumber).singleOrNull;

    if (mediaType.usesAnimeSources) {
      // 5. Determine progress (advance to next within the same filtered list)
      final threshold = ref.read(trackingPrefsProvider).syncThreshold;
      final isWatched =
          entry.total > 0 && entry.progress >= entry.total * threshold;
      Duration? startPosition = sameSource
          ? Duration(milliseconds: entry.progress)
          : null;

      if (isWatched && targetEpisode != null) {
        filtered.sort((a, b) => a.number.compareTo(b.number));
        final currentIndex = filtered.indexOf(targetEpisode);
        if (currentIndex != -1 && currentIndex + 1 < filtered.length) {
          targetEpisode = filtered[currentIndex + 1];
        }
        startPosition = null; // Reset position
      }

      if (targetEpisode == null) {
        throw Exception('Episode not found in the selected source.');
      }

      return PlayerModeOnline(
        media: entry.toUnifiedMedia(playbackId: providerId),
        episode: targetEpisode,
        sourceInfo: sourceInfo,
        startPosition: startPosition,
      );
    } else {
      if (targetEpisode == null) {
        throw Exception('Chapter not found in the selected source.');
      }

      return ReaderModeOnline(
        media: entry.toUnifiedMedia(playbackId: providerId),
        episode: targetEpisode,
        sourceInfo: sourceInfo,
        startPosition: sameSource && entry.progress > 0 && entry.progress <= entry.total
            ? entry.progress
            : 1,
      );
    }
  }
}
