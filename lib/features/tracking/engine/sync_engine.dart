import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_list_item.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/providers/media_tracking_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_link_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';

final syncEngineProvider = Provider<SyncEngine>((ref) => SyncEngine(ref));

class SyncEngine {
  final Ref ref;

  final Set<String> _sessionSyncedCache = {};

  final _log = AppLogger.scope(SyncEngine);

  SyncEngine(this.ref);

  // Normalize episode/chapter numbers so 1.0 and 1 produce the same session key.
  String _sessionKey(String mediaId, double number) {
    final n = number % 1 == 0 ? number.toInt().toString() : number.toString();
    return '${mediaId}_$n';
  }

  Future<void> processPlayback({
    required UnifiedMedia media,
    required double episodeNumber,
    required Duration position,
    required Duration duration,
  }) {
    if (duration.inSeconds <= 0) return Future.value();
    return _processProgress(
      logScope: 'processPlayback',
      media: media,
      number: episodeNumber,
      unitLabel: 'Ep',
      progressPercent: position.inSeconds / duration.inSeconds,
    );
  }

  Future<void> processReading({
    required UnifiedMedia media,
    required double chapterNumber,
    required int positionPage,
    required int totalPages,
  }) {
    if (totalPages <= 0) return Future.value();
    return _processProgress(
      logScope: 'processReading',
      media: media,
      number: chapterNumber,
      unitLabel: 'Ch',
      progressPercent: positionPage / totalPages,
    );
  }

  Future<void> _processProgress({
    required String logScope,
    required UnifiedMedia media,
    required double number,
    required String unitLabel,
    required double progressPercent,
  }) async {
    final log = _log.child(logScope);
    final sessionKey = _sessionKey(media.id, number);
    if (_sessionSyncedCache.contains(sessionKey)) return;

    final threshold = ref.read(trackingPrefsProvider).syncThreshold;
    log.v(
      'Progress ${(progressPercent * 100).toStringAsFixed(1)}% (Threshold: ${(threshold * 100).toInt()}%)',
    );

    if (progressPercent >= threshold) {
      _sessionSyncedCache.add(sessionKey);
      log.i('Threshold hit → syncing $unitLabel $number');
      await syncEpisodeProgress(media: media, episodeNumber: number);
    }
  }

  Future<void> syncEpisodeProgress({
    required UnifiedMedia media,
    required double episodeNumber,
  }) async {
    final log = _log.child('syncEpisodeProgress');

    final prefs = ref.read(trackingPrefsProvider);
    final isIncognito =
        ref.read(securityPrefsProvider).incognitoMode || prefs.isIncognito;

    if (isIncognito) {
      log.w('Incognito mode → sync skipped');
      return;
    }

    final enabledTrackers = ref
        .read(availableTrackersProvider)
        .where((t) => prefs.isTrackerEnabled(t.type))
        .toList();
    if (enabledTrackers.isEmpty) return;

    // Only load remote tracker links if at least one non-local tracker is enabled.
    final needsRemoteLinks = enabledTrackers.any(
      (t) => t.type != TrackerType.local,
    );
    final linkedIds = needsRemoteLinks
        ? await ref.read(trackerLinkProvider(media.storageKey).future)
        : const <TrackerType, dynamic>{};

    final eligible = <(TrackingService tracker, String trackingId)>[];
    for (final tracker in enabledTrackers) {
      final trackingId = tracker.type == TrackerType.local
          ? media.storageKey
          : linkedIds[tracker.type]?.trackingId;

      if (trackingId == null || trackingId.isEmpty) {
        log.d('Skip ${tracker.type.displayName} → not linked to media');
        continue;
      }

      eligible.add((tracker, trackingId));
    }

    if (eligible.isEmpty) return;

    // Check auth and fetch current data in parallel across all eligible trackers.
    final preflightResults = await Future.wait(
      eligible.map((e) async {
        final (tracker, trackingId) = e;

        if (!(await tracker.isAuthenticated)) {
          log.i('Skip ${tracker.type.displayName} → not authenticated/ready');
          return null;
        }

        TrackedListItem? currentData;
        if (ref.mounted) {
          try {
            final query = TrackingQuery(tracker.type, media);
            currentData = await ref.read(mediaTrackingProvider(query).future);
          } catch (err, st) {
            log.w(
              'Fetch current data failed (${tracker.type.displayName})',
              err,
              st,
            );
          }
        }

        return (tracker: tracker, trackingId: trackingId, data: currentData);
      }),
    );

    final syncTasks = <Future<void>>[];

    for (final result in preflightResults) {
      if (result == null) continue;
      final (:tracker, :trackingId, :data) = result;

      if (data != null && data.progress >= episodeNumber) {
        log.i(
          'Skip ${tracker.type.displayName} → ${tracker.type == TrackerType.local ? 'local' : 'cloud'} ahead (${data.progress})',
        );
        continue;
      }

      final totalCount = media.episodes;
      final isFinishedAll =
          totalCount != null && totalCount > 0 && episodeNumber >= totalCount;
      final updateStatus =
          (data?.status == TrackedStatus.completed || isFinishedAll)
          ? TrackedStatus.completed
          : TrackedStatus.watching;

      final query = TrackingQuery(tracker.type, media);
      syncTasks.add(
        tracker
            .updateListItem(
              media: media,
              trackingId: trackingId,
              progress: episodeNumber,
              status: updateStatus,
            )
            .then((_) {
              if (ref.mounted) {
                ref.invalidate(mediaTrackingProvider(query));
              }
              log.s(
                '${tracker.type.displayName} → Ep $episodeNumber ($updateStatus)',
              );
            })
            .catchError((e, st) {
              log.e('Sync failed (${tracker.type.displayName})', e, st);
              _sessionSyncedCache.remove(_sessionKey(media.id, episodeNumber));
            }),
      );
    }

    if (syncTasks.isNotEmpty) {
      log.d('Waiting for ${syncTasks.length} trackers');
      await Future.wait(syncTasks);
      log.s('Sync batch complete');
    }
  }
}
