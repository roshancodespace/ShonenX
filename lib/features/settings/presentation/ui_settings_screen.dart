import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/appearance_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/card_style_picker.dart';
import 'package:shonenx/features/settings/presentation/widgets/episode_mode_picker.dart';
import 'package:shonenx/core/shell/shell_prefs_provider.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';

class UiSettingsScreen extends ConsumerWidget {
  const UiSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final prefs = ref.watch(uiPrefsProvider);
    final notifier = ref.read(uiPrefsProvider.notifier);

    final themePrefs = ref.watch(themePrefsProvider);
    final themeNotifier = ref.read(themePrefsProvider.notifier);

    return AppScaffold(
      title: context.l10n.settingsUi,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 50),
        children: [
          SettingsSection(
            title: l10n.uiSettingsExperimental,
            child: SettingsChoiceTile<bool>(
              icon: Icons.tv_rounded,
              title: l10n.uiSettingsExperimentalTvTitle,
              subtitle: l10n.uiSettingsExperimentalTvSubtitle,
              value: prefs.useNewUi,
              segments: const [
                ButtonSegment<bool>(value: false, label: Text('Normal')),
                ButtonSegment<bool>(value: true, label: Text('TV Mode')),
              ],
              onChanged: notifier.setUseNewUi,
            ),
          ),

          SettingsSection(
            title: l10n.uiSettingsLayoutMotion,
            subtitle: l10n.uiSettingsLayoutMotionSubtitle,
            children: [
              SettingsChoiceTile<SettingsStyle>(
                title: 'UI Style',
                value: prefs.settingsStyle,
                segments: SettingsStyle.values
                    .map(
                      (s) => ButtonSegment<SettingsStyle>(
                        value: s,
                        label: Text(s.displayName),
                      ),
                    )
                    .toList(),
                onChanged: notifier.updateSettingsStyle,
              ),
              SettingsActionTile(
                icon: Icons.tune_rounded,
                title: l10n.uiSettingsSizingTitle,
                subtitle: l10n.uiSettingsSizingSubtitle,
                onTap: () => showAppearanceSheet(
                  context,
                  ref,
                  themeNotifier,
                  themePrefs,
                  theme,
                ),
              ),
              SettingsChoiceTile<bool>(
                title: l10n.uiSettingsSheetPhysicsTitle,
                subtitle: l10n.uiSettingsSheetPhysicsSubtitle,
                value: prefs.sheetPhysics,
                segments: [
                  ButtonSegment<bool>(
                    value: true,
                    label: Text(l10n.uiSettingsSheetPhysicsHammer),
                  ),
                  ButtonSegment<bool>(
                    value: false,
                    label: Text(l10n.uiSettingsSheetPhysicsSlideUp),
                  ),
                ],
                onChanged: notifier.setSheetPhysics,
              ),
              SettingsChoiceTile<bool>(
                icon: Icons.fullscreen_rounded,
                title: 'Immersive Mode',
                subtitle: 'Hide system bars or window frame across the app',
                value: prefs.immersiveMode,
                segments: const [
                  ButtonSegment<bool>(value: false, label: Text('Edge-to-Edge')),
                  ButtonSegment<bool>(value: true, label: Text('Immersive')),
                ],
                onChanged: notifier.updateImmersiveMode,
              ),
            ],
          ),

          SettingsSection(
            title: l10n.uiSettingsMediaCards,
            children: [
              SettingsActionTile(
                icon: Icons.style_outlined,
                title: l10n.uiSettingsCardStyleTitle,
                subtitle: l10n.uiSettingsCardStyleSubtitle,
                trailing: SettingsValueChip(label: prefs.cardStyle.displayName),
                onTap: () => showCardStyleSheet(context, ref, notifier, theme),
              ),
              SettingsActionTile(
                icon: Icons.play_circle_outline_rounded,
                title: l10n.uiSettingsContinueWatchingTitle,
                subtitle: l10n.uiSettingsContinueWatchingSubtitle,
                trailing: SettingsValueChip(
                  label: prefs.continueWatchingStyle.displayName,
                ),
                onTap: () =>
                    showContinueWatchingSheet(context, ref, notifier, theme),
              ),
              SettingsActionTile(
                icon: Icons.menu_book_rounded,
                title: l10n.uiSettingsContinueReadingTitle,
                subtitle: l10n.uiSettingsContinueReadingSubtitle,
                trailing: SettingsValueChip(
                  label: prefs.continueReadingStyle.displayName,
                ),
                onTap: () =>
                    showContinueReadingSheet(context, ref, notifier, theme),
              ),
            ],
          ),

          SettingsSection(
            title: l10n.uiSettingsEpisodes,
            child: SettingsActionTile(
              icon: Icons.view_list_rounded,
              title: l10n.uiSettingsEpisodeViewTitle,
              subtitle: l10n.uiSettingsEpisodeViewSubtitle,
              trailing: SettingsValueChip(
                label: prefs.episodeViewMode.displayName,
              ),
              onTap: () => showEpisodeModeSheet(context, ref, notifier, theme),
            ),
          ),

          SettingsSection(
            title: l10n.uiSettingsNavigationBar,
            child: SettingsActionTile(
              icon: Icons.dashboard_customize_rounded,
              title: 'Shell Customizer',
              subtitle: 'Customize layout, style, bars & blocks',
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
