import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/models/app_theme_preset.dart';
import 'package:shonenx/shared/providers/preset_provider.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';

class PresetApplyDialog extends ConsumerStatefulWidget {
  final AppThemePreset preset;

  const PresetApplyDialog({super.key, required this.preset});

  static Future<bool?> show(BuildContext context, AppThemePreset preset) {
    return AppSheet.show<bool>(
      context: context,
      title: 'Apply "${preset.name}"',
      titleIcon: Icons.auto_awesome_rounded,
      child: PresetApplyDialog(preset: preset),
    );
  }

  @override
  ConsumerState<PresetApplyDialog> createState() => _PresetApplyDialogState();
}

class _PresetApplyDialogState extends ConsumerState<PresetApplyDialog> {
  late bool _applyTheme;
  late bool _applyWallpaper;
  late bool _applyCardStyles;
  late bool _applyShell;
  bool _isApplying = false;

  @override
  void initState() {
    super.initState();
    _applyTheme = true;
    _applyWallpaper = widget.preset.hasWallpaper;
    _applyCardStyles = true;
    _applyShell = widget.preset.shell != null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final ff = widget.preset.formFactor;
    final hasMismatch =
        (isWide && ff == PresetFormFactor.mobile) ||
        (!isWide && ff == PresetFormFactor.desktop);

    final scope = PresetApplyScope(
      theme: _applyTheme,
      wallpaper: _applyWallpaper,
      cardStyles: _applyCardStyles,
      shell: _applyShell && widget.preset.shell != null,
    );

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'by ${widget.preset.author}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              AppChip(
                label: ff.label,
                icon: switch (ff) {
                  PresetFormFactor.mobile => Icons.smartphone_rounded,
                  PresetFormFactor.desktop => Icons.desktop_windows_rounded,
                  PresetFormFactor.both => Icons.devices_rounded,
                },
                showBorder: false,
              ),
            ],
          ),
          if (widget.preset.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              widget.preset.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
          if (hasMismatch) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cs.tertiaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: cs.onTertiaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Designed for ${ff.label}. You can still apply only Theme or Card Styles.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onTertiaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 6),
          SettingsSection(
            title: context.t.settings.choosePartsToApply,
            children: [
              SettingsSwitchTile(
                icon: Icons.palette_outlined,
                title: context.t.settings.themeColors,
                subtitle: context.t.settings.modeSchemeGradientsNoiseRoundness,
                value: _applyTheme,
                onChanged: (v) => setState(() => _applyTheme = v),
              ),
              SettingsSwitchTile(
                icon: Icons.wallpaper_rounded,
                title: context.t.settings.backgroundWallpaper,
                subtitle: widget.preset.hasWallpaper
                    ? 'Apply preset wallpaper & blur/opacity processing'
                    : 'No wallpaper in preset (enabling clears current wallpaper)',
                value: _applyWallpaper,
                onChanged: (v) => setState(() => _applyWallpaper = v),
              ),
              SettingsSwitchTile(
                icon: Icons.style_outlined,
                title: context.t.settings.cardListStyles,
                subtitle: context.t.settings.mediaCardsContinueWatchingEpisode,
                value: _applyCardStyles,
                onChanged: (v) => setState(() => _applyCardStyles = v),
              ),
              SettingsSwitchTile(
                icon: Icons.dashboard_customize_outlined,
                title: context.t.settings.appShell,
                subtitle: widget.preset.shell != null
                    ? '${widget.preset.shell!.layoutMode.label} • ${widget.preset.shell!.style.label}'
                    : 'Not included in this preset',
                value: _applyShell && widget.preset.shell != null,
                onChanged: widget.preset.shell != null
                    ? (v) => setState(() => _applyShell = v)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppButton(
                label: context.t.common.cancel,
                variant: AppButtonVariant.text,
                onPressed: _isApplying
                    ? null
                    : () => Navigator.pop(context, false),
              ),
              const SizedBox(width: 8),
              AppButton(
                label: context.t.settings.applySelected,
                icon: Icons.check_rounded,
                isLoading: _isApplying,
                onPressed: (!scope.anySelected || _isApplying)
                    ? null
                    : () async {
                        setState(() => _isApplying = true);
                        try {
                          await ref
                              .read(presetProvider.notifier)
                              .applyPreset(widget.preset, scope: scope);
                          if (context.mounted) Navigator.pop(context, true);
                        } catch (e) {
                          if (context.mounted) {
                            setState(() => _isApplying = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed to apply preset: $e'),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        }
                      },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
