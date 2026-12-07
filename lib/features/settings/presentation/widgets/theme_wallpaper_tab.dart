import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/core/utils/wallpaper_processor.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/features/settings/presentation/widgets/wallpaper_color_schemes_selector.dart';
import 'package:shonenx/features/settings/presentation/widgets/wallpaper_customization_sheet.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';

class ThemeWallpaperTab extends ConsumerWidget {
  const ThemeWallpaperTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themePrefs = ref.watch(themePrefsProvider);
    final notifier = ref.read(themePrefsProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;

    return ListView(
      padding: const EdgeInsets.only(bottom: 50),
      children: [
        // Wallpaper
        SettingsSection(
          title: l10n.settingsWallpaper,
          children: [
            SettingsActionTile(
              icon: Icons.image_outlined,
              title: l10n.themeWallpaperCustomTitle,
              subtitle: themePrefs.useAmoled
                  ? l10n.themeEffectsDisabledWithPureBlack
                  : themePrefs.customBackgroundImagePath != null
                  ? l10n.themeWallpaperChangeSubtitle
                  : l10n.themeWallpaperSelectSubtitle,
              onTap: themePrefs.useAmoled
                  ? null
                  : () async {
                      final result = await FilePicker.platform
                          .pickFiles(type: FileType.image);
                      if (result != null && result.files.single.path != null) {
                        final selectedPath = result.files.single.path!;

                        final safeOriginalPath =
                            await WallpaperProcessor.saveOriginalWallpaper(
                              selectedPath,
                            );

                        if (context.mounted) {
                          showWallpaperCustomizationSheet(
                            context,
                            imagePath: safeOriginalPath,
                            initialBlur: 0.0,
                            initialOpacity: 0.4,
                            initialSaturation: 1.0,
                            initialBrightness: 1.0,
                            isNewWallpaper: true,
                          );
                        }
                      }
                    },
            ),
            if (themePrefs.customBackgroundImagePath != null &&
                !themePrefs.useAmoled &&
                !themePrefs.customBackgroundImagePath!.startsWith(
                  'http',
                )) ...[
              SettingsActionTile(
                icon: Icons.tune_rounded,
                title: l10n.themeWallpaperCustomizeTitle,
                subtitle: l10n.themeWallpaperCustomizeSubtitle,
                onTap: () {
                  final ws = themePrefs.wallpaperSettings;
                  if (context.mounted &&
                      themePrefs.customBackgroundImagePath != null) {
                    showWallpaperCustomizationSheet(
                      context,
                      imagePath: themePrefs.customBackgroundImagePath!,
                      initialBlur: ws?.blur ?? 0.0,
                      initialOpacity: ws?.opacity ?? 0.4,
                      initialSaturation: ws?.saturation ?? 1.0,
                      initialBrightness: ws?.brightness ?? 1.0,
                      isNewWallpaper: false,
                    );
                  }
                },
              ),
              SettingsSwitchTile(
                icon: Icons.color_lens_outlined,
                title: l10n.themeWallpaperUseColors,
                subtitle: l10n.themeWallpaperUseColorsSubtitle,
                value: themePrefs.useImageColors,
                onChanged: (v) => notifier.updateTheme(
                  (p) => p.copyWith(useImageColors: v),
                ),
              ),
              SettingsActionTile(
                icon: Icons.delete_outline_rounded,
                title: l10n.themeWallpaperRemoveTitle,
                subtitle: l10n.themeWallpaperRemoveSubtitle,
                isDestructive: true,
                onTap: () async {
                  WallpaperProcessor.clearCache();
                  notifier.updateTheme(
                    (p) => p.copyWith(
                      clearWallpaperSettings: true,
                      useImageColors: false,
                    ),
                  );
                  final docDir =
                      await getApplicationDocumentsDirectory();
                  final dir = Directory(docDir.path);
                  try {
                    final files = dir.listSync();
                    for (final file in files) {
                      if (file is File &&
                          (file.path.contains('blurred_wallpaper_') ||
                              file.path.contains(
                                'original_wallpaper.png',
                              ))) {
                        await file.delete();
                      }
                    }
                  } catch (_) {}
                },
              ),
            ],
          ],
        ),
        if (themePrefs.customBackgroundImagePath != null &&
            !themePrefs.useAmoled &&
            !themePrefs.customBackgroundImagePath!.startsWith('http')) ...[
          if (themePrefs.useImageColors)
            WallpaperColorSchemesSelector(
              imagePath: themePrefs.customBackgroundImagePath!,
              currentSeed: themePrefs.wallpaperSettings?.imageColorSeed,
              isDark: isDark,
              onSelect: (seedArgb) {
                notifier.updateTheme(
                  (p) => p.copyWith(
                    wallpaperSettings:
                        (p.wallpaperSettings ??
                                WallpaperSettings(
                                  imagePath:
                                      themePrefs.customBackgroundImagePath!,
                                ))
                            .copyWith(imageColorSeed: seedArgb),
                    useImageColors: true,
                  ),
                );
              },
            ),
          _WallpaperAdjustmentsSection(
            themePrefs: themePrefs,
            notifier: notifier,
          ),
        ],
      ],
    );
  }
}

class _WallpaperAdjustmentsSection extends StatelessWidget {
  final ThemePrefsState themePrefs;
  final ThemePrefsNotifier notifier;

  const _WallpaperAdjustmentsSection({
    required this.themePrefs,
    required this.notifier,
  });

  Future<void> _reprocess({
    required double blur,
    required double opacity,
    required double saturation,
    required double brightness,
  }) async {
    final path = themePrefs.customBackgroundImagePath;
    if (path == null) return;
    final result = await notifier.processBackgroundImage(
      path,
      blur,
      saturation,
      brightness,
    );
    notifier.updateTheme(
      (p) => p.copyWith(
        wallpaperSettings: WallpaperSettings(
          imagePath: path,
          processedPath: result?.processedPath ?? path,
          blur: blur,
          opacity: opacity,
          saturation: saturation,
          brightness: brightness,
          imageColorSeed:
              result?.imageColorSeed ?? p.wallpaperSettings?.imageColorSeed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ws = themePrefs.wallpaperSettings;
    final blur = (ws?.blur ?? 0.0).clamp(0.0, 25.0);
    final opacity = (ws?.opacity ?? themePrefs.backgroundImageOpacity).clamp(
      0.05,
      1.0,
    );
    final saturation = (ws?.saturation ?? 1.0).clamp(0.0, 2.0);
    final brightness = (ws?.brightness ?? 1.0).clamp(0.5, 1.5);

    return SettingsSection(
      title: 'Adjustments',
      children: [
        SettingsSliderTile(
          icon: Icons.opacity_rounded,
          title: 'Opacity',
          value: opacity,
          min: 0.05,
          max: 1.0,
          divisions: 19,
          label: '${(opacity * 100).round()}%',
          onChanged: (v) {
            final path = themePrefs.customBackgroundImagePath;
            if (path == null) return;
            notifier.updateTheme(
              (p) => p.copyWith(
                wallpaperSettings: (p.wallpaperSettings ??
                        WallpaperSettings(imagePath: path))
                    .copyWith(opacity: v),
              ),
            );
          },
        ),
        SettingsSliderTile(
          icon: Icons.blur_on_rounded,
          title: 'Blur',
          value: blur,
          min: 0.0,
          max: 25.0,
          divisions: 25,
          label: '${blur.round()}',
          onChanged: (v) => _reprocess(
            blur: v,
            opacity: opacity,
            saturation: saturation,
            brightness: brightness,
          ),
        ),
        SettingsSliderTile(
          icon: Icons.color_lens_rounded,
          title: 'Saturation',
          value: saturation,
          min: 0.0,
          max: 2.0,
          divisions: 20,
          label: '${saturation.toStringAsFixed(1)}x',
          onChanged: (v) => _reprocess(
            blur: blur,
            opacity: opacity,
            saturation: v,
            brightness: brightness,
          ),
        ),
        SettingsSliderTile(
          icon: Icons.light_mode_rounded,
          title: 'Brightness',
          value: brightness,
          min: 0.5,
          max: 1.5,
          divisions: 10,
          label: '${brightness.toStringAsFixed(1)}x',
          onChanged: (v) => _reprocess(
            blur: blur,
            opacity: opacity,
            saturation: saturation,
            brightness: v,
          ),
        ),
      ],
    );
  }
}
