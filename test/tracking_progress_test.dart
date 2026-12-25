import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/sync_engine.dart';
import 'package:shonenx/features/tracking/providers/episode_tracking_provider.dart';
import 'package:shonenx/features/tracking/providers/tracking_queue_provider.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

void main() {
  test('episode completion is season-aware and does not fill gaps', () {
    final first = trackingEpisodeKey(1, 1);
    final second = trackingEpisodeKey(1, 2);
    final tracking = EpisodeTracking(completed: {first, second});
    expect(
      tracking.contains(const UnifiedEpisode(id: 's1', number: 1, season: 1)),
      isTrue,
    );
    expect(
      tracking.contains(const UnifiedEpisode(id: 's2', number: 1, season: 2)),
      isTrue,
    );
    expect(
      tracking.contains(const UnifiedEpisode(id: 's3', number: 1, season: 3)),
      isFalse,
    );
    expect(
      contiguousTrackingProgress({
        trackingEpisodeKey(1, null),
        trackingEpisodeKey(3, null),
      }, 0),
      1,
    );
    expect(
      contiguousTrackingProgress({trackingEpisodeKey(6, null)}, 5),
      6,
    );
    expect(
      HistoryEntrySchema.indexes['mediaId_itemNumber']!.properties
          .map((property) => property.name),
      ['mediaId', 'season', 'itemNumber'],
    );
  });

  test('sessions and account-bound pending updates survive restart', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final media = UnifiedMedia(
      id: '42',
      type: MediaType.TV,
      origin: const MediaRef.tracker('trakt', '42'),
    );
    final key = trackingMediaKey(media);
    final current = EpisodeTracking(
      completed: {trackingEpisodeKey(1, 2)},
      previousSessions: [
        {trackingEpisodeKey(1, 1), trackingEpisodeKey(1, 2)},
      ],
      startedAt: DateTime.utc(2026, 1, 1),
    );
    final first = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    await first.read(episodeTrackingProvider.notifier).save(key, current);
    final pending = TrackingUpdate(
      media: media,
      tracker: TrackerType.trakt,
      accountId: 'account',
      trackingId: '42',
      progress: 1,
      season: 2,
      exact: true,
    );
    await first.read(trackingQueueProvider.notifier).enqueue([pending]);
    first.dispose();

    final restored = ProviderContainer.test(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    final progress = restored.read(episodeTrackingForMediaProvider(key))!;
    expect(progress.session, 2);
    expect(progress.totalCompleted, 3);
    expect(progress.startedAt, current.startedAt);
    final restoredUpdate = restored.read(trackingQueueProvider).values.single;
    expect(restoredUpdate.key, pending.key);
    expect(restoredUpdate.accountId, 'account');
    expect(restoredUpdate.season, 2);
    expect(restoredUpdate.media.storageKey, media.storageKey);
  });

  test('linearTrackingTypes includes simkl and trakt for non-TV sync', () {
    expect(
      linearTrackingTypes,
      containsAll([
        TrackerType.anilist,
        TrackerType.myanimelist,
        TrackerType.kitsu,
        TrackerType.simkl,
        TrackerType.trakt,
        TrackerType.mangabaka,
      ]),
    );
  });

  test('syncErrorsProvider records and clears per-update errors', () {
    final container = ProviderContainer.test();
    expect(container.read(syncErrorsProvider), isEmpty);

    final notifier = container.read(syncErrorsProvider.notifier);
    notifier.setError('trakt:101', 'Trakt rejected this request (403 Forbidden).');
    expect(
      container.read(syncErrorsProvider),
      {'trakt:101': 'Trakt rejected this request (403 Forbidden).'},
    );

    notifier.clearError('missing');
    expect(container.read(syncErrorsProvider), hasLength(1));

    notifier.clearError('trakt:101');
    expect(container.read(syncErrorsProvider), isEmpty);
  });
}
