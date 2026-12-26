import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/features/discovery/presentation/widgets/source_avatar_icon.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/localization/app_translation_scope.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/discovery_sources_sheet.dart';
import 'package:shonenx/features/discovery/providers/home_feed_provider.dart';
import 'package:shonenx/features/discovery/providers/source_catalogs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/anime_source.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/source_registry.dart';

class _VideoSource extends Fake implements AnimeSource {
  @override
  Future<List<UnifiedMedia>> getTrending({int page = 1}) async => [
    UnifiedMedia(
      id: 'video',
      type: MediaType.MOVIE,
      title: const MediaTitle(english: 'Test video'),
    ),
  ];
}

void main() {
  testWidgets('CloudStream video sources can be selected for the Home feed', (
    tester,
  ) async {
    const video = SourceInfo(
      id: 'cs-test',
      name: 'CloudStream Test',
      type: SourceType.extension,
      mediaType: MediaType.MOVIE,
    );
    const anime = SourceInfo(
      id: 'anime-test',
      name: 'Anime Test',
      type: SourceType.inbuilt,
      mediaType: MediaType.ANIME,
    );
    SharedPreferences.setMockInitialValues({'discovery_mode': 'source'});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        metadataSourcesProvider.overrideWithValue(const []),
        availableVideoSourcesProvider.overrideWith(
          (ref) async => [anime, video],
        ),
        availableMangaSourcesProvider.overrideWith((ref) async => []),
        availableNovelSourcesProvider.overrideWith((ref) async => []),
        animeSourceProvider(video).overrideWith((ref) => _VideoSource()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          builder: (context, child) => AppTranslationScope(child: child!),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => DiscoverySourcesSheet.show(context),
                child: const Text('Open discovery mode'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open discovery mode'));
    await tester.pumpAndSettle();

    expect(find.text('Video sources'), findsOneWidget);
    expect(find.text(video.name), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  cloudstream  ');
    await tester.pumpAndSettle();
    expect(find.text(video.name), findsOneWidget);
    expect(find.text('Anime sources'), findsNothing);

    await tester.tap(find.text(video.name));
    await tester.pumpAndSettle();
    expect(preferences.getStringList('discovery_sources'), [video.key]);

    final feed = container.listen(homeFeedSectionsProvider, (_, _) {});
    addTearDown(feed.close);
    await container.read(sourceCatalogsProvider(video).future);
    await tester.pumpAndSettle();
    final section = container
        .read(homeFeedSectionsProvider)
        .singleWhere((section) => section.sourceInfo == video);
    expect(section.mediaType, MediaType.MOVIE);
    final items = await container.read(homeSectionFeedProvider(section).future);
    expect(items.single.title.english, 'Test video');

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Anime sources'), findsNothing);
    expect(find.text('Video sources'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(DiscoverySourcesSheet), findsNothing);
  });

  testWidgets('CloudStream providers in one archive remain selectable', (
    tester,
  ) async {
    const sources = [
      SourceInfo(
        id: 'vega',
        name: 'VegaMovies',
        type: SourceType.extension,
        mediaType: MediaType.MOVIE,
        lang: 'hi',
        pkgName: 'VegaMovies',
        engineId: 'cloudstream',
      ),
      SourceInfo(
        id: 'rog',
        name: 'Rogmovies',
        type: SourceType.extension,
        mediaType: MediaType.MOVIE,
        lang: 'hi',
        pkgName: 'VegaMovies',
        engineId: 'cloudstream',
      ),
      SourceInfo(
        id: 'goku',
        name: 'GokuHD',
        type: SourceType.extension,
        mediaType: MediaType.MOVIE,
        lang: 'hi',
        pkgName: 'VegaMovies',
        engineId: 'cloudstream',
      ),
    ];
    SharedPreferences.setMockInitialValues({'discovery_mode': 'source'});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        metadataSourcesProvider.overrideWithValue(const []),
        availableMangaSourcesProvider.overrideWith((ref) async => []),
        availableNovelSourcesProvider.overrideWith((ref) async => []),
        availableVideoSourcesProvider.overrideWith((ref) async => sources),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          builder: (context, child) => AppTranslationScope(child: child!),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => DiscoverySourcesSheet.show(context),
                child: const Text('Open discovery mode'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open discovery mode'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('View All'));
    await tester.pumpAndSettle();

    for (final source in sources) {
      expect(find.text(source.name), findsOneWidget);
    }
    expect(find.text('CloudStream • 3 languages'), findsNothing);
    expect(find.text('CloudStream • HI'), findsNWidgets(3));

    await tester.ensureVisible(find.text('Rogmovies'));
    await tester.tap(find.text('Rogmovies'));
    await tester.pumpAndSettle();

    expect(preferences.getStringList('discovery_sources'), ['cloudstream:rog']);
  });

  testWidgets(
    'Multi-language provider groups expand and toggle variants cleanly',
    (tester) async {
      const pkgAll = SourceInfo(
        id: 'fx_all',
        name: 'Manga18fx',
        type: SourceType.extension,
        mediaType: MediaType.MANGA,
        lang: 'all',
        pkgName: 'eu.kanade.tachiyomi.extension.all.manga18fx',
        engineId: 'aniyomi',
        baseUrl: 'https://manga18fx.com',
      );
      const pkgEn = SourceInfo(
        id: 'fx_en',
        name: 'Manga18fx',
        type: SourceType.extension,
        mediaType: MediaType.MANGA,
        lang: 'en',
        pkgName: 'eu.kanade.tachiyomi.extension.all.manga18fx',
        engineId: 'aniyomi',
        baseUrl: 'https://manga18fx.com',
      );
      SharedPreferences.setMockInitialValues({'discovery_mode': 'source'});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          metadataSourcesProvider.overrideWithValue(const []),
          availableMangaSourcesProvider.overrideWith(
            (ref) async => [pkgAll, pkgEn],
          ),
          availableNovelSourcesProvider.overrideWith((ref) async => []),
          availableVideoSourcesProvider.overrideWith((ref) async => []),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            builder: (context, child) => AppTranslationScope(child: child!),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => DiscoverySourcesSheet.show(context),
                  child: const Text('Open discovery mode'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open discovery mode'));
      await tester.pumpAndSettle();

      expect(find.text('Manga18fx'), findsOneWidget);
      expect(find.text('Aniyomi • 2 languages'), findsOneWidget);

      await tester.tap(find.text('Manga18fx'));
      await tester.pumpAndSettle();

      expect(find.text('ALL'), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);
      expect(find.text('manga18fx.com'), findsNWidgets(2));

      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();

      expect(preferences.getStringList('discovery_sources'), ['aniyomi:fx_en']);
      expect(find.text('1/2'), findsOneWidget);
    },
  );

  testWidgets(
    'Manga source sheet follows the primary tracker and excludes video sources',
    (tester) async {
      const anilist = SourceInfo(
        id: 'anilist',
        name: 'AniList',
        type: SourceType.metadata,
        mediaType: MediaType.MANGA,
      );
      const mal = SourceInfo(
        id: 'myanimelist',
        name: 'MyAnimeList',
        type: SourceType.metadata,
        mediaType: MediaType.MANGA,
      );
      const manga = SourceInfo(
        id: 'manga',
        name: 'Manga Test',
        type: SourceType.extension,
        mediaType: MediaType.MANGA,
      );
      const video = SourceInfo(
        id: 'video',
        name: 'Video Test',
        type: SourceType.extension,
        mediaType: MediaType.ANIME,
      );
      SharedPreferences.setMockInitialValues({
        'discovery_sources': [anilist.key, manga.key],
        'discovery_auto_tracker': true,
      });
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          metadataSourcesProvider.overrideWithValue([anilist, mal]),
          allAvailableSourcesProvider.overrideWith(
            (ref) async => [manga, video],
          ),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(trackingPrefsProvider, (_, _) {});
      addTearDown(subscription.close);
      container
          .read(trackingPrefsProvider.notifier)
          .setPrimaryTracker(TrackerType.anilist);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            builder: (context, child) => AppTranslationScope(child: child!),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => DiscoverySourcesSheet.show(
                    context,
                    mediaType: MediaType.MANGA,
                  ),
                  child: const Text('Open sources'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open sources'));
      await tester.pumpAndSettle();

      expect(find.text('AniList'), findsOneWidget);
      expect(find.text('Primary tracker'), findsOneWidget);
      expect(find.byIcon(Icons.sync_rounded), findsNothing);
      expect(
        tester.widget<SourceAvatarIcon>(find.byType(SourceAvatarIcon)).source,
        anilist,
      );
      expect(find.text('MyAnimeList'), findsNothing);
      expect(find.text('Manga Test'), findsOneWidget);
      expect(find.text('Video Test'), findsNothing);
      expect(find.text('Done'), findsNothing);

      container
          .read(trackingPrefsProvider.notifier)
          .setPrimaryTracker(TrackerType.myanimelist);
      await tester.pumpAndSettle();
      expect(find.text('MyAnimeList'), findsOneWidget);
      expect(find.text('AniList'), findsNothing);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.text('AniList'), findsOneWidget);
      expect(find.text('MyAnimeList'), findsOneWidget);
      expect(container.read(discoveryPrefsProvider).autoTracker, isFalse);
      expect(
        tester
            .widget<SelectionCardTile>(
              find.ancestor(
                of: find.text('AniList'),
                matching: find.byType(SelectionCardTile),
              ),
            )
            .isSelected,
        isTrue,
      );
    },
  );
}
