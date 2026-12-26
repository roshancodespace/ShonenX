import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/features/discovery/presentation/widgets/source_avatar_icon.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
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
    final metadata = ref.watch(metadataSourcesProvider);
    final prefs = ref.watch(discoveryPrefsProvider);
    final activeIds = prefs.activeSources.toSet();
    final enabledTypes = ref.watch(
      contentPrefsProvider.select((p) => p.enabledMediaTypes),
    );
    final autoNames = metadata
        .where(
          (source) =>
              enabledTypes.contains(source.mediaType) &&
              prefs.automaticMetadata[source.mediaType] == source.key,
        )
        .map((source) => source.name)
        .toSet()
        .join(' · ');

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
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _searchController,
          builder: (context, value, _) {
            final query = value.text.trim();
            final metadataByKey = <String, List<SourceInfo>>{};
            for (final info in metadata) {
              if (!info.name.toLowerCase().contains(query.toLowerCase()))
                continue;
              metadataByKey.putIfAbsent(info.key, () => []).add(info);
            }
            final selected = ref.read(discoveryPrefsProvider.notifier);
            final extensions = sources.value ?? const <SourceInfo>[];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (metadataByKey.isNotEmpty)
                  SelectionCardGroup(
                    title: 'Metadata',
                    children: [
                      if (query.isEmpty)
                        SelectionCardTile(
                          title: 'Follow primary tracker',
                          subtitle: prefs.autoTracker && autoNames.isNotEmpty
                              ? autoNames
                              : null,
                          leading: const Icon(Icons.sync_rounded),
                          isSelected: prefs.autoTracker,
                          onTap: () => selected.setAutoTracker(true),
                        ),
                      if (query.isEmpty && prefs.autoTracker)
                        SelectionCardTile(
                          title: 'Choose manually',
                          leading: const Icon(Icons.tune_rounded),
                          isSelected: false,
                          onTap: () => selected.setAutoTracker(false),
                        ),
                      if (!prefs.autoTracker || query.isNotEmpty)
                        for (final group in metadataByKey.values)
                          SelectionCardTile(
                            title: group.first.name,
                            subtitle: group
                                .map((s) => s.mediaType.displayName)
                                .join(' · '),
                            leading: SourceAvatarIcon(
                              source: group.first,
                              size: 30,
                            ),
                            isSelected:
                                !prefs.autoTracker &&
                                activeIds.contains(group.first.key),
                            onTap: () => selected.toggleSource(group.first.key),
                          ),
                    ],
                  ),
                const SizedBox(height: 12),
                if (sources.isLoading)
                  const Center(
                    child: AppProgressIndicator(type: AppProgressType.circular),
                  )
                else if (extensions.any(isDiscoverySource))
                  _SourceGroups(
                    sources: extensions.where(isDiscoverySource).toList(),
                    query: query,
                    activeIds: {
                      for (final s in extensions)
                        if (activeIds.any(s.matchesKey)) s.key,
                    },
                    onToggle: (key) {
                      final s = extensions.firstWhere((s) => s.key == key);
                      selected.toggleSource(key, legacyId: s.id);
                    },
                  )
                else if (metadataByKey.isEmpty)
                  AppEmptyState(
                    icon: Icons.search_off_rounded,
                    title: context.t.source.noSources,
                  ),
              ],
            );
          },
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
        .where((source) => widget.activeIds.contains(source.key))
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
              isSelected: widget.activeIds.contains(group.sources.first.key),
              onTap: () => widget.onToggle(group.sources.first.key),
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
