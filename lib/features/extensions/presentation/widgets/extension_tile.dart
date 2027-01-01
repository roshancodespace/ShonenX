import 'package:shonenx/features/discovery/presentation/widgets/source_avatar_icon.dart';

import 'dart:io';

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx/source_engine/providers/source_health_provider.dart';
import 'package:shonenx/features/extensions/models/unified_source.dart';
import 'package:shonenx/features/extensions/providers/extensions_provider.dart';
import 'package:shonenx/features/settings/presentation/source_settings_sheet.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_expandable.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';
import 'package:shonenx/source_engine/models/source_setting.dart';
import 'package:shonenx/source_engine/providers/media_source.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

import 'addon_configure_sheet.dart';
import 'extension_badge.dart';
import 'extension_icon.dart';
import 'extension_source_helpers.dart';
import 'install_method_sheet.dart';

import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/source_engine/framework_integration.dart';

class SourceSettingsButton extends ConsumerWidget {
  final SourceInfo sourceInfo;
  final fw.MediaType type;
  final double iconSize;

  const SourceSettingsButton({
    super.key,
    required this.sourceInfo,
    required this.type,
    this.iconSize = 18,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWatchType =
        type == fw.MediaType.anime || type == fw.MediaType.video;
    final sourceImpl = isWatchType
        ? ref.read(animeSourceProvider(sourceInfo)) as MediaSource
        : ref.read(readingSourceProvider(sourceInfo)) as MediaSource;

    final runtimeSource = ShonenXExtensionService.instance?.findInstalledSource(
      id: sourceInfo.id,
      name: sourceInfo.name,
      engineId: sourceInfo.engineId,
    );
    final hasAddonConfig =
        runtimeSource != null &&
        (runtimeSource.capabilities.configurable ||
            runtimeSource.capabilities.playerEvents ||
            runtimeSource.capabilities.libraryEvents);

    return FutureBuilder<List<SourceSetting>>(
      future: sourceImpl.getSettingsSchema(),
      builder: (context, snapshot) {
        final dynamicSettings = snapshot.data ?? const [];
        if (dynamicSettings.isEmpty && !hasAddonConfig) {
          return const SizedBox.shrink();
        }

        return AppIconButton(
          icon: Icon(Icons.settings_outlined, size: iconSize),
          foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
          tooltip: context.t.extensions.sourceSettings,
          size: iconSize <= 16 ? 30 : 34,
          onPressed: () {
            if (dynamicSettings.isNotEmpty) {
              AppSheet.showContent(
                context: context,
                useRootNavigator: false,
                builder: (context) => SourceSettingsSheet(
                  source: sourceInfo,
                  schema: dynamicSettings,
                ),
              );
            } else if (runtimeSource != null) {
              AddonConfigureSheet.show(context, runtimeSource);
            }
          },
        );
      },
    );
  }
}

class ExtensionSourceSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const ExtensionSourceSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 28,
      child: FittedBox(
        fit: BoxFit.contain,
        child: Switch(
          value: value,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

bool _isDefaultSource(WidgetRef ref, SourceInfo? source) {
  if (source == null || !source.canPlay) return false;
  final defaults = ref.watch(sourceDefaultsProvider);
  final storage = ref.watch(sharedPreferencesProvider);
  return MediaType.values.where(source.supportsType).any((type) {
    final sources = ref.watch(type.playbackSourcesProvider).value ?? const <SourceInfo>[];
    return defaultSourceKey(type, sources, defaults, storage) == source.key;
  });
}

void _chooseDefaultSource(BuildContext context, SourceInfo source) {
  AppSheet.show(
    context: context,
    title: 'Default source',
    subtitle: source.name,
    child: Consumer(
      builder: (context, ref, _) {
        final defaults = ref.watch(sourceDefaultsProvider);
        final storage = ref.watch(sharedPreferencesProvider);
        final types = [
          for (final type in MediaType.values)
            if (source.supportsType(type) &&
                (ref.watch(type.playbackSourcesProvider).value ?? []).contains(source))
              type,
        ];
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (types.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No compatible playback types available.'),
              ),
            for (final type in types)
              CheckboxListTile(
                title: Text(type.displayName),
                value: defaultSourceKey(
                  type, ref.watch(type.playbackSourcesProvider).value ?? [], defaults, storage,
                ) == source.key,
                onChanged: (enabled) => ref.read(sourceDefaultsProvider.notifier)
                    .setDefault(type, enabled == true ? source.key : null),
              ),
          ],
        );
      },
    ),
  );
}

class _SourcePinButton extends StatelessWidget {
  final bool isDefault;
  final VoidCallback onPressed;
  final double size;
  final double iconSize;

  const _SourcePinButton({
    required this.isDefault,
    required this.onPressed,
    this.size = 34,
    this.iconSize = 18,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AppIconButton(
      icon: Icon(
        isDefault ? Icons.push_pin_rounded : Icons.push_pin_outlined,
        size: iconSize,
      ),
      foregroundColor: isDefault
          ? cs.primary
          : cs.onSurfaceVariant.withValues(alpha: 0.65),
      tooltip: isDefault ? 'Pinned as Default Source' : 'Pin as Default Source',
      size: size,
      onPressed: onPressed,
    );
  }
}

class _MetadataText extends StatelessWidget {
  final List<String> parts;
  final String? highlightedPart;
  final double fontSize;
  final double opacity;

  const _MetadataText({
    required this.parts,
    this.highlightedPart,
    this.fontSize = 11.5,
    this.opacity = 0.8,
  });

  @override
  Widget build(BuildContext context) {
    if (parts.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final baseStyle = TextStyle(
      fontSize: fontSize,
      height: 1.25,
      color: cs.onSurfaceVariant.withValues(alpha: opacity),
    );

    if (highlightedPart == null || !parts.contains(highlightedPart)) {
      return Text(
        parts.join(' • '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: baseStyle,
      );
    }

    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < parts.length; i++) ...[
            if (i > 0) TextSpan(text: ' • ', style: baseStyle),
            TextSpan(
              text: parts[i],
              style: parts[i] == highlightedPart
                  ? baseStyle.copyWith(
                      color: cs.primary.withValues(
                        alpha: opacity.clamp(0.7, 1.0),
                      ),
                      fontWeight: FontWeight.w600,
                    )
                  : baseStyle,
            ),
          ],
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class ExtensionTile extends ConsumerWidget {
  final UnifiedSource source;
  final fw.MediaType type;
  final bool isInstalled;

  const ExtensionTile({
    super.key,
    required this.source,
    required this.type,
    required this.isInstalled,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final isClassic =
        ref.watch(uiPrefsProvider.select((s) => s.settingsStyle)) ==
        SettingsStyle.classic;
    final isProcessing = ref
        .watch(extensionsControllerProvider)
        .contains(source.id);
    final disabledIds = ref.watch(disabledSourcesProvider);
    final isEnabled =
        !isInstalled || isExtensionSourceEnabled(source, disabledIds);
    final controller = ref.read(extensionsControllerProvider.notifier);

    final isDefault =
        isInstalled &&
        isEnabled &&
        source.sourceInfo != null &&
        _isDefaultSource(ref, source.sourceInfo);

    final versionText = formatExtensionVersion(source);
    final engineText = formatExtensionEngine(source);
    final langText = formatExtensionLang(source);
    final metaParts = <String>[
      if (source.bridgeSource?.capabilities.isStreamOnly == true)
        'Playback only',
      if (versionText != null) versionText,
      if (engineText != null) engineText,
      if (langText != 'ALL' && langText != 'MULTI' && langText != 'INBUILT')
        langText,
    ];

    final baseSurface = isClassic ? Colors.transparent : cs.surfaceContainer;
    final tileColor = (isDefault || source.isInbuilt)
        ? Color.alphaBlend(
            cs.primary.withValues(alpha: isClassic ? 0.08 : 0.1),
            isClassic ? cs.surfaceContainerLow : cs.surfaceContainer,
          )
        : (isEnabled
              ? baseSurface
              : cs.surfaceContainerHighest.withValues(alpha: 0.42));

    return AppCardSurface(
      color: tileColor,
      borderRadius: AppCardScope.radiusOf(context),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Opacity(
            opacity: isEnabled ? 1.0 : 0.5,
            child: source.sourceInfo != null
                ? SourceAvatarIcon(source: source.sourceInfo!, size: 40)
                : ExtensionIcon(iconUrl: source.iconUrl),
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
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface.withValues(
                            alpha: isEnabled ? 1.0 : 0.5,
                          ),
                        ),
                      ),
                    ),
                    if (source.effectiveNsfw) ...[
                      const SizedBox(width: 6),
                      ExtensionBadge(
                        label: '18+',
                        backgroundColor: cs.errorContainer.withValues(
                          alpha: 0.8,
                        ),
                        foregroundColor: cs.onErrorContainer,
                      ),
                    ],
                    if (isDefault) ...[
                      const SizedBox(width: 6),
                      ExtensionBadge(
                        label: 'DEFAULT',
                        backgroundColor: cs.primary,
                        foregroundColor: cs.onPrimary,
                      ),
                    ] else if (source.isInbuilt) ...[
                      const SizedBox(width: 6),
                      ExtensionBadge(
                        label: 'INBUILT',
                        backgroundColor: cs.secondaryContainer,
                        foregroundColor: cs.onSecondaryContainer,
                      ),
                    ],
                  ],
                ),
                if (metaParts.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  _MetadataText(
                    parts: metaParts,
                    highlightedPart: source.hasUpdate ? versionText : null,
                    opacity: isEnabled ? 0.82 : 0.45,
                  ),
                ],
                if (isInstalled && isEnabled && !source.isInbuilt && source.sourceInfo != null)
                  _SourceHealthLabel(source.sourceInfo!),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _buildTrailing(
            context,
            ref,
            controller: controller,
            isProcessing: isProcessing,
            isEnabled: isEnabled,
            isDefault: isDefault,
          ),
        ],
      ),
    );
  }

  Widget _buildTrailing(
    BuildContext context,
    WidgetRef ref, {
    required ExtensionsController controller,
    required bool isProcessing,
    required bool isEnabled,
    required bool isDefault,
  }) {
    final cs = Theme.of(context).colorScheme;

    if (!isInstalled) {
      if (isProcessing) {
        return const Padding(
          padding: EdgeInsets.all(8),
          child: SizedBox(
            width: 18,
            height: 18,
            child: AppProgressIndicator(
              type: AppProgressType.circular,
              strokeWidth: 2,
            ),
          ),
        );
      }
      return AppButton(
        label: context.t.common.install,
        icon: Icons.download_rounded,
        variant: AppButtonVariant.tonal,
        size: AppButtonSize.small,
        onPressed: () {
          if (Platform.isAndroid &&
              source.bridgeSource?.engineId == 'aniyomi') {
            showInstallMethodSheet(context, source, controller);
          } else {
            controller.installSource(context, source);
          }
        },
      );
    }

    if (isProcessing) {
      return const Padding(
        padding: EdgeInsets.all(8),
        child: SizedBox(
          width: 18,
          height: 18,
          child: AppProgressIndicator(
            type: AppProgressType.circular,
            strokeWidth: 2,
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (source.sourceInfo != null && isEnabled) ...[
          if (source.sourceInfo!.canPlay)
            _SourcePinButton(
            isDefault: isDefault,
            onPressed: () => _chooseDefaultSource(context, source.sourceInfo!),
          ),
          SourceSettingsButton(sourceInfo: source.sourceInfo!, type: type),
        ],
        if (source.hasUpdate)
          Padding(
            padding: const EdgeInsets.only(left: 2, right: 4),
            child: AppButton(
              label: context.t.common.update,
              icon: Icons.arrow_upward_rounded,
              variant: AppButtonVariant.tonal,
              size: AppButtonSize.small,
              onPressed: () => controller.updateSource(context, source, type),
            ),
          ),
        if (!source.isInbuilt) ...[
          const SizedBox(width: 2),
          ExtensionSourceSwitch(
            value: isEnabled,
            onChanged: (val) => ref
                .read(disabledSourcesProvider.notifier)
                .setEnabled(source.id, val, engineId: source.engineId),
          ),
          const SizedBox(width: 2),
          AppIconButton(
            icon: const Icon(Icons.delete_outline_rounded, size: 19),
            foregroundColor: cs.onSurfaceVariant,
            tooltip: 'Uninstall ${source.name}',
            size: 34,
            onPressed: () => controller.uninstallSource(context, source, type),
          ),
        ],
      ],
    );
  }
}

class ExtensionGroupTile extends ConsumerWidget {
  final String name;
  final List<UnifiedSource> groupSources;
  final bool isExpanded;
  final VoidCallback onTap;
  final bool isInstalled;
  final fw.MediaType type;

  const ExtensionGroupTile({
    super.key,
    required this.name,
    required this.groupSources,
    required this.isExpanded,
    required this.onTap,
    required this.isInstalled,
    required this.type,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final isGroupProcessing = ref
        .watch(extensionsControllerProvider)
        .contains(name);
    final isNsfw = groupSources.any((s) => s.effectiveNsfw);
    final controller = ref.read(extensionsControllerProvider.notifier);
    final disabledIds = ref.watch(disabledSourcesProvider);

    final enabledCount = groupSources
        .where((s) => isExtensionSourceEnabled(s, disabledIds))
        .length;

    final summary = summarizeExtensionGroup(groupSources);
    final metaParts = <String>[
      if (summary.commonVersion != null) summary.commonVersion!,
      if (summary.commonEngine != null) summary.commonEngine!,
      isInstalled
          ? '$enabledCount/${groupSources.length} enabled'
          : '${groupSources.length} variants',
    ];

    return AppExpandable(
      expanded: isExpanded,
      onExpansionChanged: (_) => onTap(),
      headerPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      childrenPadding: const EdgeInsets.fromLTRB(10, 2, 10, 10),
      outerRadius: 14.0,
      innerRadius: 4.0,
      selectedRadius: 4.0,
      leading: Opacity(
        opacity: !isInstalled || enabledCount > 0 ? 1.0 : 0.5,
        child: groupSources.first.sourceInfo != null
            ? SourceAvatarIcon(source: groupSources.first.sourceInfo!, size: 40)
            : ExtensionIcon(iconUrl: groupSources.first.iconUrl),
      ),
      titleWidget: Row(
        children: [
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600, color: cs.onSurface),
            ),
          ),
          if (isNsfw) ...[
            const SizedBox(width: 6),
            ExtensionBadge(
              label: '18+',
              backgroundColor: cs.errorContainer.withValues(alpha: 0.8),
              foregroundColor: cs.onErrorContainer,
            ),
          ],
        ],
      ),
      subtitleWidget: Padding(
        padding: const EdgeInsets.only(top: 1),
        child: _MetadataText(
          parts: metaParts,
          highlightedPart: summary.hasAnyUpdate ? summary.commonVersion : null,
          opacity: 0.78,
        ),
      ),
      trailing: _buildGroupTrailing(
        context,
        controller: controller,
        isGroupProcessing: isGroupProcessing,
        hasAnyUpdate: summary.hasAnyUpdate,
      ),
      children: [
        for (final source in groupSources)
          _ExtensionVariantRow(
            source: source,
            type: type,
            isInstalled: isInstalled,
            isEnabled:
                !isInstalled || isExtensionSourceEnabled(source, disabledIds),
            groupSummary: summary,
          ),
      ],
    );
  }

  Widget _buildGroupTrailing(
    BuildContext context, {
    required ExtensionsController controller,
    required bool isGroupProcessing,
    required bool hasAnyUpdate,
  }) {
    final cs = Theme.of(context).colorScheme;
    if (isGroupProcessing) {
      return const Padding(
        padding: EdgeInsets.all(6),
        child: SizedBox(
          width: 18,
          height: 18,
          child: AppProgressIndicator(
            type: AppProgressType.circular,
            strokeWidth: 2,
          ),
        ),
      );
    }

    if (isInstalled) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasAnyUpdate)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: AppButton(
                label: context.t.common.update,
                icon: Icons.arrow_upward_rounded,
                variant: AppButtonVariant.tonal,
                size: AppButtonSize.small,
                onPressed: () =>
                    controller.updateVariantGroup(context, name, groupSources),
              ),
            ),
          AppIconButton(
            icon: const Icon(Icons.delete_outline_rounded, size: 19),
            foregroundColor: cs.onSurfaceVariant,
            tooltip: context.t.extensions.uninstallAllVariants,
            size: 34,
            onPressed: () => controller.uninstallVariantGroup(
              context,
              name,
              groupSources,
              type,
            ),
          ),
        ],
      );
    }

    return AppButton(
      label: context.t.extensions.installAll,
      icon: Icons.download_rounded,
      variant: AppButtonVariant.tonal,
      size: AppButtonSize.small,
      onPressed: () =>
          controller.installVariantGroup(context, name, groupSources),
    );
  }
}

class _ExtensionVariantRow extends ConsumerWidget {
  final UnifiedSource source;
  final fw.MediaType type;
  final bool isInstalled;
  final bool isEnabled;
  final ExtensionGroupSummary groupSummary;

  const _ExtensionVariantRow({
    required this.source,
    required this.type,
    required this.isInstalled,
    required this.isEnabled,
    required this.groupSummary,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final controller = ref.read(extensionsControllerProvider.notifier);
    final isDefault =
        isInstalled &&
        isEnabled &&
        _isDefaultSource(ref, source.sourceInfo);

    final langStr = formatExtensionLang(source);
    final versionText = formatExtensionVersion(source);
    final engineText = formatExtensionEngine(source);

    final deltaParts = <String>[
      if (versionText != null &&
          (groupSummary.commonVersion == null || source.hasUpdate))
        versionText,
      if (engineText != null && groupSummary.commonEngine == null) engineText,
    ];

    final isClassic =
        AppCardScope.maybeOf(context)?.style == SettingsStyle.classic;
    final bgColor = isDefault
        ? Color.alphaBlend(
            cs.primary.withValues(alpha: 0.12),
            isClassic ? cs.surfaceContainerLow : cs.surfaceContainerHigh,
          )
        : (isEnabled
              ? (isClassic ? Colors.transparent : cs.surfaceContainer)
              : cs.surfaceContainerHighest.withValues(alpha: 0.42));

    return AppCardSurface(
      color: bgColor,
      borderRadius: AppCardScope.radiusOf(context),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      langStr,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: (isDefault ? cs.primary : cs.onSurface)
                            .withValues(alpha: isEnabled ? 1.0 : 0.45),
                      ),
                    ),
                    if (isDefault) ...[
                      const SizedBox(width: 8),
                      ExtensionBadge(
                        label: 'DEFAULT',
                        backgroundColor: cs.primary,
                        foregroundColor: cs.onPrimary,
                      ),
                    ],
                  ],
                ),
                if (deltaParts.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  _MetadataText(
                    parts: deltaParts,
                    highlightedPart: source.hasUpdate ? versionText : null,
                    fontSize: 11,
                    opacity: isEnabled ? 0.8 : 0.45,
                  ),
                ],
                if (isInstalled && isEnabled && !source.isInbuilt && source.sourceInfo != null)
                  _SourceHealthLabel(source.sourceInfo!),
              ],
            ),
          ),
          if (isInstalled && source.sourceInfo != null) ...[
            if (isEnabled) ...[
              if (source.sourceInfo!.canPlay)
                _SourcePinButton(
                isDefault: isDefault,
                size: 30,
                iconSize: 16,
                onPressed: () => _chooseDefaultSource(context, source.sourceInfo!),
              ),
              SourceSettingsButton(
                sourceInfo: source.sourceInfo!,
                type: type,
                iconSize: 16,
              ),
            ],
            if (!source.isInbuilt) ...[
              const SizedBox(width: 4),
              ExtensionSourceSwitch(
                value: isEnabled,
                onChanged: (val) => ref
                    .read(disabledSourcesProvider.notifier)
                    .setEnabled(source.id, val, engineId: source.engineId),
              ),
            ],
          ] else if (!isInstalled)
            Consumer(
              builder: (context, ref, _) {
                final isProcessing = ref
                    .watch(extensionsControllerProvider)
                    .contains(source.id);
                if (isProcessing) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: AppProgressIndicator(
                        type: AppProgressType.circular,
                        strokeWidth: 2,
                      ),
                    ),
                  );
                }
                return AppIconButton(
                  icon: const Icon(Icons.download_rounded, size: 18),
                  foregroundColor: cs.primary,
                  tooltip: context.t.common.install,
                  size: 32,
                  onPressed: () {
                    if (Platform.isAndroid &&
                        source.bridgeSource?.engineId == 'aniyomi') {
                      showInstallMethodSheet(context, source, controller);
                    } else {
                      controller.installSource(context, source);
                    }
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}

class _SourceHealthLabel extends ConsumerWidget {
  const _SourceHealthLabel(this.source);
  final SourceInfo source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(sourceHealthProvider.select(
      (values) => values[sourceHealthKey(source)],
    ));
    final colors = Theme.of(context).colorScheme;
    final label = health == null
        ? 'Not used yet'
        : switch (health.failure) {
            null => 'Last request succeeded',
            SourceRequestFailureKind.verificationRequired => 'Verification required',
            SourceRequestFailureKind.accessDenied => 'Access denied',
            SourceRequestFailureKind.network => 'Connection failed',
            SourceRequestFailureKind.unknown => 'Last request failed',
          };
    return Tooltip(
      message: health == null
          ? label
          : '${health.operation} · ${health.checkedAt.toLocal()}',
      child: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            color: health == null
                ? colors.onSurfaceVariant
                : health.failure == null
                ? colors.primary
                : colors.error,
          ),
        ),
      ),
    );
  }
}
