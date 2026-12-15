import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/core/shell/app_shell.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/discovery/domain/models/search_filter_options.dart';
import 'package:shonenx/features/discovery/presentation/widgets/discover/active_filter_bar.dart';
import 'package:shonenx/features/discovery/presentation/widgets/discover/discover_grouped_results.dart';
import 'package:shonenx/features/discovery/presentation/widgets/discover/discover_landing_view.dart';
import 'package:shonenx/features/discovery/presentation/widgets/discover/discover_results_grid.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/advanced_search_sheet.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/discovery/providers/metadata_tags_provider.dart';
import 'package:shonenx/features/discovery/providers/search_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/navbar_action_provider.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';

final _discoverMediaTypesProvider = Provider.autoDispose<List<MediaType>>((
  ref,
) {
  final mode = ref.watch(discoveryPrefsProvider.select((prefs) => prefs.mode));
  return mode == MetadataMode.source
      ? MediaType.values
      : ref.watch(metadataSourceProvider).supportedMediaTypes;
});

class DiscoverScreen extends ConsumerStatefulWidget {
  final String? initialQuery;
  final String? category;
  final MediaType type;
  final Map<String, List<String>> initialFilters;
  final String? source;
  final String? customTitle;

  const DiscoverScreen({
    super.key,
    this.initialQuery,
    this.category,
    this.type = MediaType.ANIME,
    this.initialFilters = const {},
    this.source,
    this.customTitle,
  });

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;
  late final ScrollController _scrollController;

  Timer? _debounceTimer;
  String _query = '';
  String? _category;
  late MediaType _selectedType;
  Map<String, List<String>> _filters = {};
  List<String> _selectedSources = [];
  List<MediaType> _supportedMediaTypes = [];
  bool _isLoadingMore = false;
  bool _browseAll = false;
  bool _isListLayout = false;
  bool? _wasBranchActive;

  Map<String, List<String>> _cloneFilters(Map<String, List<String>> src) => {
    for (final e in src.entries)
      if (e.value.isNotEmpty) e.key: List<String>.from(e.value),
  };

  void _initFromWidget() {
    _query = widget.initialQuery?.trim() ?? '';
    _category = widget.category;
    _selectedType = widget.type;
    _filters = _cloneFilters(widget.initialFilters);
    _selectedSources = widget.source != null ? [widget.source!] : [];
  }

  @override
  void initState() {
    super.initState();
    _initFromWidget();
    _searchController = TextEditingController(text: _query)
      ..addListener(_onSearchInputChanged);
    _searchFocusNode = FocusNode();
    _scrollController = ScrollController()..addListener(_onScroll);

    _supportedMediaTypes = ref.read(_discoverMediaTypesProvider);
    if (!_supportedMediaTypes.contains(_selectedType) &&
        _supportedMediaTypes.isNotEmpty) {
      _selectedType = _supportedMediaTypes.first;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncNavSelectables();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isBranchActive = TickerMode.valuesOf(context).enabled;
    final hasInitialSearch =
        widget.initialQuery != null ||
        widget.initialFilters.values.any((v) => v.isNotEmpty) ||
        widget.category != null ||
        widget.source != null;

    if (_wasBranchActive == null) {
      _wasBranchActive = isBranchActive;
      if (isBranchActive && !hasInitialSearch) _requestSearchFocus();
    } else if (_wasBranchActive != isBranchActive) {
      _wasBranchActive = isBranchActive;
      if (isBranchActive) {
        _requestSearchFocus();
      } else {
        _searchFocusNode.unfocus();
      }
    }
  }

  @override
  void didUpdateWidget(covariant DiscoverScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialQuery != widget.initialQuery ||
        oldWidget.category != widget.category ||
        oldWidget.type != widget.type ||
        oldWidget.source != widget.source ||
        !mapEquals(oldWidget.initialFilters, widget.initialFilters)) {
      setState(() {
        _initFromWidget();
        _searchController.text = _query;
      });
      _syncNavSelectables();
      _resetScroll();
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.removeListener(_onSearchInputChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();

    Future.microtask(() {
      try {
        ref.read(navBarProvider.notifier).clearSelectables(branchIndex: 1);
      } catch (_) {}
    });

    super.dispose();
  }

  void _requestSearchFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (TickerMode.valuesOf(context).enabled &&
          (ModalRoute.of(context)?.isCurrent ?? true)) {
        _searchFocusNode.requestFocus();
      }
    });
  }

  IconData _iconFor(MediaType type) => switch (type) {
    MediaType.ANIME => Icons.movie_outlined,
    MediaType.MANGA => Icons.menu_book_outlined,
    MediaType.NOVEL => Icons.menu_book_rounded,
    MediaType.TV => Icons.tv_outlined,
    MediaType.MOVIE => Icons.local_movies_outlined,
  };

  void _syncNavSelectables() {
    Future.microtask(() {
      try {
        if (!mounted || Navigator.of(context).canPop()) return;
        ref
            .read(navBarProvider.notifier)
            .setSelectables(
              NavBarSelectables(
                items: _supportedMediaTypes
                    .map(
                      (t) => NavBarSelectableItem(
                        id: t.name,
                        label: t == MediaType.TV ? 'TV' : t.displayName,
                        icon: _iconFor(t),
                      ),
                    )
                    .toList(),
                selectedId: _selectedType.name,
                onSelected: (id) {
                  final next = _supportedMediaTypes.firstWhere(
                    (t) => t.name == id,
                    orElse: () => _selectedType,
                  );
                  if (next != _selectedType) {
                    setState(() {
                      _selectedType = next;
                      _selectedSources.clear();
                    });
                    _syncNavSelectables();
                    _resetScroll();
                  }
                },
              ),
              branchIndex: 1,
            );
      } catch (_) {}
    });
  }

  bool get _hasActiveFilterChips =>
      _filters.values.any((v) => v.isNotEmpty) ||
      (_category != null && _category!.isNotEmpty);

  bool get _hasActiveFilters =>
      _hasActiveFilterChips || _selectedSources.isNotEmpty;

  int get _activeFilterCount =>
      _filters.values.fold<int>(0, (sum, list) => sum + list.length) +
      ((_category != null && _category!.isNotEmpty) ? 1 : 0) +
      _selectedSources.length;

  bool get _hasLocalChanges =>
      _browseAll ||
      _query.trim() != (widget.initialQuery?.trim() ?? '') ||
      _category != widget.category ||
      !mapEquals(_filters, _cloneFilters(widget.initialFilters)) ||
      !listEquals(
        _selectedSources,
        widget.source != null ? [widget.source!] : const <String>[],
      );

  bool get _isSearchingOrFiltering =>
      _browseAll ||
      _query.trim().isNotEmpty ||
      _hasActiveFilters ||
      widget.initialQuery != null;

  SearchArgs? get _currentSearchArgs {
    if (!_isSearchingOrFiltering) return null;
    return SearchArgs(
      query: _query.trim(),
      category: _category,
      type: _selectedType,
      source: _selectedSources.length == 1 ? _selectedSources.first : null,
      sources: List<String>.unmodifiable(_selectedSources),
      filters: _cloneFilters(_filters),
      browseAll: _browseAll,
    );
  }

  void _onSearchInputChanged() {
    final text = _searchController.text.trim();
    if (text.isEmpty) {
      _debounceTimer?.cancel();
      if (_query.isNotEmpty) {
        setState(() => _query = '');
        _resetScroll();
      }
      return;
    }
    if (text == _query) return;

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      final current = _searchController.text.trim();
      if (current != _query) {
        setState(() => _query = current);
        _resetScroll();
      }
    });
  }

  void _onSearchSubmitted(String value) {
    _debounceTimer?.cancel();
    final trimmed = value.trim();
    setState(() {
      _query = trimmed;
      _browseAll = true;
    });
    _resetScroll();
    _searchFocusNode.unfocus();
  }

  void _clearSearch() {
    _debounceTimer?.cancel();
    final initial = widget.initialQuery ?? '';
    _searchController.text = initial;
    if (_query != initial) {
      setState(() => _query = initial);
      _resetScroll();
    }
  }

  void _clearAllFilters() {
    setState(() {
      _browseAll = false;
      _category = widget.category;
      _filters = _cloneFilters(widget.initialFilters);
      _selectedSources = widget.source != null ? [widget.source!] : [];
    });
    _resetScroll();
  }

  void _resetScroll() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _onScroll({bool isAutomatic = false}) {
    if (!_scrollController.hasClients || _isLoadingMore) return;
    final pos = _scrollController.position;
    if (!pos.hasContentDimensions ||
        (!pos.isScrollingNotifier.value && !isAutomatic)) {
      return;
    }
    if (pos.pixels >= pos.maxScrollExtent - 250) {
      _loadNextPage(isAutomatic: isAutomatic);
    }
  }

  Future<void> _loadNextPage({bool isAutomatic = false}) async {
    final isTrackerMode =
        ref.read(discoveryPrefsProvider).mode == MetadataMode.tracker;
    if (!isTrackerMode && _selectedSources.length != 1) return;
    final args = _currentSearchArgs;
    if (args == null || !_scrollController.hasClients || _isLoadingMore) return;
    if (ref.read(searchProvider(args)).value?.hasNextPage != true) return;

    setState(() => _isLoadingMore = true);
    try {
      if (isAutomatic) {
        await Future.delayed(const Duration(milliseconds: 600));
      }
      if (!mounted || _currentSearchArgs != args) return;
      await ref.read(searchProvider(args).notifier).loadNextPage();
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  void _openAdvancedSearch() {
    AppSheet.show(
      context: context,
      title: 'Filters & Search',
      titleIcon: Icons.tune_rounded,
      useRootNavigator: true,
      maxWidth: 750,
      child: AdvancedSearchSheet(
        initialQuery: _query,
        type: _selectedType,
        initialFilters: _filters,
        sourceId: _selectedSources.length == 1 ? _selectedSources.first : null,
        onApply: (query, filters) {
          setState(() {
            final trimmed = query.trim();
            if (trimmed != _query) {
              _query = trimmed;
              _searchController.text = trimmed;
            }
            _filters = filters;
            _browseAll = true;
          });
          _resetScroll();
        },
        onReset: () {
          _clearSearch();
          _clearAllFilters();
        },
      ),
    );
  }

  void _toggleSource(String sourceId) {
    setState(() {
      if (!_selectedSources.remove(sourceId)) {
        _selectedSources.add(sourceId);
      }
    });
    _resetScroll();
  }

  void _removeFilter(String groupId, String optionId) {
    setState(() {
      final updated = Map<String, List<String>>.from(_filters);
      final list = List<String>.from(updated[groupId] ?? const []);
      list.remove(optionId);
      if (list.isEmpty) {
        updated.remove(groupId);
      } else {
        updated[groupId] = list;
      }
      _filters = updated;
    });
    _resetScroll();
  }

  void _openSourceResults(SourceInfo source, SearchArgs args) {
    final title = source.type == SourceType.inbuilt
        ? source.name
        : '${source.name} (${source.displayLang})';
    context.pushDiscover(
      query: args.query.isNotEmpty ? args.query : null,
      source: source.id,
      type: args.type,
      genres: args.genres,
      tags: args.tags,
      category: args.category,
      title: title,
      sort: args.sort,
      status: args.status,
      format: args.format,
    );
  }

  void _handleBack() {
    if (_hasLocalChanges) {
      _clearSearch();
      _clearAllFilters();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(discoveryPrefsProvider);
    final isTrackerMode = prefs.mode == MetadataMode.tracker;
    final isMultiSourceView = !isTrackerMode && _selectedSources.length != 1;
    final List<FilterGroup> filterGroups = _hasActiveFilterChips
        ? ref
                  .watch(
                    discoveryFiltersProvider((
                      type: _selectedType,
                      sourceId: _selectedSources.length == 1
                          ? _selectedSources.first
                          : null,
                    )),
                  )
                  .value
                  ?.groups ??
              const <FilterGroup>[]
        : const <FilterGroup>[];

    final searchArgs = _currentSearchArgs;
    final searchState = (searchArgs != null && !isMultiSourceView)
        ? ref.watch(searchProvider(searchArgs))
        : null;
    final multiSourceState = (searchArgs != null && isMultiSourceView)
        ? ref.watch(multiSourceSearchProvider(searchArgs))
        : null;
    final canPop = Navigator.of(context).canPop();

    ref.listen(_discoverMediaTypesProvider, (prev, next) {
      if (!listEquals(prev, next)) {
        setState(() {
          _supportedMediaTypes = next;
          if (!_supportedMediaTypes.contains(_selectedType) &&
              _supportedMediaTypes.isNotEmpty) {
            _selectedType = _supportedMediaTypes.first;
          }
        });
        _syncNavSelectables();
      }
    });

    if (searchArgs != null && !isMultiSourceView) {
      ref.listen(searchProvider(searchArgs), (_, next) {
        if (!next.isLoading && next.hasValue) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted ||
                _currentSearchArgs != searchArgs ||
                !_scrollController.hasClients) {
              return;
            }
            final position = _scrollController.position;
            if (isTrackerMode ||
                (position.hasContentDimensions &&
                    position.maxScrollExtent <= 0)) {
              _onScroll(isAutomatic: true);
            }
          });
        }
      });
    }

    final showBack = canPop || _hasLocalChanges;
    final isWideScreen = MediaQuery.sizeOf(context).width >= 840;
    final hPad = isWideScreen ? 28.0 : 16.0;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: canPop && !_hasLocalChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: AppScaffold(
        showBackButton: false,
        bottomNavigationBar: null,
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                hPad,
                ShellFloatingInsets.of(context).top > 0
                    ? ShellFloatingInsets.of(context).top + 10
                    : 16,
                hPad,
                8,
              ),
              child: AppSearchBar(
                controller: _searchController,
                focusNode: _searchFocusNode,
                autofocus: false,
                leading: showBack ? null : const Icon(Icons.search_rounded),
                hintText: widget.customTitle != null
                    ? 'Search in ${widget.customTitle}...'
                    : 'Search ${_selectedType.displayName.toLowerCase()}...',
                hasFilters: _hasActiveFilters,
                filterBadge: _activeFilterCount > 0
                    ? '$_activeFilterCount'
                    : null,
                onBackPressed: _handleBack,
                onClearPressed: _clearSearch,
                onSubmitted: _onSearchSubmitted,
                onFilterPressed: _openAdvancedSearch,
                margin: EdgeInsets.zero,
              ),
            ),
            if (!isTrackerMode && _searchController.text.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SourceFilterBar(
                  selectedType: _selectedType,
                  selectedSources: _selectedSources,
                  onToggleSource: _toggleSource,
                  onClearSources: () {
                    setState(() => _selectedSources.clear());
                    _resetScroll();
                  },
                ),
              ),
            if (_hasActiveFilterChips)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ActiveFilterBar(
                  category: _category,
                  filters: _filters,
                  filterGroups: filterGroups,
                  onClearCategory: () {
                    setState(() => _category = null);
                    _resetScroll();
                  },
                  onRemoveFilter: _removeFilter,
                  onClearAll: _clearAllFilters,
                ),
              ),
            Expanded(
              child: searchArgs == null
                  ? DiscoverLandingView(
                      selectedType: _selectedType,
                      selectedSources: _selectedSources,
                      onQuickFilterTap: (groupId, optionId) {
                        setState(() {
                          _filters = {
                            groupId: [optionId],
                          };
                        });
                        _resetScroll();
                      },
                      onCategoryTap: (cat) {
                        setState(() => _category = cat.id);
                        _resetScroll();
                      },
                      onToggleSource: _toggleSource,
                    )
                  : isMultiSourceView
                  ? DiscoverGroupedResults(
                      state: multiSourceState!,
                      query: _query,
                      hasActiveFilters: _hasActiveFilters,
                      scrollController: _scrollController,
                      onOpenSource: (source) =>
                          _openSourceResults(source, searchArgs),
                      onRetry: () =>
                          ref.invalidate(multiSourceSearchProvider(searchArgs)),
                      onResetAll: () {
                        _clearSearch();
                        _clearAllFilters();
                      },
                    )
                  : Column(
                      children: [
                        if ((searchState?.value?.items ?? const []).isNotEmpty)
                          Padding(
                            padding: EdgeInsets.fromLTRB(hPad, 2, hPad, 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${searchState!.value!.items.length}${searchState.value!.hasNextPage ? '+' : ''} results',
                                    style: textTheme.labelMedium?.copyWith(
                                      color: cs.onSurfaceVariant,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                AppActionButtonGroup(
                                  height: 32,
                                  outlined: false,
                                  items: [
                                    AppActionItem(
                                      icon: Icons.grid_view_rounded,
                                      activeIcon: Icons.view_agenda_rounded,
                                      isActive: _isListLayout,
                                      tooltip: _isListLayout
                                          ? 'Grid View'
                                          : 'List View',
                                      onTap: () => setState(
                                        () => _isListLayout = !_isListLayout,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        Expanded(
                          child: DiscoverResultsGrid(
                            items: searchState?.value?.items ?? const [],
                            hasNextPage:
                                searchState?.value?.hasNextPage ?? false,
                            isLoading: searchState?.isLoading ?? false,
                            isLoadingMore: _isLoadingMore,
                            error: searchState != null && searchState.hasError
                                ? searchState.error
                                : null,
                            query: _query,
                            hasActiveFilters: _hasActiveFilters,
                            scrollController: _scrollController,
                            isListLayout: _isListLayout,
                            onRetry: () {
                              ref.invalidate(searchProvider(searchArgs));
                            },
                            onResetAll: () {
                              _clearSearch();
                              _clearAllFilters();
                            },
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
