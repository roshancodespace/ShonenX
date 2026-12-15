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
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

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

class _WallpaperAdjustmentsSection extends StatefulWidget {
  final ThemePrefsState themePrefs;
  final ThemePrefsNotifier notifier;

  const _WallpaperAdjustmentsSection({
    required this.themePrefs,
    required this.notifier,
  });

  @override
  State<_WallpaperAdjustmentsSection> createState() =>
      _WallpaperAdjustmentsSectionState();
}

class _WallpaperAdjustmentsSectionState
    extends State<_WallpaperAdjustmentsSection> {
  late double _blur;
  late double _opacity;
  late double _saturation;
  late double _brightness;
  bool _processing = false;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _syncFromPrefs();
  }

  @override
  void didUpdateWidget(covariant _WallpaperAdjustmentsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.themePrefs.wallpaperSettings !=
        widget.themePrefs.wallpaperSettings) {
      _syncFromPrefs();
    }
  }

  void _syncFromPrefs() {
    final ws = widget.themePrefs.wallpaperSettings;
    _blur = (ws?.blur ?? 0.0).clamp(0.0, 25.0);
    _opacity = (ws?.opacity ?? widget.themePrefs.backgroundImageOpacity).clamp(
      0.05,
      1.0,
    );
    _saturation = (ws?.saturation ?? 1.0).clamp(0.0, 2.0);
    _brightness = (ws?.brightness ?? 1.0).clamp(0.5, 1.5);
  }

  void _commitOpacity(double opacity) {
    final path = widget.themePrefs.customBackgroundImagePath;
    if (path == null) return;
    widget.notifier.updateTheme(
      (p) => p.copyWith(
        wallpaperSettings:
            (p.wallpaperSettings ?? WallpaperSettings(imagePath: path))
                .copyWith(opacity: opacity),
      ),
    );
  }

  Future<void> _reprocess() async {
    final path = widget.themePrefs.customBackgroundImagePath;
    if (path == null) return;
    final requestId = ++_requestId;
    final blur = _blur;
    final opacity = _opacity;
    final saturation = _saturation;
    final brightness = _brightness;
    setState(() => _processing = true);
    try {
      final result = await widget.notifier.processBackgroundImage(
        path,
        blur,
        saturation,
        brightness,
      );
      if (!mounted || requestId != _requestId) return;
      widget.notifier.updateTheme(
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
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() => _processing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: 'Adjustments',
      children: [
        if (_processing)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: AppProgressIndicator(type: AppProgressType.linear),
          ),
        SettingsSliderTile(
          icon: Icons.opacity_rounded,
          title: 'Opacity',
          value: _opacity,
          min: 0.05,
          max: 1.0,
          divisions: 19,
          label: '${(_opacity * 100).round()}%',
          onChanged: (v) => setState(() => _opacity = v),
          onChangeEnd: _commitOpacity,
        ),
        SettingsSliderTile(
          icon: Icons.blur_on_rounded,
          title: 'Blur',
          value: _blur,
          min: 0.0,
          max: 25.0,
          divisions: 25,
          label: '${_blur.round()}',
          onChanged: (v) => setState(() => _blur = v),
          onChangeEnd: (_) => _reprocess(),
        ),
        SettingsSliderTile(
          icon: Icons.color_lens_rounded,
          title: 'Saturation',
          value: _saturation,
          min: 0.0,
          max: 2.0,
          divisions: 20,
          label: '${_saturation.toStringAsFixed(1)}x',
          onChanged: (v) => setState(() => _saturation = v),
          onChangeEnd: (_) => _reprocess(),
        ),
        SettingsSliderTile(
          icon: Icons.light_mode_rounded,
          title: 'Brightness',
          value: _brightness,
          min: 0.5,
          max: 1.5,
          divisions: 10,
          label: '${_brightness.toStringAsFixed(1)}x',
          onChanged: (v) => setState(() => _brightness = v),
          onChangeEnd: (_) => _reprocess(),
        ),
      ],
    );
  }
}
