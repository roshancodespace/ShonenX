import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/localization/app_translation_scope.dart';
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx/features/discovery/presentation/widgets/discover/discover_grouped_results.dart';
import 'package:shonenx/features/discovery/presentation/widgets/discover/discover_landing_view.dart';
import 'package:shonenx/features/discovery/presentation/widgets/rows/horizontal_section.dart';
import 'package:shonenx/features/discovery/providers/search_provider.dart';
import 'package:shonenx/features/discovery/providers/source_catalogs_provider.dart';
import 'package:shonenx/features/discovery/providers/source_filters_provider.dart';
import 'package:shonenx/features/discovery/domain/models/search_filter_options.dart';
import 'package:shonenx/source_engine/models/source_catalog.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/manga_source.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/source_registry.dart';

class _DelayedMangaSource extends Fake implements MangaSource {
  final Future<List<UnifiedMedia>> Function() handler;

  _DelayedMangaSource(this.handler);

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
  }) => handler();
}

void main() {
  test(
    'source search retains failures instead of returning an empty page',
    () async {
      const source = SourceInfo(
        id: 'blocked',
        name: 'Blocked source',
        type: SourceType.extension,
        mediaType: MediaType.MANGA,
        baseUrl: 'https://example.org',
      );
      SharedPreferences.setMockInitialValues({
        'discovery_sources': <String>[
          'aniyomi:md_en',
          'aniyomi:md_es',
          'extension:empty_src',
          'aniyomi:pururin_all',
          'aniyomi:pururin_en',
          'aniyomi:pururin_ja',
          'aniyomi:h2r',
        ],
      });
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          metadataSourcesProvider.overrideWithValue(const []),
          availableMangaSourcesProvider.overrideWith((ref) async => [source]),
          mangaSourceProvider(source).overrideWith(
            (ref) => _DelayedMangaSource(() async {
              throw const SourceRequestFailure(
                SourceRequestFailureKind.verificationRequired,
              );
            }),
          ),
        ],
      );
      addTearDown(container.dispose);
      const args = SearchArgs(
        query: 'example',
        type: MediaType.MANGA,
        sources: ['blocked'],
      );
      final subscription = container.listen(
        multiSourceSearchProvider(args),
        (_, _) {},
      );
      addTearDown(subscription.close);
      for (var i = 0; i < 20; i++) {
        if (container.read(multiSourceSearchProvider(args)).isDone) break;
        await Future<void>.delayed(Duration.zero);
      }
      final grouped = container.read(multiSourceSearchProvider(args));
      expect(grouped.isDone, isTrue);
      expect(grouped.sections.single.items.hasError, isTrue);
      expect(grouped.failedCount, 1);

      final single = container.listen(searchProvider(args), (_, _) {});
      addTearDown(single.close);
      await expectLater(
        container.read(searchProvider(args).future),
        throwsA(
          isA<SourceRequestFailure>()
              .having(
                (error) => error.kind,
                'kind',
                SourceRequestFailureKind.verificationRequired,
              )
              .having((error) => error.sourceName, 'source', 'Blocked source'),
        ),
      );
    },
  );

  testWidgets(
    'multiSourceSearchProvider streams results progressively and DiscoverGroupedResults shows variant lang and arrow callback',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const sourceEn = SourceInfo(
        id: 'md_en',
        name: 'MangaDex',
        type: SourceType.extension,
        mediaType: MediaType.MANGA,
        lang: 'en',
        engineId: 'aniyomi',
      );
      const sourceEs = SourceInfo(
        id: 'md_es',
        name: 'MangaDex',
        type: SourceType.extension,
        mediaType: MediaType.MANGA,
        lang: 'es',
        engineId: 'aniyomi',
      );
      const sourceEmpty = SourceInfo(
        id: 'empty_src',
        name: 'EmptySource',
        type: SourceType.extension,
        mediaType: MediaType.MANGA,
        lang: 'en',
      );

      final esCompleter = Completer<List<UnifiedMedia>>();
      final emptyCompleter = Completer<List<UnifiedMedia>>();

      SharedPreferences.setMockInitialValues({
        'discovery_sources': <String>[
          'aniyomi:md_en',
          'aniyomi:md_es',
          'extension:empty_src',
          'aniyomi:pururin_all',
          'aniyomi:pururin_en',
          'aniyomi:pururin_ja',
          'aniyomi:h2r',
        ],
      });
      final preferences = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          metadataSourcesProvider.overrideWithValue(const []),
          availableMangaSourcesProvider.overrideWith(
            (ref) async => [sourceEn, sourceEs, sourceEmpty],
          ),
          mangaSourceProvider(sourceEn).overrideWith(
            (ref) => _DelayedMangaSource(
              () async => [
                UnifiedMedia(
                  id: '1',
                  type: MediaType.MANGA,
                  title: const MediaTitle(english: 'One Piece EN'),
                ),
              ],
            ),
          ),
          mangaSourceProvider(sourceEs).overrideWith(
            (ref) => _DelayedMangaSource(() => esCompleter.future),
          ),
          mangaSourceProvider(sourceEmpty).overrideWith(
            (ref) => _DelayedMangaSource(() => emptyCompleter.future),
          ),
        ],
      );
      addTearDown(container.dispose);

      const args = SearchArgs(query: 'one piece', type: MediaType.MANGA);
      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);
      SourceInfo? openedSource;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            builder: (context, child) => AppTranslationScope(child: child!),
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) {
                  final state = ref.watch(multiSourceSearchProvider(args));
                  return DiscoverGroupedResults(
                    state: state,
                    query: args.query,
                    hasActiveFilters: false,
                    scrollController: scrollController,
                    onOpenSource: (source) => openedSource = source,
                    onRetry: () {},
                    onResetAll: () {},
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump();

      expect(find.text('One Piece EN'), findsOneWidget);
      expect(find.text('EN'), findsWidgets);
      expect(find.text('ES'), findsOneWidget);
      expect(find.byType(HorizontalSection<UnifiedMedia>), findsNWidgets(3));

      emptyCompleter.complete(const []);
      await tester.pump();
      expect(find.text('EmptySource'), findsNothing);
      expect(find.byType(HorizontalSection<UnifiedMedia>), findsNWidgets(2));

      esCompleter.complete([
        UnifiedMedia(
          id: '2',
          type: MediaType.MANGA,
          title: const MediaTitle(english: 'One Piece ES'),
        ),
      ]);
      await tester.pump();

      expect(find.text('One Piece ES'), findsOneWidget);
      expect(container.read(multiSourceSearchProvider(args)).isDone, isTrue);

      await tester.tap(find.byIcon(Icons.arrow_forward_ios).first);
      expect(openedSource?.id, sourceEn.id);
    },
  );

  testWidgets(
    'Compact source filter preserves variant selection and search filter badge',
    (tester) async {
      const pAll = SourceInfo(
        id: 'pururin_all',
        name: 'Pururin',
        type: SourceType.extension,
        mediaType: MediaType.MANGA,
        lang: 'all',
        pkgName: 'eu.kanade.tachiyomi.extension.all.pururin',
        engineId: 'aniyomi',
      );
      const pEn = SourceInfo(
        id: 'pururin_en',
        name: 'Pururin',
        type: SourceType.extension,
        mediaType: MediaType.MANGA,
        lang: 'en',
        pkgName: 'eu.kanade.tachiyomi.extension.all.pururin',
        engineId: 'aniyomi',
      );
      const pJa = SourceInfo(
        id: 'pururin_ja',
        name: 'Pururin',
        type: SourceType.extension,
        mediaType: MediaType.MANGA,
        lang: 'ja',
        pkgName: 'eu.kanade.tachiyomi.extension.all.pururin',
        engineId: 'aniyomi',
      );
      const single = SourceInfo(
        id: 'h2r',
        name: 'Hentai2Read',
        type: SourceType.extension,
        mediaType: MediaType.MANGA,
        lang: 'en',
        pkgName: 'eu.kanade.tachiyomi.extension.en.hentai2read',
        engineId: 'aniyomi',
      );

      SharedPreferences.setMockInitialValues({
        'discovery_sources': <String>[
          'aniyomi:md_en',
          'aniyomi:md_es',
          'extension:empty_src',
          'aniyomi:pururin_all',
          'aniyomi:pururin_en',
          'aniyomi:pururin_ja',
          'aniyomi:h2r',
        ],
      });
      final preferences = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          metadataSourcesProvider.overrideWithValue(const []),
          availableVideoSourcesProvider.overrideWith((ref) async => []),
          availableNovelSourcesProvider.overrideWith((ref) async => []),
          availableMangaSourcesProvider.overrideWith(
            (ref) async => [pAll, pEn, pJa, single],
          ),
        ],
      );
      addTearDown(container.dispose);

      final searchController = TextEditingController();
      addTearDown(searchController.dispose);
      String? toggledId;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            builder: (context, child) => AppTranslationScope(child: child!),
            home: Scaffold(
              body: Column(
                children: [
                  AppSearchBar(
                    controller: searchController,
                    hasFilters: true,
                    filterBadge: '2',
                    onBackPressed: () {},
                    onClearPressed: () {},
                    onFilterPressed: () {},
                  ),
                  Expanded(
                    child: SourceFilterBar(
                      selectedType: MediaType.MANGA,
                      selectedSources: const [],
                      onClearSources: () {},
                      onToggleSource: (id) => toggledId = id,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('2'), findsOneWidget);
      expect(find.text('4 sources enabled'), findsOneWidget);
      expect(find.text('Hentai2Read'), findsNothing);
      expect(find.text('Pururin'), findsNothing);

      await tester.tap(find.byTooltip('Search sources...'));
      await tester.pumpAndSettle();

      expect(find.text('Pururin'), findsNWidgets(3));
      expect(find.text('All sources'), findsOneWidget);
      expect(find.text('JA'), findsOneWidget);

      await tester.tap(find.text('EN').first);
      await tester.pumpAndSettle();

      expect(toggledId, 'aniyomi:pururin_en');
    },
  );

  testWidgets('Discovery previews filters and keeps the full list searchable', (
    tester,
  ) async {
    const tracker = SourceInfo(
      id: 'anilist',
      name: 'AniList',
      type: SourceType.metadata,
      mediaType: MediaType.MANGA,
    );
    const extension = SourceInfo(
      id: 'other',
      name: 'Other source',
      type: SourceType.extension,
      mediaType: MediaType.MANGA,
    );
    SharedPreferences.setMockInitialValues({
      'discovery_sources': [tracker.key, extension.key],
      'discovery_auto_tracker': false,
    });
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        discoverySourcesProvider.overrideWithValue([tracker, extension]),
        sourceCatalogsProvider(tracker).overrideWith(
          (ref) async => [
            const SourceCatalog('Trending', 'Trending manga', MediaType.MANGA),
            const SourceCatalog('Popular', 'Popular manga', MediaType.MANGA),
            const SourceCatalog(
              'Top Rated',
              'Top rated manga',
              MediaType.MANGA,
            ),
            const SourceCatalog('Upcoming', 'Upcoming manga', MediaType.MANGA),
          ],
        ),
        discoveryFiltersProvider((type: MediaType.MANGA, sourceId: tracker.key))
            .overrideWith(
              (ref) async => SourceFilters(
                groups: [
                  FilterGroup(
                    id: 'genre',
                    label: 'Genres',
                    type: FilterControlType.multiSelect,
                    showInQuickBrowse: true,
                    options: List.generate(
                      8,
                      (i) => FilterOption(id: 'genre$i', label: 'Genre $i'),
                    ),
                  ),
                  FilterGroup(
                    id: 'tag',
                    label: 'Tags',
                    type: FilterControlType.searchableMultiSelect,
                    showInQuickBrowse: true,
                    options: List.generate(
                      20,
                      (i) => FilterOption(id: 'tag$i', label: 'Tag $i'),
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
    addTearDown(container.dispose);
    (String, String, String)? applied;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          builder: (context, child) => AppTranslationScope(child: child!),
          home: Scaffold(
            body: DiscoverLandingView(
              selectedType: MediaType.MANGA,
              selectedSources: const [],
              onQuickFilterTap: (source, group, option) =>
                  applied = (source, group, option),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Trending'), findsOneWidget);
    expect(find.text('Genre 5'), findsOneWidget);
    expect(find.text('Genre 7'), findsNothing);
    expect(find.text('Tag 19'), findsNothing);
    await tester.ensureVisible(find.text('Explore tags'));
    await tester.tap(find.text('Explore tags'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Tag 19');
    await tester.pumpAndSettle();
    final result = find.widgetWithText(ListTile, 'Tag 19');
    expect(result, findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Tag 18'), findsNothing);
    await tester.tap(result);
    await tester.pumpAndSettle();
    expect(applied, (tracker.key, 'tag', 'tag19'));
  });
}
