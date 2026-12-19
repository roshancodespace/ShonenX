import 'package:shonenx/features/settings/presentation/definitions/settings_pages.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_list.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/shell/shell_customizer_screen.dart';
import 'package:shonenx/features/settings/presentation/discord_settings_screen.dart';
import 'package:shonenx/features/extensions/presentation/extensions_settings_screen.dart';
import 'package:shonenx/features/extensions/presentation/extension_tester_screen.dart';
import 'package:shonenx/core/remote_config/ui/remote_config_editor_screen.dart';
import 'package:shonenx/features/settings/presentation/addons_settings_screen.dart';
import 'package:shonenx/features/settings/presentation/home_settings_screen.dart';
import 'package:shonenx/features/settings/presentation/permissions_settings_screen.dart';
import 'package:shonenx/features/settings/presentation/gesture_customization_screen.dart';
import 'package:shonenx/features/settings/presentation/settings_screen.dart';
import 'package:shonenx/features/settings/presentation/theme_settings_screen.dart';
import 'package:shonenx/features/settings/presentation/tracking_settings_screen.dart';
import 'package:shonenx/features/settings/presentation/backup_settings_screen.dart';
import 'package:shonenx/features/settings/presentation/import_preview_screen.dart';
import 'package:shonenx/features/settings/presentation/debug_settings_screen.dart';
import 'package:shonenx/features/settings/presentation/extension_framework_debug_screen.dart';
import 'package:shonenx/features/notifications/presentation/notifications_settings_screen.dart';
import 'package:shonenx/features/settings/presentation/logs_screen.dart';
import 'package:shonenx/features/settings/presentation/about_screen.dart';
import 'package:shonenx/features/settings/presentation/security_settings_screen.dart';
import 'package:shonenx/features/settings/presentation/update_settings_screen.dart';
import 'package:shonenx/features/settings/presentation/troubleshoot_settings_screen.dart';
import 'package:shonenx/features/settings/presentation/subtitle_debug_screen.dart';
import 'package:shonenx/features/settings/presentation/tracker_bio_debug_screen.dart';
import 'package:shonenx/core/services/backup_service.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_search.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_workspace.dart';

ShellRoute settingsRoute() => ShellRoute(
  builder: (context, state, child) => SettingsWorkspace(child: child),
  routes: [
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
      routes: [
        for (final entry in settingsPages.entries)
          GoRoute(
            path: entry.key,
            builder: (_, state) => _settingsSearchPage(
              state,
              DefinedSettingsPage(definition: entry.value),
            ),
            routes: _settingsSubpages[entry.key] ?? [],
          ),
        for (final entry in _settingsPages.entries)
          GoRoute(
            path: entry.key,
            builder: (_, state) => _settingsSearchPage(state, entry.value),
          ),
        GoRoute(
          path: 'extensions',
          builder: (context, state) {
            final autoAddUrl = state.uri.queryParameters['autoAddUrl'];
            final autoAddType = state.uri.queryParameters['autoAddType'];
            final autoAddManager = state.uri.queryParameters['autoAddManager'];
            return ExtensionsSettingsScreen(
              autoAddUrl: autoAddUrl,
              autoAddType: autoAddType,
              autoAddManager: autoAddManager,
            );
          },
          routes: [
            GoRoute(
              path: 'test',
              builder: (context, state) => const ExtensionTesterScreen(),
            ),
          ],
        ),
        GoRoute(
          path: 'theme',
          builder: (context, state) => _settingsSearchPage(
            state,
            ThemeSettingsScreen(
              initialTab:
                  (int.tryParse(state.uri.queryParameters['tab'] ?? '') ?? 0)
                      .clamp(0, 2),
            ),
          ),
        ),
        GoRoute(
          path: 'backup',
          builder: (context, state) =>
              _settingsSearchPage(state, const BackupSettingsScreen()),
          routes: [
            GoRoute(
              path: 'preview',
              builder: (context, state) {
                final manifest = state.extra as BackupManifest;
                return ImportPreviewScreen(manifest: manifest);
              },
            ),
          ],
        ),
        GoRoute(
          path: 'debug',
          builder: (context, state) =>
              _settingsSearchPage(state, const DebugSettingsScreen()),
          routes: [
            GoRoute(
              path: 'subtitles',
              builder: (context, state) => const SubtitleDebugScreen(),
            ),
            GoRoute(
              path: 'tracker-bio',
              builder: (context, state) => const TrackerBioDebugScreen(),
            ),
            GoRoute(
              path: 'extension-framework',
              builder: (context, state) =>
                  const ExtensionFrameworkDebugScreen(),
            ),
          ],
        ),
        GoRoute(path: 'logs', builder: (context, state) => const LogsScreen()),
      ],
    ),
  ],
);

const _settingsPages = <String, Widget>{
  'permissions': PermissionsSettingsScreen(),
  'tracking': TrackingSettingsScreen(),
  'addons': AddonsSettingsScreen(),
  'troubleshoot': TroubleshootSettingsScreen(),
  'updates': UpdateSettingsScreen(),
  'about': AboutScreen(),
  'security': SecuritySettingsScreen(),
  'discord': DiscordSettingsScreen(),
  'notifications': NotificationsSettingsScreen(),
  'remote_config_editor': RemoteConfigEditorScreen(),
  'home': HomeSettingsScreen(),
};

final _settingsSubpages = {
  'player': [
    GoRoute(
      path: 'gestures',
      builder: (_, state) =>
          _settingsSearchPage(state, const GestureCustomizationScreen()),
    ),
  ],
  'ui': [
    GoRoute(path: 'shell', builder: (_, _) => const ShellCustomizerScreen()),
  ],
};

Widget _settingsSearchPage(GoRouterState state, Widget child) {
  final query = state.uri.queryParameters['find'];
  return query == null ? child : SettingsSearchSeed(query: query, child: child);
}
