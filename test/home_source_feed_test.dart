import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/localization/app_translation_scope.dart';
import 'package:shonenx/features/discovery/presentation/widgets/rows/source_feed_status.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx/features/discovery/providers/home_feed_provider.dart';
import 'package:shonenx/features/discovery/domain/models/home_section.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/anime_source.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';

class _FeedSource extends Fake implements AnimeSource {
  final Object? feedError;
  final Object? searchError;
  int searchCalls = 0;
  final refreshRequests = <bool>[];

  _FeedSource({this.feedError, this.searchError});

  @override
  Future<List<UnifiedMedia>> getTrending({int page = 1}) async {
    if (feedError != null) throw feedError!;
    return const [];
  }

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
  }) async {
    searchCalls++;
    refreshRequests.add(forceRefresh);
    if (searchError != null) throw searchError!;
    return const [];
  }
}

const _source = SourceInfo(
  id: 'test-feed',
  name: 'Test source',
  type: SourceType.extension,
  mediaType: MediaType.ANIME,
  baseUrl: 'https://example.org',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'verification failure is preserved instead of retrying as an empty feed',
    () async {
      final source = _FeedSource(
        feedError: const SourceRequestFailure(
          SourceRequestFailureKind.verificationRequired,
        ),
      );
      final container = ProviderContainer.test(
        overrides: [animeSourceProvider(_source).overrideWithValue(source)],
      );
      final provider = homeSectionFeedProvider(
        const HomeFeedSection(
          id: 'feed',
          title: 'Feed',
          sourceInfo: _source,
          homeSection: HomeSection(
            id: 'feed',
            title: 'Feed',
            type: HomeSectionType.discovery,
            catalogId: 'popular',
          ),
        ),
      );
      final subscription = container.listen(provider, (_, _) {});
      addTearDown(subscription.close);
      await expectLater(
        container.read(provider.future),
        throwsA(
          isA<SourceRequestFailure>()
              .having(
                (e) => e.kind,
                'kind',
                SourceRequestFailureKind.verificationRequired,
              )
              .having((e) => e.sourceName, 'source', _source.name),
        ),
      );
      expect(source.searchCalls, 0);
    },
  );

  test('a genuine empty feed remains empty after search fallback', () async {
    final source = _FeedSource();
    final container = ProviderContainer.test(
      overrides: [animeSourceProvider(_source).overrideWithValue(source)],
    );
    final provider = homeSectionFeedProvider(
      const HomeFeedSection(
        id: 'feed',
        title: 'Feed',
        sourceInfo: _source,
        homeSection: HomeSection(
          id: 'feed',
          title: 'Feed',
          type: HomeSectionType.discovery,
          catalogId: 'popular',
        ),
      ),
    );
    final subscription = container.listen(provider, (_, _) {});
    addTearDown(subscription.close);
    expect(await container.read(provider.future), isEmpty);
    expect(source.searchCalls, 1);
    expect(source.refreshRequests, [false]);
    container.invalidate(provider);
    expect(await container.read(provider.future), isEmpty);
    expect(source.refreshRequests, [false, true]);
  });

  test('fallback errors are not discarded', () async {
    final source = _FeedSource(searchError: StateError('unavailable'));
    final container = ProviderContainer.test(
      overrides: [animeSourceProvider(_source).overrideWithValue(source)],
    );
    final provider = homeSectionFeedProvider(
      const HomeFeedSection(
        id: 'feed',
        title: 'Feed',
        sourceInfo: _source,
        homeSection: HomeSection(
          id: 'feed',
          title: 'Feed',
          type: HomeSectionType.discovery,
          catalogId: 'popular',
        ),
      ),
    );
    final subscription = container.listen(provider, (_, _) {});
    addTearDown(subscription.close);
    await expectLater(
      container.read(provider.future),
      throwsA(isA<SourceRequestFailure>()),
    );
    expect(source.searchCalls, 1);
  });
  testWidgets('empty and failed source feeds show distinct recovery actions', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var searches = 0;
    var retries = 0;

    Future<void> mount(SourceRequestFailure? failure) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            builder: (context, child) => AppTranslationScope(child: child!),
            home: Scaffold(
              body: SourceFeedStatus(
                failure: failure,
                onRetry: () => retries++,
                onSearch: () => searches++,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await mount(null);
    expect(find.text('Nothing in this feed. Try searching.'), findsOneWidget);
    expect(find.text('Verify website'), findsNothing);
    await tester.tap(find.text('Search source'));
    await tester.pumpAndSettle();
    expect(searches, 1);

    await mount(
      SourceRequestFailure.from(
        const SourceRequestFailure(
          SourceRequestFailureKind.verificationRequired,
        ),
        baseUrl: _source.baseUrl,
      ),
    );
    expect(find.text('Website verification required.'), findsOneWidget);
    expect(find.text('Verify website'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(retries, 1);
  });
}
