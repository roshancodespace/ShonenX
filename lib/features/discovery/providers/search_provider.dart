import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx/core/utils/concurrency.dart';
import 'package:shonenx/features/discovery/domain/models/search_filter_options.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_category.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/source_engine/adapters/base_source_adapter.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/source_engine/models/paginated_result.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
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
  final bool allSources;

  const SearchArgs({
    this.query = '',
    this.category,
    this.type = MediaType.ANIME,
    this.source,
    this.sources = const [],
    this.filters = const {},
    this.browseAll = false,
    this.allSources = false,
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
    bool? allSources,
  }) {
    return SearchArgs(
      query: query ?? this.query,
      category: clearCategory ? null : (category ?? this.category),
      type: type ?? this.type,
      source: clearSource ? null : (source ?? this.source),
      sources: sources ?? this.sources,
      filters: filters ?? this.filters,
      browseAll: browseAll ?? this.browseAll,
      allSources: allSources ?? this.allSources,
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
    allSources,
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
        browseAll == other.browseAll &&
        allSources == other.allSources;
  }
}

Future<List<SourceInfo>> _resolveTargetSources(
  Ref ref,
  SearchArgs arg,
  DiscoveryPrefs prefs,
) async {
  if (arg.allSources && arg.query.trim().isNotEmpty) {
    final metadata = ref.read(metadataSourcesProvider);
    final allowAdult =
        ref.read(contentPrefsProvider).adultContentMode !=
        AdultContentMode.safe;
    final extensions = await ref.read(arg.type.availableSourcesProvider.future);
    if (!ref.mounted) return const [];
    return universalSearchTargets(
      [...metadata, ...extensions],
      arg.type,
      allowAdult: allowAdult,
    );
  }
  final keys = arg.sources.isNotEmpty
      ? arg.sources
      : arg.source != null
      ? [arg.source!]
      : prefs.keysFor(arg.type);
  if (keys.isEmpty) return const [];
  final metadata = keys.any((key) => key.startsWith('metadata:'))
      ? ref.read(metadataSourcesProvider)
      : const <SourceInfo>[];
  final extensions = keys.any((key) => !key.startsWith('metadata:'))
      ? await ref.read(arg.type.availableSourcesProvider.future)
      : const <SourceInfo>[];
  if (!ref.mounted) return const [];
  return discoveryTargets(
        [...metadata, ...extensions.where(isDiscoverySource)],
        prefs,
        arg.type,
        keys: keys,
      )
      .where(
        (s) => arg.category != null
            ? s.canBrowse
            : s.canSearchType(arg.type) || arg.query.isEmpty,
      )
      .toList();
}

Future<({List<UnifiedMedia> items, bool hasNextPage})> fetchSourcePage(
  Ref ref,
  SearchArgs arg,
  SourceInfo info,
  int page,
) async {
  try {
    return await _fetchSourcePage(ref, arg, info, page);
  } catch (error, stackTrace) {
    Error.throwWithStackTrace(
      SourceRequestFailure.from(
        error,
        sourceName: info.name,
        baseUrl: info.baseUrl,
      ),
      stackTrace,
    );
  }
}

Future<({List<UnifiedMedia> items, bool hasNextPage})> _fetchSourcePage(
  Ref ref,
  SearchArgs arg,
  SourceInfo info,
  int page,
) async {
  if (info.isTrackerSource) {
    final tracker = ref.read(discoveryTrackerProvider(info.id));
    final adultMode = ref.read(contentPrefsProvider).adultContentMode;
    final result = await fetchTrackerSearchPage(tracker, arg, page, adultMode);
    return (items: result.items, hasNextPage: result.hasNextPage);
  }
  if (info.type == SourceType.metadata) {
    await ref.read(shonenXExtensionServiceProvider.future);
    if (!ref.mounted) return (items: <UnifiedMedia>[], hasNextPage: false);
  }
  final source = arg.type.usesAnimeSources
      ? ref.read(animeSourceProvider(info))
      : ref.read(readingSourceProvider(info));

  Future<({List<UnifiedMedia> items, bool hasNextPage})> search(
    String query, {
    List<String> genres = const [],
    List<String> tags = const [],
  }) async {
    if (source is BaseSourceAdapter) {
      return source.searchPage(
        query,
        arg.type,
        page: page,
        genres: genres,
        tags: tags,
        filterSelections: arg.filters,
        forceRefresh: ref.isRefresh,
      );
    }
    final items = await source.search(
      query,
      arg.type,
      page: page,
      genres: genres,
      tags: tags,
      forceRefresh: ref.isRefresh,
    );
    return (items: items, hasNextPage: items.length >= 8);
  }

  Future<({List<UnifiedMedia> items, bool hasNextPage})> trending() async {
    if (source is BaseSourceAdapter) return source.getTrendingPage(page: page);
    try {
      final items = await source.getTrending(page: page);
      if (items.isNotEmpty) {
        return (items: items, hasNextPage: items.length >= 8);
      }
    } catch (error) {
      if (SourceRequestFailure.from(error).kind !=
          SourceRequestFailureKind.unknown) {
        rethrow;
      }
    }
    if (!ref.mounted) return (items: <UnifiedMedia>[], hasNextPage: false);
    return search('');
  }

  final catalog = arg.category;
  if (source is BaseSourceAdapter &&
      catalog != null &&
      (catalog == 'popular' ||
          catalog == 'latest' ||
          catalog.startsWith('catalog:'))) {
    final result = await source.getCatalogPage(
      catalog,
      arg.type,
      page: page,
      genre: arg.genres.firstOrNull,
      query: arg.query,
    );
    final items = arg.query.isEmpty
        ? result.items
        : result.items
              .where(
                (item) => item.title.getPreferedTitle.toLowerCase().contains(
                  arg.query.toLowerCase(),
                ),
              )
              .toList();
    return (
      items: _applySourceFilters(arg, items),
      hasNextPage: result.hasNextPage,
    );
  }

  if (catalog == 'popular' && arg.query.isEmpty && arg.filters.isEmpty)
    return trending();
  final category = arg.category;
  final isSourceCategory = category == '${info.name} (${arg.type.displayName})';
  final term = arg.query.isNotEmpty
      ? arg.query
      : isSourceCategory
      ? ''
      : category ?? '';
  final sourceOptions = [
    ...arg.genres,
    for (final entry in arg.filters.entries)
      if (!const {
        'genre',
        'tag',
        'sort',
        'status',
        'format',
      }.contains(entry.key))
        ...entry.value,
  ];
  final result = term.isEmpty && arg.filters.isEmpty
      ? await trending()
      : await search(term, genres: sourceOptions, tags: arg.tags);
  return (
    items: source is BaseSourceAdapter
        ? result.items
        : _applySourceFilters(arg, result.items),
    hasNextPage: result.hasNextPage,
  );
}

List<UnifiedMedia> _applySourceFilters(
  SearchArgs arg,
  List<UnifiedMedia> items,
) {
  var filtered = List<UnifiedMedia>.from(items);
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
        return item.isUpcoming;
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

  if (!arg.filters.containsKey('sort')) return filtered;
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

@immutable
class SourceSearchSectionState {
  final SourceInfo source;
  final AsyncValue<List<UnifiedMedia>> items;

  const SourceSearchSectionState({required this.source, required this.items});
}

@immutable
class MultiSourceSearchState {
  final bool isResolvingSources;
  final List<SourceSearchSectionState> sections;
  final int totalSources;
  final int failedCount;
  final Object? firstError;
  final bool isDone;

  const MultiSourceSearchState({
    this.isResolvingSources = true,
    this.sections = const [],
    this.totalSources = 0,
    this.failedCount = 0,
    this.firstError,
    this.isDone = false,
  });
}

final multiSourceSearchProvider = NotifierProvider.autoDispose
    .family<MultiSourceSearchNotifier, MultiSourceSearchState, SearchArgs>(
      MultiSourceSearchNotifier.new,
      name: 'multiSourceSearchProvider',
    );

class MultiSourceSearchNotifier extends Notifier<MultiSourceSearchState> {
  final SearchArgs arg;
  int _runId = 0;

  MultiSourceSearchNotifier(this.arg);

  @override
  MultiSourceSearchState build() {
    if (arg.isEmpty) {
      return const MultiSourceSearchState(
        isResolvingSources: false,
        isDone: true,
      );
    }

    final prefs = arg.sources.isEmpty && arg.source == null
        ? ref.watch(discoveryPrefsProvider)
        : ref.read(discoveryPrefsProvider);
    final runId = ++_runId;
    final buildRef = ref;
    Future.microtask(() => _run(buildRef, runId, prefs));
    return const MultiSourceSearchState(isResolvingSources: true);
  }

  Future<void> _run(Ref buildRef, int runId, DiscoveryPrefs prefs) async {
    if (!buildRef.mounted || runId != _runId) return;

    final List<SourceInfo> targetSources;
    try {
      targetSources = await _resolveTargetSources(buildRef, arg, prefs);
    } catch (e) {
      if (!buildRef.mounted || runId != _runId) return;
      state = MultiSourceSearchState(
        isResolvingSources: false,
        totalSources: 1,
        failedCount: 1,
        firstError: e,
        isDone: true,
      );
      return;
    }

    if (!buildRef.mounted || runId != _runId) return;
    if (targetSources.isEmpty) {
      state = const MultiSourceSearchState(
        isResolvingSources: false,
        isDone: true,
      );
      return;
    }

    final statuses = <SourceInfo, AsyncValue<List<UnifiedMedia>>>{
      for (final s in targetSources) s: const AsyncLoading(),
    };
    final completedOrder = <SourceInfo>[];
    var finishedCount = 0;
    var failedCount = 0;
    Object? firstError;

    void emit() {
      if (!buildRef.mounted || runId != _runId) return;
      final visible = <SourceSearchSectionState>[
        for (final id in completedOrder)
          SourceSearchSectionState(source: id, items: statuses[id]!),
        for (final s in targetSources)
          if (statuses[s] is AsyncLoading)
            SourceSearchSectionState(source: s, items: statuses[s]!),
      ];
      state = MultiSourceSearchState(
        isResolvingSources: false,
        sections: visible,
        totalSources: targetSources.length,
        failedCount: failedCount,
        firstError: firstError,
        isDone: finishedCount == targetSources.length,
      );
    }

    emit();

    await mapWithConcurrency(targetSources, _maxConcurrentSourceQueries, (
      info,
    ) async {
      if (!buildRef.mounted || runId != _runId) return;
      try {
        final res = await fetchSourcePage(buildRef, arg, info, 1);
        if (!buildRef.mounted || runId != _runId) return;
        statuses[info] = AsyncData(res.items);
        if (res.items.isNotEmpty) {
          completedOrder.add(info);
        }
      } catch (e, st) {
        if (!buildRef.mounted || runId != _runId) return;
        statuses[info] = AsyncError(e, st);
        completedOrder.add(info);
        failedCount++;
        firstError ??= e;
      } finally {
        finishedCount++;
        emit();
      }
    });
  }
}

class SearchResult extends PaginatedResult<UnifiedMedia> {
  final bool isLoadingMore;

  const SearchResult({
    required super.items,
    required super.hasNextPage,
    this.isLoadingMore = false,
  });
}

final searchProvider = AsyncNotifierProvider.autoDispose
    .family<SearchNotifier, SearchResult?, SearchArgs>(
      SearchNotifier.new,
      name: 'searchProvider',
    );

class SearchNotifier extends AsyncNotifier<SearchResult?> {
  int _currentPage = 1;
  final SearchArgs arg;
  Set<SourceInfo> _exhaustedSources = {};

  SearchNotifier(this.arg);

  int _revision = 0;
  late DiscoveryPrefs _prefs;

  @override
  Future<SearchResult?> build() async {
    final requestRef = ref;
    _revision++;
    _currentPage = 1;
    _exhaustedSources = {};
    _prefs = arg.sources.isEmpty && arg.source == null
        ? ref.watch(discoveryPrefsProvider)
        : ref.read(discoveryPrefsProvider);
    if (arg.isEmpty) return null;
    final result = await _fetchPage(requestRef, 1);
    return SearchResult(items: result.items, hasNextPage: result.hasNextPage);
  }

  Future<PaginatedResult<UnifiedMedia>> _fetchPage(
    Ref requestRef,
    int page,
  ) async {
    return _fetchSourceSearchPage(requestRef, page, _prefs);
  }

  Future<PaginatedResult<UnifiedMedia>> _fetchSourceSearchPage(
    Ref requestRef,
    int page,
    DiscoveryPrefs prefs,
  ) async {
    final exhausted = _exhaustedSources;
    final targetSources = await _resolveTargetSources(requestRef, arg, prefs);
    if (targetSources.isEmpty) {
      return const PaginatedResult(items: [], hasNextPage: false);
    }

    if (!requestRef.mounted) {
      return const PaginatedResult(items: [], hasNextPage: false);
    }
    var anyHasNextPage = false;
    var successfulCount = 0;
    Object? firstError;
    StackTrace? firstStack;
    final remainingSources = targetSources
        .where((s) => !exhausted.contains(s))
        .toList();
    final results = await mapWithConcurrency(
      remainingSources,
      _maxConcurrentSourceQueries,
      (info) async {
        if (!requestRef.mounted) return <UnifiedMedia>[];
        try {
          final res = await fetchSourcePage(requestRef, arg, info, page);
          if (!requestRef.mounted) return <UnifiedMedia>[];
          successfulCount++;
          if (res.hasNextPage) {
            anyHasNextPage = true;
          } else {
            exhausted.add(info);
          }
          return res.items;
        } catch (error, stackTrace) {
          firstError ??= error;
          firstStack ??= stackTrace;
          return <UnifiedMedia>[];
        }
      },
    );
    if (successfulCount == 0 && firstError != null) {
      Error.throwWithStackTrace(firstError!, firstStack!);
    }

    final merged = results.expand((list) => list).toList();

    return PaginatedResult(items: merged, hasNextPage: anyHasNextPage);
  }

  Future<void> loadNextPage() async {
    final requestRef = ref;
    final revision = _revision;
    if (state.isLoading) return;
    final currentData = state.value;
    if (currentData == null ||
        currentData.isLoadingMore ||
        !currentData.hasNextPage) {
      return;
    }

    state = AsyncData(
      SearchResult(
        items: currentData.items,
        hasNextPage: true,
        isLoadingMore: true,
      ),
    );
    final nextPage = _currentPage + 1;
    try {
      final result = await _fetchPage(requestRef, nextPage);
      if (!requestRef.mounted || revision != _revision) return;
      final seen = currentData.items.map((item) => item.storageKey).toSet();
      _currentPage = nextPage;
      state = AsyncData(
        SearchResult(
          items: [
            ...currentData.items,
            ...result.items.where((item) => seen.add(item.storageKey)),
          ],
          hasNextPage: result.hasNextPage,
        ),
      );
    } catch (_) {
      if (!requestRef.mounted || revision != _revision) return;
      // Preserve the page and allow a retry.
      state = AsyncData(currentData);
    }
  }
}

/// One request path for category, query and filter changes.
Future<PaginatedResult<UnifiedMedia>> fetchTrackerSearchPage(
  TrackerMetadata tracker,
  SearchArgs args,
  int page,
  AdultContentMode adultMode,
) async {
  final category = TrackerCategory.tryFromId(args.category);
  if (category != null && tracker is CategorySearchTracker) {
    return (tracker as CategorySearchTracker).searchCategory(
      category,
      args.query,
      type: args.type,
      page: page,
      genres: args.genres,
      tags: args.tags,
      sort: args.filters['sort']?.isNotEmpty == true ? args.sort : null,
      status: args.status,
      format: args.format,
      adultMode: adultMode,
    );
  }

  if (category != null) {
    // Some tracker APIs expose category feeds separately from search.
    // Keep category ordering and apply constraints to each fetched page.
    final result = await tracker.getCategoryItems(
      category,
      type: args.type,
      page: page,
      adultMode: adultMode,
    );
    bool containsAll(Iterable<String>? values, List<String> wanted) {
      final normalized = values?.map((v) => v.toLowerCase()).toSet() ?? {};
      return wanted.every((v) => normalized.contains(v.toLowerCase()));
    }

    final query = args.query.toLowerCase();
    final items = result.items
        .where(
          (item) =>
              (query.isEmpty ||
                  [
                    item.title.getPreferedTitle,
                    ...?item.synonyms,
                  ].any((title) => title.toLowerCase().contains(query))) &&
              containsAll(item.genres, args.genres) &&
              containsAll(item.tags?.map((tag) => tag.name), args.tags),
        )
        .toList();
    return PaginatedResult(
      items: _applySourceFilters(args, items),
      hasNextPage: result.hasNextPage,
    );
  }

  return tracker.search(
    args.query,
    type: args.type,
    page: page,
    adultMode: adultMode,
    genres: [
      ...args.genres,
      if (args.category?.isNotEmpty == true) args.category!,
    ],
    tags: args.tags,
    sort: args.sort,
    status: args.status,
    format: args.format,
  );
}
