import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/appearance_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/card_style_picker.dart';
import 'package:shonenx/features/settings/presentation/widgets/episode_mode_picker.dart';
import 'package:shonenx/core/shell/shell_prefs_provider.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

class UiSettingsScreen extends ConsumerWidget {
  const UiSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final theme = Theme.of(context);

    final prefs = ref.watch(uiPrefsProvider);
    final notifier = ref.read(uiPrefsProvider.notifier);

    final themePrefs = ref.watch(themePrefsProvider);
    final themeNotifier = ref.read(themePrefsProvider.notifier);

    return AppScaffold(
      title: context.t.settings.ui,
      body: ListView(
        padding: EdgeInsets.only(bottom: AppPageInsets.bottomOf(context)),
        children: [
          SettingsSection(
            title: t.ui.settingsExperimental,
            child: SettingsSwitchTile(
              icon: Icons.tv_rounded,
              title: t.ui.settingsExperimentalTvTitle,
              subtitle: t.ui.settingsExperimentalTvSubtitle,
              value: prefs.useNewUi,
              onChanged: notifier.setUseNewUi,
            ),
          ),

          SettingsSection(
            title: t.ui.settingsLayoutMotion,
            subtitle: t.ui.settingsLayoutMotionSubtitle,
            children: [
              SettingsSwitchTile(
                icon: Icons.auto_awesome_rounded,
                title: context.t.settings.expressiveUiStyle,
                subtitle: 'Current: ${prefs.settingsStyle.displayName}',
                value: prefs.isExpressive,
                onChanged: notifier.setExpressiveStyle,
              ),
              SettingsActionTile(
                icon: Icons.tune_rounded,
                title: t.ui.settingsSizingTitle,
                subtitle: t.ui.settingsSizingSubtitle,
                onTap: () => showAppearanceSheet(
                  context,
                  ref,
                  themeNotifier,
                  themePrefs,
                  theme,
                ),
              ),
              SettingsSwitchTile(
                icon: Icons.animation_rounded,
                title: t.ui.settingsSheetPhysicsTitle,
                subtitle:
                    '${t.ui.settingsSheetPhysicsSubtitle} (${prefs.sheetPhysics ? t.ui.settingsSheetPhysicsHammer : t.ui.settingsSheetPhysicsSlideUp})',
                value: prefs.sheetPhysics,
                onChanged: notifier.setSheetPhysics,
              ),
              SettingsSwitchTile(
                icon: Icons.fullscreen_rounded,
                title: context.t.settings.immersiveMode,
                subtitle: context.t.settings.hideSystemBarsWindowFrame,
                value: prefs.immersiveMode,
                onChanged: notifier.updateImmersiveMode,
              ),
            ],
          ),

          SettingsSection(
            title: t.ui.settingsMediaCards,
            children: [
              SettingsActionTile(
                icon: Icons.style_outlined,
                title: t.ui.settingsCardStyleTitle,
                subtitle: t.ui.settingsCardStyleSubtitle,
                trailing: SettingsValueChip(label: prefs.cardStyle.displayName),
                onTap: () => showCardStyleSheet(context, ref, notifier, theme),
              ),
              SettingsActionTile(
                icon: Icons.play_circle_outline_rounded,
                title: t.ui.settingsContinueWatchingTitle,
                subtitle: t.ui.settingsContinueWatchingSubtitle,
                trailing: SettingsValueChip(
                  label: prefs.continueWatchingStyle.displayName,
                ),
                onTap: () =>
                    showContinueWatchingSheet(context, ref, notifier, theme),
              ),
              SettingsActionTile(
                icon: Icons.menu_book_rounded,
                title: t.ui.settingsContinueReadingTitle,
                subtitle: t.ui.settingsContinueReadingSubtitle,
                trailing: SettingsValueChip(
                  label: prefs.continueReadingStyle.displayName,
                ),
                onTap: () =>
                    showContinueReadingSheet(context, ref, notifier, theme),
              ),
            ],
          ),

          SettingsSection(
            title: t.ui.settingsEpisodes,
            child: SettingsActionTile(
              icon: Icons.view_list_rounded,
              title: t.ui.settingsEpisodeViewTitle,
              subtitle: t.ui.settingsEpisodeViewSubtitle,
              trailing: SettingsValueChip(
                label: prefs.episodeViewMode.displayName,
              ),
              onTap: () => showEpisodeModeSheet(context, ref, notifier, theme),
            ),
          ),

          SettingsSection(
            title: t.ui.settingsNavigationBar,
            child: SettingsActionTile(
              icon: Icons.dashboard_customize_rounded,
              title: context.t.settings.shellCustomizer,
              subtitle: context.t.settings.customizeLayoutStyleBarsBlocks,
              trailing: SettingsValueChip(
                label:
                    '${ref.watch(shellPrefsProvider.select((p) => p.layoutMode.label))} • ${ref.watch(shellPrefsProvider.select((p) => p.style.label))}',
              ),
              onTap: () => context.pushSettingsShellCustomizer(),
            ),
          ),
        ],
      ),
    );
  }
}
