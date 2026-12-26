import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/discovery/providers/search_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/manga_source.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/source_registry.dart';

class _Source extends Fake implements MangaSource {
  _Source(this.firstPageSize);
  final int firstPageSize;
  final pages = <int>[];
  Completer<void>? nextPageGate;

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
    pages.add(page);
    if (page > 1) await nextPageGate?.future;
    return List.generate(
      page == 1 ? firstPageSize : 1,
      (index) => UnifiedMedia(
        id: '$page-$index',
        type: type,
        title: MediaTitle(english: 'Result $index'),
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('pagination skips sources that reached their last page', () async {
    const shortInfo = SourceInfo(
      id: 'short',
      name: 'Short',
      type: SourceType.inbuilt,
      mediaType: MediaType.MANGA,
    );
    const longInfo = SourceInfo(
      id: 'long',
      name: 'Long',
      type: SourceType.inbuilt,
      mediaType: MediaType.MANGA,
    );
    final short = _Source(1);
    final long = _Source(8);
    SharedPreferences.setMockInitialValues({
      'discovery_sources': ['inbuilt:short', 'inbuilt:long'],
    });
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer.test(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        availableMangaSourcesProvider.overrideWith(
          (ref) async => [shortInfo, longInfo],
        ),
        mangaSourceProvider(shortInfo).overrideWithValue(short),
        mangaSourceProvider(longInfo).overrideWithValue(long),
      ],
    );
    final provider = searchProvider(
      const SearchArgs(query: 'test', type: MediaType.MANGA),
    );
    final subscription = container.listen(provider, (_, _) {});
    addTearDown(subscription.close);

    expect((await container.read(provider.future))?.hasNextPage, isTrue);
    long.nextPageGate = Completer<void>();
    final initialItems = container.read(provider).value!.items;
    final pending = container.read(provider.notifier).loadNextPage();
    expect(container.read(provider).value?.isLoadingMore, isTrue);
    expect(container.read(provider).value?.items, initialItems);
    await container.read(provider.notifier).loadNextPage();
    long.nextPageGate!.complete();
    await pending;
    expect(container.read(provider).value?.isLoadingMore, isFalse);

    expect(short.pages, [1]);
    expect(long.pages, [1, 2]);
    expect(container.read(provider).value?.hasNextPage, isFalse);
  });
}
