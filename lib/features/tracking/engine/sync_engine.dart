import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/history/providers/history_provider.dart';
import 'package:shonenx/features/library/providers/cloud_library_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/providers/episode_tracking_provider.dart';
import 'package:shonenx/features/tracking/providers/media_tracking_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_link_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/features/tracking/providers/tracking_queue_provider.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';

const linearTrackingTypes = {
  TrackerType.anilist,
  TrackerType.myanimelist,
  TrackerType.kitsu,
  TrackerType.simkl,
  TrackerType.trakt,
  TrackerType.mangabaka,
};

class SyncErrorsNotifier extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => const {};

  void setError(String key, String message) {
    state = {...state, key: message};
  }

  void clearError(String key) {
    if (!state.containsKey(key)) return;
    state = {...state}..remove(key);
  }
}

final syncErrorsProvider =
    NotifierProvider<SyncErrorsNotifier, Map<String, String>>(
      SyncErrorsNotifier.new,
    );

final syncEngineProvider = Provider<SyncEngine>(
  (ref) => SyncEngine(ref, ref.watch(availableTrackersProvider)),
);

class SyncEngine {
  final Ref ref;
  final _log = AppLogger.scope(SyncEngine);
  final _recording = <String>{};
  bool _syncing = false;
  bool _retryRequested = false;

  final List<TrackingService> trackers;

  SyncEngine(this.ref, this.trackers);

  bool get _incognito =>
      ref.read(securityPrefsProvider).incognitoMode ||
      ref.read(trackingPrefsProvider).isIncognito;

  Future<void> processPlayback({
    required UnifiedMedia media,
    required double episodeNumber,
    int? season,
    required Duration position,
    required Duration duration,
    List<UnifiedEpisode> episodes = const [],
  }) async {
    if (duration.inMilliseconds <= 0) return;
    if (position.inMilliseconds / duration.inMilliseconds <
        ref.read(trackingPrefsProvider).syncThreshold) {
      return;
    }
    final episode = UnifiedEpisode(
      id: '',
      number: episodeNumber,
      season: season,
    );
    await markEpisodes(
      media,
      media.type == MediaType.TV || media.type == MediaType.ANIME
          ? episodesThrough(episode, episodes)
          : [episode],
    );
  }

  Future<void> processReading({
    required UnifiedMedia media,
    required double chapterNumber,
    required int positionPage,
    required int totalPages,
  }) async {
    if (totalPages <= 0 ||
        positionPage / totalPages <
            ref.read(trackingPrefsProvider).syncThreshold) {
      return;
    }
    await syncEpisodeProgress(media: media, episodeNumber: chapterNumber);
  }

  Future<void> syncEpisodeProgress({
    required UnifiedMedia media,
    required double episodeNumber,
    int? season,
  }) => markEpisodes(
    media,
    [UnifiedEpisode(id: '', number: episodeNumber, season: season)],
  );

  Future<EpisodeTracking> _loadProgress(UnifiedMedia media) async {
    final key = trackingMediaKey(media);
    final saved = ref.read(episodeTrackingProvider)[key];
    if (saved != null) return saved;
    final threshold = ref.read(trackingPrefsProvider).syncThreshold;
    final entries = await ref.read(historyRepositoryProvider).allForMedia(
      media.storageKey,
    );
    return EpisodeTracking(completed: {
      for (final entry in entries)
        if (entry.total > 0 && entry.progress >= entry.total * threshold)
          trackingEpisodeKey(entry.itemNumber, entry.season),
    });
  }

  Future<void> markEpisodes(
    UnifiedMedia media,
    Iterable<UnifiedEpisode> episodes, {
    bool completed = true,
  }) async {
    if (_incognito) return;
    final key = trackingMediaKey(media);
    if (!_recording.add(key)) return;
    try {
      final existing = ref.read(episodeTrackingProvider)[key];
      final changes =
          {
                for (final episode in episodes)
                  if (episode.number.isFinite && episode.number > 0)
                    trackingEpisodeKey(episode.number, episode.season): episode,
              }.values
              .where(
                (episode) =>
                    existing == null || existing.contains(episode) != completed,
              )
              .toList();
      if (changes.isEmpty) return;
      final current = await _loadProgress(media);
      if (!ref.mounted || _incognito) return;
      final units = {...current.completed};
      for (final episode in changes) {
        final unit = trackingEpisodeKey(episode.number, episode.season);
        completed ? units.add(unit) : units.remove(unit);
      }
      final next = EpisodeTracking(
        completed: units,
        previousSessions: current.previousSessions,
        startedAt: current.startedAt,
      );
      await ref.read(episodeTrackingProvider.notifier).save(key, next);
      if (!ref.mounted || _incognito || next.session > 1) return;

      try {
        final local = trackers.firstWhere((tracker) => tracker.type == TrackerType.local);
        final previous = await local.fetchUserListItem(
          mediaId: media.storageKey,
          mediaType: media.type,
        );
        if (!ref.mounted || _incognito) return;
        final progress = next.completed.length.toDouble();
        final total = media.chapters ?? media.episodes;
        final status = total != null && total > 0 && progress >= total
            ? TrackedStatus.completed
            : completed && previous?.status == TrackedStatus.completed
            ? TrackedStatus.completed
            : TrackedStatus.watching;
        await local.updateListItem(
          media: media,
          trackingId: media.storageKey,
          progress: completed && previous != null && previous.progress > progress
              ? previous.progress
              : progress,
          status: status,
        );
        if (!ref.mounted) return;
        ref.invalidate(mediaTrackingProvider(TrackingQuery(TrackerType.local, media)));
        ref.invalidate(cloudLibraryProvider);
      } catch (error, stack) {
        _log.e('Local library update failed', error, stack);
      }
      if (!ref.mounted || _incognito) return;
      if (completed) {
        await _enqueue(media, changes);
      } else {
        final queue = ref.read(trackingQueueProvider);
        for (final update in queue.values) {
          if (trackingMediaKey(update.media) == key &&
              update.exact &&
              changes.any((episode) =>
                  episode.number == update.progress && episode.season == update.season)) {
            await ref.read(trackingQueueProvider.notifier).remove(update);
          }
        }
      }
    } catch (error, stack) {
      _log.e('Tracking update failed', error, stack);
    } finally {
      _recording.remove(key);
    }
  }

  Future<void> startRewatch(UnifiedMedia media) async {
    if (_incognito) return;
    final key = trackingMediaKey(media);
    if (!_recording.add(key)) return;
    try {
      final current = await _loadProgress(media);
      if (!ref.mounted || _incognito || current.completed.isEmpty) return;
      await ref.read(episodeTrackingProvider.notifier).save(
        key,
        EpisodeTracking(startedAt: DateTime.now(), previousSessions: [
          ...current.previousSessions,
          current.completed,
        ]),
      );
    } finally {
      _recording.remove(key);
    }
  }

  Future<void> _enqueue(
    UnifiedMedia media,
    List<UnifiedEpisode> episodes,
  ) async {
    final prefs = ref.read(trackingPrefsProvider);
    final enabled = trackers.where(
      (tracker) =>
          tracker.type != TrackerType.local &&
          prefs.isTrackerEnabled(tracker.type) &&
          tracker.supportsMediaType(media.type),
    );
    if (enabled.isEmpty) return;
    final links = await ref.read(trackerLinkProvider(media.storageKey).future);
    if (!ref.mounted || _incognito) return;
    final profiles = ref.read(trackerProfileProvider);
    final updates = <TrackingUpdate>[];
    for (final tracker in enabled) {
      final id = links[tracker.type]?.trackingId;
      final account = profiles[tracker.type]?.id;
      if (id == null || account == null) continue;
      if (tracker is EpisodeTrackingService && media.type == MediaType.TV) {
        for (final episode in episodes) {
          if (episode.season == null || episode.number != episode.number.round()) {
            continue;
          }
          updates.add(TrackingUpdate(
            media: media,
            tracker: tracker.type,
            accountId: account,
            trackingId: id,
            progress: episode.number,
            season: episode.season,
            exact: true,
          ));
        }
      } else if (media.type != MediaType.TV) {
        final value = episodes.fold<double>(
          0,
          (max, episode) => episode.number > max ? episode.number : max,
        );
        if (value <= 0) continue;
        updates.add(TrackingUpdate(
          media: media,
          tracker: tracker.type,
          accountId: account,
          trackingId: id,
          progress: value,
        ));
      }
    }
    if (updates.isEmpty) return;
    await ref.read(trackingQueueProvider.notifier).enqueue(updates);
    unawaited(retryPending());
  }

  Future<void> synchronizeProgress(UnifiedMedia media, double target) async {
    if (_incognito || media.type == MediaType.TV || target <= 0) return;
    final links = await ref.read(trackerLinkProvider(media.storageKey).future);
    if (!ref.mounted || _incognito) return;
    final profiles = ref.read(trackerProfileProvider);
    final prefs = ref.read(trackingPrefsProvider);
    final updates = <TrackingUpdate>[];
    for (final type in linearTrackingTypes) {
      if (!prefs.isTrackerEnabled(type)) continue;
      final tracker = trackers.firstWhere((tracker) => tracker.type == type);
      if (!tracker.supportsMediaType(media.type)) continue;
      final id = links[type]?.trackingId;
      final account = profiles[type]?.id;
      if (id == null || account == null) continue;
      updates.add(TrackingUpdate(
        media: media,
        tracker: type,
        accountId: account,
        trackingId: id,
        progress: target,
        explicit: true,
      ));
    }
    await ref.read(trackingQueueProvider.notifier).enqueue(updates);
    await retryPending();
  }

  Future<void> retryPending() async {
    if (_incognito) return;
    if (_syncing) {
      _retryRequested = true;
      return;
    }
    _syncing = true;
    try {
      final queue = ref.read(trackingQueueProvider);
      for (final update in queue.values) {
        if (!ref.mounted || _incognito) return;
        final prefs = ref.read(trackingPrefsProvider);
        final account = ref.read(trackerProfileProvider)[update.tracker]?.id;
        if (account != update.accountId || !prefs.isTrackerEnabled(update.tracker)) {
          continue;
        }
        final tracker = trackers.firstWhere((tracker) => tracker.type == update.tracker);
        try {
          if (!await tracker.isAuthenticated) continue;
          final links = await ref.read(
            trackerLinkProvider(update.media.storageKey).future,
          );
          if (!ref.mounted || _incognito) return;
          final currentId = links[update.tracker]?.trackingId;
          if (currentId != update.trackingId ||
              ref.read(trackerProfileProvider)[update.tracker]?.id != update.accountId ||
              ref.read(trackingQueueProvider)[update.key] != update) {
            continue;
          }
          if (update.exact && tracker is EpisodeTrackingService) {
            await tracker.markEpisode(
              trackingId: update.trackingId,
              season: update.season!,
              episode: update.progress.toInt(),
            );
          } else if (!update.exact) {
            final item = await tracker.fetchUserListItem(
              mediaId: update.trackingId,
              mediaType: update.media.type,
            );
            if (!ref.mounted || _incognito) return;
            final baseline = item?.progress ?? 0;
            final saved = ref.read(episodeTrackingProvider)[
              trackingMediaKey(update.media)
            ];
            final completed = saved != null && saved.previousSessions.isNotEmpty
                ? saved.previousSessions.first
                : saved?.completed ?? const <String>{};
            final target = update.explicit
                ? update.progress
                : contiguousTrackingProgress(completed, baseline);
            if (ref.read(trackerProfileProvider)[update.tracker]?.id !=
                    update.accountId ||
                ref.read(trackingQueueProvider)[update.key] != update) {
              continue;
            }
            if (baseline < target) {
              final total = update.media.chapters ?? update.media.episodes;
              await tracker.updateListItem(
                media: update.media,
                trackingId: update.trackingId,
                progress: target,
                status: update.explicit
                    ? null
                    : item?.status == TrackedStatus.completed ||
                          (total != null && total > 0 && target >= total)
                    ? TrackedStatus.completed
                    : TrackedStatus.watching,
              );
            }
          } else {
            continue;
          }
          if (!ref.mounted) return;
          await ref.read(trackingQueueProvider.notifier).remove(update);
          ref.read(syncErrorsProvider.notifier).clearError(update.key);
          ref.invalidate(mediaTrackingProvider(TrackingQuery(update.tracker, update.media)));
          ref.invalidate(cloudLibraryProvider);
        } catch (error, stack) {
          if (ref.mounted) {
            final raw = error
                .toString()
                .replaceFirst(RegExp(r'^(Bad state|Exception|StateError):\s*'), '')
                .trim();
            ref.read(syncErrorsProvider.notifier).setError(
              update.key,
              raw.isEmpty ? 'Sync failed' : raw,
            );
          }
          _log.w('Sync pending for ${update.tracker.displayName}', [error, stack]);
        }
      }
    } finally {
      _syncing = false;
      if (_retryRequested && ref.mounted) {
        _retryRequested = false;
        unawaited(retryPending());
      }
    }
  }
}
