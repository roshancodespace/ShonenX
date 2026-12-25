import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/discovery/presentation/widgets/source_avatar_icon.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/discovery/providers/metadata_tags_provider.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_category.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';
import 'package:shonenx/shared/widgets/app_sidebar.dart';

class DiscoverLandingView extends ConsumerStatefulWidget {
  final MediaType selectedType;
  final List<String> selectedSources;
  final void Function(String groupId, String optionId) onQuickFilterTap;
  final ValueChanged<TrackerCategory> onCategoryTap;
  final ValueChanged<String> onToggleSource;

  const DiscoverLandingView({
    super.key,
    required this.selectedType,
    required this.selectedSources,
    required this.onQuickFilterTap,
    required this.onCategoryTap,
    required this.onToggleSource,
  });

  @override
  ConsumerState<DiscoverLandingView> createState() =>
      _DiscoverLandingViewState();
}

class _DiscoverLandingViewState extends ConsumerState<DiscoverLandingView> {
  String? _activeQuickGroupId;

  IconData _categoryIcon(String id) {
    final lower = id.toLowerCase();
    if (lower.contains('trend')) return Icons.trending_up_rounded;
    if (lower.contains('popular')) return Icons.whatshot_rounded;
    if (lower.contains('upcoming') || lower.contains('soon')) {
      return Icons.upcoming_rounded;
    }
    if (lower.contains('top') || lower.contains('rat')) {
      return Icons.star_rounded;
    }
    if (lower.contains('airing') || lower.contains('current')) {
      return Icons.live_tv_rounded;
    }
    return Icons.explore_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(discoveryPrefsProvider);
    final isTrackerMode = prefs.mode == MetadataMode.tracker;
    final isWideScreen = MediaQuery.sizeOf(context).width >= 840;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    if (!isTrackerMode) {
      return _SourceLandingView(
        selectedType: widget.selectedType,
        prefs: prefs,
        selectedSources: widget.selectedSources,
        onToggleSource: widget.onToggleSource,
      );
    }

    final tracker = ref.watch(metadataSourceProvider);
    final filtersAsync = ref.watch(
      discoveryFiltersProvider((type: widget.selectedType, sourceId: null)),
    );

    return filtersAsync.when(
      loading: () => _buildSkeleton(context),
      error: (_, __) => AppEmptyState(
        icon: Icons.category_outlined,
        title: 'Failed to load filters from ${tracker.type.displayName}',
        subtitle: context.t.discovery.checkYourConnectionOrTryAgain,
        action: AppButton(
          label: context.t.common.retry,
          icon: Icons.refresh_rounded,
          variant: AppButtonVariant.outlined,
          size: AppButtonSize.small,
          onPressed: () => ref.invalidate(
            discoveryFiltersProvider((
              type: widget.selectedType,
              sourceId: null,
            )),
          ),
        ),
      ),
      data: (filterState) {
        final quickGroups = filterState.quickBrowseGroups;
        final categories = tracker.supportedCategories;

        if (quickGroups.isEmpty && categories.isEmpty) {
          return AppEmptyState(
            icon: Icons.category_outlined,
            title: 'No browse filters for ${tracker.type.displayName}',
            subtitle: context.t.discovery.useSearchBarAboveFind,
          );
        }

        final activeGroup = quickGroups.isEmpty
            ? null
            : quickGroups.firstWhere(
                (g) => g.id == _activeQuickGroupId,
                orElse: () => quickGroups.first,
              );

        if (isWideScreen && categories.isNotEmpty) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 280,
                child: AppSidebar(
                  child: AppSidebarSection.items(
                    title: 'CATEGORIES',
                    items: [
                      for (final category in categories)
                        AppSidebarTile(
                          title: category.id,
                          icon: _categoryIcon(category.id),
                          onTap: () => widget.onCategoryTap(category),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppPageInsets.paneGap),
              Expanded(
                child: activeGroup == null
                    ? const SizedBox.shrink()
                    : CustomScrollView(
                        physics: const BouncingScrollPhysics(),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(
                                end: AppPageInsets.horizontal,
                                top: AppPageInsets.top,
                                bottom: 12,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    activeGroup.label,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${activeGroup.options.length}',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: cs.onSurfaceVariant,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  const Spacer(),
                                  if (quickGroups.length > 1)
                                    AppButtonGroup<String>(
                                      height: 34,
                                      selected: {activeGroup.id},
                                      segments: quickGroups
                                          .map(
                                            (g) => ButtonSegment(
                                              value: g.id,
                                              label: Text(g.label),
                                            ),
                                          )
                                          .toList(),
                                      onSelectionChanged: (sel) {
                                        if (sel.isNotEmpty) {
                                          setState(
                                            () =>
                                                _activeQuickGroupId = sel.first,
                                          );
                                        }
                                      },
                                    ),
                                ],
                              ),
                            ),
                          ),
                          SliverPadding(
                            padding: AppPageInsets.scroll(
                              context,
                              top: 0,
                              besideSidebar: true,
                            ),
                            sliver: SliverToBoxAdapter(
                              child: AppChipGroup(
                                spacing: 8,
                                runSpacing: 8,
                                children: activeGroup.options
                                    .map(
                                      (opt) => AppChip(
                                        showBorder: false,
                                        label: activeGroup.id == 'tag'
                                            ? '#${opt.label}'
                                            : opt.label,
                                        onTap: () => widget.onQuickFilterTap(
                                          activeGroup.id,
                                          opt.id,
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          );
        }

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            if (categories.isNotEmpty)
              SliverPadding(
                padding: AppPageInsets.sides.copyWith(top: 4, bottom: 12),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.t.discovery.categories,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (categories.length <= 4)
                        AppCardGroup(
                          direction: Axis.horizontal,
                          padding: EdgeInsets.zero,
                          gap: 3,
                          outerRadius: 16,
                          innerRadius: 6,
                          children: [
                            for (final cat in categories)
                              AppCardSurface(
                                enableHaptics: true,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 10,
                                ),
                                onTap: () => widget.onCategoryTap(cat),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _categoryIcon(cat.id),
                                      size: 18,
                                      color: cs.primary,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      cat.id,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: cs.onSurface,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        )
                      else
                        AppChipGroup(
                          spacing: 8,
                          runSpacing: 8,
                          children: categories
                              .map(
                                (cat) => AppChip(
                                  showBorder: false,
                                  label: cat.id,
                                  icon: _categoryIcon(cat.id),
                                  onTap: () => widget.onCategoryTap(cat),
                                ),
                              )
                              .toList(),
                        ),
                    ],
                  ),
                ),
              ),
            if (activeGroup != null) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: AppPageInsets.sides.copyWith(top: 4, bottom: 12),
                  child: Row(
                    children: [
                      Text(
                        activeGroup.label,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 8),
                      AppChip(
                        showBorder: false,
                        label: '${activeGroup.options.length}',
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                      ),
                      const Spacer(),
                      if (quickGroups.length > 1)
                        AppButtonGroup<String>(
                          height: 34,
                          selected: {activeGroup.id},
                          segments: quickGroups
                              .map(
                                (g) => ButtonSegment(
                                  value: g.id,
                                  label: Text(g.label),
                                ),
                              )
                              .toList(),
                          onSelectionChanged: (sel) {
                            if (sel.isNotEmpty) {
                              setState(() => _activeQuickGroupId = sel.first);
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: AppPageInsets.scroll(context, top: 0),
                sliver: SliverToBoxAdapter(
                  child: AppChipGroup(
                    spacing: 8,
                    runSpacing: 8,
                    children: activeGroup.options
                        .map(
                          (opt) => AppChip(
                            showBorder: false,
                            label: activeGroup.id == 'tag'
                                ? '#${opt.label}'
                                : opt.label,
                            onTap: () =>
                                widget.onQuickFilterTap(activeGroup.id, opt.id),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    const dummy = [
      'Action',
      'Adventure',
      'Comedy',
      'Drama',
      'Fantasy',
      'Horror',
      'Romance',
      'Sci-Fi',
      'Slice of Life',
      'Supernatural',
      'Mystery',
      'Sports',
    ];
    return Skeletonizer(
      enabled: true,
      child: Padding(
        padding: AppPageInsets.scroll(context, top: 12),
        child: AppChipGroup(
          title: context.t.discovery.genres,
          children: dummy.map((e) => AppChip(label: e)).toList(),
        ),
      ),
    );
  }
}

class _SourceLandingView extends ConsumerWidget {
  final MediaType selectedType;
  final DiscoveryPrefs prefs;
  final List<String> selectedSources;
  final ValueChanged<String> onToggleSource;

  const _SourceLandingView({
    required this.selectedType,
    required this.prefs,
    required this.selectedSources,
    required this.onToggleSource,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sourcesAsync = ref.watch(selectedType.availableSourcesProvider);

    return sourcesAsync.when(
      loading: () => const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: AppProgressIndicator(
            type: AppProgressType.circular,
            strokeWidth: 2.5,
          ),
        ),
      ),
      error: (e, _) => AppEmptyState(
        icon: Icons.error_outline_rounded,
        title: context.t.source.failedLoadSources,
        subtitle: e.toString(),
      ),
      data: (allSources) {
        final active = allSources
            .where((s) => prefs.activeSources.contains(s.id))
            .toList();
        final sources = active.isNotEmpty ? active : allSources;

        if (sources.isEmpty) {
          return AppEmptyState(
            icon: Icons.extension_off_rounded,
            title: context.t.source.noSources,
            subtitle:
                context.t.discovery.installExtensionsDiscoverContentDirectly,
            action: AppButton(
              label: context.t.extensions.manageExtensions,
              icon: Icons.extension_rounded,
              size: AppButtonSize.small,
              onPressed: () => context.pushSettingsExtensions(),
            ),
          );
        }

        final service = ShonenXExtensionService.instance;
        final searchableSources = sources
            .where(
              (s) =>
                  service?.isDirectStreamOnly(
                    id: s.id,
                    name: s.name,
                    engineId: s.engineId,
                  ) !=
                  true,
            )
            .toList();
        final streamOnlySources = sources
            .where(
              (s) =>
                  service?.isDirectStreamOnly(
                    id: s.id,
                    name: s.name,
                    engineId: s.engineId,
                  ) ==
                  true,
            )
            .toList();

        if (searchableSources.isEmpty && streamOnlySources.isNotEmpty) {
          final names = streamOnlySources
              .map((s) => s.name)
              .take(3)
              .join(', ');
          final suffix = streamOnlySources.length > 3
              ? ' +${streamOnlySources.length - 3} more'
              : '';
          return AppEmptyState(
            icon: Icons.play_circle_outline_rounded,
            title: 'Stream-only sources',
            subtitle:
                '$names$suffix provide playback streams only (no search or catalog). Switch to Tracker mode to find titles and play with them.',
            action: AppButton(
              label: 'Switch to Tracker',
              icon: Icons.cloud_rounded,
              size: AppButtonSize.small,
              onPressed: () => ref
                  .read(discoveryPrefsProvider.notifier)
                  .setMode(MetadataMode.tracker),
            ),
          );
        }

        final packageGroups = groupSourcesByProvider(searchableSources)
            .map((group) => group.sources)
            .toList();
        final duplicateNames = _findDuplicatePackageNames(packageGroups);

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: AppPageInsets.scroll(context),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppChipGroup(
                      title: context.t.extensions.sourcesTitle,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final variants in packageGroups)
                          _SourcePackageChip(
                            variants: variants,
                            duplicateNames: duplicateNames,
                            selectedSources: selectedSources,
                            onToggleSource: onToggleSource,
                          ),
                      ],
                    ),
                    if (streamOnlySources.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Stream-only (${streamOnlySources.map((s) => s.name).take(3).join(', ')}'
                        '${streamOnlySources.length > 3 ? ' +${streamOnlySources.length - 3} more' : ''}) — '
                        'no search or catalog. Switch to Tracker mode to browse and play with them.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class SourceFilterBar extends ConsumerWidget {
  final MediaType selectedType;
  final List<String> selectedSources;
  final ValueChanged<String> onToggleSource;
  final VoidCallback onClearSources;

  const SourceFilterBar({
    super.key,
    required this.selectedType,
    required this.selectedSources,
    required this.onToggleSource,
    required this.onClearSources,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(discoveryPrefsProvider);
    final sourcesAsync = ref.watch(selectedType.availableSourcesProvider);

    return sourcesAsync.when(
      loading: () => const SizedBox(
        height: 36,
        child: Center(
          child: SizedBox(
            width: 16,
            height: 16,
            child: AppProgressIndicator(
              type: AppProgressType.circular,
              strokeWidth: 2,
            ),
          ),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (allSources) {
        final service = ShonenXExtensionService.instance;
        final active = allSources
            .where((s) => prefs.activeSources.contains(s.id))
            .toList();
        final baseSources = active.isNotEmpty ? active : allSources;
        final sources = baseSources
            .where(
              (s) =>
                  service?.isDirectStreamOnly(
                    id: s.id,
                    name: s.name,
                    engineId: s.engineId,
                  ) !=
                  true,
            )
            .toList();

        if (sources.isEmpty) {
          return Padding(
            padding: AppPageInsets.sides,
            child: Align(
              alignment: Alignment.centerLeft,
              child: AppChip(
                showBorder: false,
                label: context.t.extensions.manageExtensions,
                icon: Icons.extension_rounded,
                onTap: () => context.pushSettingsExtensions(),
              ),
            ),
          );
        }

        final packageGroups = groupSourcesByProvider(sources)
            .map((group) => group.sources)
            .toList();
        final duplicateNames = _findDuplicatePackageNames(packageGroups);

        return SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: AppPageInsets.sides,
            physics: const BouncingScrollPhysics(),
            children: [
              if (selectedSources.isNotEmpty) ...[
                Center(
                  child: AppChip(
                    showBorder: false,
                    label: 'Clear (${selectedSources.length})',
                    icon: Icons.close_rounded,
                    selected: true,
                    showCheckmark: false,
                    onTap: onClearSources,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              for (final variants in packageGroups) ...[
                Center(
                  child: _SourcePackageChip(
                    variants: variants,
                    duplicateNames: duplicateNames,
                    selectedSources: selectedSources,
                    onToggleSource: onToggleSource,
                    avatarSize: 15,
                    hideAvatarWhenSelected: true,
                    showCheckmark: true,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        );
      },
    );
  }
}

Set<String> _findDuplicatePackageNames(List<List<SourceInfo>> packageGroups) {
  final counts = <String, int>{};
  for (final group in packageGroups) {
    final key = group.first.name.trim().toLowerCase();
    counts[key] = (counts[key] ?? 0) + 1;
  }
  return {
    for (final e in counts.entries)
      if (e.value > 1) e.key,
  };
}

String? _formatVariantHost(SourceInfo source) {
  final raw = source.baseUrl?.trim();
  if (raw == null || raw.isEmpty) return null;
  final uri = Uri.tryParse(raw);
  if (uri != null && uri.host.isNotEmpty) return uri.host;
  return raw;
}

class _SourcePackageChip extends StatelessWidget {
  final List<SourceInfo> variants;
  final Set<String> duplicateNames;
  final List<String> selectedSources;
  final ValueChanged<String> onToggleSource;
  final double avatarSize;
  final bool hideAvatarWhenSelected;
  final bool showCheckmark;

  const _SourcePackageChip({
    required this.variants,
    required this.duplicateNames,
    required this.selectedSources,
    required this.onToggleSource,
    this.avatarSize = 16,
    this.hideAvatarWhenSelected = false,
    this.showCheckmark = false,
  });

  String _baseLabel(SourceInfo source) {
    final hasDuplicateName = duplicateNames.contains(
      source.name.trim().toLowerCase(),
    );
    if (hasDuplicateName &&
        source.engineId != null &&
        source.engineId!.isNotEmpty) {
      return '${source.name} · ${ExtensionAdapter.engineDisplayName(source.engineId!)}';
    }
    return source.name;
  }

  @override
  Widget build(BuildContext context) {
    final first = variants.first;
    final base = _baseLabel(first);

    if (variants.length == 1) {
      final isSelected = selectedSources.contains(first.id);
      return AppChip(
        showBorder: false,
        label: base,
        selected: isSelected,
        showCheckmark: showCheckmark,
        avatar: (hideAvatarWhenSelected && isSelected)
            ? null
            : SourceAvatarIcon(source: first, size: avatarSize),
        onSelected: (_) => onToggleSource(first.id),
      );
    }

    final selectedInGroup = variants
        .where((s) => selectedSources.contains(s.id))
        .toList();
    final isSelected = selectedInGroup.isNotEmpty;
    final label = switch (selectedInGroup.length) {
      0 => '$base (${variants.length})',
      1 => '$base · ${selectedInGroup.first.displayLang}',
      _ => '$base (${selectedInGroup.length}/${variants.length})',
    };

    return AppChip(
      showBorder: false,
      label: label,
      selected: isSelected,
      showCheckmark: showCheckmark && isSelected,
      avatar: (hideAvatarWhenSelected && isSelected)
          ? null
          : SourceAvatarIcon(source: first, size: avatarSize),
      onSelected: (_) {
        final cs = Theme.of(context).colorScheme;
        AppSheet.showSelector<SourceInfo>(
          context: context,
          title: base,
          subtitle: '${variants.length} variants',
          titleIcon: Icons.translate_rounded,
          items: variants,
          selectedValue: selectedInGroup.firstOrNull,
          itemLabel: (v) => v.name != first.name
              ? '${v.name} · ${v.displayLang}'
              : v.displayLang,
          subtitleBuilder: _formatVariantHost,
          leadingBuilder: (v, _) => SourceAvatarIcon(source: v, size: 22),
          trailingBuilder: (v, _) => selectedSources.contains(v.id)
              ? Icon(Icons.check_rounded, size: 18, color: cs.primary)
              : null,
          onChanged: (v) => onToggleSource(v.id),
        );
      },
    );
  }
}
