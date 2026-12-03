import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/discovery/providers/metadata_tags_provider.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_category.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';
import 'package:skeletonizer/skeletonizer.dart';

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

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(discoveryPrefsProvider);
    final isTrackerMode = prefs.mode == MetadataMode.tracker;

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
      loading: () => _buildSkeleton(),
      error: (_, __) => AppEmptyState(
        icon: Icons.category_outlined,
        title: 'Failed to load filters from ${tracker.type.displayName}',
        subtitle: 'Check your connection or try again.',
        action: AppButton(
          label: 'Retry',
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
            subtitle: 'Use the search bar above to find media directly.',
          );
        }

        final activeGroup = quickGroups.isEmpty
            ? null
            : quickGroups.firstWhere(
                (g) => g.id == _activeQuickGroupId,
                orElse: () => quickGroups.first,
              );

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            if (categories.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                sliver: SliverToBoxAdapter(
                  child: AppChipGroup(
                    title: 'Categories',
                    spacing: 8,
                    runSpacing: 8,
                    children: categories
                        .map(
                          (cat) => AppChip(
                            showBorder: false,
                            label: cat.id,
                            icon: Icons.explore_rounded,
                            onTap: () => widget.onCategoryTap(cat),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            if (activeGroup != null) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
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
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 136),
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

  Widget _buildSkeleton() {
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
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 136),
        child: AppChipGroup(
          title: 'Genres',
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
        title: 'Failed to load sources',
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
            title: 'No sources available',
            subtitle:
                'Install extensions to discover content directly from sources.',
            action: AppButton(
              label: 'Manage Extensions',
              icon: Icons.extension_rounded,
              size: AppButtonSize.small,
              onPressed: () => context.pushSettingsExtensions(),
            ),
          );
        }

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 136),
              sliver: SliverToBoxAdapter(
                child: AppChipGroup(
                  title: 'Sources',
                  spacing: 8,
                  runSpacing: 8,
                  children: sources.map((source) {
                    final isSelected = selectedSources.contains(source.id);
                    return AppChip(
                      showBorder: false,
                      label: source.name,
                      selected: isSelected,
                      showCheckmark: false,
                      avatar: SourceAvatarIcon(source: source, size: 16),
                      onSelected: (_) => onToggleSource(source.id),
                    );
                  }).toList(),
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
        final active = allSources
            .where((s) => prefs.activeSources.contains(s.id))
            .toList();
        final sources = active.isNotEmpty ? active : allSources;

        if (sources.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: AppChip(
                showBorder: false,
                label: 'Manage Extensions',
                icon: Icons.extension_rounded,
                onTap: () => context.pushSettingsExtensions(),
              ),
            ),
          );
        }

        return SizedBox(
          height: 38,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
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
              for (final source in sources) ...[
                Center(
                  child: AppChip(
                    showBorder: false,
                    label: source.name,
                    selected: selectedSources.contains(source.id),
                    avatar: selectedSources.contains(source.id)
                        ? null
                        : SourceAvatarIcon(source: source, size: 15),
                    onSelected: (_) => onToggleSource(source.id),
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

class SourceAvatarIcon extends StatelessWidget {
  final SourceInfo source;
  final double size;

  const SourceAvatarIcon({super.key, required this.source, this.size = 16});

  @override
  Widget build(BuildContext context) {
    final fallbackIcon = source.type == SourceType.inbuilt
        ? Icons.home_rounded
        : Icons.extension_rounded;
    final color = Theme.of(context).colorScheme.primary;

    if (source.iconUrl != null && source.iconUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SmartImage(
          imageUrl: source.iconUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) =>
              Icon(fallbackIcon, size: size, color: color),
        ),
      );
    }
    return Icon(fallbackIcon, size: size, color: color);
  }
}
