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
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/adapters/anime_source_adapter.dart';
import 'package:shonenx/source_engine/models/paginated_result.dart';
import 'package:shonenx/source_engine/models/source_catalog.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/cinemeta_source.dart';
import 'package:shonenx/source_engine/providers/anime_source.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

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

class _CatalogSession extends Fake implements fw.ExtensionSession {
  @override
  final fw.ExtensionSource source;
  String? catalogId;
  Map<String, String>? extras;
  int? page;

  _CatalogSession(this.source);

  @override
  Future<List<dynamic>> getFilterList() async => [];

  @override
  Future<List<fw.CatalogDescriptor>> getCatalogs() async => [
    for (final catalog in source.metadata['manifest']['catalogs'] as List)
      fw.CatalogDescriptor.fromJson({
        ...Map<String, dynamic>.from(catalog as Map),
        'extras': catalog['extra'],
      }),
  ];

  @override
  Future<fw.MediaPage> getCatalog(
    fw.CatalogDescriptor catalog, {
    int page = 1,
    Map<String, String> extras = const {},
    fw.CancellationToken? cancellationToken,
  }) async {
    catalogId = catalog.id;
    this.extras = extras;
    this.page = page;
    return const fw.MediaPage(items: [], hasNextPage: true);
  }
}

void main() {
  test('universal search excludes incompatible and unconfigured sources', () {
    const sources = [
      SourceInfo(
        id: 'movie',
        name: 'Movies',
        type: SourceType.extension,
        mediaType: MediaType.MOVIE,
        searchableTypes: ['movie'],
      ),
      SourceInfo(
        id: 'setup',
        name: 'Setup',
        type: SourceType.extension,
        mediaType: MediaType.MOVIE,
        configurationRequired: true,
      ),
      SourceInfo(
        id: 'adult',
        name: 'Adult',
        type: SourceType.extension,
        mediaType: MediaType.MOVIE,
        isNsfw: true,
      ),
      SourceInfo(
        id: 'catalog',
        name: 'Catalog',
        type: SourceType.extension,
        mediaType: MediaType.MOVIE,
        canSearch: false,
      ),
    ];
    expect(
      universalSearchTargets(
        sources,
        MediaType.MOVIE,
        allowAdult: false,
      ).map((source) => source.id),
      ['movie'],
    );
    expect(
      universalSearchTargets(sources, MediaType.TV, allowAdult: false),
      isEmpty,
    );
    expect(
      const SearchArgs(query: 'test', allSources: true),
      isNot(const SearchArgs(query: 'test')),
    );
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  test('Cinemeta exposes and sends native genre filters', () async {
    for (final info in cinemetaSources) {
      final source = cinemetaRuntimeSource(info.mediaType);
      final session = _CatalogSession(source);
      final adapter = AnimeSourceAdapter(
        sourceInfo: info,
        source: source,
        session: session,
      );
      final genre = (await adapter.getFilterSchema()).single;
      expect(genre.id, 'genre');
      expect(genre.options.any((option) => option.id == 'Action'), isTrue);
      expect(
        genre.options.any((option) => option.id == 'Reality-TV'),
        info.mediaType == MediaType.TV,
      );
      final result = await adapter.searchPage(
        '',
        info.mediaType,
        page: 2,
        filterSelections: {
          'genre': ['Action'],
        },
      );
      expect(session.catalogId, 'top');
      expect(session.extras, {'genre': 'Action'});
      expect(session.page, 2);
      expect(result.hasNextPage, isTrue);

      final protocol = info.mediaType == MediaType.MOVIE ? 'movie' : 'series';
      await adapter.getCatalogPage(
        'catalog:$protocol:imdbRating',
        info.mediaType,
        genre: 'Comedy',
      );
      expect(session.catalogId, 'imdbRating');
      expect(session.extras, {'genre': 'Comedy'});
    }
  });

  test(
    'automatic discovery follows tracker capabilities and keeps extensions',
    () async {
      const manga = SourceInfo(
        id: 'mangabaka',
        name: 'MangaBaka',
        type: SourceType.metadata,
        mediaType: MediaType.MANGA,
      );
      const mal = SourceInfo(
        id: 'myanimelist',
        name: 'MyAnimeList',
        type: SourceType.metadata,
        mediaType: MediaType.ANIME,
      );
      const movies = SourceInfo(
        id: 'simkl',
        name: 'Simkl',
        type: SourceType.metadata,
        mediaType: MediaType.MOVIE,
      );
      SharedPreferences.setMockInitialValues({
        'discovery_auto_tracker': true,
        'discovery_sources': [metadata.key, extension.key],
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          metadataSourcesProvider.overrideWithValue([
            metadata,
            manga,
            mal,
            movies,
            ...cinemetaSources,
          ]),
          discoverySourcesProvider.overrideWithValue([
            metadata,
            manga,
            mal,
            movies,
            ...cinemetaSources,
            extension,
          ]),
          for (final source in [
            metadata,
            manga,
            mal,
            movies,
            ...cinemetaSources,
            extension,
          ])
            sourceCatalogsProvider(source).overrideWith(
              (ref) async => [
                SourceCatalog('popular', 'Popular', source.mediaType),
              ],
            ),
        ],
      );
      final subscription = container.listen(
        homeFeedSectionsProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      final tracker = container.read(trackingPrefsProvider.notifier);
      final discovery = container.read(discoveryPrefsProvider.notifier);
      expect(container.read(discoveryPrefsProvider).keysFor(MediaType.ANIME), [
        extension.key,
        metadata.key,
      ]);
      tracker.setPrimaryTracker(MediaType.ANIME, TrackerType.myanimelist);
      await container.read(sourceCatalogsProvider(mal).future);
      await container.pump();
      expect(container.read(discoveryPrefsProvider).keysFor(MediaType.ANIME), [
        extension.key,
        mal.key,
      ]);
      expect(
        container
            .read(discoveryPrefsProvider)
            .automaticMetadata[MediaType.MANGA],
        manga.key,
      );
      expect(
        container
            .read(discoveryPrefsProvider)
            .automaticMetadata[MediaType.MOVIE],
        cinemetaSources.first.key,
      );
      expect(
        container.read(homeFeedSectionsProvider).map((row) => row.sourceInfo),
        containsAll([mal, extension]),
      );
      expect(
        container.read(homeFeedSectionsProvider).map((row) => row.sourceInfo),
        isNot(contains(metadata)),
      );
      discovery.setAutoTracker(false);
      expect(container.read(discoveryPrefsProvider).activeSources, [
        metadata.key,
        extension.key,
      ]);
      tracker.setPrimaryTracker(MediaType.MANGA, TrackerType.mangabaka);
      expect(container.read(discoveryPrefsProvider).keysFor(MediaType.ANIME), [
        metadata.key,
        extension.key,
      ]);
      discovery.setAutoTracker(true);
      expect(
        container
            .read(discoveryPrefsProvider)
            .automaticMetadata[MediaType.MANGA],
        manga.key,
      );
      discovery.toggleSource(mal.key);
      expect(container.read(discoveryPrefsProvider).autoTracker, isFalse);
      expect(container.read(discoveryPrefsProvider).activeSources, [
        extension.key,
        mal.key,
      ]);
    },
  );

  test(
    'unselected Cinemeta media remain discoverable without changing prefs',
    () async {
      SharedPreferences.setMockInitialValues({
        'discovery_auto_tracker': false,
        'discovery_sources': [metadata.key],
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          discoverySourcesProvider.overrideWithValue([
            metadata,
            ...cinemetaSources,
          ]),
        ],
      );
      final subscription = container.listen(
        discoveryMediaTypesProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      expect(
        container.read(discoveryMediaTypesProvider),
        containsAll([MediaType.ANIME, MediaType.MOVIE, MediaType.TV]),
      );
      final discovery = container.read(discoveryPrefsProvider);
      expect(discovery.activeSources, [metadata.key]);
      expect(
        discoveryTargets(
          container.read(discoverySourcesProvider),
          discovery,
          MediaType.MOVIE,
          keys: [cinemetaSources.first.key],
        ),
        [cinemetaSources.first],
      );
      expect(container.read(discoveryPrefsProvider).activeSources, [
        metadata.key,
      ]);
    },
  );

  test('reordering visible home sections keeps hidden rows in place', () async {
    final first = continueSection(MediaType.ANIME);
    final hidden = continueSection(MediaType.NOVEL);
    final last = continueSection(MediaType.MANGA);
    SharedPreferences.setMockInitialValues({
      'discovery_sources': <String>[],
      'home_sections': [first.toJson(), hidden.toJson(), last.toJson()],
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer.test(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        discoverySourcesProvider.overrideWithValue([]),
      ],
    );
    final subscription = container.listen(homeSectionsProvider, (_, _) {});
    addTearDown(subscription.close);
    final layout = container.read(homeSectionsProvider.notifier);
    layout.reorderVisible([first.id, last.id], 0, 2);
    expect(container.read(homeSectionsProvider).map((row) => row.id), [
      last.id,
      hidden.id,
      first.id,
    ]);
    final renamed = first.copyWith(title: 'My queue', customTitle: true);
    layout.updateSection(renamed);
    expect(HomeSection.fromJson(renamed.toJson()).customTitle, isTrue);
    expect(container.read(homeSectionsProvider).last.title, 'My queue');
  });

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
