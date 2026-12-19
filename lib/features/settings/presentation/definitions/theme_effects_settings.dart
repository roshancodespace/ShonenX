import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';

import 'package:shonenx/features/settings/presentation/widgets/settings_definition.dart';

bool _wallpaperAbsent(WidgetRef ref) =>
    ref.watch(themePrefsProvider).customBackgroundImagePath == null;

bool _gradientEnabled(WidgetRef ref) {
  final prefs = ref.watch(themePrefsProvider);
  return prefs.customBackgroundImagePath == null &&
      prefs.useGradients &&
      !prefs.useAmoled;
}

bool _linearGradientEnabled(WidgetRef ref) =>
    _gradientEnabled(ref) &&
    ref.watch(themePrefsProvider).gradientStyle ==
        BackgroundGradientStyle.linear;

bool _noiseEnabled(WidgetRef ref) {
  final prefs = ref.watch(themePrefsProvider);
  return prefs.useNoiseOverlay && !prefs.useAmoled;
}

final themeEffectsSettings = [
  SettingsSectionDefinition(
    id: 'surface-styling',
    title: (l10n) => l10n.themeEffectsSurfaceStyling,
    settings: [
      SettingDefinition(
        id: 'blend-level',
        title: (l10n) => l10n.themeEffectsBlendLevel,
        keywords: 'surface tint opacity',
        builder: (context, ref, title) {
          final themePrefs = ref.watch(themePrefsProvider);
          final notifier = ref.read(themePrefsProvider.notifier);
          final l10n = context.l10n;
          return SettingsSliderTile(
            icon: Icons.opacity_outlined,
            title: title,
            subtitle: l10n.themeEffectsBlendLevelSubtitle,
            value: themePrefs.blendLevel.toDouble(),
            min: 0,
            max: 40,
            divisions: 40,
            label: '${(themePrefs.blendLevel / 40 * 100).toInt()}%',
            onChanged: (v) =>
                notifier.updateTheme((p) => p.copyWith(blendLevel: v.toInt())),
          );
        },
      ),
      SettingDefinition(
        id: 'gradient-surfaces',
        title: (l10n) => l10n.themeEffectsGradientSurfaces,
        keywords: 'background gradient',
        visibleWhen: _wallpaperAbsent,
        builder: (context, ref, title) {
          final themePrefs = ref.watch(themePrefsProvider);
          final notifier = ref.read(themePrefsProvider.notifier);
          final l10n = context.l10n;
          return SettingsSwitchTile(
            icon: Icons.gradient_outlined,
            title: title,
            subtitle: themePrefs.useAmoled
                ? l10n.themeEffectsDisabledWithPureBlack
                : l10n.themeEffectsGradientSurfacesSubtitle,
            value: themePrefs.useGradients,
            onChanged: themePrefs.useAmoled
                ? null
                : (v) =>
                      notifier.updateTheme((p) => p.copyWith(useGradients: v)),
          );
        },
      ),
      SettingDefinition(
        id: 'gradient-shape',
        title: (l10n) => l10n.themeEffectsGradientShape,
        keywords: 'background linear radial top glow sweep',
        visibleWhen: _gradientEnabled,
        builder: (context, ref, title) {
          final themePrefs = ref.watch(themePrefsProvider);
          final notifier = ref.read(themePrefsProvider.notifier);
          return SettingsDropdownTile<BackgroundGradientStyle>(
            icon: Icons.auto_awesome_outlined,
            title: title,
            value: themePrefs.gradientStyle,
            items: BackgroundGradientStyle.values
                .map(
                  (s) => DropdownMenuItem(value: s, child: Text(s.displayName)),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) {
                notifier.updateTheme((p) => p.copyWith(gradientStyle: v));
              }
            },
          );
        },
      ),
      SettingDefinition(
        id: 'gradient-angle',
        title: (l10n) => l10n.themeEffectsGradientAngle,
        keywords: 'background linear direction',
        visibleWhen: _linearGradientEnabled,
        builder: (context, ref, title) {
          final themePrefs = ref.watch(themePrefsProvider);
          final notifier = ref.read(themePrefsProvider.notifier);
          return SettingsDropdownTile<BackgroundGradientDirection>(
            icon: Icons.explore_outlined,
            title: title,
            value: themePrefs.gradientDirection,
            items: BackgroundGradientDirection.values
                .map(
                  (d) => DropdownMenuItem(value: d, child: Text(d.displayName)),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) {
                notifier.updateTheme((p) => p.copyWith(gradientDirection: v));
              }
            },
          );
        },
      ),
      SettingDefinition(
        id: 'gradient-palette',
        title: (l10n) => l10n.themeEffectsGradientPalette,
        keywords: 'background primary secondary surface colors',
        visibleWhen: _gradientEnabled,
        builder: (context, ref, title) {
          final themePrefs = ref.watch(themePrefsProvider);
          final notifier = ref.read(themePrefsProvider.notifier);
          return SettingsDropdownTile<BackgroundGradientColorPair>(
            icon: Icons.color_lens_outlined,
            title: title,
            value: themePrefs.gradientColorPair,
            items: BackgroundGradientColorPair.values
                .map(
                  (c) => DropdownMenuItem(value: c, child: Text(c.displayName)),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) {
                notifier.updateTheme((p) => p.copyWith(gradientColorPair: v));
              }
            },
          );
        },
      ),
      SettingDefinition(
        id: 'gradient-intensity',
        title: (l10n) => l10n.themeEffectsGradientIntensity,
        keywords: 'background opacity strength',
        visibleWhen: _gradientEnabled,
        builder: (context, ref, title) {
          final themePrefs = ref.watch(themePrefsProvider);
          final notifier = ref.read(themePrefsProvider.notifier);
          final l10n = context.l10n;
          return SettingsSliderTile(
            icon: Icons.tune_rounded,
            title: title,
            subtitle: l10n.themeEffectsGradientIntensitySubtitle,
            value: themePrefs.gradientIntensity,
            min: 0.05,
            max: 1.0,
            divisions: 19,
            label: '${(themePrefs.gradientIntensity * 100).toInt()}%',
            onChanged: (v) =>
                notifier.updateTheme((p) => p.copyWith(gradientIntensity: v)),
          );
        },
      ),
    ],
  ),
  SettingsSectionDefinition(
    id: 'texture-effects',
    title: (l10n) => l10n.themeEffectsTextureSection,
    settings: [
      SettingDefinition(
        id: 'noise-overlay',
        title: (l10n) => l10n.themeEffectsNoiseOverlay,
        keywords: 'grain texture background',
        builder: (context, ref, title) {
          final themePrefs = ref.watch(themePrefsProvider);
          final notifier = ref.read(themePrefsProvider.notifier);
          final l10n = context.l10n;
          return SettingsSwitchTile(
            icon: Icons.grain_rounded,
            title: title,
            subtitle: themePrefs.useAmoled
                ? l10n.themeEffectsDisabledWithPureBlack
                : l10n.themeEffectsNoiseOverlaySubtitle,
            value: themePrefs.useNoiseOverlay,
            onChanged: themePrefs.useAmoled
                ? null
                : (v) => notifier.updateTheme(
                    (p) => p.copyWith(useNoiseOverlay: v),
                  ),
          );
        },
      ),
      SettingDefinition(
        id: 'noise-intensity',
        title: (l10n) => l10n.themeEffectsNoiseIntensity,
        keywords: 'grain texture opacity',
        visibleWhen: _noiseEnabled,
        builder: (context, ref, title) {
          final themePrefs = ref.watch(themePrefsProvider);
          final notifier = ref.read(themePrefsProvider.notifier);
          final l10n = context.l10n;
          return SettingsSliderTile(
            icon: Icons.opacity_rounded,
            title: title,
            subtitle: l10n.themeEffectsNoiseIntensitySubtitle,
            value: themePrefs.noiseOpacity > 0.15
                ? 0.15
                : themePrefs.noiseOpacity,
            min: 0.0,
            max: 0.15,
            divisions: 15,
            label: '${(themePrefs.noiseOpacity * 100).toInt()}%',
            onChanged: (v) =>
                notifier.updateTheme((p) => p.copyWith(noiseOpacity: v)),
          );
        },
      ),
    ],
  ),
];
