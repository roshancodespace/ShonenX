import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/discovery/presentation/widgets/source_avatar_icon.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_registry.dart';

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
          hintText: 'Search sources...',
          leading: const Icon(Icons.search_rounded),
          onBackPressed: () => Navigator.of(context).pop(),
          onClearPressed: _searchController.clear,
          clearTooltip: 'Clear search',
        ),
        const SizedBox(height: 12),
        sources.when(
          data: (sources) {
            if (sources.isEmpty) {
              return const AppEmptyState(
                icon: Icons.extension_off_rounded,
                title: 'No sources available',
                subtitle:
                    'Install extensions to discover content from sources.',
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
            title: 'Failed to load sources',
            subtitle: error.toString(),
          ),
        ),
      ],
    );
  }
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

  @override
  Widget build(BuildContext context) {
    final search = query.toLowerCase();
    final groups = <String, List<SourceInfo>>{};
    for (final source in sources) {
      if (!source.name.toLowerCase().contains(search)) continue;
      final title = switch (source.mediaType) {
        MediaType.ANIME => 'Anime sources',
        MediaType.MANGA => 'Manga sources',
        MediaType.NOVEL => 'Novel sources',
        MediaType.TV || MediaType.MOVIE => 'Video sources',
      };
      (groups[title] ??= []).add(source);
    }

    if (groups.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(
          'No sources matching "$query"',
          textAlign: TextAlign.center,
        ),
      );
    }

    return Column(
      children: [
        for (final entry in groups.entries)
          _SourceGroup(
            key: ValueKey(entry.key),
            title: entry.key,
            sources: entry.value,
            forceExpanded: query.isNotEmpty,
            activeIds: activeIds,
            onToggle: onToggle,
          ),
      ],
    );
  }
}

class _SourceGroup extends StatefulWidget {
  const _SourceGroup({
    super.key,
    required this.title,
    required this.sources,
    required this.forceExpanded,
    required this.activeIds,
    required this.onToggle,
  });

  final String title;
  final List<SourceInfo> sources;
  final bool forceExpanded;
  final Set<String> activeIds;
  final ValueChanged<String> onToggle;

  @override
  State<_SourceGroup> createState() => _SourceGroupState();
}

class _SourceGroupState extends State<_SourceGroup> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final expanded = widget.forceExpanded || _expanded;
    final activeCount = widget.sources
        .where((source) => widget.activeIds.contains(source.id))
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: expanded,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            title: Text(widget.title),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$activeCount/${widget.sources.length}'),
                const SizedBox(width: 8),
                Icon(expanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
            onTap: widget.forceExpanded
                ? null
                : () => setState(() => _expanded = !_expanded),
          ),
        ),
        if (expanded)
          SelectionCardGroup(
            children: [
              for (final (index, source) in widget.sources.indexed)
                SelectionCardTile(
                  isSelected: widget.activeIds.contains(source.id),
                  title: source.name,
                  subtitle: source.type == SourceType.inbuilt
                      ? 'Built-in source'
                      : 'Extension',
                  leading: SourceAvatarIcon(source: source, size: 28),
                  showDivider: index < widget.sources.length - 1,
                  onTap: () => widget.onToggle(source.id),
                ),
            ],
          ),
      ],
    );
  }
}
