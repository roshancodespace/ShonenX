import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';

void showAppearanceSheet(
  BuildContext context,
  WidgetRef ref,
  ThemePrefsNotifier themeNotifier,
  ThemePrefsState initialThemePrefs,
  ThemeData theme,
) {
  final l10n = context.l10n;
  AppBottomSheet.show(
    context: context,
    title: l10n.appearanceGlobalUiTitle,
    child: Consumer(
      builder: (_, r, __) {
        final currentPrefs = r.watch(themePrefsProvider);
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildGlobalUiPreview(
                context,
                theme,
                currentPrefs.uiRoundness,
                currentPrefs.fontScaleFactor,
                currentPrefs.uiScaleFactor,
              ),
              const SizedBox(height: 16),
              SettingsGroup(
                padding: EdgeInsets.zero,
                children: [
                  SettingsSliderTile(
                    title: l10n.appearanceBorderRoundness,
                    subtitle: l10n.appearanceBorderRoundnessSubtitle,
                    value: currentPrefs.uiRoundness,
                    min: 0.0,
                    max: 32.0,
                    divisions: 32,
                    label: currentPrefs.uiRoundness.toStringAsFixed(1),
                    icon: Icons.rounded_corner_outlined,
                    onChanged: (v) => themeNotifier.updateTheme(
                      (s) => s.copyWith(uiRoundness: v),
                    ),
                  ),
                  SettingsSliderTile(
                    title: l10n.appearanceFontScale,
                    subtitle: l10n.appearanceFontScaleSubtitle,
                    value: currentPrefs.fontScaleFactor,
                    min: 0.8,
                    max: 1.5,
                    divisions: 7,
                    label: '${(currentPrefs.fontScaleFactor * 100).toInt()}%',
                    icon: Icons.format_size_outlined,
                    onChanged: (v) => themeNotifier.updateTheme(
                      (s) => s.copyWith(fontScaleFactor: v),
                    ),
                  ),
                  SettingsSliderTile(
                    title: l10n.appearanceWidgetScale,
                    subtitle: l10n.appearanceWidgetScaleSubtitle,
                    value: currentPrefs.uiScaleFactor,
                    min: 0.8,
                    max: 1.5,
                    divisions: 7,
                    label: '${(currentPrefs.uiScaleFactor * 100).toInt()}%',
                    icon: Icons.aspect_ratio_outlined,
                    onChanged: (v) => themeNotifier.updateTheme(
                      (s) => s.copyWith(uiScaleFactor: v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Reset to defaults',
                icon: Icons.restart_alt_rounded,
                variant: AppButtonVariant.tonal,
                size: AppButtonSize.small,
                isExpanded: true,
                onPressed: () {
                  const defaults = ThemePrefsState();
                  themeNotifier.updateTheme(
                    (s) => s.copyWith(
                      uiRoundness: defaults.uiRoundness,
                      fontScaleFactor: defaults.fontScaleFactor,
                      uiScaleFactor: defaults.uiScaleFactor,
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    ),
  );
}

Widget _buildGlobalUiPreview(
  BuildContext context,
  ThemeData theme,
  double roundness,
  double fontScale,
  double uiScale,
) {
  final l10n = context.l10n;
  final cs = theme.colorScheme;
  return SizedBox(
    height: 112,
    width: double.infinity,
    child: Center(
      child: AnimatedScale(
        scale: uiScale,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: Builder(
          builder: (context) {
            final currentTextScale = MediaQuery.of(
              context,
            ).textScaler.scale(1.0);
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(currentTextScale / uiScale),
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                curve: Curves.easeOutCubic,
                width: 248,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(roundness),
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      curve: Curves.easeOutCubic,
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(
                          (roundness * 0.55).clamp(0.0, 21.0),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Aa',
                        style: TextStyle(
                          color: cs.onPrimaryContainer,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.appearancePrimaryText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14 * fontScale,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.appearanceSecondaryText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5 * fontScale,
                              fontWeight: FontWeight.w500,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}
