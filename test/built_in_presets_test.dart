import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/theme/theme_color_resolver.dart';
import 'package:shonenx/shared/models/app_theme_preset.dart';
import 'package:shonenx/shared/models/built_in_presets.dart';
import 'package:shonenx/shared/providers/preset_provider.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';

void main() {
  test('curated presets offer distinct, compact light and dark options', () {
    final presets = BuiltInPresets.all;
    expect(presets, hasLength(3));
    expect(presets.map((preset) => preset.id).toSet(), hasLength(3));
    expect(presets.map((preset) => preset.cardStyle).toSet(), hasLength(3));
    expect(presets.map((preset) => preset.themeMode), [
      ThemeMode.light,
      ThemeMode.dark,
      ThemeMode.dark,
    ]);
    expect(presets.where((preset) => preset.useAmoled), hasLength(1));

    for (final preset in presets) {
      expect(preset.description.length, lessThanOrEqualTo(32));
      expect(preset.formFactor, PresetFormFactor.both);
      expect(preset.hasWallpaper, isFalse);
      expect(preset.useGradients, isFalse);
      expect(preset.useNoiseOverlay, isFalse);
      expect(preset.shell, isNull);
      expect(preset.previewColors, [
        preset.primaryColor,
        preset.secondaryColor,
        preset.surfaceColor,
      ]);

      final prefs = preset.applyToThemePrefs(
        const ThemePrefsState(colorSeed: 0xFFFF0000, exclusiveScheme: 'netflix'),
      );
      final resolved = resolveThemeColors(
        prefs,
        brightness: preset.themeMode == ThemeMode.light
            ? Brightness.light
            : Brightness.dark,
      );
      expect(resolved.source, ThemeColorSource.customPrimary);
      expect(resolved.colorScheme.primary.toARGB32(), preset.primaryColor);
      expect(resolved.colorScheme.secondary.toARGB32(), preset.secondaryColor);
    }
  });

  test('custom snapshots with a legacy built-in ID stay available', () {
    final snapshot = BuiltInPresets.all.first.copyWith(
      id: '1',
      name: 'Saved snapshot',
    );
    final state = PresetState(customPresets: [snapshot], activePresetId: '1');
    expect(state.allPresets, hasLength(4));
    expect(state.activePreset, same(snapshot));
  });
}
