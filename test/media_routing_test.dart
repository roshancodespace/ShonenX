import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/reading_library_page.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/models/paginated_result.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('legacy primary migrates only to supported media', () {
    final prefs = TrackingPrefsState.fromMap({
      'primaryTracker': 'anilist',
      'autoTrackPrimary': true,
    });
    expect(prefs.primaryFor(MediaType.ANIME), TrackerType.anilist);
    expect(prefs.primaryFor(MediaType.MANGA), TrackerType.anilist);
    expect(prefs.primaryFor(MediaType.NOVEL), TrackerType.anilist);
    expect(prefs.primaryFor(MediaType.TV), isNull);
    expect(prefs.primaryFor(MediaType.MOVIE), isNull);
    expect(prefs.autoLink, isTrue);
    expect(TrackingPrefsState.fromJson(prefs.toJson()).primaryTrackers,
        prefs.primaryTrackers);
  });

  test('compatible defaults are independent and survive account changes', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer.test(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    final notifier = container.read(trackingPrefsProvider.notifier);
    notifier.setPrimaryTracker(MediaType.ANIME, TrackerType.anilist);
    notifier.setPrimaryTracker(MediaType.MANGA, TrackerType.mangabaka);
    notifier.setPrimaryTracker(MediaType.TV, TrackerType.trakt);
    notifier.setPrimaryTracker(MediaType.TV, TrackerType.mangabaka);
    notifier.toggleTracker(TrackerType.trakt, false);
    final assignments = container.read(trackingPrefsProvider);
    expect(assignments.primaryFor(MediaType.ANIME), TrackerType.anilist);
    expect(assignments.primaryFor(MediaType.MANGA), TrackerType.mangabaka);
    expect(assignments.primaryFor(MediaType.TV), TrackerType.trakt);
    expect(resolvePrimaryTracker(MediaType.TV, TrackerType.trakt, {
      TrackerType.anilist,
    }), TrackerType.local);
    expect(resolvePrimaryTracker(MediaType.TV, null, {
      TrackerType.anilist, TrackerType.trakt,
    }), TrackerType.trakt);
  });

  test('media preferences distinguish origins and media types', () {
    const origin = MediaRef.tracker('anilist', '42');
    const first = MediaArgs(mediaTitle: 'Title', type: MediaType.ANIME, origin: origin);
    expect(first.preferenceKey, first.copyWith(mediaTitle: 'Another title').preferenceKey);
    expect(first.preferenceKey, isNot(const MediaArgs(
      mediaTitle: 'Title', type: MediaType.MANGA, origin: origin,
    ).preferenceKey));
    expect(first.preferenceKey, isNot(const MediaArgs(
      mediaTitle: 'Title', type: MediaType.ANIME,
      origin: MediaRef.tracker('myanimelist', '42'),
    ).preferenceKey));
  });

  test('source defaults use qualified keys and do not adopt ambiguous ids', () async {
    const a = SourceInfo(id: 'same', name: 'A', type: SourceType.extension,
        mediaType: MediaType.ANIME, engineId: 'aniyomi');
    const b = SourceInfo(id: 'same', name: 'B', type: SourceType.extension,
        mediaType: MediaType.ANIME, engineId: 'cloudstream');
    SharedPreferences.setMockInitialValues({'source_order_VIDEO': ['same']});
    final storage = await SharedPreferences.getInstance();
    expect(defaultSourceKey(MediaType.ANIME, [a, b], {}, storage), isNull);
    expect(defaultSourceKey(MediaType.ANIME, [a], {}, storage), a.key);
    expect(prioritizeSource([a, b], b.key), [b, a]);
    final container = ProviderContainer.test(
      overrides: [sharedPreferencesProvider.overrideWithValue(storage)],
    );
    final notifier = container.read(sourceDefaultsProvider.notifier);
    await notifier.setDefault(MediaType.ANIME, a.key);
    await notifier.setDefault(MediaType.TV, b.key);
    expect(container.read(sourceDefaultsProvider), {
      MediaType.ANIME: a.key, MediaType.TV: b.key,
    });
    await notifier.setDefault(MediaType.ANIME, null);
    expect(defaultSourceKey(MediaType.ANIME, [a], container.read(sourceDefaultsProvider), storage), '');
  });

  test('filtered library pagination follows upstream continuation', () async {
    final pages = {
      1: const PaginatedResult(items: [1, 2], hasNextPage: true),
      2: const PaginatedResult(items: [3, 4], hasNextPage: true),
      3: const PaginatedResult(items: [6], hasNextPage: false),
    };
    Future<PaginatedResult<int>> fetch(int page) async => pages[page]!;
    final first = await readingLibraryPage(
      page: 1, fetch: fetch, matches: (item) => item.isEven, pageSize: 2,
    );
    final second = await readingLibraryPage(
      page: 2, fetch: fetch, matches: (item) => item.isEven, pageSize: 2,
    );
    expect(first.items, [2, 4]);
    expect(first.hasNextPage, isTrue);
    expect(second.items, [6]);
    expect(second.hasNextPage, isFalse);
  });

  test('legacy incognito migrates without dropping tracker settings', () async {
    SharedPreferences.setMockInitialValues({
      'app_tracking_prefs': jsonEncode({'isIncognito': true, 'primaryTracker': 'trakt'}),
    });
    final storage = await SharedPreferences.getInstance();
    migrateLegacyIncognito(storage);
    expect(jsonDecode(storage.getString('security_prefs')!)['incognitoMode'], isTrue);
    final tracking = jsonDecode(storage.getString('app_tracking_prefs')!);
    expect(tracking['isIncognito'], isNull);
    expect(tracking['primaryTracker'], 'trakt');
  });
}
