import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/features/discovery/presentation/widgets/continue/continue_media_mixin.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/history/presentation/continue_history_formatters.dart';
import 'package:shonenx/features/history/providers/continue_history_resolver.dart';
import 'package:shonenx/features/history/providers/history_provider.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/models/content_category.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_grid.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

export 'continue_history_items_screen.dart';

enum _ContinueStatusFilter { all, inProgress, completed }

enum _ContinueSort { recent, title, progress }

class ContinueHistoryScreen extends ConsumerStatefulWidget {
  final MediaType initialType;

  const ContinueHistoryScreen({super.key, this.initialType = MediaType.ANIME});

  @override
  ConsumerState<ContinueHistoryScreen> createState() =>
      _ContinueHistoryScreenState();
}

class _ContinueHistoryScreenState extends ConsumerState<ContinueHistoryScreen>
    with ContinueMediaMixin<ContinueHistoryScreen> {
  late MediaType _activeType;
  final Set<String> _selectedIds = {};
  bool _isSelectionMode = false;
  String _searchQuery = '';
  String? _resolvingMediaId;
  _ContinueStatusFilter _statusFilter = _ContinueStatusFilter.all;
  _ContinueSort _sortBy = _ContinueSort.recent;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  List<MediaType> get _availableTypes {
    const base = [MediaType.ANIME, MediaType.MANGA];
    if (base.contains(widget.initialType)) return base;
    return [widget.initialType, ...base];
  }

  @override
  void initState() {
    super.initState();
    _activeType = widget.initialType;
  }

  @override
  void didUpdateWidget(covariant ContinueHistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialType != oldWidget.initialType) {
      setState(() {
        _activeType = widget.initialType;
        _selectedIds.clear();
        _isSelectionMode = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _switchMediaType(MediaType type) {
    if (_activeType == type) return;
    HapticFeedback.selectionClick();
    setState(() {
      _activeType = type;
      _selectedIds.clear();
      _isSelectionMode = false;
    });
  }

  void _toggleSelection(String id) {
    setState(() {
      if (!_selectedIds.remove(id)) {
        _selectedIds.add(id);
      }
      if (_selectedIds.isEmpty) {
        _isSelectionMode = false;
      }
    });
  }

  void _deleteSelected() {
    if (_selectedIds.isEmpty) return;
    final toDelete = _selectedIds.toList();
    ConfirmationBottomSheet.show(
      context,
      title: context.l10n.historyDeleteSelected,
      message: context.l10n.historyDeletedCount(toDelete.length).replaceFirst('Deleted ', 'Delete '),
      confirmText: context.l10n.commonDelete,
      cancelText: context.l10n.commonCancel,
      isDestructive: true,
      onConfirm: () async {
        setState(() {
          _selectedIds.clear();
          _isSelectionMode = false;
        });

        await ref.read(historyRepositoryProvider).deleteByMediaIds(toDelete);

        if (mounted) {
          AppSnackbar.success(
            context,
            context.l10n.historyDeletedCount(toDelete.length),
          );
        }
      },
    );
  }

  Future<void> _resumeEntry(HistoryEntry entry) async {
    if (_resolvingMediaId != null) return;
    final isWatching = _activeType.contentCategory == ContentCategory.watching;
    setState(() => _resolvingMediaId = entry.mediaId);
    AppSnackbar.info(
      context,
      'Resolving ${entry.mediaTitle} · ${formatContinueItemCode(entry, isWatching)}...',
    );
    try {
      await handleResumeMedia(
        resolveAndPlay: () async {
          final mode = await ref
              .read(continueHistoryResolverProvider)
              .resolve(entry);
          if (!mounted) return;
          ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
          if (mode is ReaderModeOffline) {
            context.pushReader(mode);
            return;
          }
          if (mode is PlayerModeOffline) {
            context.pushPlayer(mode);
            return;
          }
          context.pushDetails(
            mediaType: mode.media.type,
            media: mode.media,
            initialTabIndex: 1,
            autoPlayMode: mode,
          );
        },
        mediaType: _activeType,
        mediaTitle: entry.mediaTitle,
        availableSourcesProvider: _activeType.availableSourcesProvider,
      );
    } finally {
      if (mounted) {
        setState(() => _resolvingMediaId = null);
      }
    }
  }

  void _showMediaOptionsBottomSheet(BuildContext context, HistoryEntry entry) {
    final isWatching = _activeType.contentCategory == ContentCategory.watching;
    final id = entry.mediaId;
    final title = entry.mediaTitle;
    final imageUrl =
        entry.cover ?? (isWatching ? entry.thumbnailUrl : null) ?? '';

    AppSheet.show(
      context: context,
      title: title,
      child: AppCardGroup(
        padding: EdgeInsets.zero,
        children: [
          AppCardSurface(
            padding: EdgeInsets.zero,
            onTap: () {
              Navigator.pop(context);
              _resumeEntry(entry);
            },
            child: ListTile(
              leading: Icon(
                isWatching ? Icons.play_arrow_rounded : Icons.menu_book_rounded,
              ),
              title: Text(
                isWatching
                    ? context.l10n.homeContinueWatching
                    : context.l10n.homeContinueReading,
              ),
              subtitle: Text(formatContinueItemCode(entry, isWatching)),
            ),
          ),
          AppCardSurface(
            padding: EdgeInsets.zero,
            onTap: () {
              Navigator.pop(context);
              context.pushContinueHistoryItem(_activeType, id);
            },
            child: ListTile(
              leading: const Icon(Icons.history_rounded),
              title: Text(isWatching ? 'Watched Episodes' : 'Read Chapters'),
            ),
          ),
          AppCardSurface(
            padding: EdgeInsets.zero,
            onTap: () {
              Navigator.pop(context);
              context.pushDetails(
                mediaType: _activeType,
                media: UnifiedMedia(
                  id: id,
                  title: MediaTitle(english: title),
                  type: _activeType,
                  cover: imageUrl,
                  banner: entry.banner,
                ),
              );
            },
            child: ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(context.l10n.historyOpenDetails),
            ),
          ),
          AppCardSurface(
            padding: EdgeInsets.zero,
            onTap: () {
              Navigator.pop(context);
              setState(() {
                _isSelectionMode = true;
                _selectedIds.add(id);
              });
            },
            child: ListTile(
              leading: const Icon(Icons.checklist_rounded),
              title: Text(context.l10n.historySelectItems),
            ),
          ),
          AppCardSurface(
            padding: EdgeInsets.zero,
            onTap: () {
              final hostContext = this.context;
              final removedMsg = hostContext.l10n.historyRemoved;
              Navigator.pop(context);
              ConfirmationBottomSheet.show(
                hostContext,
                title: hostContext.l10n.commonRemove,
                message: 'Remove "$title" from history?',
                confirmText: hostContext.l10n.commonRemove,
                cancelText: hostContext.l10n.commonCancel,
                isDestructive: true,
                onConfirm: () async {
                  await ref.read(historyRepositoryProvider).deleteByMediaId(id);
                  if (mounted) {
                    AppSnackbar.success(this.context, removedMsg);
                  }
                },
              );
            },
            child: ListTile(
              leading: Icon(
                Icons.delete_outline_rounded,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                context.l10n.commonRemove,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _progressRatio(HistoryEntry entry) {
    if (entry.total <= 0) return 0.0;
    return (entry.progress / entry.total).clamp(0.0, 1.0);
  }

  bool _isCompleted(HistoryEntry entry, double threshold) {
    return entry.total > 0 && entry.progress >= entry.total * threshold;
  }

  List<HistoryEntry> _applyFiltersAndSort(
    List<HistoryEntry> entries,
    double threshold,
  ) {
    Iterable<HistoryEntry> result = entries;

    if (_searchQuery.isNotEmpty) {
      result = result.where(
        (e) =>
            e.mediaTitle.toLowerCase().contains(_searchQuery) ||
            (e.itemTitle?.toLowerCase().contains(_searchQuery) ?? false) ||
            (e.sourceName?.toLowerCase().contains(_searchQuery) ?? false),
      );
    }

    switch (_statusFilter) {
      case _ContinueStatusFilter.all:
        break;
      case _ContinueStatusFilter.inProgress:
        result = result.where((e) => !_isCompleted(e, threshold));
      case _ContinueStatusFilter.completed:
        result = result.where((e) => _isCompleted(e, threshold));
    }

    final list = result.toList();
    switch (_sortBy) {
      case _ContinueSort.recent:
        list.sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
      case _ContinueSort.title:
        list.sort(
          (a, b) => a.mediaTitle.toLowerCase().compareTo(
            b.mediaTitle.toLowerCase(),
          ),
        );
      case _ContinueSort.progress:
        list.sort((a, b) => _progressRatio(b).compareTo(_progressRatio(a)));
    }
    return list;
  }

  Widget _buildMediaTypeButtonGroup(
    List<MediaType> types,
    Map<MediaType, int?> countsByType,
  ) {
    return AppActionButtonGroup(
      expandItems: true,
      height: 42,
      variant: AppActionGroupVariant.surface,
      items: [
        for (final type in types)
          AppActionItem(
            icon: type.contentCategory == ContentCategory.watching
                ? Icons.play_circle_outline_rounded
                : Icons.auto_stories_rounded,
            label: type.displayName,
            badge: countsByType[type]?.toString(),
            isSelected: _activeType == type,
            onTap: () => _switchMediaType(type),
          ),
      ],
    );
  }

  void _showSortAndFilterSheet(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    AppSheet.show(
      context: context,
      title: 'Sort & Filter',
      child: StatefulBuilder(
        builder: (context, setSheetState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _SectionEyebrow(label: 'STATUS', color: cs.onSurfaceVariant),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _ContinueStatusFilter.values.map((filter) {
                  return AppChip(
                    label: _statusLabel(filter),
                    selected: _statusFilter == filter,
                    showBorder: false,
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() => _statusFilter = filter);
                      setSheetState(() {});
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              _SectionEyebrow(label: 'SORT BY', color: cs.onSurfaceVariant),
              const SizedBox(height: 8),
              AppCardGroup(
                padding: EdgeInsets.zero,
                children: _ContinueSort.values.map((sort) {
                  final selected = _sortBy == sort;
                  return AppCardSurface(
                    selected: selected,
                    selectedColor: cs.primaryContainer,
                    enableHaptics: true,
                    padding: EdgeInsets.zero,
                    onTap: () {
                      setState(() => _sortBy = sort);
                      Navigator.pop(context);
                    },
                    child: ListTile(
                      leading: Icon(_sortIcon(sort)),
                      title: Text(_sortLabel(sort)),
                      trailing: selected
                          ? const Icon(Icons.check_rounded)
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildToolbar({
    required BuildContext context,
    required List<HistoryEntry> filteredList,
    required bool showFilterButton,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final hasActiveFilters =
        _statusFilter != _ContinueStatusFilter.all ||
        _sortBy != _ContinueSort.recent;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: _isSelectionMode
          ? Container(
              key: const ValueKey('selection-bar'),
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: cs.primaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(23),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.itemsSelected(_selectedIds.length),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                  AppActionButtonGroup(
                    height: 34,
                    variant: AppActionGroupVariant.tonal,
                    items: [
                      AppActionItem(
                        icon:
                            _selectedIds.length == filteredList.length &&
                                filteredList.isNotEmpty
                            ? Icons.deselect_rounded
                            : Icons.select_all_rounded,
                        tooltip: _selectedIds.length == filteredList.length
                            ? context.l10n.historyDeselectAll
                            : context.l10n.historySelectAll,
                        onTap: () {
                          if (filteredList.isEmpty) return;
                          setState(() {
                            if (_selectedIds.length == filteredList.length) {
                              _selectedIds.clear();
                            } else {
                              for (final e in filteredList) {
                                _selectedIds.add(e.mediaId);
                              }
                            }
                          });
                        },
                      ),
                      AppActionItem(
                        icon: Icons.delete_outline_rounded,
                        tooltip: context.l10n.historyDeleteSelected,
                        isDestructive: true,
                        onTap: () {
                          if (_selectedIds.isNotEmpty) _deleteSelected();
                        },
                      ),
                      AppActionItem(
                        icon: Icons.close_rounded,
                        tooltip: context.l10n.historyCancelSelection,
                        onTap: () => setState(() {
                          _isSelectionMode = false;
                          _selectedIds.clear();
                        }),
                      ),
                    ],
                  ),
                ],
              ),
            )
          : AppSearchBar(
              key: const ValueKey('search-bar'),
              controller: _searchController,
              focusNode: _searchFocusNode,
              height: 46,
              hintText: context.l10n.historySearchHint,
              autofocus: false,
              leading: Padding(
                padding: const EdgeInsets.only(left: 14, right: 4),
                child: Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: cs.onSurfaceVariant,
                ),
              ),
              onBackPressed: () {},
              onClearPressed: () {
                _searchController.clear();
                setState(() => _searchQuery = '');
              },
              onChanged: (val) {
                setState(() => _searchQuery = val.trim().toLowerCase());
              },
              onFilterPressed: showFilterButton
                  ? () => _showSortAndFilterSheet(context)
                  : null,
              hasFilters: showFilterButton && hasActiveFilters,
              trailingActions: [
                if (filteredList.isNotEmpty)
                  AppActionItem(
                    icon: Icons.checklist_rounded,
                    tooltip: context.l10n.historySelectItems,
                    onTap: () => setState(() => _isSelectionMode = true),
                  ),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isWideScreen = MediaQuery.sizeOf(context).width >= 840;
    const horizontalPad = AppPageInsets.horizontal;
    final threshold = ref.watch(
      trackingPrefsProvider.select((p) => p.syncThreshold),
    );
    final types = _availableTypes;

    final countsByType = <MediaType, int?>{
      for (final type in types)
        type: ref
            .watch(historyPerMediaProvider((mediaType: type.id, limit: 100)))
            .value
            ?.length,
    };

    final activeHistoryAsync = ref.watch(
      historyPerMediaProvider((mediaType: _activeType.id, limit: 100)),
    );
    final isWatching = _activeType.contentCategory == ContentCategory.watching;
    final filteredList =
        activeHistoryAsync
            .whenData((entries) => _applyFiltersAndSort(entries, threshold))
            .value ??
        const <HistoryEntry>[];

    return AppScaffold(
      title: isWatching
          ? context.l10n.homeContinueWatching
          : context.l10n.homeContinueReading,
      subtitle: context.l10n.historyPickUpWhereYouLeftOff,
      body: isWideScreen
          ? _buildWideBody(
              context: context,
              cs: cs,
              types: types,
              countsByType: countsByType,
              activeHistoryAsync: activeHistoryAsync,
              filteredList: filteredList,
              threshold: threshold,
              horizontalPad: horizontalPad,
            )
          : _buildCompactBody(
              context: context,
              cs: cs,
              types: types,
              countsByType: countsByType,
              activeHistoryAsync: activeHistoryAsync,
              filteredList: filteredList,
              threshold: threshold,
              horizontalPad: horizontalPad,
            ),
    );
  }

  Widget _buildWideBody({
    required BuildContext context,
    required ColorScheme cs,
    required List<MediaType> types,
    required Map<MediaType, int?> countsByType,
    required AsyncValue<List<HistoryEntry>> activeHistoryAsync,
    required List<HistoryEntry> filteredList,
    required double threshold,
    required double horizontalPad,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPad),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 296,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 8, bottom: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionEyebrow(
                    label: 'MEDIA TYPE',
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(height: 8),
                  _buildMediaTypeButtonGroup(types, countsByType),
                  const SizedBox(height: 22),
                  _SectionEyebrow(label: 'STATUS', color: cs.onSurfaceVariant),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _ContinueStatusFilter.values.map((filter) {
                      return AppChip(
                        label: _statusLabel(filter),
                        selected: _statusFilter == filter,
                        showBorder: false,
                        showCheckmark: false,
                        onSelected: (_) =>
                            setState(() => _statusFilter = filter),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),
                  _SectionEyebrow(label: 'SORT BY', color: cs.onSurfaceVariant),
                  const SizedBox(height: 8),
                  AppCardGroup(
                    padding: EdgeInsets.zero,
                    children: _ContinueSort.values.map((sort) {
                      final selected = _sortBy == sort;
                      return AppCardSurface(
                        selected: selected,
                        selectedColor: cs.primaryContainer,
                        enableHaptics: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        onTap: () => setState(() => _sortBy = sort),
                        child: Row(
                          children: [
                            Icon(
                              _sortIcon(sort),
                              size: 18,
                              color: selected
                                  ? cs.onPrimaryContainer
                                  : cs.onSurfaceVariant,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _sortLabel(sort),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? cs.onPrimaryContainer
                                      : cs.onSurface,
                                ),
                              ),
                            ),
                            if (selected)
                              Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: cs.onPrimaryContainer,
                              ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 28),
          Expanded(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 10),
                  child: _buildToolbar(
                    context: context,
                    filteredList: filteredList,
                    showFilterButton: false,
                  ),
                ),
                Expanded(
                  child: _buildMainPane(
                    context: context,
                    activeHistoryAsync: activeHistoryAsync,
                    filteredList: filteredList,
                    threshold: threshold,
                    padding: EdgeInsets.only(top: 4, bottom: AppPageInsets.bottomOf(context)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactBody({
    required BuildContext context,
    required ColorScheme cs,
    required List<MediaType> types,
    required Map<MediaType, int?> countsByType,
    required AsyncValue<List<HistoryEntry>> activeHistoryAsync,
    required List<HistoryEntry> filteredList,
    required double threshold,
    required double horizontalPad,
  }) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(horizontalPad, 6, horizontalPad, 8),
          child: _buildMediaTypeButtonGroup(types, countsByType),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(horizontalPad, 0, horizontalPad, 8),
          child: _buildToolbar(
            context: context,
            filteredList: filteredList,
            showFilterButton: true,
          ),
        ),
        Expanded(
          child: _buildMainPane(
            context: context,
            activeHistoryAsync: activeHistoryAsync,
            filteredList: filteredList,
            threshold: threshold,
            padding: AppPageInsets.scroll(context, top: 4),
          ),
        ),
      ],
    );
  }

  Widget _buildMainPane({
    required BuildContext context,
    required AsyncValue<List<HistoryEntry>> activeHistoryAsync,
    required List<HistoryEntry> filteredList,
    required double threshold,
    required EdgeInsetsGeometry padding,
  }) {
    final cs = Theme.of(context).colorScheme;
    final isWatching = _activeType.contentCategory == ContentCategory.watching;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: KeyedSubtree(
        key: ValueKey(_activeType),
        child: activeHistoryAsync.when(
          loading: () => const Center(
            child: AppProgressIndicator(type: AppProgressType.circular),
          ),
          error: (err, _) => AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Failed to load history',
            subtitle: err.toString(),
          ),
          data: (rawEntries) {
            if (rawEntries.isEmpty) {
              return AppEmptyState(
                icon: isWatching
                    ? Icons.play_circle_outline_rounded
                    : Icons.auto_stories_rounded,
                title: context.l10n.historyEmpty,
                subtitle: context.l10n.historyPickUpWhereYouLeftOff,
              );
            }

            if (filteredList.isEmpty) {
              return AppEmptyState(
                icon: Icons.filter_list_off_rounded,
                title: 'No matching history items',
                subtitle: _searchQuery.isNotEmpty
                    ? 'Try a different search query or clear filters.'
                    : 'No ${_activeType.displayName.toLowerCase()} entries match this filter.',
                action: AppButton(
                  label: 'Reset Filters',
                  icon: Icons.refresh_rounded,
                  variant: AppButtonVariant.tonal,
                  size: AppButtonSize.small,
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                      _statusFilter = _ContinueStatusFilter.all;
                    });
                  },
                ),
              );
            }

            final showSpotlight =
                !_isSelectionMode &&
                _searchQuery.isEmpty &&
                _statusFilter == _ContinueStatusFilter.all &&
                _sortBy == _ContinueSort.recent &&
                filteredList.isNotEmpty;

            final spotlightEntry = showSpotlight ? filteredList.first : null;
            final listEntries = showSpotlight
                ? filteredList.skip(1).toList()
                : filteredList;
                      final screenWidth = MediaQuery.sizeOf(context).width;
            final crossAxisCount = screenWidth >= 840
                ? (screenWidth >= 1180 ? 2 : 1)
                : (screenWidth >= 720 ? 2 : 1);

            return AbsorbPointer(
              absorbing: _resolvingMediaId != null,
              child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: padding,
                  sliver: SliverList.list(
                    children: [
                      if (spotlightEntry != null) ...[
                        _SectionEyebrow(label: 'UP NEXT', color: cs.primary),
                        const SizedBox(height: 8),
                        _ContinueSpotlightCard(
                          entry: spotlightEntry,
                          mediaType: _activeType,
                          isResolving:
                              _resolvingMediaId == spotlightEntry.mediaId,
                          progressRatio: _progressRatio(spotlightEntry),
                          isCompleted: _isCompleted(spotlightEntry, threshold),
                          onResume: () => _resumeEntry(spotlightEntry),
                          onOpenHistory: () => context.pushContinueHistoryItem(
                            _activeType,
                            spotlightEntry.mediaId,
                          ),
                          onOpenDetails: () => context.pushDetails(
                            mediaType: _activeType,
                            media: UnifiedMedia(
                              id: spotlightEntry.mediaId,
                              title: MediaTitle(
                                english: spotlightEntry.mediaTitle,
                              ),
                              type: _activeType,
                              cover: spotlightEntry.cover,
                              banner: spotlightEntry.banner,
                            ),
                          ),
                          onMore: () => _showMediaOptionsBottomSheet(
                            context,
                            spotlightEntry,
                          ),
                        ),
                        const SizedBox(height: 22),
                      ],
                      if (listEntries.isNotEmpty) ...[
                        _SectionEyebrow(
                          label: spotlightEntry != null
                              ? 'EARLIER · ${listEntries.length} ${listEntries.length == 1 ? 'TITLE' : 'TITLES'}'
                              : '${filteredList.length} ${filteredList.length == 1 ? 'TITLE' : 'TITLES'}',
                          color: cs.onSurfaceVariant,
                        ),
                        const SizedBox(height: 8),
                        AppCardGrid.count(
                          crossAxisCount: crossAxisCount,
                          padding: EdgeInsets.zero,
                          gap: 3,
                          items: [
                            for (final entry in listEntries)
                              _buildContinueGridItem(
                                context: context,
                                entry: entry,
                                mediaType: _activeType,
                                progressRatio: _progressRatio(entry),
                                isCompleted: _isCompleted(entry, threshold),
                                isSelectionMode: _isSelectionMode,
                                isSelected: _selectedIds.contains(
                                  entry.mediaId,
                                ),
                                isResolving:
                                    _resolvingMediaId == entry.mediaId,
                                onTap: () {
                                  if (_isSelectionMode) {
                                    _toggleSelection(entry.mediaId);
                                  } else {
                                    context.pushContinueHistoryItem(
                                      _activeType,
                                      entry.mediaId,
                                    );
                                  }
                                },
                                onLongPress: () {
                                  if (_isSelectionMode) {
                                    _toggleSelection(entry.mediaId);
                                  } else {
                                    _showMediaOptionsBottomSheet(
                                      context,
                                      entry,
                                    );
                                  }
                                },
                                onSecondaryTap: () {
                                  if (!_isSelectionMode) {
                                    _showMediaOptionsBottomSheet(
                                      context,
                                      entry,
                                    );
                                  }
                                },
                                onResume: () => _resumeEntry(entry),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            );
          },
        ),
      ),
    );
  }

  String _statusLabel(_ContinueStatusFilter filter) => switch (filter) {
    _ContinueStatusFilter.all => 'All',
    _ContinueStatusFilter.inProgress => 'In Progress',
    _ContinueStatusFilter.completed => 'Completed',
  };

  String _sortLabel(_ContinueSort sort) => switch (sort) {
    _ContinueSort.recent => 'Recent',
    _ContinueSort.title => 'Title',
    _ContinueSort.progress => 'Progress',
  };

  IconData _sortIcon(_ContinueSort sort) => switch (sort) {
    _ContinueSort.recent => Icons.schedule_rounded,
    _ContinueSort.title => Icons.sort_by_alpha_rounded,
    _ContinueSort.progress => Icons.donut_large_rounded,
  };
}

class _SectionEyebrow extends StatelessWidget {
  final String label;
  final Color color;

  const _SectionEyebrow({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.0,
        color: color,
      ),
    );
  }
}

class _ContinueSpotlightCard extends StatelessWidget {
  final HistoryEntry entry;
  final MediaType mediaType;
  final bool isResolving;
  final double progressRatio;
  final bool isCompleted;
  final VoidCallback onResume;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenDetails;
  final VoidCallback onMore;

  const _ContinueSpotlightCard({
    required this.entry,
    required this.mediaType,
    required this.isResolving,
    required this.progressRatio,
    required this.isCompleted,
    required this.onResume,
    required this.onOpenHistory,
    required this.onOpenDetails,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isWatching = mediaType.contentCategory == ContentCategory.watching;
    final bannerUrl = entry.banner ?? entry.cover ?? entry.thumbnailUrl;
    final posterUrl = entry.cover ?? entry.thumbnailUrl ?? entry.banner ?? '';
    final radius = BorderRadius.circular(
      GlobalUI.uiRoundness.clamp(12.0, 22.0),
    );
    final posterRadius = BorderRadius.circular(
      (GlobalUI.uiRoundness * 0.55).clamp(8.0, 14.0),
    );
    final statusMicro = formatContinueStatusMicroLabel(
      entry: entry,
      isWatching: isWatching,
      progressRatio: progressRatio,
      isCompleted: isCompleted,
    );

    return GestureDetector(
      onSecondaryTap: onMore,
      child: AppCardSurface(
        enableHaptics: true,
        padding: EdgeInsets.zero,
        borderRadius: radius,
        onTap: onOpenHistory,
        onLongPress: onMore,
        child: Stack(
          children: [
            if (bannerUrl != null && bannerUrl.isNotEmpty)
              Positioned.fill(
                child: Opacity(
                  opacity: 0.24,
                  child: ShaderMask(
                    shaderCallback: (rect) => const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Colors.transparent, Colors.white],
                      stops: [0.12, 1.0],
                    ).createShader(rect),
                    blendMode: BlendMode.dstIn,
                    child: SmartImage(
                      imageUrl: bannerUrl,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 80,
                        height: 120,
                        decoration: BoxDecoration(
                          borderRadius: posterRadius,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.32),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: posterRadius,
                          child: posterUrl.isNotEmpty
                              ? SmartImage(
                                  imageUrl: posterUrl,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  color: cs.surfaceContainerHighest,
                                  child: Icon(
                                    isWatching
                                        ? Icons.movie_outlined
                                        : Icons.menu_book_outlined,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Text(
                                  formatContinueItemCode(entry, isWatching),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.3,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                    color: cs.primary,
                                  ),
                                ),
                                if (entry.totalItems != null &&
                                    entry.totalItems! > 0)
                                  Text(
                                    '/${entry.totalItems}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                if (statusMicro != null) ...[
                                  Text(
                                    ' · ',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    statusMicro,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontSize: 11,
                                      fontWeight: isCompleted
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: isCompleted
                                          ? cs.primary
                                          : cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                                Text(
                                  ' · ',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    formatContinueRelativeTime(
                                      entry.lastUpdated,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 11,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              entry.mediaTitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),
                            if (entry.total > 0) ...[
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: AppProgressIndicator(
                                      type: AppProgressType.linear,
                                      value: progressRatio,
                                      height: 4,
                                      trackColor: cs.surfaceContainerHighest,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '${(progressRatio * 100).round()}%',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                      color: isCompleted
                                          ? cs.primary
                                          : cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      AppButton(
                        label: isResolving
                            ? 'Resolving...'
                            : (isWatching ? 'Resume' : 'Continue'),
                        icon: isResolving
                            ? null
                            : (isWatching
                                  ? Icons.play_arrow_rounded
                                  : Icons.menu_book_rounded),
                        size: AppButtonSize.small,
                        onPressed: isResolving ? null : onResume,
                      ),
                      const SizedBox(width: 8),
                      AppActionButtonGroup(
                        height: 34,
                        variant: AppActionGroupVariant.tonal,
                        items: [
                          AppActionItem(
                            icon: Icons.history_rounded,
                            tooltip: isWatching
                                ? 'Watched Episodes'
                                : 'Read Chapters',
                            onTap: onOpenHistory,
                          ),
                          AppActionItem(
                            icon: Icons.info_outline_rounded,
                            tooltip: 'Details',
                            onTap: onOpenDetails,
                          ),
                          AppActionItem(
                            icon: Icons.more_horiz_rounded,
                            tooltip: 'More options',
                            onTap: onMore,
                          ),
                        ],
                      ),
                      if (entry.sourceName != null &&
                          entry.sourceName!.isNotEmpty) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            entry.sourceName!,
                            textAlign: TextAlign.end,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 11,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ],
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

AppCardGridItem _buildContinueGridItem({
  required BuildContext context,
  required HistoryEntry entry,
  required MediaType mediaType,
  required double progressRatio,
  required bool isCompleted,
  required bool isSelectionMode,
  required bool isSelected,
  required bool isResolving,
  required VoidCallback onTap,
  required VoidCallback onLongPress,
  required VoidCallback onSecondaryTap,
  required VoidCallback onResume,
}) {
  final theme = Theme.of(context);
  final cs = theme.colorScheme;
  final isWatching = mediaType.contentCategory == ContentCategory.watching;
  final posterUrl = entry.cover ?? entry.thumbnailUrl ?? entry.banner ?? '';
  final bannerUrl = entry.banner ?? entry.cover ?? entry.thumbnailUrl;
  final posterRadius = BorderRadius.circular(
    (GlobalUI.uiRoundness * 0.55).clamp(6.0, 14.0),
  );
  final statusMicro = formatContinueStatusMicroLabel(
    entry: entry,
    isWatching: isWatching,
    progressRatio: progressRatio,
    isCompleted: isCompleted,
  );

  return AppCardGridItem(
    padding: EdgeInsets.zero,
    color: isSelected ? cs.primaryContainer.withValues(alpha: 0.45) : null,
    onTap: onTap,
    onLongPress: onLongPress,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onSecondaryTap: onSecondaryTap,
      child: Stack(
        children: [
          if (bannerUrl != null && bannerUrl.isNotEmpty)
            Positioned.fill(
              child: Opacity(
                opacity: 0.08,
                child: ShaderMask(
                  shaderCallback: (rect) => const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Colors.transparent, Colors.white],
                    stops: [0.22, 1.0],
                  ).createShader(rect),
                  blendMode: BlendMode.dstIn,
                  child: SmartImage(
                    imageUrl: bannerUrl,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                if (isSelectionMode)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 24,
                    height: 24,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? cs.primary
                          : cs.surfaceContainerHighest,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? null
                          : Border.all(color: cs.outlineVariant, width: 1.5),
                    ),
                    child: isSelected
                        ? Icon(
                            Icons.check_rounded,
                            size: 15,
                            color: cs.onPrimary,
                          )
                        : null,
                  ),
                ClipRRect(
                  borderRadius: posterRadius,
                  child: SizedBox(
                    width: 48,
                    height: 72,
                    child: posterUrl.isNotEmpty
                        ? SmartImage(imageUrl: posterUrl, fit: BoxFit.cover)
                        : Container(
                            color: cs.surfaceContainerHighest,
                            child: Icon(
                              isWatching
                                  ? Icons.movie_outlined
                                  : Icons.menu_book_outlined,
                              size: 20,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        entry.mediaTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Text(
                            formatContinueItemCode(entry, isWatching),
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: cs.primary,
                            ),
                          ),
                          if (entry.totalItems != null &&
                              entry.totalItems! > 0)
                            Text(
                              '/${entry.totalItems}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          if (statusMicro != null) ...[
                            Text(
                              ' · ',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              statusMicro,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 11,
                                fontWeight: isCompleted
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: isCompleted
                                    ? cs.primary
                                    : cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                          Text(
                            ' · ',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              formatContinueRelativeTime(entry.lastUpdated),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 11,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (entry.total > 0) ...[
                        const SizedBox(height: 6),
                        AppProgressIndicator(
                          type: AppProgressType.linear,
                          value: progressRatio,
                          height: 3.5,
                          trackColor: cs.surfaceContainerHighest,
                        ),
                      ],
                    ],
                  ),
                ),
                if (!isSelectionMode) ...[
                  const SizedBox(width: 12),
                  AppActionButtonGroup(
                    height: 34,
                    variant: AppActionGroupVariant.tonal,
                    items: [
                      AppActionItem(
                        icon: isResolving
                            ? Icons.hourglass_top_rounded
                            : (isWatching
                                  ? Icons.play_arrow_rounded
                                  : Icons.menu_book_rounded),
                        tooltip: isWatching ? 'Resume' : 'Continue',
                        onTap: isResolving ? () {} : onResume,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
