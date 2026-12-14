import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/utils/concurrency.dart';
import 'package:shonenx/features/discovery/domain/models/search_filter_options.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_category.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/source_engine/adapters/base_source_adapter.dart';
import 'package:shonenx/source_engine/models/paginated_result.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

const _maxConcurrentSourceQueries = 4;

@immutable
class SearchArgs {
  final String query;
  final String? category;
  final MediaType type;
  final String? source;
  final List<String> sources;
  final Map<String, List<String>> filters;
  final bool browseAll;

  const SearchArgs({
    this.query = '',
    this.category,
    this.type = MediaType.ANIME,
    this.source,
    this.sources = const [],
    this.filters = const {},
    this.browseAll = false,
  });

  List<String> get genres => filters['genre'] ?? const [];
  List<String> get tags => filters['tag'] ?? const [];
  SearchSort get sort => filters['sort']?.isNotEmpty == true
      ? SearchSort.tryFromId(filters['sort']!.first)
      : SearchSort.popularity;
  SearchStatusFilter get status => filters['status']?.isNotEmpty == true
      ? SearchStatusFilter.tryFromId(filters['status']!.first)
      : SearchStatusFilter.all;
  SearchFormatFilter get format => filters['format']?.isNotEmpty == true
      ? SearchFormatFilter.tryFromId(filters['format']!.first)
      : SearchFormatFilter.all;

  bool get isEmpty =>
      !browseAll &&
      query.isEmpty &&
      (category == null || category!.isEmpty) &&
      source == null &&
      sources.isEmpty &&
      filters.values.every((v) => v.isEmpty);

  SearchArgs copyWith({
    String? query,
    String? category,
    bool clearCategory = false,
    MediaType? type,
    String? source,
    bool clearSource = false,
    List<String>? sources,
    Map<String, List<String>>? filters,
    bool? browseAll,
  }) {
    return SearchArgs(
      query: query ?? this.query,
      category: clearCategory ? null : (category ?? this.category),
      type: type ?? this.type,
      source: clearSource ? null : (source ?? this.source),
      sources: sources ?? this.sources,
      filters: filters ?? this.filters,
      browseAll: browseAll ?? this.browseAll,
    );
  }

  static const _mapEq = MapEquality<String, List<String>>(
    values: ListEquality<String>(),
  );

  @override
  int get hashCode => Object.hash(
    query,
    category,
    type,
    source,
    Object.hashAll(sources),
    _mapEq.hash(filters),
    browseAll,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SearchArgs) return false;

    return query == other.query &&
        category == other.category &&
        type == other.type &&
        source == other.source &&
        const ListEquality().equals(sources, other.sources) &&
        _mapEq.equals(filters, other.filters) &&
        browseAll == other.browseAll;
  }
}

final searchProvider = AsyncNotifierProvider.autoDispose
    .family<SearchNotifier, PaginatedResult<UnifiedMedia>?, SearchArgs>(
      SearchNotifier.new,
      name: 'searchProvider',
    );

class SearchNotifier extends AsyncNotifier<PaginatedResult<UnifiedMedia>?> {
  int _currentPage = 1;
  bool _isFetchingNextPage = false;
  SearchArgs arg;

  SearchNotifier(this.arg);

  @override
  Future<PaginatedResult<UnifiedMedia>?> build() async {
    _currentPage = 1;
    _isFetchingNextPage = false;
    if (arg.isEmpty) return null;
    return _fetchPage(1);
  }

  Future<PaginatedResult<UnifiedMedia>> _fetchPage(int page) async {
    final prefs = ref.read(discoveryPrefsProvider);

    if (arg.category != null && arg.category!.isNotEmpty) {
      return _fetchCategoryPage(page, prefs);
    }

    if (prefs.mode == MetadataMode.tracker) {
      final engine = ref.read(metadataSourceProvider);
      final adultMode = ref.read(contentPrefsProvider).adultContentMode;
      return await engine.search(
        arg.query,
        type: arg.type,
        page: page,
        adultMode: adultMode,
        genres: arg.genres,
        tags: arg.tags,
        sort: arg.sort,
        status: arg.status,
        format: arg.format,
      );
    } else {
      return _fetchSourceSearchPage(page, prefs);
    }
  }

  Future<PaginatedResult<UnifiedMedia>> _fetchCategoryPage(
    int page,
    DiscoveryPrefs prefs,
  ) async {
    final category = arg.category!;

    if (prefs.mode == MetadataMode.tracker) {
      final engine = ref.read(metadataSourceProvider);
      final adultMode = ref.read(contentPrefsProvider).adultContentMode;
      final matchedCategory = TrackerCategory.tryFromId(category);

      if (matchedCategory != null) {
        return await engine.getCategoryItems(
          matchedCategory,
          type: arg.type,
          page: page,
          cacheDuration: const Duration(hours: 6),
          adultMode: adultMode,
        );
      } else {
        return await engine.search(
          '',
          type: arg.type,
          page: page,
          genres: [category],
          adultMode: adultMode,
          cacheDuration: const Duration(hours: 6),
        );
      }
    } else {
      final allSources = await ref.read(
        arg.type.availableSourcesProvider.future,
      );
      if (!ref.mounted) {
        return const PaginatedResult(items: [], hasNextPage: false);
      }

      final List<SourceInfo> targetSources;
      if (arg.sources.isNotEmpty) {
        targetSources = allSources
            .where((s) => arg.sources.contains(s.id))
            .toList();
      } else if (arg.source != null) {
        targetSources = allSources.where((s) => s.id == arg.source).toList();
      } else {
        final active = allSources
            .where((s) => prefs.activeSources.contains(s.id))
            .toList();
        targetSources = active.isNotEmpty ? active : allSources;
      }

      if (targetSources.isEmpty) {
        return const PaginatedResult(items: [], hasNextPage: false);
      }

      final mediaTypeName = arg.type.displayName;
      final targetSourceInfo = targetSources.firstWhereOrNull((s) {
        final expectedTitle = '${s.name} ($mediaTypeName)';
        return expectedTitle == category;
      });

      if (targetSourceInfo != null) {
        try {
          final source = arg.type.usesAnimeSources
              ? ref.read(animeSourceProvider(targetSourceInfo))
              : ref.read(mangaSourceProvider(targetSourceInfo));
          List<UnifiedMedia> items = [];
          try {
            items = await source.getTrending(page: page);
          } catch (_) {}
          if (!ref.mounted) return const PaginatedResult(items: [], hasNextPage: false);
          if (items.isEmpty) {
            items = await source.search('', arg.type, page: page);
          }
          return PaginatedResult(
            items: items,
            hasNextPage: items.isNotEmpty && items.length >= 8,
          );
        } catch (_) {
          return const PaginatedResult(items: [], hasNextPage: false);
        }
      }

      final results = await mapWithConcurrency(targetSources, _maxConcurrentSourceQueries, (info) async {
        if (!ref.mounted) return <UnifiedMedia>[];
        try {
          final source = arg.type.usesAnimeSources
              ? ref.read(animeSourceProvider(info))
              : ref.read(mangaSourceProvider(info));
          return await source.search(category, arg.type, page: page);
        } catch (_) {
          return <UnifiedMedia>[];
        }
      });
      final merged = results.expand((list) => list).toList();

      return PaginatedResult(
        items: merged,
        hasNextPage: merged.isNotEmpty && merged.length >= 8,
      );
    }
  }

  Future<PaginatedResult<UnifiedMedia>> _fetchSourceSearchPage(
    int page,
    DiscoveryPrefs prefs,
  ) async {
    final allSources = await ref.read(arg.type.availableSourcesProvider.future);
    if (!ref.mounted) {
      return const PaginatedResult(items: [], hasNextPage: false);
    }

    final List<SourceInfo> targetSources;
    if (arg.sources.isNotEmpty) {
      targetSources = allSources
          .where((s) => arg.sources.contains(s.id))
          .toList();
    } else if (arg.source != null) {
      targetSources = allSources.where((s) => s.id == arg.source).toList();
    } else {
      final active = allSources
          .where((s) => prefs.activeSources.contains(s.id))
          .toList();
      targetSources = active.isNotEmpty ? active : allSources;
    }

    if (targetSources.isEmpty) {
      return const PaginatedResult(items: [], hasNextPage: false);
    }

    final genres = arg.genres;
    final tags = arg.tags;

    if (arg.query.isEmpty && genres.isEmpty && tags.isEmpty && arg.filters.isEmpty) {
      var anyHasNextPage = false;
      final results = await mapWithConcurrency(
        targetSources,
        _maxConcurrentSourceQueries,
        (info) async {
          if (!ref.mounted) return <UnifiedMedia>[];
          try {
            final source = arg.type.usesAnimeSources
                ? ref.read(animeSourceProvider(info))
                : ref.read(mangaSourceProvider(info));
            List<UnifiedMedia> items = [];
            try {
              items = await source.getTrending(page: page);
            } catch (_) {}
            if (!ref.mounted) return <UnifiedMedia>[];
            if (items.isEmpty) {
              items = await source.search('', arg.type, page: page);
            }
            if (source is BaseSourceAdapter && source.lastHasNextPage) {
              anyHasNextPage = true;
            }
            return _applySourceFilters(items);
          } catch (_) {
            return <UnifiedMedia>[];
          }
        },
      );

      var merged = results.expand((list) => list).toList();
      merged = _applySourceFilters(merged);

      return PaginatedResult(
        items: merged,
        hasNextPage: merged.isNotEmpty && (anyHasNextPage || merged.length >= 8),
      );
    }

    var anyHasNextPage = false;
    final results = await mapWithConcurrency(
      targetSources,
      _maxConcurrentSourceQueries,
      (info) async {
        if (!ref.mounted) return <UnifiedMedia>[];
        try {
          final source = arg.type.usesAnimeSources
              ? ref.read(animeSourceProvider(info))
              : ref.read(mangaSourceProvider(info));
          final allFilterValues = arg.filters.values.expand((v) => v).toList();
          final items = await source.search(
            arg.query,
            arg.type,
            page: page,
            genres: [...genres, ...allFilterValues],
            tags: tags,
          );
          if (source is BaseSourceAdapter && source.lastHasNextPage) {
            anyHasNextPage = true;
          }
          return items;
        } catch (_) {
          return <UnifiedMedia>[];
        }
      },
    );

    var merged = results.expand((list) => list).toList();
    merged = _applySourceFilters(merged);

    return PaginatedResult(
      items: merged,
      hasNextPage: merged.isNotEmpty && (anyHasNextPage || merged.length >= 8),
    );
  }

  List<UnifiedMedia> _applySourceFilters(List<UnifiedMedia> items) {
    var filtered = items;
    final status = arg.status;
    final format = arg.format;
    final sort = arg.sort;

    if (status != SearchStatusFilter.all) {
      filtered = filtered.where((item) {
        final st = item.status?.toLowerCase() ?? '';
        if (status == SearchStatusFilter.releasing) {
          return st.contains('releasing') || st.contains('ongoing');
        } else if (status == SearchStatusFilter.finished) {
          return st.contains('finished') || st.contains('completed');
        } else if (status == SearchStatusFilter.notYetReleased) {
          return st.contains('not_yet_released') ||
              st.contains('upcoming') ||
              st.contains('unreleased');
        }
        return true;
      }).toList();
    }

    if (format != SearchFormatFilter.all) {
      filtered = filtered.where((item) {
        final fmt = item.format?.toUpperCase() ?? '';
        switch (format) {
          case SearchFormatFilter.tv:
            return fmt.contains('TV');
          case SearchFormatFilter.movie:
            return fmt.contains('MOVIE');
          case SearchFormatFilter.ova:
            return fmt.contains('OVA') ||
                fmt.contains('ONA') ||
                fmt.contains('SPECIAL');
          case SearchFormatFilter.manga:
            return fmt.contains('MANGA');
          case SearchFormatFilter.oneShot:
            return fmt.contains('ONE_SHOT') || fmt.contains('ONE SHOT');
          case SearchFormatFilter.all:
            return true;
        }
      }).toList();
    }

    switch (sort) {
      case SearchSort.alphabeticalAZ:
        filtered.sort(
          (a, b) => a.title.getPreferedTitle.toLowerCase().compareTo(
            b.title.getPreferedTitle.toLowerCase(),
          ),
        );
        break;
      case SearchSort.alphabeticalZA:
        filtered.sort(
          (a, b) => b.title.getPreferedTitle.toLowerCase().compareTo(
            a.title.getPreferedTitle.toLowerCase(),
          ),
        );
        break;
      case SearchSort.newest:
        filtered.sort((a, b) => (b.season ?? '').compareTo(a.season ?? ''));
        break;
      case SearchSort.oldest:
        filtered.sort((a, b) => (a.season ?? '').compareTo(b.season ?? ''));
        break;
      case SearchSort.score:
        filtered.sort((a, b) => (b.score ?? 0).compareTo(a.score ?? 0));
        break;
      case SearchSort.popularity:
        break;
    }

    return filtered;
  }

  Future<void> loadNextPage() async {
    if (_isFetchingNextPage) return;
    final currentData = state.value;
    if (currentData == null || !currentData.hasNextPage) return;

    _isFetchingNextPage = true;
    _currentPage++;

    try {
      final newPageResult = await _fetchPage(_currentPage);
      if (!ref.mounted) return;
      final newItems = newPageResult.items;
      final hasNext = newPageResult.hasNextPage && newItems.isNotEmpty;
      state = AsyncData(
        PaginatedResult(
          items: [...currentData.items, ...newItems],
          hasNextPage: hasNext,
        ),
      );
    } catch (e) {
      if (!ref.mounted) return;
      _currentPage--;
      state = AsyncData(
        PaginatedResult(items: currentData.items, hasNextPage: false),
      );
    } finally {
      _isFetchingNextPage = false;
    }
  }
}
