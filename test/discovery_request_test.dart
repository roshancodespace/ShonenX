import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/discovery/domain/models/search_filter_options.dart';
import 'package:shonenx/features/discovery/providers/search_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_category.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/source_engine/models/paginated_result.dart';

class _CategoryTracker extends Fake
    implements RemoteTracker, CategorySearchTracker {
  late TrackerCategory category;
  late String query;
  late List<String> genres;
  late List<String> tags;
  late int page;

  @override
  Future<PaginatedResult<UnifiedMedia>> searchCategory(
    TrackerCategory category,
    String query, {
    required MediaType type,
    required int page,
    required List<String> genres,
    required List<String> tags,
    SearchSort? sort,
    required SearchStatusFilter status,
    required SearchFormatFilter format,
    required AdultContentMode adultMode,
  }) async {
    this.category = category;
    this.query = query;
    this.genres = genres;
    this.tags = tags;
    this.page = page;
    return const PaginatedResult(items: [], hasNextPage: true);
  }
}

class _SeparateCategoryTracker extends Fake implements RemoteTracker {
  @override
  Future<PaginatedResult<UnifiedMedia>> getCategoryItems(
    TrackerCategory category, {
    int page = 1,
    MediaType type = MediaType.ANIME,
    Duration? cacheDuration,
    AdultContentMode adultMode = AdultContentMode.safe,
  }) async => PaginatedResult(
    items: [
      UnifiedMedia(
        id: '1',
        type: type,
        genres: ['Fantasy'],
        status: 'Upcoming',
      ),
      UnifiedMedia(id: '2', type: type, genres: ['Action'], status: 'Ongoing'),
    ],
    hasNextPage: true,
  );
}

void main() {
  test(
    'category ordering and search constraints reach the same request',
    () async {
      final tracker = _CategoryTracker();
      const args = SearchArgs(
        type: MediaType.NOVEL,
        category: 'Trending',
        query: 'magic',
        filters: {
          'genre': ['Fantasy'],
          'tag': ['Magic'],
        },
      );
      await fetchTrackerSearchPage(tracker, args, 2, AdultContentMode.safe);
      expect(tracker.category, TrackerCategory.trending);
      expect(tracker.query, 'magic');
      expect(tracker.genres, ['Fantasy']);
      expect(tracker.tags, ['Magic']);
      expect(tracker.page, 2);
      expect(
        args.copyWith(
          filters: {
            'genre': ['Action'],
          },
        ),
        isNot(args),
      );
    },
  );

  test(
    'separate category APIs filter pages without dropping pagination',
    () async {
      final result = await fetchTrackerSearchPage(
        _SeparateCategoryTracker(),
        const SearchArgs(
          category: 'Popular',
          filters: {
            'genre': ['Fantasy'],
            'status': ['notYetReleased'],
          },
        ),
        1,
        AdultContentMode.safe,
      );
      expect(result.items.map((item) => item.id), ['1']);
      expect(result.hasNextPage, isTrue);
      final empty = await fetchTrackerSearchPage(
        _SeparateCategoryTracker(),
        const SearchArgs(
          category: 'Popular',
          filters: {
            'genre': ['Mystery'],
          },
        ),
        1,
        AdultContentMode.safe,
      );
      expect(empty.items, isEmpty);
      expect(empty.hasNextPage, isTrue);
    },
  );
}
