import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/core/shell/app_shell.dart';

import 'dart:async';

import 'package:shonenx/i18n/generated/translations.g.dart';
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
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

final _discoverMediaTypesProvider = Provider.autoDispose<List<MediaType>>((
  ref,
) {
  final mode = ref.watch(discoveryPrefsProvider.select((prefs) => prefs.mode));
  final enabled = ref.watch(
    contentPrefsProvider.select((p) => p.enabledMediaTypes),
  );
  final supported = mode == MetadataMode.source
      ? MediaType.values
      : ref.watch(metadataSourceProvider).supportedMediaTypes;
  return supported.where(enabled.contains).toList();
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
  late SearchArgs _request;
  List<MediaType> _supportedMediaTypes = [];
  SearchArgs? _autoFilledRequest;
  bool _isListLayout = false;
  bool? _wasBranchActive;

  String get _query => _request.query;
  String? get _category => _request.category;
  MediaType get _selectedType => _request.type;
  Map<String, List<String>> get _filters => _request.filters;
  List<String> get _selectedSources => _request.sources;

  Map<String, List<String>> _cloneFilters(Map<String, List<String>> src) =>
      Map.unmodifiable({
        for (final e in src.entries)
          if (e.value.isNotEmpty) e.key: List<String>.unmodifiable(e.value),
      });

  SearchArgs get _initialRequest => SearchArgs(
    query: widget.initialQuery?.trim() ?? '',
    category: widget.category,
    type: widget.type,
    filters: _cloneFilters(widget.initialFilters),
    sources: widget.source != null ? [widget.source!] : const [],
    browseAll: widget.initialQuery != null,
  );

  void _initFromWidget() {
    _debounceTimer?.cancel();
    _request = _initialRequest;
    _autoFilledRequest = null;
  }

  void _changeRequest(SearchArgs next) {
    if (next == _request) return;
    setState(() {
      _request = next;
      _autoFilledRequest = null;
    });
    _resetScroll();
  }

  void _changeType(MediaType type) {
    _changeRequest(
      _request.copyWith(
        type: type,
        sources: const [],
        clearSource: true,
        clearCategory: true,
        filters: const {},
      ),
    );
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
      _request = _request.copyWith(
        type: _supportedMediaTypes.first,
        clearCategory: true,
        clearSource: true,
        sources: const [],
        filters: const {},
      );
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
        SearchArgs(filters: oldWidget.initialFilters) !=
            SearchArgs(filters: widget.initialFilters)) {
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
                    _changeType(next);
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
      _request != _initialRequest.copyWith(type: _selectedType);

  SearchArgs? get _currentSearchArgs => _request.isEmpty ? null : _request;

  void _onSearchInputChanged() {
    final text = _searchController.text.trim();
    if (text.isEmpty) {
      _debounceTimer?.cancel();
      if (_query.isNotEmpty) {
        _changeRequest(_request.copyWith(query: ''));
      }
      return;
    }
    _debounceTimer?.cancel();
    if (text == _query) return;
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      final current = _searchController.text.trim();
      if (current != _query) {
        _changeRequest(_request.copyWith(query: current));
      }
    });
  }

  void _onSearchSubmitted(String value) {
    _debounceTimer?.cancel();
    final trimmed = value.trim();
    _changeRequest(_request.copyWith(query: trimmed, browseAll: true));
    _searchFocusNode.unfocus();
  }

  void _clearSearch() {
    _debounceTimer?.cancel();
    _changeRequest(_request.copyWith(query: _initialRequest.query));
    _searchController.text = _query;
  }

  void _clearAllFilters() {
    _changeRequest(
      _request.copyWith(
        browseAll: _initialRequest.browseAll,
        clearCategory: true,
        clearSource: true,
        filters: const {},
        sources: const [],
      ),
    );
  }

  void _resetRequest() {
    _debounceTimer?.cancel();
    _changeRequest(_initialRequest.copyWith(type: _selectedType));
    _searchController.text = _query;
  }

  void _resetScroll() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _onScroll({bool isAutomatic = false}) {
    if (!_scrollController.hasClients) return;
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
    if (args == null) return;
    final search = ref.read(searchProvider(args));
    if (search.isLoading ||
        search.value?.isLoadingMore == true ||
        search.value?.hasNextPage != true) {
      return;
    }
    if (isAutomatic) {
      if (_autoFilledRequest == args) return;
      _autoFilledRequest = args;
    }
    await ref.read(searchProvider(args).notifier).loadNextPage();
  }

  void _openAdvancedSearch() {
    AppSheet.show(
      context: context,
      title: context.t.discovery.filtersSearch,
      titleIcon: Icons.tune_rounded,
      useRootNavigator: true,
      maxWidth: 750,
      child: AdvancedSearchSheet(
        initialQuery: _query,
        type: _selectedType,
        initialFilters: _filters,
        sourceId: _selectedSources.length == 1 ? _selectedSources.first : null,
        onApply: (query, filters) {
          _debounceTimer?.cancel();
          _changeRequest(
            _request.copyWith(
              query: query.trim(),
              filters: _cloneFilters(filters),
              browseAll: true,
            ),
          );
          _searchController.text = _query;
        },
        onReset: () {
          _clearSearch();
          _clearAllFilters();
        },
      ),
    );
  }

  void _toggleSource(String sourceId) {
    final selected = [..._selectedSources];
    if (!selected.remove(sourceId)) selected.add(sourceId);
    _changeRequest(
      _request.copyWith(
        sources: List.unmodifiable(selected),
        clearSource: true,
        filters: const {},
      ),
    );
  }

  void _removeFilter(String groupId, String optionId) {
    final updated = Map<String, List<String>>.from(_filters);
    final list = [...?updated[groupId]]..remove(optionId);
    if (list.isEmpty) {
      updated.remove(groupId);
    } else {
      updated[groupId] = list;
    }
    _changeRequest(_request.copyWith(filters: _cloneFilters(updated)));
  }

  void _openSourceResults(SourceInfo source, SearchArgs args) {
    final title = source.type == SourceType.inbuilt
        ? source.name
        : '${source.name} (${source.displayLang})';
    context.pushDiscover(
      query: args.query.isNotEmpty ? args.query : null,
      source: source.id,
      type: args.type,
      filters: args.filters,
      category: args.category,
      title: title,
    );
  }

  void _handleBack() {
    if (_hasLocalChanges) {
      _resetRequest();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final supported = ref.watch(_discoverMediaTypesProvider);
    ref.listen(_discoverMediaTypesProvider, (prev, next) {
      if (!listEquals(prev, next)) {
        setState(() {
          _supportedMediaTypes = next;
          if (!_supportedMediaTypes.contains(_selectedType) &&
              _supportedMediaTypes.isNotEmpty) {
            _request = _request.copyWith(
              type: _supportedMediaTypes.first,
              clearCategory: true,
              clearSource: true,
              sources: const [],
              filters: const {},
            );
          }
        });
        _syncNavSelectables();
      }
    });
    if (supported.isEmpty) {
      return AppScaffold(
        title: context.t.discovery.discovery,
        body: AppEmptyState(
          icon: Icons.search_off_rounded,
          title: context.t.discovery.noSupportedMediaTypes,
          subtitle: context.t.discovery.enableCompatibleMedia,
        ),
      );
    }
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

    ref.listen(
      discoveryPrefsProvider.select((p) => (p.mode, p.metadataTrackerId)),
      (prev, next) {
        if (prev == next) return;
        _changeRequest(
          _request.copyWith(
            clearCategory: true,
            clearSource: true,
            sources: const [],
            filters: const {},
          ),
        );
      },
    );

    if (searchArgs != null && !isMultiSourceView) {
      ref.listen(searchProvider(searchArgs), (_, next) {
        if (!next.isLoading &&
            next.hasValue &&
            next.value?.isLoadingMore != true) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted ||
                _currentSearchArgs != searchArgs ||
                !_scrollController.hasClients) {
              return;
            }
            final position = _scrollController.position;
            if (position.hasContentDimensions &&
                position.maxScrollExtent <= 0) {
              _onScroll(isAutomatic: true);
            }
          });
        }
      });
    }

    final showBack = canPop || _hasLocalChanges;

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
              padding: AppPageInsets.sides.copyWith(
                top: ShellFloatingInsets.of(context).top + AppPageInsets.top,
                bottom: 8,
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
                    _changeRequest(
                      _request.copyWith(
                        sources: const [],
                        clearSource: true,
                        filters: const {},
                      ),
                    );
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
                    _changeRequest(_request.copyWith(clearCategory: true));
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
                        _changeRequest(
                          _request.copyWith(
                            filters: _cloneFilters({
                              groupId: [optionId],
                            }),
                          ),
                        );
                      },
                      onCategoryTap: (cat) {
                        _changeRequest(_request.copyWith(category: cat.id));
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
                  : !isTrackerMode &&
                        _selectedSources.length == 1 &&
                        (ref
                                .watch(allAvailableSourcesProvider)
                                .value
                                ?.any(
                                  (s) =>
                                      s.id == _selectedSources.first &&
                                      ShonenXExtensionService.instance
                                              ?.isDirectStreamOnly(
                                                id: s.id,
                                                name: s.name,
                                                engineId: s.engineId,
                                              ) ==
                                          true,
                                ) ==
                            true)
                  ? AppEmptyState(
                      icon: Icons.play_circle_outline_rounded,
                      title: 'Stream-only source',
                      subtitle:
                          'This extension provides playback streams only (no search or catalog). Switch to Tracker mode to find titles and play with it.',
                      action: AppButton(
                        label: 'Switch to Tracker',
                        icon: Icons.cloud_rounded,
                        size: AppButtonSize.small,
                        onPressed: () => ref
                            .read(discoveryPrefsProvider.notifier)
                            .setMode(MetadataMode.tracker),
                      ),
                    )
                  : Column(
                      children: [
                        if ((searchState?.value?.items ?? const []).isNotEmpty)
                          Padding(
                            padding: AppPageInsets.sides.copyWith(
                              top: 2,
                              bottom: 6,
                            ),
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
                            isLoading:
                                searchState?.isLoading == true &&
                                searchState?.value == null,
                            isLoadingMore:
                                searchState?.value?.isLoadingMore == true ||
                                (searchState?.isLoading == true &&
                                    searchState?.value != null),
                            onLoadMore: _loadNextPage,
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
