import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/extensions/presentation/widgets/extension_badge.dart';
import 'package:shonenx/features/extensions/presentation/widgets/extension_icon.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_expandable.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

bool _isStreamOnly(SourceInfo source) =>
    ShonenXExtensionService.instance?.isDirectStreamOnly(
      id: source.id,
      name: source.name,
      engineId: source.engineId,
    ) ==
    true;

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

class _SelectionCheckIndicator extends StatelessWidget {
  final bool isSelected;

  const _SelectionCheckIndicator({required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? cs.primary : Colors.transparent,
        border: Border.all(
          color: isSelected ? cs.primary : cs.outlineVariant,
          width: 1.5,
        ),
      ),
      child: isSelected
          ? Icon(Icons.check_rounded, size: 13, color: cs.onPrimary)
          : null,
    );
  }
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
    final isClassic =
        AppCardScope.maybeOf(context)?.style == SettingsStyle.classic;

    final bgColor = isSelected
        ? Color.alphaBlend(
            cs.primary.withValues(alpha: 0.12),
            isClassic ? cs.surfaceContainerLow : cs.surfaceContainerHigh,
          )
        : (isClassic ? Colors.transparent : cs.surfaceContainer);

    final streamOnly = _isStreamOnly(source);
    final subtitle = source.type == SourceType.inbuilt
        ? 'Built-in source'
        : streamOnly
            ? '${_sourceEngineLabel(source)} • ${source.displayLang} • Playback only'
            : '${_sourceEngineLabel(source)} • ${source.displayLang}';

    return AppCardSurface(
      color: bgColor,
      borderRadius: AppCardScope.radiusOf(context),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      onTap: onTap,
      child: Row(
        children: [
          ExtensionIcon(
            iconUrl: source.iconUrl,
            size: 36,
            radius: 10,
            fallbackIcon: source.type == SourceType.inbuilt
                ? Icons.home_rounded
                : Icons.extension_rounded,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        source.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: isSelected ? cs.primary : cs.onSurface,
                        ),
                      ),
                    ),
                    if (streamOnly) ...[
                      const SizedBox(width: 6),
                      ExtensionBadge(
                        label: 'Stream-only',
                        backgroundColor: cs.secondaryContainer.withValues(
                          alpha: 0.9,
                        ),
                        foregroundColor: cs.onSecondaryContainer,
                      ),
                    ],
                    if (source.isNsfw) ...[
                      const SizedBox(width: 6),
                      ExtensionBadge(
                        label: '18+',
                        backgroundColor: cs.errorContainer.withValues(
                          alpha: 0.8,
                        ),
                        foregroundColor: cs.onErrorContainer,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: cs.onSurfaceVariant.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _SelectionCheckIndicator(isSelected: isSelected),
        ],
      ),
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
    final activeInGroup = variants.where((s) => activeIds.contains(s.id)).length;
    final hasNsfw = variants.any((s) => s.isNsfw);
    final allStreamOnly = variants.every(_isStreamOnly);
    final engineLabel = _sourceEngineLabel(first);

    return AppExpandable(
      leading: ExtensionIcon(
        iconUrl: first.iconUrl,
        size: 36,
        radius: 10,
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
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
          ),
          if (allStreamOnly) ...[
            const SizedBox(width: 6),
            ExtensionBadge(
              label: 'Stream-only',
              backgroundColor: cs.secondaryContainer.withValues(alpha: 0.9),
              foregroundColor: cs.onSecondaryContainer,
            ),
          ],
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
            isSelected: activeIds.contains(variant.id),
            onTap: () => onToggle(variant.id),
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
    final cs = Theme.of(context).colorScheme;
    final isClassic =
        AppCardScope.maybeOf(context)?.style == SettingsStyle.classic;
    final hostSubtitle = _formatVariantSubtitle(variant);

    final bgColor = isSelected
        ? Color.alphaBlend(
            cs.primary.withValues(alpha: 0.12),
            isClassic ? cs.surfaceContainerLow : cs.surfaceContainerHigh,
          )
        : (isClassic ? Colors.transparent : cs.surfaceContainer);

    return AppCardSurface(
      color: bgColor,
      borderRadius: AppCardScope.radiusOf(context),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  variant.displayLang,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? cs.primary : cs.onSurface,
                  ),
                ),
                if (hostSubtitle != null) ...[
                  const SizedBox(height: 1),
                  Text(
                    hostSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurfaceVariant.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          _SelectionCheckIndicator(isSelected: isSelected),
        ],
      ),
    );
  }
}
