import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_collapsible_section.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_registry.dart';

import 'discovery_source_tile.dart';

class DiscoverySourcesTab extends ConsumerStatefulWidget {
  const DiscoverySourcesTab({super.key});

  @override
  ConsumerState<DiscoverySourcesTab> createState() =>
      _DiscoverySourcesTabState();
}

class _DiscoverySourcesTabState extends ConsumerState<DiscoverySourcesTab> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sources = ref.watch(allAvailableSourcesProvider);
    final activeIds = ref
        .watch(discoveryPrefsProvider.select((prefs) => prefs.activeSources))
        .toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSearchBar(
          controller: _searchController,
          autofocus: false,
          hintText: context.t.source.searchSources,
          leading: const Icon(Icons.search_rounded),
          onBackPressed: () => Navigator.of(context).pop(),
          onClearPressed: _searchController.clear,
          clearTooltip: 'Clear search',
        ),
        const SizedBox(height: 12),
        sources.when(
          data: (sources) {
            if (sources.isEmpty) {
              return AppEmptyState(
                icon: Icons.extension_off_rounded,
                title: context.t.source.noSources,
                subtitle:
                    context.t.discovery.installExtensionsDiscoverContentSources,
              );
            }

            return ValueListenableBuilder<TextEditingValue>(
              valueListenable: _searchController,
              builder: (context, value, _) => _SourceGroups(
                sources: sources,
                query: value.text.trim(),
                activeIds: activeIds,
                onToggle: ref
                    .read(discoveryPrefsProvider.notifier)
                    .toggleSource,
              ),
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: AppProgressIndicator(type: AppProgressType.circular),
            ),
          ),
          error: (error, _) => AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: context.t.source.failedLoadSources,
            subtitle: error.toString(),
          ),
        ),
      ],
    );
  }
}

class _CategoryEntry {
  final String title;
  final IconData icon;
  final List<SourceInfo> sources;

  const _CategoryEntry({
    required this.title,
    required this.icon,
    required this.sources,
  });
}

class _SourceGroups extends StatelessWidget {
  const _SourceGroups({
    required this.sources,
    required this.query,
    required this.activeIds,
    required this.onToggle,
  });

  final List<SourceInfo> sources;
  final String query;
  final Set<String> activeIds;
  final ValueChanged<String> onToggle;

  static (String, IconData) _categoryMeta(MediaType type) => switch (type) {
    MediaType.MANGA => ('Manga sources', Icons.menu_book_outlined),
    MediaType.NOVEL => ('Novel sources', Icons.auto_stories_outlined),
    MediaType.ANIME ||
    MediaType.TV ||
    MediaType.MOVIE => ('Video sources', Icons.live_tv_outlined),
  };

  @override
  Widget build(BuildContext context) {
    final search = query.toLowerCase();
    final categories = <String, _CategoryEntry>{};

    for (final source in sources) {
      final matchesSearch =
          search.isEmpty ||
          source.name.toLowerCase().contains(search) ||
          (source.lang?.toLowerCase().contains(search) ?? false) ||
          (source.engineId?.toLowerCase().contains(search) ?? false);
      if (!matchesSearch) continue;

      final (title, icon) = _categoryMeta(source.mediaType);
      final entry = categories.putIfAbsent(
        title,
        () => _CategoryEntry(title: title, icon: icon, sources: []),
      );
      entry.sources.add(source);
    }

    if (categories.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: AppEmptyState(
          icon: Icons.search_off_rounded,
          title: 'No sources matching "$query"',
          subtitle: context.t.discovery.trySearchingSourceNameLanguage,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in categories.values)
          _SourceCategorySection(
            key: ValueKey(entry.title),
            entry: entry,
            forceExpanded: query.isNotEmpty,
            activeIds: activeIds,
            onToggle: onToggle,
          ),
      ],
    );
  }
}

class _SourceCategorySection extends StatefulWidget {
  const _SourceCategorySection({
    super.key,
    required this.entry,
    required this.forceExpanded,
    required this.activeIds,
    required this.onToggle,
  });

  final _CategoryEntry entry;
  final bool forceExpanded;
  final Set<String> activeIds;
  final ValueChanged<String> onToggle;

  @override
  State<_SourceCategorySection> createState() => _SourceCategorySectionState();
}

class _SourceCategorySectionState extends State<_SourceCategorySection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final expanded = widget.forceExpanded || _expanded;
    final sourceGroups = groupSourcesByProvider(widget.entry.sources);
    final activeCount = widget.entry.sources
        .where((source) => widget.activeIds.contains(source.id))
        .length;

    return AppCollapsibleSection(
      title: widget.entry.title,
      uppercaseTitle: false,
      icon: widget.entry.icon,
      countLabel: activeCount > 0
          ? '$activeCount/${widget.entry.sources.length}'
          : '${widget.entry.sources.length}',
      highlightCount: activeCount > 0,
      expanded: expanded,
      onExpansionChanged: widget.forceExpanded
          ? null
          : (val) => setState(() => _expanded = val),
      children: [
        for (final group in sourceGroups)
          if (group.sources.length == 1)
            DiscoverySourceTile(
              key: ValueKey(group.key),
              source: group.sources.first,
              isSelected: widget.activeIds.contains(group.sources.first.id),
              onTap: () => widget.onToggle(group.sources.first.id),
            )
          else
            DiscoveryPackageGroupTile(
              key: ValueKey(group.key),
              variants: group.sources,
              variantLabel: group.variantLabel,
              activeIds: widget.activeIds,
              onToggle: widget.onToggle,
            ),
      ],
    );
  }
}
