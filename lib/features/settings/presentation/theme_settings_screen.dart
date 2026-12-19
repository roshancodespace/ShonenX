import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_search.dart';
import 'package:shonenx/features/settings/presentation/definitions/theme_effects_settings.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_list.dart';
import 'package:shonenx/features/settings/presentation/widgets/theme_mode_colors_tab.dart';
import 'package:shonenx/features/settings/presentation/widgets/theme_wallpaper_tab.dart';
import 'package:shonenx/shared/providers/preset_provider.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';

class ThemeSettingsScreen extends ConsumerStatefulWidget {
  const ThemeSettingsScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  ConsumerState<ThemeSettingsScreen> createState() =>
      _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends ConsumerState<ThemeSettingsScreen>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(
    length: 3,
    initialIndex: widget.initialTab,
    vsync: this,
  );

  @override
  void didUpdateWidget(ThemeSettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _tabs.index = widget.initialTab;
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = [
      (
        l10n.settingsThemeModeColors,
        Icons.palette_outlined,
        const ThemeModeColorsTab(),
      ),
      (
        l10n.settingsEffects,
        Icons.auto_awesome_outlined,
        DefinedSettingsList(sections: themeEffectsSettings),
      ),
      (
        l10n.settingsWallpaper,
        Icons.wallpaper_outlined,
        const ThemeWallpaperTab(),
      ),
    ];
    final seed = SettingsSearchSeed.of(context);

    return AppScaffold(
      title: l10n.settingsThemes,
      actions: [
        AppIconButton(
          icon: const Icon(Icons.restart_alt_rounded),
          tooltip: l10n.settingsResetDefaults,
          onPressed: () => ConfirmationBottomSheet.show(
            context,
            title: l10n.settingsResetDefaults,
            message: l10n.settingsThemeResetMessage,
            confirmText: l10n.commonReset,
            cancelText: l10n.commonCancel,
            isDestructive: true,
            onConfirm: () {
              ref
                  .read(themePrefsProvider.notifier)
                  .updateTheme((_) => const ThemePrefsState());
              ref.read(presetProvider.notifier).clearActivePresetMark();
              AppSnackbar.success(context, l10n.settingsThemeResetSuccess);
            },
          ),
        ),
        const SizedBox(width: AppPageInsets.horizontal),
      ],
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compactTabs =
              constraints.maxWidth < 480 ||
              MediaQuery.textScalerOf(context).scale(14) > 17;
          return Column(
            children: [
              Padding(
                padding: AppPageInsets.sidesOf(
                  context,
                ).copyWith(top: 8, bottom: 8),
                child: ListenableBuilder(
                  listenable: _tabs,
                  builder: (context, _) => AppActionButtonGroup(
                    variant: AppActionGroupVariant.surface,
                    expandItems: true,
                    height: 44,
                    itemPadding: compactTabs
                        ? const EdgeInsets.symmetric(horizontal: 6)
                        : null,
                    items: [
                      for (final (index, (label, icon, _)) in tabs.indexed)
                        AppActionItem(
                          icon: icon,
                          label: compactTabs && index == 0
                              ? l10n.settingsThemes
                              : label,
                          tooltip: label,
                          isSelected: index == _tabs.index,
                          onTap: () => _tabs.animateTo(index),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabs,
                  children: [
                    for (final (index, (_, _, page)) in tabs.indexed)
                      SettingsSearchSeed(
                        query: index == widget.initialTab ? seed : '',
                        child: page,
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
