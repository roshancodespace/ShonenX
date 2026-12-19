import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/domain/source_media_type_preferences.dart';
import 'package:shonenx/features/discovery/providers/episodes_provider.dart';
import 'package:shonenx/features/discovery/providers/matched_media_provider.dart';
import 'package:shonenx/features/discovery/providers/media_preference_provider.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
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
      final itemTitle = entry.itemTitle ?? p.basenameWithoutExtension(localPath);
      final ep = UnifiedEpisode(
        id: localPath,
        number: entry.itemNumber,
        season: entry.season,
        scanlator: entry.scanlator,
        title: itemTitle,
      );
      final media = UnifiedMedia(
        id: entry.mediaId,
        idMal: entry.mediaIdMal,
        externalIds: entry.externalIds,
        cover: entry.cover,
        banner: entry.banner,
        sourceId: entry.sourceId,
        sourceName: entry.sourceName,
        providerId: entry.providerId,
        type: mediaType,
        title: MediaTitle(english: entry.mediaTitle),
      );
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

    // 1. Fetch preferences
    final prefState = await ref.read(
      mediaPreferenceProvider(
        MediaArgs.fromTitle(entry.mediaTitle, type: mediaType),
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
        mediaType.availableSourcesProvider.future,
      );
      sourceInfo =
          availableSourcesInfo.firstWhereOrNull(
            (s) => s.id == entry.sourceId && s.name == entry.sourceName,
          ) ??
          availableSourcesInfo.firstWhereOrNull((s) => s.id == entry.sourceId);
      providerId = entry.providerId!;
    }

    if (sourceInfo == null || providerId == null) {
      final matchState = await ref.read(
        matchedMediaProvider(
          MediaArgs.fromTitle(entry.mediaTitle, type: mediaType),
        ).future,
      );
      if (matchState.matchedMedia == null) {
        throw Exception('Could not resolve media source.');
      }
      sourceInfo = matchState.sourceInfo;
      providerId = matchState.matchedMedia!.id;
    }

    // 3. Fetch episodes/chapters
    final episodesProvider = sourceEpisodesProvider((
      providerId: providerId,
      sourceId: sourceInfo.id,
      sourceType: sourceInfo.type,
      type: mediaType,
    ));
    // Continue cards make a one-shot request outside the episode screen.
    // Keep the auto-dispose provider observed until the request finishes.
    final subscription = ref.listen(episodesProvider, (_, _) {});
    final EpisodesListState episodesState;
    try {
      episodesState = await ref.read(episodesProvider.future);
    } finally {
      subscription.close();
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

      final sourceType =
          entry.sourceId == sourceInfo.id &&
              entry.providerId == providerId &&
              entry.mediaId.startsWith('$providerId|')
          ? readSourceMediaType(
              ref.read(sharedPreferencesProvider),
              sourceInfo.id,
              providerId,
            )
          : null;
      return PlayerModeOnline(
        media: UnifiedMedia(
          id: entry.mediaId,
          idMal: entry.mediaIdMal,
          providerId: providerId,
          sourceId: sourceType != null ? sourceInfo.id : null,
          sourceName: sourceType != null ? sourceInfo.name : null,
          externalIds: entry.externalIds,
          cover: entry.cover,
          banner: entry.banner,
          type: sourceType ?? mediaType,
          title: MediaTitle(english: entry.mediaTitle),
        ),
        episode: targetEpisode,
        sourceInfo: sourceInfo,
        startPosition: startPosition,
      );
    } else {
      if (targetEpisode == null) {
        throw Exception('Chapter not found in the selected source.');
      }

      return ReaderModeOnline(
        media: UnifiedMedia(
          id: entry.mediaId,
          idMal: entry.mediaIdMal,
          externalIds: entry.externalIds,
          cover: entry.cover,
          banner: entry.banner,
          sourceId: sourceInfo.id,
          sourceName: sourceInfo.name,
          providerId: providerId,
          type: mediaType,
          title: MediaTitle(english: entry.mediaTitle),
        ),
        episode: targetEpisode,
        sourceInfo: sourceInfo,
        startPosition: entry.progress > 0 && entry.progress <= entry.total
            ? entry.progress
            : 1,
      );
    }
  }
}
