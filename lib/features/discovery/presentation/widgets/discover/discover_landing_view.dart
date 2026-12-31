import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/discovery/domain/models/search_filter_options.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/discovery_sources_sheet.dart';
import 'package:shonenx/features/discovery/presentation/widgets/source_avatar_icon.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/features/discovery/providers/source_filters_provider.dart';
import 'package:shonenx/features/discovery/providers/source_catalogs_provider.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_grid.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';
import 'package:shonenx/source_engine/models/source_catalog.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

class DiscoverLandingView extends ConsumerWidget {
  final MediaType selectedType;
  final List<String> selectedSources;
  final void Function(String sourceKey, String groupId, String optionId)
  onQuickFilterTap;

  const DiscoverLandingView({
    super.key,
    required this.selectedType,
    required this.selectedSources,
    required this.onQuickFilterTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(discoveryPrefsProvider);
    final sources = discoveryTargets(
      ref.watch(discoverySourcesProvider),
      prefs,
      selectedType,
      keys: selectedSources,
    );
    if (sources.isEmpty) {
      return AppEmptyState(
        icon: Icons.explore_off_rounded,
        title: context.t.discovery.noDiscoverySourcesSelected,
        subtitle: context.t.discovery.installOrEnableSourcesToSearch,
        action: AppButton(
          label: context.t.source.selectSources,
          onPressed: () =>
              DiscoverySourcesSheet.show(context, mediaType: selectedType),
        ),
      );
    }

    final primaryId = ref.watch(
      trackingPrefsProvider.select((p) => p.primaryFor(selectedType)?.id),
    );
    final primary =
        discoveryDisplaySource(sources, primaryTrackerId: primaryId) ??
        sources.first;
    final filters = ref
        .watch(
          discoveryFiltersProvider((type: selectedType, sourceId: primary.key)),
        )
        .value;
    final others = sources.where((source) => source != primary).toList();
    return ListView(
      padding: AppPageInsets.scroll(context),
      children: [
        _CatalogGroup(source: primary, mediaType: selectedType),
        for (final group in filters?.quickBrowseGroups ?? const <FilterGroup>[])
          _QuickBrowseGroup(
            group: group,
            onSelected: (option) =>
                onQuickFilterTap(primary.key, group.id, option.id),
          ),
        if (others.isNotEmpty) ...[
          const _SectionHeader(title: 'More sources'),
          AppCardGroup(
            padding: EdgeInsets.zero,
            outerRadius: 16,
            innerRadius: 6,
            children: [
              for (final source in others)
                AppCardSurface(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: SourceAvatarIcon(source: source, size: 24),
                    title: Text(source.name),
                    subtitle: source.type == SourceType.extension
                        ? Text(source.displayLang)
                        : null,
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.pushDiscover(
                      source: source.key,
                      type: selectedType,
                      title: source.name,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onViewAll;

  const _SectionHeader({required this.title, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          if (onViewAll != null)
            AppButton(
              label: context.t.common.viewAll,
              variant: AppButtonVariant.text,
              size: AppButtonSize.small,
              onPressed: onViewAll,
            ),
        ],
      ),
    );
  }
}

class _CatalogGroup extends ConsumerWidget {
  const _CatalogGroup({required this.source, required this.mediaType});

  final SourceInfo source;
  final MediaType mediaType;

  String _label(SourceCatalog catalog) {
    if (source.isTrackerSource) return catalog.id;
    return switch (catalog.id) {
      'popular' => 'Popular',
      'latest' => 'Latest',
      _ => catalog.title,
    };
  }

  IconData _icon(SourceCatalog catalog) => switch (catalog.id.toLowerCase()) {
    'trending' => Icons.trending_up_rounded,
    'popular' || 'popular this season' => Icons.local_fire_department_outlined,
    'top rated' => Icons.star_outline_rounded,
    'upcoming' => Icons.calendar_today_outlined,
    'latest' || 'recently updated' => Icons.schedule_rounded,
    _ => Icons.explore_outlined,
  };

  Future<void> _showAll(
    BuildContext context,
    List<SourceCatalog> catalogs,
  ) async {
    final catalog = await AppSheet.showSelector<SourceCatalog>(
      context: context,
      title: context.t.onboarding.browse,
      items: catalogs,
      itemLabel: _label,
      leadingBuilder: (catalog, _) => Icon(_icon(catalog)),
      onChanged: (_) {},
    );
    if (catalog != null && context.mounted) _open(context, catalog);
  }

  void _open(BuildContext context, SourceCatalog catalog) {
    context.pushDiscover(
      source: source.key,
      category: catalog.id,
      type: catalog.mediaType,
      title: catalog.title,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogs = ref.watch(sourceCatalogsProvider(source));
    return catalogs.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: AppProgressIndicator(type: AppProgressType.circular),
        ),
      ),
      error: (_, __) => AppButton(
        label: context.t.common.retry,
        icon: Icons.refresh_rounded,
        variant: AppButtonVariant.text,
        onPressed: () => ref.invalidate(sourceCatalogsProvider(source)),
      ),
      data: (items) {
        final available = items
            .where((catalog) => catalog.mediaType == mediaType)
            .toList();
        if (available.isEmpty) return const SizedBox.shrink();
        final preferred = ['trending', 'popular', 'top rated', 'upcoming'];
        final ordered = [
          for (final id in preferred)
            ...available.where((catalog) => catalog.id.toLowerCase() == id),
          ...available.where(
            (catalog) => !preferred.contains(catalog.id.toLowerCase()),
          ),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionHeader(
              title: context.t.onboarding.browse,
              onViewAll: ordered.length > 4
                  ? () => _showAll(context, ordered)
                  : null,
            ),
            AppCardGrid.count(
              crossAxisCount: 2,
              outerRadius: 16,
              innerRadius: 6,
              gap: 6,
              items: [
                for (final catalog in ordered.take(4))
                  AppCardGridItem(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    onTap: () => _open(context, catalog),
                    child: Row(
                      children: [
                        Icon(
                          _icon(catalog),
                          size: 22,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _label(catalog),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _QuickBrowseGroup extends StatelessWidget {
  final FilterGroup group;
  final ValueChanged<FilterOption> onSelected;

  const _QuickBrowseGroup({required this.group, required this.onSelected});

  Future<void> _showAll(BuildContext context) async {
    final option = await AppSheet.showContent<FilterOption>(
      context: context,
      builder: (_) => _FilterOptionsSheet(group: group),
    );
    if (option != null && context.mounted) onSelected(option);
  }

  @override
  Widget build(BuildContext context) {
    final isTags = group.id == 'tag';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: group.label,
          onViewAll: !isTags && group.options.length > 6
              ? () => _showAll(context)
              : null,
        ),
        if (isTags)
          AppButton(
            label: 'Explore tags',
            icon: Icons.sell_outlined,
            trailing: const Icon(Icons.chevron_right_rounded),
            variant: AppButtonVariant.tonal,
            shape: AppButtonShape.square,
            onPressed: () => _showAll(context),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final option in group.options.take(6))
                AppChip(
                  label: option.label,
                  showBorder: false,
                  onTap: () => onSelected(option),
                ),
            ],
          ),
      ],
    );
  }
}

class _FilterOptionsSheet extends StatefulWidget {
  final FilterGroup group;

  const _FilterOptionsSheet({required this.group});

  @override
  State<_FilterOptionsSheet> createState() => _FilterOptionsSheetState();
}

class _FilterOptionsSheetState extends State<_FilterOptionsSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: widget.group.label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSearchBar(
            controller: _controller,
            autofocus: false,
            hintText: context.t.common.search,
            leading: const Icon(Icons.search_rounded),
            onBackPressed: () => Navigator.of(context).pop(),
            onClearPressed: _controller.clear,
          ),
          const SizedBox(height: 8),
          Flexible(
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (context, value, _) {
                final query = value.text.trim().toLowerCase();
                final options = widget.group.options
                    .where(
                      (option) => option.label.toLowerCase().contains(query),
                    )
                    .toList();
                return ListView.builder(
                  shrinkWrap: true,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  itemCount: options.length,
                  itemBuilder: (context, index) => ListTile(
                    title: Text(options[index].label),
                    onTap: () => Navigator.of(context).pop(options[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class SourceFilterBar extends ConsumerWidget {
  final MediaType selectedType;
  final List<String> selectedSources;
  final ValueChanged<String> onToggleSource;
  final VoidCallback onClearSources;
  final bool allSources;
  final VoidCallback onSearchEverySource;

  const SourceFilterBar({
    super.key,
    required this.selectedType,
    required this.selectedSources,
    required this.onToggleSource,
    required this.onClearSources,
    required this.allSources,
    required this.onSearchEverySource,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(discoverySourcesProvider);
    final prefs = ref.watch(discoveryPrefsProvider);
    final sources = discoveryTargets(all, prefs, selectedType);
    final targets = discoveryTargets(
      all,
      prefs,
      selectedType,
      keys: selectedSources,
    );
    final primaryId = ref.watch(
      trackingPrefsProvider.select((p) => p.primaryFor(selectedType)?.id),
    );
    final display = discoveryDisplaySource(
      targets,
      primaryTrackerId: primaryId,
    );
    final searchable = {
      for (final source in [...sources, ...targets])
        if (source.canSearchType(selectedType)) source.key: source,
    }.values.toList();
    return Padding(
      padding: AppPageInsets.sides,
      child: Row(
        children: [
          Flexible(
            flex: 5,
            child: AppButton(
              label: display == null
                  ? context.t.source.selectSources
                  : 'Browse: ${display.name}',
              leading: display == null
                  ? const Icon(Icons.travel_explore_rounded, size: 20)
                  : SourceAvatarIcon(
                      source: display,
                      size: 20,
                      color: Theme.of(context).colorScheme.onSecondaryContainer,
                    ),
              trailing: const Icon(Icons.keyboard_arrow_down_rounded),
              variant: AppButtonVariant.tonal,
              size: AppButtonSize.small,
              shape: AppButtonShape.square,
              tooltip: context.t.source.selectSources,
              onPressed: () =>
                  DiscoverySourcesSheet.show(context, mediaType: selectedType),
            ),
          ),
          const Spacer(flex: 1),
          Flexible(
            flex: 6,
            child: AppButton(
              label: allSources
                  ? 'Search: All sources'
                  : selectedSources.isNotEmpty
                  ? 'Search: ${targets.length} selected'
                  : 'Search: Discovery',
              trailing: const Icon(Icons.keyboard_arrow_down_rounded),
              variant: AppButtonVariant.text,
              size: AppButtonSize.small,
              tooltip: context.t.source.searchSources,
              onPressed: () => _showScope(context, searchable),
            ),
          ),
        ],
      ),
    );
  }

  void _showScope(BuildContext context, List<SourceInfo> sources) {
    final selected = [...selectedSources];
    var everySource = allSources;
    AppSheet.show(
      context: context,
      title: context.t.source.searchSources,
      child: StatefulBuilder(
        builder: (context, setState) => SingleChildScrollView(
          child: SelectionCardGroup(
            children: [
              SelectionCardTile(
                title: 'All enabled sources',
                subtitle: 'Search across available sources for this media type',
                isSelected: everySource,
                leading: const Icon(Icons.travel_explore_rounded),
                onTap: () {
                  onSearchEverySource();
                  Navigator.of(context).pop();
                },
              ),
              SelectionCardTile(
                title: 'Discovery sources',
                isSelected: !everySource && selected.isEmpty,
                leading: const Icon(Icons.search_rounded),
                onTap: () {
                  onClearSources();
                  Navigator.of(context).pop();
                },
              ),
              for (final source in sources)
                SelectionCardTile(
                  title: source.name,
                  subtitle: source.type == SourceType.extension
                      ? source.displayLang
                      : null,
                  leading: SourceAvatarIcon(source: source, size: 24),
                  isSelected: selected.any(source.matchesKey),
                  onTap: () {
                    onToggleSource(source.key);
                    setState(() {
                      everySource = false;
                      if (!selected.remove(source.key))
                        selected.add(source.key);
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
