import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/core/shell/shell_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/appearance_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/card_style_picker.dart';
import 'package:shonenx/features/settings/presentation/widgets/episode_mode_picker.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_definition.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';

final _ui = SettingsSource(uiPrefsProvider, uiPrefsProvider.notifier);

final uiSettings = SettingsPageDefinition(
  title: (l10n) => l10n.settingsUi,
  sections: [
    SettingsSectionDefinition(
      id: 'ui-layout',
      title: (l10n) => l10n.uiSettingsLayoutMotion,
      settings: [
        SettingDefinition.toggle(
          id: 'ui-expressive',
          title: (_) => 'Expressive UI Style',
          icon: Icons.auto_awesome_rounded,
          binding: _ui.bind(
            (p) => p.isExpressive,
            (n, v) => n.setExpressiveStyle(v),
          ),
          keywords: 'normal classic material animation',
        ),
        SettingDefinition.action(
          id: 'ui-sizing',
          title: (l10n) => l10n.uiSettingsSizingTitle,
          subtitle: (l10n) => l10n.uiSettingsSizingSubtitle,
          icon: Icons.tune_rounded,
          keywords: 'font size scale roundness padding',
          onTap: (context, ref) => showAppearanceSheet(
            context,
            ref,
            ref.read(themePrefsProvider.notifier),
            ref.read(themePrefsProvider),
            Theme.of(context),
          ),
        ),
        SettingDefinition.toggle(
          id: 'ui-sheet-physics',
          title: (l10n) => l10n.uiSettingsSheetPhysicsTitle,
          subtitle: (l10n) => l10n.uiSettingsSheetPhysicsSubtitle,
          icon: Icons.animation_rounded,
          binding: _ui.bind(
            (p) => p.sheetPhysics,
            (n, v) => n.setSheetPhysics(v),
          ),
        ),
        SettingDefinition.toggle(
          id: 'ui-immersive',
          title: (_) => 'Immersive Mode',
          subtitle: (_) => 'Hide system bars or the window frame',
          icon: Icons.fullscreen_rounded,
          binding: _ui.bind(
            (p) => p.immersiveMode,
            (n, v) => n.updateImmersiveMode(v),
          ),
        ),
      ],
    ),
    SettingsSectionDefinition(
      id: 'ui-card-styles',
      title: (l10n) => l10n.uiSettingsMediaCards,
      settings: [
        SettingDefinition.action(
          id: 'ui-card-style',
          title: (l10n) => l10n.uiSettingsCardStyleTitle,
          icon: Icons.style_outlined,
          keywords: 'posters grid artwork',
          summary: (ref, _) =>
              ref.watch(uiPrefsProvider.select((p) => p.cardStyle.displayName)),
          onTap: (context, ref) => showCardStyleSheet(
            context,
            ref,
            ref.read(uiPrefsProvider.notifier),
            Theme.of(context),
          ),
        ),
        SettingDefinition.action(
          id: 'ui-watching-style',
          title: (l10n) => l10n.uiSettingsContinueWatchingTitle,
          icon: Icons.play_circle_outline_rounded,
          summary: (ref, _) => ref.watch(
            uiPrefsProvider.select((p) => p.continueWatchingStyle.displayName),
          ),
          onTap: (context, ref) => showContinueWatchingSheet(
            context,
            ref,
            ref.read(uiPrefsProvider.notifier),
            Theme.of(context),
          ),
        ),
        SettingDefinition.action(
          id: 'ui-reading-style',
          title: (l10n) => l10n.uiSettingsContinueReadingTitle,
          icon: Icons.menu_book_rounded,
          summary: (ref, _) => ref.watch(
            uiPrefsProvider.select((p) => p.continueReadingStyle.displayName),
          ),
          onTap: (context, ref) => showContinueReadingSheet(
            context,
            ref,
            ref.read(uiPrefsProvider.notifier),
            Theme.of(context),
          ),
        ),
      ],
    ),
    SettingsSectionDefinition(
      id: 'ui-content-navigation',
      title: (l10n) => l10n.uiSettingsNavigationBar,
      settings: [
        SettingDefinition.action(
          id: 'ui-episode-view',
          title: (l10n) => l10n.uiSettingsEpisodeViewTitle,
          icon: Icons.view_list_rounded,
          keywords: 'episodes chapters view mode',
          summary: (ref, _) => ref.watch(
            uiPrefsProvider.select((p) => p.episodeViewMode.displayName),
          ),
          onTap: (context, ref) => showEpisodeModeSheet(
            context,
            ref,
            ref.read(uiPrefsProvider.notifier),
            Theme.of(context),
          ),
        ),
        SettingDefinition.action(
          id: 'ui-shell',
          title: (_) => 'Shell Customizer',
          icon: Icons.dashboard_customize_rounded,
          keywords: 'shell bottom sidebar navigation bar layout',
          subpage: 'ui/shell',
          summary: (ref, _) => ref.watch(
            shellPrefsProvider.select(
              (p) => '${p.layoutMode.label} · ${p.style.label}',
            ),
          ),
          onTap: (context, _) => context.pushSettingsShellCustomizer(),
        ),
      ],
    ),
    SettingsSectionDefinition(
      id: 'ui-experimental',
      title: (l10n) => l10n.uiSettingsExperimental,
      advanced: true,
      settings: [
        SettingDefinition.toggle(
          id: 'ui-tv',
          title: (l10n) => l10n.uiSettingsExperimentalTvTitle,
          subtitle: (l10n) => l10n.uiSettingsExperimentalTvSubtitle,
          icon: Icons.tv_rounded,
          binding: _ui.bind((p) => p.useNewUi, (n, v) => n.setUseNewUi(v)),
        ),
      ],
    ),
  ],
);
