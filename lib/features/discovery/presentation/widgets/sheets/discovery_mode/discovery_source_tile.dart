import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/extensions/presentation/widgets/extension_badge.dart';
import 'package:shonenx/features/extensions/presentation/widgets/extension_icon.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';
import 'package:shonenx/shared/widgets/app_expandable.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

String _sourceEngineLabel(SourceInfo source) {
  if (source.type == SourceType.inbuilt) return 'Built-in';
  final engineId = source.engineId;
  if (engineId != null && engineId.isNotEmpty) {
    return ExtensionAdapter.engineDisplayName(engineId);
  }
  return 'Extension';
}

String? _formatVariantSubtitle(SourceInfo source) {
  final raw = source.baseUrl?.trim();
  if (raw == null || raw.isEmpty) return null;
  final uri = Uri.tryParse(raw);
  if (uri != null && uri.host.isNotEmpty) return uri.host;
  return raw;
}

class DiscoverySourceTile extends StatelessWidget {
  final SourceInfo source;
  final bool isSelected;
  final VoidCallback onTap;

  const DiscoverySourceTile({
    super.key,
    required this.source,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final subtitle = source.type == SourceType.inbuilt
        ? 'Built-in source'
        : '${_sourceEngineLabel(source)} • ${source.displayLang}${source.metadataOnly ? ' • Metadata only' : ''}';

    return SelectionCardTile(
      title: source.name,
      subtitle: subtitle,
      leading: ExtensionIcon(
        iconUrl: source.iconUrl,
        size: 28,
        radius: 6,
        fallbackIcon: source.type == SourceType.inbuilt
            ? Icons.home_rounded
            : Icons.extension_rounded,
      ),
      trailing: source.isNsfw
          ? ExtensionBadge(
              label: '18+',
              backgroundColor: cs.errorContainer,
              foregroundColor: cs.onErrorContainer,
            )
          : null,
      isSelected: isSelected,
      onTap: onTap,
    );
  }
}

class DiscoveryPackageGroupTile extends StatelessWidget {
  final List<SourceInfo> variants;
  final String variantLabel;
  final Set<String> activeIds;
  final ValueChanged<String> onToggle;

  const DiscoveryPackageGroupTile({
    super.key,
    required this.variants,
    required this.variantLabel,
    required this.activeIds,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final first = variants.first;
    final activeInGroup = variants
        .where((s) => activeIds.contains(s.key))
        .length;
    final hasNsfw = variants.any((s) => s.isNsfw);
    final engineLabel = _sourceEngineLabel(first);

    return AppExpandable(
      leading: ExtensionIcon(
        iconUrl: first.iconUrl,
        size: 28,
        radius: 6,
        fallbackIcon: first.type == SourceType.inbuilt
            ? Icons.home_rounded
            : Icons.extension_rounded,
      ),
      titleWidget: Row(
        children: [
          Flexible(
            child: Text(
              first.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600, color: cs.onSurface),
            ),
          ),
          if (hasNsfw) ...[
            const SizedBox(width: 6),
            ExtensionBadge(
              label: '18+',
              backgroundColor: cs.errorContainer.withValues(alpha: 0.8),
              foregroundColor: cs.onErrorContainer,
            ),
          ],
          if (activeInGroup > 0) ...[
            const SizedBox(width: 6),
            ExtensionBadge(
              label: '$activeInGroup/${variants.length}',
              backgroundColor: cs.primaryContainer,
              foregroundColor: cs.onPrimaryContainer,
            ),
          ],
        ],
      ),
      subtitleWidget: Padding(
        padding: const EdgeInsets.only(top: 1),
        child: Text(
          '$engineLabel • $variantLabel',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            color: cs.onSurfaceVariant.withValues(alpha: 0.8),
          ),
        ),
      ),
      headerPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      childrenPadding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
      outerRadius: 14.0,
      innerRadius: 4.0,
      selectedRadius: 4.0,
      children: [
        for (final variant in variants)
          _DiscoveryVariantRow(
            variant: variant,
            isSelected: activeIds.contains(variant.key),
            onTap: () => onToggle(variant.key),
          ),
      ],
    );
  }
}

class _DiscoveryVariantRow extends StatelessWidget {
  final SourceInfo variant;
  final bool isSelected;
  final VoidCallback onTap;

  const _DiscoveryVariantRow({
    required this.variant,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SelectionCardTile(
      title: variant.displayLang,
      subtitle: _formatVariantSubtitle(variant),
      isSelected: isSelected,
      isSubItem: true,
      onTap: onTap,
    );
  }
}
