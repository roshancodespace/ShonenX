import 'package:material_ui/material_ui.dart';
import 'package:shonenx/l10n/generated/app_localizations.dart';

class SettingsTopic {
  const SettingsTopic(
    this.title, {
    this.keywords = '',
    this.section,
    this.path,
    this.tab,
  });

  final String title;
  final String keywords;
  final String? section;
  final String? path;
  final int? tab;
}

enum SettingsAction { language, support }

class SettingsDestination {
  const SettingsDestination(
    this.title,
    this.subtitle,
    this.icon, {
    this.path,
    this.action,
    this.keywords = '',
    this.topics = const [],
  }) : assert((path != null) != (action != null));

  final String title;
  final String subtitle;
  final IconData icon;
  final String? path;
  final SettingsAction? action;
  final String keywords;
  final List<SettingsTopic> topics;

  String? location([SettingsTopic? topic]) {
    final destination = topic?.path ?? path;
    if (destination == null) return null;
    final query = {
      if (topic?.section case final section?) 'find': section,
      if (topic?.tab case final tab?) 'tab': '$tab',
    };
    return Uri(
      path: '/settings/$destination',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }
}

class SettingsCategory {
  const SettingsCategory(
    this.title,
    this.destinations, {
    this.advanced = false,
  });

  final String title;
  final List<SettingsDestination> destinations;
  final bool advanced;
}

List<SettingsCategory> settingsCatalogue(
  AppLocalizations l10n, {
  required bool android,
}) => [
  SettingsCategory(l10n.settingsGeneral, [
    SettingsDestination(
      l10n.settingsLanguage,
      l10n.settingsLanguageSubtitle,
      Icons.translate_rounded,
      action: SettingsAction.language,
      keywords: 'locale translation app language',
    ),
    SettingsDestination(
      l10n.settingsContent,
      l10n.settingsContentSubtitle,
      Icons.filter_alt_outlined,
      path: 'content',
      keywords: 'adult 18+ nsfw anime manga content filters',
    ),
    SettingsDestination(
      l10n.settingsNotifications,
      l10n.settingsNotificationsSubtitle,
      Icons.notifications_active_outlined,
      path: 'notifications',
      keywords: 'alerts reminder schedule airing inbox',
    ),
  ]),
  SettingsCategory(l10n.settingsAppearance, [
    SettingsDestination(
      l10n.settingsThemes,
      l10n.settingsAppearanceSubtitle,
      Icons.palette_outlined,
      path: 'theme',
      keywords: 'appearance dark light colors amoled theme',
      topics: [
        SettingsTopic(
          l10n.settingsThemeMode,
          keywords: 'dark mode light system',
          section: l10n.settingsMode,
        ),
        SettingsTopic(
          l10n.settingsEffects,
          keywords: 'gradients noise blur animations visual effects',
          tab: 1,
        ),
        SettingsTopic(
          l10n.settingsWallpaper,
          keywords: 'background art image opacity',
          tab: 2,
        ),
      ],
    ),
    SettingsDestination(
      l10n.settingsUi,
      l10n.settingsUiSubtitle,
      Icons.view_comfortable_outlined,
      path: 'ui',
      topics: [
        SettingsTopic(
          'Expressive UI Style',
          keywords: 'normal classic material animation',
          section: l10n.uiSettingsLayoutMotion,
        ),
        SettingsTopic(
          l10n.uiSettingsSizingTitle,
          keywords: 'font size scale roundness padding',
          section: l10n.uiSettingsLayoutMotion,
        ),
        SettingsTopic(
          l10n.uiSettingsCardStyleTitle,
          keywords: 'posters grid artwork',
          section: l10n.uiSettingsMediaCards,
        ),
        SettingsTopic(
          l10n.uiSettingsEpisodeViewTitle,
          keywords: 'episodes chapters view mode',
          section: l10n.uiSettingsEpisodeViewTitle,
        ),
        SettingsTopic(
          l10n.uiSettingsNavigationBar,
          keywords: 'shell bottom sidebar navigation layout',
          path: 'ui/shell',
        ),
      ],
    ),
    SettingsDestination(
      l10n.settingsHome,
      l10n.settingsHomeSubtitle,
      Icons.home_outlined,
      path: 'home',
      keywords: 'home feed add sections reorder watching reading trending',
    ),
  ]),
  SettingsCategory('${l10n.settingsPlayer} & ${l10n.settingsReader}', [
    SettingsDestination(
      l10n.settingsPlayer,
      l10n.settingsPlayerSubtitle,
      Icons.video_settings_outlined,
      path: 'player',
      topics: [
        SettingsTopic(
          l10n.playerDefaultVideoQuality,
          keywords: 'resolution 1080p 720p audio default language playback',
          section: l10n.playerPlaybackDefaultsSection,
        ),
        SettingsTopic(
          l10n.playerVideoEngineSection,
          keywords: 'mpv mediakit decoder hardware exoplayer',
          section: l10n.playerVideoEngineSection,
        ),
        SettingsTopic(
          l10n.playerAutoSwitchNextEpisode,
          keywords: 'autoplay auto next quick skip',
          section: l10n.playerAutoNextQuickSkipSection,
        ),
        SettingsTopic(
          l10n.playerSubtitleTranslation,
          keywords: 'translate captions srt font subtitle language',
          section: l10n.playerSubtitlesGesturesSection,
        ),
        const SettingsTopic(
          'Picture-in-Picture',
          keywords: 'pip floating player mini player',
          section: 'Picture-in-Picture',
        ),
        SettingsTopic(
          l10n.playerGestureArea,
          keywords: 'touch tap seek volume brightness',
          path: 'player/gestures',
        ),
      ],
    ),
    SettingsDestination(
      l10n.settingsReader,
      l10n.settingsReaderSubtitle,
      Icons.chrome_reader_mode_outlined,
      path: 'reader',
      topics: [
        SettingsTopic(
          l10n.readerBackgroundColor,
          keywords: 'reading background black white',
          section: l10n.settingsDisplay,
        ),
        SettingsTopic(
          l10n.readerTapToTurnPages,
          keywords: 'gestures page turn awake chapter transition',
          section: l10n.readerControlsBehavior,
        ),
        const SettingsTopic(
          'Page preloading',
          keywords: 'prefetch pages webtoon manga cache loading',
          section: 'Preload Pages',
        ),
      ],
    ),
  ]),
  SettingsCategory(l10n.settingsStorage, [
    SettingsDestination(
      l10n.settingsExtensions,
      l10n.settingsExtensionsSubtitle,
      Icons.extension_outlined,
      path: 'extensions',
      keywords: 'sources repositories repos install cloudstream aniyomi',
      topics: [
        const SettingsTopic(
          'Extension Tester',
          keywords: 'test sources categories search streams',
          path: 'extensions/test',
        ),
      ],
    ),
    SettingsDestination(
      l10n.settingsAddons,
      l10n.settingsAddonsSubtitle,
      Icons.dashboard_customize_outlined,
      path: 'addons',
      keywords: 'torrent engine torrentio jackett streaming addons',
    ),
    SettingsDestination(
      l10n.settingsDownloads,
      l10n.settingsDownloadsSubtitle,
      Icons.download_outlined,
      path: 'downloads',
      topics: [
        SettingsTopic(
          l10n.settingsLocation,
          keywords:
              'offline folder directory save path change download location',
          section: l10n.settingsStorage,
        ),
        SettingsTopic(
          l10n.downloadFileNameFormat,
          keywords: 'filename template rename naming organize',
          section: l10n.downloadOrganizationSection,
        ),
        SettingsTopic(
          l10n.downloadWifiOnly,
          keywords: 'wi fi wifi cellular mobile data 1dm network',
          section: l10n.downloadNetworkSection,
        ),
        SettingsTopic(
          l10n.downloadMaxQueue,
          keywords: 'simultaneous concurrent threads queue speed',
          section: l10n.downloadMaxQueue,
        ),
      ],
    ),
    SettingsDestination(
      l10n.settingsCache,
      l10n.settingsCacheSubtitle,
      Icons.storage_outlined,
      path: 'cache',
      keywords: 'disk space images thumbnails clear cache',
    ),
  ]),
  SettingsCategory(l10n.settingsDataSync, [
    SettingsDestination(
      l10n.settingsTracking,
      l10n.settingsTrackingSubtitle,
      Icons.sync_outlined,
      path: 'tracking',
      keywords: 'account login anilist myanimelist mal simkl trakt kitsu sync',
    ),
    SettingsDestination(
      l10n.settingsBackup,
      l10n.settingsBackupSubtitle,
      Icons.import_export_outlined,
      path: 'backup',
      keywords: 'restore backup export import transfer data',
      topics: [
        SettingsTopic(
          l10n.backupRestoreFromFile,
          keywords: 'import file migrate',
          section: l10n.backupRestoreSection,
        ),
        SettingsTopic(
          l10n.backupExportSection,
          keywords: 'save export backup history library',
          section: l10n.backupExportSection,
        ),
      ],
    ),
    SettingsDestination(
      l10n.settingsSecurity,
      l10n.settingsSecuritySubtitle,
      Icons.lock_outline_rounded,
      path: 'security',
      topics: [
        SettingsTopic(
          l10n.securityEnableAppLock,
          keywords: 'pin fingerprint face biometrics app lock',
          section: l10n.securityAppLockSection,
        ),
        SettingsTopic(
          l10n.securityIncognitoMode,
          keywords: 'privacy private hide history',
          section: l10n.securityPrivacySection,
        ),
        SettingsTopic(
          l10n.securityDohTitle,
          keywords: 'dns https resolver cloudflare',
          section: l10n.securityNetworkDnsSection,
        ),
      ],
    ),
    if (android)
      SettingsDestination(
        l10n.settingsPermissions,
        l10n.settingsPermissionsSubtitle,
        Icons.security_outlined,
        path: 'permissions',
        keywords: 'android battery alarms notifications storage',
      ),
    SettingsDestination(
      l10n.settingsDiscordRpc,
      l10n.settingsDiscordRpcSubtitle,
      Icons.discord,
      path: 'discord',
      keywords: 'discord presence activity integration',
    ),
  ]),
  SettingsCategory(l10n.settingsSupport, [
    SettingsDestination(
      l10n.settingsUpdates,
      l10n.settingsUpdatesSubtitle,
      Icons.system_update_outlined,
      path: 'updates',
      keywords: 'version upgrade release check update',
    ),
    SettingsDestination(
      l10n.settingsAbout,
      l10n.settingsAboutSubtitle,
      Icons.info_outline_rounded,
      path: 'about',
      keywords: 'version credits license github release',
    ),
    SettingsDestination(
      l10n.settingsSupportDevelopment,
      l10n.settingsSupportDevelopmentSubtitle,
      Icons.coffee_outlined,
      action: SettingsAction.support,
      keywords: 'donate support coffee',
    ),
  ]),
  SettingsCategory(l10n.settingsAdvanced, [
    SettingsDestination(
      l10n.settingsTroubleshoot,
      l10n.settingsTroubleshootSubtitle,
      Icons.auto_fix_high_outlined,
      path: 'troubleshoot',
      keywords: 'cleanup reset repair cache authentication mappings',
      topics: [
        SettingsTopic(
          l10n.troubleshootClearDataSelectiveTitle,
          keywords: 'clear data delete reset',
          section: l10n.troubleshootDataMgmtSection,
        ),
      ],
    ),
    SettingsDestination(
      l10n.settingsDebug,
      l10n.settingsDebugSubtitle,
      Icons.bug_report_outlined,
      path: 'debug',
      keywords: 'developer diagnostics test notifications',
      topics: const [
        SettingsTopic(
          'Subtitle Debug',
          keywords: 'subtitle rendering testing',
          path: 'debug/subtitles',
        ),
        SettingsTopic(
          'Tracker Bio Debug',
          keywords: 'profile markdown rendering',
          path: 'debug/tracker-bio',
        ),
        SettingsTopic(
          'Extension Framework Debug',
          keywords: 'runtime framework diagnostics',
          path: 'debug/extension-framework',
        ),
        SettingsTopic(
          'Remote Config Editor',
          keywords: 'developer configuration remote settings',
          path: 'remote_config_editor',
        ),
      ],
    ),
    SettingsDestination(
      l10n.settingsLogs,
      l10n.settingsLogsSubtitle,
      Icons.article_outlined,
      path: 'logs',
      keywords: 'developer logs errors export diagnostics',
    ),
  ], advanced: true),
];
