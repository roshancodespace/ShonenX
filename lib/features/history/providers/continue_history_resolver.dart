import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shonenx/features/discovery/domain/media_args.dart';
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

    // 4. Apply saved season & scanlator filters before matching episode/chapter
    var filtered = List<UnifiedEpisode>.from(episodesState.episodes);
    if (entry.season != null) {
      final bySeason = filtered.where((e) => e.season == entry.season).toList();
      if (bySeason.isNotEmpty) filtered = bySeason;
    }
    if (entry.scanlator != null && entry.scanlator!.isNotEmpty) {
      final byScanlator = filtered
          .where((e) => e.scanlator == entry.scanlator)
          .toList();
      if (byScanlator.isNotEmpty) filtered = byScanlator;
    }

    UnifiedEpisode? targetEpisode =
        (entry.itemId != null && entry.itemId!.isNotEmpty
            ? filtered.firstWhereOrNull((e) => e.id == entry.itemId)
            : null) ??
        filtered.firstWhereOrNull((e) => e.number == entry.itemNumber);

    if (mediaType.usesAnimeSources) {
      // 5. Determine progress (advance to next within the same filtered list)
      final threshold = ref.read(trackingPrefsProvider).syncThreshold;
      final isWatched =
          entry.total > 0 && entry.progress >= entry.total * threshold;
      Duration? startPosition = Duration(milliseconds: entry.progress);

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
        startPosition: entry.progress > 0 && entry.progress <= entry.total
            ? entry.progress
            : 1,
      );
    }
  }
}
