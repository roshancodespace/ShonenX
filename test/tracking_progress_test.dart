import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/history/data/history_repository.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/history/providers/history_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_list_item.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/sync_engine.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/providers/episode_tracking_provider.dart';
import 'package:shonenx/features/tracking/providers/tracking_queue_provider.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

class _SecurityPrefs extends SecurityPrefsNotifier {
  @override
  SecurityPrefs build() => const SecurityPrefs();
}

class _History extends Fake implements HistoryRepository {
  @override
  Future<List<HistoryEntry>> allForMedia(String mediaId) async => [];
}

class _LocalTracker extends Fake implements TrackingService {
  double progress = 0;

  @override
  TrackerType get type => TrackerType.local;

  @override
  Future<TrackedListItem?> fetchUserListItem({
    required String mediaId,
    required MediaType mediaType,
  }) async =>
      TrackedListItem(status: TrackedStatus.watching, progress: progress);

  @override
  Future<void> updateListItem({
    required String trackingId,
    required UnifiedMedia media,
    TrackedStatus? status,
    double? progress,
    double? score,
  }) async {
    if (progress != null) this.progress = progress;
  }
}

void main() {
  test('manual episode completion stays season-aware and exact', () {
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
    expect(contiguousTrackingProgress({trackingEpisodeKey(6, null)}, 5), 6);
    expect(
      HistoryEntrySchema.indexes['mediaId_itemNumber']!.properties.map(
        (property) => property.name,
      ),
      ['mediaId', 'season', 'itemNumber'],
    );
  });

  test('regular seasons come first and specials retain season zero', () {
    const episodes = [
      UnifiedEpisode(id: 'special', number: 1, season: 0),
      UnifiedEpisode(id: 's2', number: 1, season: 2),
      UnifiedEpisode(id: 's1', number: 1, season: 1),
      UnifiedEpisode(id: 's1e2', number: 2, season: 1),
    ];
    expect(episodeSeasons(episodes), [1, 2, 0]);
    expect(episodeSeasonLabel(0), 'Specials');
    expect(episodeSeasonLabel(1), 'Season 1');
    expect(episodeSeasons([episodes.first]), [0]);
    expect(
      episodeSeasons([
        ...episodes,
        const UnifiedEpisode(id: 'default', number: 1),
      ]),
      [1, 2, null, 0],
    );
  });

  test('playback fills earlier episodes in the current season', () {
    const target = UnifiedEpisode(id: 's1e8', number: 8, season: 1);
    final completed = episodesThrough(target, const []);
    expect(
      completed.map((episode) => episode.number),
      List.generate(8, (i) => i + 1),
    );
    expect(completed.every((episode) => episode.season == 1), isTrue);
    expect(
      contiguousTrackingProgress({
        for (final episode in completed)
          trackingEpisodeKey(episode.number, episode.season),
      }, 0),
      8,
    );
  });

  test(
    'known earlier seasons are completed without specials or future episodes',
    () {
      const episodes = [
        UnifiedEpisode(id: 'special', number: 1, season: 0),
        UnifiedEpisode(id: 's1e1', number: 1, season: 1),
        UnifiedEpisode(id: 's1e2', number: 2, season: 1),
        UnifiedEpisode(id: 's2e1', number: 1, season: 2),
        UnifiedEpisode(id: 's2e2', number: 2, season: 2),
        UnifiedEpisode(id: 's2e3', number: 3, season: 2),
        UnifiedEpisode(id: 's2e4', number: 4, season: 2),
        UnifiedEpisode(id: 's3e1', number: 1, season: 3),
      ];
      expect(
        episodesThrough(episodes[5], episodes).map((episode) => episode.id),
        ['s1e1', 's1e2', 's2e1', 's2e2', 's2e3'],
      );
      expect(episodesThrough(episodes.first, episodes), [episodes.first]);
      expect(
        episodesThrough(episodes[5], const []).map((episode) => episode.season),
        [2, 2, 2],
      );
    },
  );

  test('playback advances cumulative progress after the threshold', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final local = _LocalTracker();
    final container = ProviderContainer.test(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        securityPrefsProvider.overrideWith(_SecurityPrefs.new),
        historyRepositoryProvider.overrideWithValue(_History()),
      ],
    );
    final engine = container.read(Provider((ref) => SyncEngine(ref, [local])));
    final media = UnifiedMedia(
      id: 'anime',
      type: MediaType.ANIME,
      episodes: 12,
    );
    final key = trackingMediaKey(media);

    Future<void> watch(double number, {int seconds = 90}) =>
        engine.processPlayback(
          media: media,
          episodeNumber: number,
          season: 1,
          position: Duration(seconds: seconds),
          duration: const Duration(seconds: 100),
        );

    await watch(8, seconds: 50);
    expect(container.read(episodeTrackingForMediaProvider(key)), isNull);

    await watch(8);
    expect(container.read(episodeTrackingForMediaProvider(key))!.completed, {
      for (var number = 1; number <= 8; number++)
        trackingEpisodeKey(number.toDouble(), 1),
    });
    expect(local.progress, 8);

    await watch(2);
    expect(local.progress, 8);

    await engine.markEpisodes(media, [
      const UnifiedEpisode(id: 'e10', number: 10, season: 1),
    ]);
    final manual = container.read(episodeTrackingForMediaProvider(key))!;
    expect(manual.completed, contains(trackingEpisodeKey(10, 1)));
    expect(manual.completed, isNot(contains(trackingEpisodeKey(9, 1))));

    await engine.startRewatch(media);
    await watch(3);
    final rewatch = container.read(episodeTrackingForMediaProvider(key))!;
    expect(rewatch.session, 2);
    expect(rewatch.completed, {
      for (var number = 1; number <= 3; number++)
        trackingEpisodeKey(number.toDouble(), 1),
    });
    expect(rewatch.previousSessions.single, manual.completed);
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
    notifier.setError(
      'trakt:101',
      'Trakt rejected this request (403 Forbidden).',
    );
    expect(container.read(syncErrorsProvider), {
      'trakt:101': 'Trakt rejected this request (403 Forbidden).',
    });

    notifier.clearError('missing');
    expect(container.read(syncErrorsProvider), hasLength(1));

    notifier.clearError('trakt:101');
    expect(container.read(syncErrorsProvider), isEmpty);
  });
}
