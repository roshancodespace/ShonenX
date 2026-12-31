import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/source_engine/providers/cinemeta_source.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/features/discovery/presentation/widgets/source_avatar_icon.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_search_bar.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_registry.dart';

import 'discovery_source_tile.dart';

class DiscoverySourcesTab extends ConsumerStatefulWidget {
  final MediaType? mediaType;

  const DiscoverySourcesTab({super.key, this.mediaType});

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
    final catalog = ref.watch(installedExtensionCatalogProvider);
    final prefs = ref.watch(discoveryPrefsProvider);
    final tracking = ref.watch(trackingPrefsProvider);
    final enabledTypes = ref.watch(
      contentPrefsProvider.select((p) => p.enabledMediaTypes),
    );
    final metadata = ref
        .watch(metadataSourcesProvider)
        .where(
          (source) => widget.mediaType == null
              ? enabledTypes.contains(source.mediaType)
              : source.supportsType(widget.mediaType!),
        );
    final extensions = (sources.value ?? const <SourceInfo>[])
        .where(
          (source) =>
              isDiscoverySource(source) &&
              (widget.mediaType == null ||
                  source.supportsType(widget.mediaType!)),
        )
        .toList();
    final notifier = ref.read(discoveryPrefsProvider.notifier);
    final cinemeta = cinemetaSources.where(
      (source) =>
          enabledTypes.contains(source.mediaType) &&
          (widget.mediaType == null ||
              widget.mediaType == MediaType.ANIME ||
              source.mediaType == widget.mediaType),
    );
    final hasStreamOnly = (sources.value ?? const <SourceInfo>[]).any(
      (source) =>
          source.canPlay &&
          source.directById &&
          !isDiscoverySource(source) &&
          (widget.mediaType == null || source.supportsType(widget.mediaType!)),
    );

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _searchController,
      builder: (context, value, _) {
        final query = value.text.trim().toLowerCase();
        final metadataByKey = <String, List<SourceInfo>>{};
        for (final source in metadata) {
          metadataByKey.putIfAbsent(source.key, () => []).add(source);
        }
        final automatic = metadataByKey.values
            .map((group) => group.where(prefs.includes).toList())
            .where((group) => group.isNotEmpty);
        final groups = <String, List<SourceInfo>>{};
        for (final source in extensions) {
          if (query.isNotEmpty &&
              !source.name.toLowerCase().contains(query) &&
              !source.displayLang.toLowerCase().contains(query) &&
              !(source.engineId?.toLowerCase().contains(query) ?? false)) {
            continue;
          }
          groups.putIfAbsent(_category(source.mediaType), () => []).add(source);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (cinemeta.isNotEmpty) ...[
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final source in cinemeta)
                    AppButton(
                      label: '${source.mediaType.pluralDisplayName} · Cinemeta',
                      tooltip: 'Browse with Cinemeta',
                      icon: Icons.movie_outlined,
                      variant: AppButtonVariant.tonal,
                      size: AppButtonSize.small,
                      onPressed: () {
                        Navigator.of(context).pop();
                        context.pushDiscover(
                          source: source.key,
                          type: source.mediaType,
                          title: source.name,
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            if (metadataByKey.isNotEmpty) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Browse with',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    'Automatic',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: prefs.autoTracker,
                    onChanged: notifier.setAutoTracker,
                  ),
                ],
              ),
              SelectionCardGroup(
                children: [
                  if (prefs.autoTracker)
                    for (final group in automatic)
                      SelectionCardTile(
                        title: group.first.name,
                        subtitle:
                            widget.mediaType != null &&
                                group.first.id ==
                                    tracking.primaryFor(widget.mediaType!)?.id
                            ? 'Primary tracker'
                            : widget.mediaType == null
                            ? group
                                  .map((s) => s.mediaType.displayName)
                                  .join(' · ')
                            : 'Automatic',
                        leading: SourceAvatarIcon(
                          source: group.first,
                          size: 26,
                        ),
                        isSelected: true,
                      )
                  else
                    for (final group in metadataByKey.values)
                      SelectionCardTile(
                        title: group.first.name,
                        subtitle: widget.mediaType == null
                            ? group
                                  .map((s) => s.mediaType.displayName)
                                  .join(' · ')
                            : null,
                        leading: SourceAvatarIcon(
                          source: group.first,
                          size: 26,
                        ),
                        isSelected: group.any(prefs.includes),
                        onTap: () => notifier.toggleSource(group.first.key),
                      ),
                ],
              ),
              if (prefs.autoTracker &&
                  metadataByKey.values.any(
                    (group) => !group.any(prefs.includes),
                  ))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Turn off Automatic to choose other catalog providers.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              const SizedBox(height: 16),
            ],
            if (widget.mediaType == null || extensions.length > 6) ...[
              AppSearchBar(
                controller: _searchController,
                autofocus: false,
                height: 44,
                hintText: context.t.source.searchSources,
                leading: const Icon(Icons.search_rounded),
                onBackPressed: () => Navigator.of(context).pop(),
                onClearPressed: _searchController.clear,
                clearTooltip: 'Clear search',
              ),
              const SizedBox(height: 12),
            ],
            if (catalog.hasError)
              AppButton(
                label: 'Retry loading extensions',
                icon: Icons.refresh_rounded,
                variant: AppButtonVariant.text,
                onPressed: () =>
                    ref.read(extensionCatalogVersionProvider.notifier).bump(),
              ),
            if (sources.isLoading && extensions.isEmpty)
              const Center(
                child: AppProgressIndicator(type: AppProgressType.circular),
              )
            else if (sources.hasError && extensions.isEmpty)
              AppButton(
                label: context.t.common.retry,
                icon: Icons.refresh_rounded,
                variant: AppButtonVariant.text,
                onPressed: () => ref.invalidate(allAvailableSourcesProvider),
              )
            else if (groups.isEmpty && (!hasStreamOnly || query.isNotEmpty))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  query.isEmpty
                      ? context.t.source.noSources
                      : context.t.discovery.trySearchingSourceNameLanguage,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              for (final entry in groups.entries)
                _SourceSection(
                  key: ValueKey(entry.key),
                  title: entry.key,
                  sources: entry.value,
                  activeIds: {
                    for (final source in entry.value)
                      if (prefs.includes(source)) source.key,
                  },
                  forceExpanded: query.isNotEmpty,
                  onToggle: (key) {
                    final source = entry.value.firstWhere((s) => s.key == key);
                    notifier.toggleSource(key, legacyId: source.id);
                  },
                ),
            if (hasStreamOnly && query.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Stream-only addons appear when you open a title.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        );
      },
    );
  }

  String _category(MediaType type) => switch (type) {
    MediaType.MANGA => 'Manga sources',
    MediaType.NOVEL => 'Novel sources',
    _ => 'Video sources',
  };
}

class _SourceSection extends StatefulWidget {
  final String title;
  final List<SourceInfo> sources;
  final Set<String> activeIds;
  final bool forceExpanded;
  final ValueChanged<String> onToggle;

  const _SourceSection({
    super.key,
    required this.title,
    required this.sources,
    required this.activeIds,
    required this.forceExpanded,
    required this.onToggle,
  });

  @override
  State<_SourceSection> createState() => _SourceSectionState();
}

class _SourceSectionState extends State<_SourceSection> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final groups = groupSourcesByProvider(widget.sources);
    final enabled = groups.where(
      (group) => group.sources.any((s) => widget.activeIds.contains(s.key)),
    );
    final preview = [
      ...enabled,
      ...groups.where((group) => !enabled.contains(group)),
    ].take(2).toList();
    final visible = _showAll || widget.forceExpanded ? groups : preview;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                '${widget.activeIds.length} ${context.t.common.enabled.toLowerCase()}',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          AppCardGroup(
            padding: EdgeInsets.zero,
            gap: 3,
            outerRadius: 16,
            innerRadius: 6,
            children: [
              for (final group in visible)
                if (group.sources.length == 1)
                  DiscoverySourceTile(
                    key: ValueKey(group.key),
                    source: group.sources.first,
                    isSelected: widget.activeIds.contains(
                      group.sources.first.key,
                    ),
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
          ),
          if (!widget.forceExpanded && groups.length > preview.length)
            AppButton(
              label: _showAll ? 'Show less' : context.t.common.viewAll,
              trailing: Icon(_showAll ? Icons.expand_less : Icons.expand_more),
              variant: AppButtonVariant.text,
              size: AppButtonSize.small,
              onPressed: () => setState(() => _showAll = !_showAll),
            ),
        ],
      ),
    );
  }
}
