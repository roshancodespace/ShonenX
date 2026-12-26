import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/discovery/domain/models/home_section.dart';
import 'package:shonenx/features/discovery/domain/models/search_filter_options.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/features/discovery/providers/home_feed_provider.dart';
import 'package:shonenx/features/discovery/providers/home_sections_provider.dart';
import 'package:shonenx/features/discovery/providers/search_provider.dart';
import 'package:shonenx/features/discovery/providers/source_catalogs_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_category.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/models/paginated_result.dart';
import 'package:shonenx/source_engine/models/source_catalog.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/anime_source.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/source_registry.dart';

const metadata = SourceInfo(
  id: 'anilist',
  name: 'AniList',
  type: SourceType.metadata,
  mediaType: MediaType.ANIME,
  metadataOnly: true,
);
const extension = SourceInfo(
  id: 'anime',
  name: 'Anime source',
  type: SourceType.extension,
  engineId: 'aniyomi',
  mediaType: MediaType.ANIME,
  supportsLatest: true,
);

class _Tracker extends Fake implements RemoteTracker {
  @override
  Future<PaginatedResult<UnifiedMedia>> search(
    String query, {
    int page = 1,
    required MediaType type,
    List<String>? genres,
    List<String>? tags,
    SearchSort sort = SearchSort.popularity,
    SearchStatusFilter status = SearchStatusFilter.all,
    SearchFormatFilter format = SearchFormatFilter.all,
    Duration? cacheDuration,
    AdultContentMode adultMode = AdultContentMode.safe,
  }) async => PaginatedResult(
    items: [
      UnifiedMedia(
        id: 'metadata',
        type: type,
        title: MediaTitle(english: query),
      ),
    ],
    hasNextPage: false,
  );
}

class _Extension extends Fake implements AnimeSource {
  @override
  Future<List<UnifiedMedia>> search(
    String query,
    MediaType type, {
    int page = 1,
    bool isAdult = false,
    List<String> sort = const ['SEARCH_MATCH'],
    List<String> genres = const [],
    List<String> tags = const [],
    bool forceRefresh = false,
  }) async => [
    UnifiedMedia(
      id: 'extension',
      type: type,
      title: MediaTitle(english: query),
    ),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('metadata and extension can coexist in one search', () async {
    SharedPreferences.setMockInitialValues({
      'discovery_sources': [metadata.key, extension.key],
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer.test(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        metadataSourcesProvider.overrideWithValue([metadata]),
        discoveryTrackerProvider(metadata.id).overrideWithValue(_Tracker()),
        availableVideoSourcesProvider.overrideWith((ref) async => [extension]),
        animeSourceProvider(extension).overrideWithValue(_Extension()),
      ],
    );
    final args = const SearchArgs(query: 'test');
    final subscription = container.listen(searchProvider(args), (_, _) {});
    addTearDown(subscription.close);
    final result = await container.read(searchProvider(args).future);
    expect(
      result!.items.map((m) => m.id),
      unorderedEquals(['metadata', 'extension']),
    );
  });

  test(
    'legacy metadata preference and rows migrate without losing order',
    () async {
      const old = HomeSection(
        id: 'popular_anime',
        title: 'My popular row',
        type: HomeSectionType.discovery,
        targetMediaType: MediaType.ANIME,
        trackerCategory: TrackerCategory.popular,
        disabled: true,
      );
      SharedPreferences.setMockInitialValues({
        'discovery_mode': 'tracker',
        'discovery_metadata_tracker_id': 'anilist',
        'home_layout_tracker_anilist': [old.toJson()],
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          discoverySourcesProvider.overrideWithValue([metadata, extension]),
          sourceCatalogsProvider(metadata).overrideWith(
            (ref) async => [
              const SourceCatalog('Popular', 'Popular Anime', MediaType.ANIME),
              const SourceCatalog(
                'Trending',
                'Trending Anime',
                MediaType.ANIME,
              ),
            ],
          ),
          sourceCatalogsProvider(extension).overrideWith(
            (ref) async => [
              const SourceCatalog('popular', 'Popular', MediaType.ANIME),
              const SourceCatalog('latest', 'Latest', MediaType.ANIME),
            ],
          ),
        ],
      );
      final sub = container.listen(homeSectionsProvider, (_, _) {});
      addTearDown(sub.close);
      expect(container.read(discoveryPrefsProvider).activeSources, [
        metadata.key,
      ]);
      await container.read(sourceCatalogsProvider(metadata).future);
      await container.pump();
      final migrated = container.read(homeSectionsProvider).first;
      expect(migrated.sourceKey, metadata.key);
      expect(migrated.title, old.title);
      expect(migrated.disabled, isTrue);
      expect(container.read(homeSectionsProvider).length, 2);

      container
          .read(discoveryPrefsProvider.notifier)
          .toggleSource(extension.key);
      await container.read(sourceCatalogsProvider(extension).future);
      await container.pump();
      final rows = container.read(homeSectionsProvider);
      final popular = rows.singleWhere(
        (row) => row.sourceKey == extension.key && row.catalogId == 'popular',
      );
      expect(popular.disabled, isFalse);
      final latest = rows.singleWhere(
        (row) => row.sourceKey == extension.key && row.catalogId == 'latest',
      );
      expect(latest.disabled, isTrue);

      final notifier = container.read(homeSectionsProvider.notifier);
      notifier.updateSection(latest.copyWith(disabled: false));
      notifier.reorder(rows.indexOf(latest), 0);
      container.invalidate(homeSectionsProvider);
      expect(container.read(homeSectionsProvider).first.id, latest.id);
      expect(container.read(homeSectionsProvider).first.disabled, isFalse);

      container
          .read(discoveryPrefsProvider.notifier)
          .toggleSource(extension.key);
      expect(
        container
            .read(homeFeedSectionsProvider)
            .where((row) => row.sourceInfo == extension),
        isEmpty,
      );
      container
          .read(discoveryPrefsProvider.notifier)
          .toggleSource(extension.key);
      await container.pump();
      expect(
        container.read(homeFeedSectionsProvider).first.sourceInfo,
        extension,
      );
    },
  );
}
