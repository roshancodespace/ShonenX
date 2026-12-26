import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/discovery_sources_sheet.dart';
import 'package:shonenx/features/discovery/presentation/widgets/source_avatar_icon.dart';
import 'package:shonenx/features/discovery/providers/discovery_prefs_provider.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/features/discovery/providers/source_filters_provider.dart';
import 'package:shonenx/features/discovery/providers/source_catalogs_provider.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

class DiscoverLandingView extends ConsumerWidget {
  final MediaType selectedType;
  final List<String> selectedSources;
  final void Function(String groupId, String optionId) onQuickFilterTap;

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
        action: AppButton(
          label: context.t.source.selectSources,
          onPressed: () => DiscoverySourcesSheet.show(context),
        ),
      );
    }

    final filters = sources.length == 1
        ? ref
              .watch(
                discoveryFiltersProvider((
                  type: selectedType,
                  sourceId: sources.single.key,
                )),
              )
              .value
        : null;
    return ListView(
      padding: AppPageInsets.scroll(context),
      children: [
        for (final source in sources)
          _CatalogGroup(source: source, mediaType: selectedType),
        if (filters != null)
          for (final group in filters.quickBrowseGroups) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                group.label,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in group.options)
                  AppChip(
                    label: option.label,
                    onTap: () => onQuickFilterTap(group.id, option.id),
                  ),
              ],
            ),
          ],
      ],
    );
  }
}

class _CatalogGroup extends ConsumerWidget {
  const _CatalogGroup({required this.source, required this.mediaType});

  final SourceInfo source;
  final MediaType mediaType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogs = ref.watch(sourceCatalogsProvider(source));
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCardGroup(
        children: [
          ListTile(
            leading: SourceAvatarIcon(source: source, size: 28),
            title: Text(source.name),
            trailing: const Icon(Icons.search_rounded),
            onTap: () => context.pushDiscover(
              source: source.key,
              type: mediaType,
              title: source.name,
            ),
          ),
          catalogs.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(12),
              child: Center(
                child: AppProgressIndicator(type: AppProgressType.circular),
              ),
            ),
            error: (error, _) => ListTile(
              title: Text(context.t.common.retry),
              onTap: () => ref.invalidate(sourceCatalogsProvider(source)),
            ),
            data: (items) => Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final catalog in items.where(
                    (c) => c.mediaType == mediaType,
                  ))
                    AppChip(
                      label: catalog.title,
                      onTap: () => context.pushDiscover(
                        source: source.key,
                        category: catalog.id,
                        type: catalog.mediaType,
                        title: catalog.title,
                      ),
                    ),
                ],
              ),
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

  const SourceFilterBar({
    super.key,
    required this.selectedType,
    required this.selectedSources,
    required this.onToggleSource,
    required this.onClearSources,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sources = ref
        .watch(selectedDiscoverySourcesProvider)
        .where((s) => s.supportsType(selectedType) && s.canSearch)
        .toList();
    if (sources.length < 2 && selectedSources.isEmpty)
      return const SizedBox.shrink();
    final packageGroups = [
      for (final source in sources.where((s) => s.type == SourceType.metadata))
        [source],
      ...groupSourcesByProvider(
        sources.where((s) => s.type != SourceType.metadata).toList(),
      ).map((g) => g.sources),
    ];
    final duplicates = _findDuplicatePackageNames(packageGroups);
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: AppPageInsets.sides,
        children: [
          if (selectedSources.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: AppChip(
                label: context.t.common.resetAll,
                onTap: onClearSources,
              ),
            ),
          for (final variants in packageGroups)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _SourcePackageChip(
                variants: variants,
                duplicateNames: duplicates,
                selectedSources: selectedSources,
                onToggleSource: onToggleSource,
              ),
            ),
        ],
      ),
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

  const _SourcePackageChip({
    required this.variants,
    required this.duplicateNames,
    required this.selectedSources,
    required this.onToggleSource,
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
      final isSelected = selectedSources.any(first.matchesKey);
      return AppChip(
        showBorder: false,
        label: base,
        selected: isSelected,
        showCheckmark: true,
        avatar: SourceAvatarIcon(source: first),
        onSelected: (_) => onToggleSource(first.key),
      );
    }

    final selectedInGroup = variants
        .where((s) => selectedSources.any(s.matchesKey))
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
      showCheckmark: isSelected,
      avatar: SourceAvatarIcon(source: first),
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
          trailingBuilder: (v, _) => selectedSources.any(v.matchesKey)
              ? Icon(Icons.check_rounded, size: 18, color: cs.primary)
              : null,
          onChanged: (v) => onToggleSource(v.key),
        );
      },
    );
  }
}
