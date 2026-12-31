import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/player/domain/aniskip_prefs.dart';
import 'package:shonenx/features/player/presentation/widgets/better_player/better_player_settings.dart';
import 'package:shonenx/features/player/presentation/widgets/media_kit/media_kit_settings.dart';
import 'package:shonenx/features/player/providers/aniskip_prefs_provider.dart';
import 'package:shonenx/features/player/providers/mpv_engine_provider.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:shonenx/features/player/providers/player_layout_provider.dart';
import 'package:shonenx/features/player/presentation/widgets/player_layout_editor.dart';
import 'package:shonenx/features/player/presentation/widgets/keyboard_shortcuts_sheet.dart';
import 'package:shonenx/features/player/presentation/widgets/media_kit/enhancement_settings.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/features/settings/presentation/widgets/subtitle_settings_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/subtitle_translation_settings_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/models/video_server.dart';
import 'package:shonenx/core/utils/stream_cleaner.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';

import 'package:shonenx/shared/widgets/app_text_field.dart';

enum _PlayerSettingsCategory {
  playback,
  appearance,
  subtitles,
  enhancements,
  engine,
}

class PlayerSettingsScreen extends ConsumerStatefulWidget {
  const PlayerSettingsScreen({super.key}) : _category = null;
  const PlayerSettingsScreen._(this._category);

  final _PlayerSettingsCategory? _category;

  @override
  ConsumerState<PlayerSettingsScreen> createState() =>
      _PlayerSettingsScreenState();
}

class _PlayerSettingsScreenState extends ConsumerState<PlayerSettingsScreen> {
  MediaType? _scope;

  @override
  Widget build(BuildContext context) {
    final globalPrefs = ref.watch(playerPrefsProvider);
    final playerPrefs = globalPrefs.effectiveFor(_scope);
    final prefsNotifier = ref.read(playerPrefsProvider.notifier);

    final aniskipPrefs = ref.watch(aniskipPrefsProvider);
    final aniskipPrefsNotifier = ref.read(aniskipPrefsProvider.notifier);

    final cleanQuality = StreamCleaner.sanitizeDefaultQuality(
      playerPrefs.defaultQuality,
    );
    final strings = context.t;
    final category = widget._category;
    final categories = [
      (
        _PlayerSettingsCategory.playback,
        Icons.play_circle_outline,
        strings.player.playback,
        'Defaults, autoplay, skips and PiP',
      ),
      (
        _PlayerSettingsCategory.appearance,
        Icons.dashboard_customize_outlined,
        'Appearance & controls',
        'Layouts, gestures and shortcuts',
      ),
      (
        _PlayerSettingsCategory.subtitles,
        Icons.subtitles_outlined,
        'Audio & subtitles',
        'Subtitle style and translation',
      ),
      if (!Platform.isAndroid || playerPrefs.playerType == PlayerType.mediakit)
        (
          _PlayerSettingsCategory.enhancements,
          Icons.auto_awesome_outlined,
          'Enhancement',
          'Video scaling and audio processing',
        ),
      (
        _PlayerSettingsCategory.engine,
        Icons.memory_rounded,
        strings.player.videoEngineSection,
        'Decoding and advanced configuration',
      ),
    ];
    if (category == null) {
      return AppScaffold(
        title: strings.settings.player,
        body: ListView(
          children: [
            SettingsGroup(
              children: [
                for (final item in categories)
                  SettingsNavTile(
                    icon: item.$2,
                    title: item.$3,
                    subtitle: item.$4,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PlayerSettingsScreen._(item.$1),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    void updateProfile(String key, Object value, VoidCallback updateGlobal) {
      final scope = _scope;
      if (scope == null) {
        updateGlobal();
      } else {
        prefsNotifier.setProfileValue(scope, key, value);
      }
    }

    return AppScaffold(
      title: categories.firstWhere((item) => item.$1 == category).$3,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 50),
        children: [
          if (category == _PlayerSettingsCategory.appearance)
            SettingsSection(
              title: 'Appearance',
              children: [
                SettingsActionTile(
                  icon: Icons.dashboard_customize_outlined,
                  title: 'Player layout',
                  subtitle: ref.watch(
                    playerLayoutProvider.select((layout) => layout.name),
                  ),
                  onTap: () => PlayerLayoutEditor.show(context),
                ),
                SettingsNavTile(
                  icon: Icons.gesture_rounded,
                  title: strings.player.gestureArea,
                  onTap: () => context.pushSettingsPlayerGestures(),
                ),
                if (Platform.isWindows || Platform.isLinux || Platform.isMacOS)
                  SettingsNavTile(
                    icon: Icons.keyboard_alt_outlined,
                    title: strings.player.keyboardShortcuts,
                    onTap: () => KeyboardShortcutsSheet.show(context),
                  ),
              ],
            ),
          if (category == _PlayerSettingsCategory.enhancements)
            const EnhancementSettings(),
          if (category == _PlayerSettingsCategory.engine)
            SettingsSection(
              title: strings.player.videoEngineSection,
              children: [
                if (Platform.isAndroid)
                  SettingsDropdownTile<PlayerType>(
                    icon: Icons.play_circle_outline,
                    title: strings.player.videoEngineSection,
                    value: playerPrefs.playerType,
                    items: const [
                      DropdownMenuItem(
                        value: PlayerType.mediakit,
                        child: Text('MPV (MediaKit)'),
                      ),
                      DropdownMenuItem(
                        value: PlayerType.betterPlayer,
                        child: Text('Native (ExoPlayer)'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) prefsNotifier.changePlayer(value);
                    },
                  ),
                if (!Platform.isAndroid ||
                    playerPrefs.playerType == PlayerType.mediakit)
                  SettingsActionTile(
                    icon: Icons.tune_rounded,
                    title: 'MPV configuration',
                    onTap: () => AppSheet.show(
                      context: context,
                      title: 'MPV configuration',
                      child: const MediaKitAdvancedSettings(),
                    ),
                  )
                else
                  SettingsActionTile(
                    icon: Icons.tune_rounded,
                    title: strings.settings.advancedSettings,
                    onTap: () => AppSheet.show(
                      context: context,
                      title: strings.player.betterPlayerTitle,
                      child: const SingleChildScrollView(
                        child: BetterPlayerSettingsContent(),
                      ),
                    ),
                  ),
                if (Platform.isAndroid) const _AndroidMpvEngineStatusTile(),
              ],
            ),
          if (category == _PlayerSettingsCategory.playback)
            SettingsSection(
              title: strings.player.playbackDefaultsSection,
              children: [
                SettingsSwitchTile(
                  icon: Icons.bookmark_outline,
                  title: 'Remember per series',
                  subtitle: 'Keep track languages, quality and speed separate',
                  value: playerPrefs.rememberPerMedia,
                  onChanged: prefsNotifier.setRememberPerMedia,
                ),
                SettingsDropdownTile<String>(
                  icon: Icons.layers_outlined,
                  title: 'Apply defaults to',
                  value: _scope?.id ?? 'global',
                  items: [
                    const DropdownMenuItem(
                      value: 'global',
                      child: Text('All media'),
                    ),
                    for (final type in [
                      MediaType.ANIME,
                      MediaType.TV,
                      MediaType.MOVIE,
                    ])
                      DropdownMenuItem(
                        value: type.id,
                        child: Text(type.displayName),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null)
                      setState(
                        () => _scope = value == 'global'
                            ? null
                            : MediaType.fromId(value),
                      );
                  },
                ),
                if (_scope != null)
                  SettingsActionTile(
                    icon: Icons.restore,
                    title: 'Use global defaults',
                    subtitle: 'Reset overrides for this media type',
                    onTap: () => prefsNotifier.resetProfile(_scope!),
                  ),

                SettingsDropdownTile<ServerType>(
                  icon: Icons.translate_rounded,
                  title: strings.player.defaultServerType,
                  value: playerPrefs.defaultServerType,
                  items:
                      [
                            ServerType.sub,
                            ServerType.dub,
                            ServerType.raw,
                            ServerType.unknown,
                          ]
                          .map(
                            (t) => DropdownMenuItem(
                              value: t,
                              child: Text(
                                t == ServerType.unknown
                                    ? strings.player.serverAny
                                    : t.displayName,
                              ),
                            ),
                          )
                          .toList(),
                  onChanged: (val) {
                    if (val != null)
                      updateProfile(
                        'serverType',
                        val.name,
                        () => prefsNotifier.setDefaultServerType(val),
                      );
                  },
                ),
                SettingsDropdownTile<String>(
                  icon: Icons.high_quality_rounded,
                  title: strings.player.defaultVideoQuality,
                  value: cleanQuality,
                  items: [
                    ..._kQualityOptions.entries.map(
                      (e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ),
                    if (!_kQualityOptions.containsKey(cleanQuality))
                      DropdownMenuItem(
                        value: cleanQuality,
                        child: Text(cleanQuality),
                      ),
                    DropdownMenuItem(
                      value: '__custom__',
                      child: Text(strings.player.customOption),
                    ),
                  ],
                  onChanged: (val) {
                    if (val == '__custom__') {
                      _showCustomInputDialog(
                        context,
                        title: strings.player.customVideoQualityTitle,
                        hint: strings.player.customVideoQualityHint,
                        initialValue: cleanQuality,
                        onSubmitted: (q) {
                          final quality = StreamCleaner.sanitizeDefaultQuality(
                            q,
                          );
                          updateProfile(
                            'quality',
                            quality,
                            () => prefsNotifier.setDefaultQuality(quality),
                          );
                        },
                      );
                    } else if (val != null) {
                      final quality = StreamCleaner.sanitizeDefaultQuality(val);
                      updateProfile(
                        'quality',
                        quality,
                        () => prefsNotifier.setDefaultQuality(quality),
                      );
                    }
                  },
                ),
                SettingsDropdownTile<String>(
                  icon: Icons.audiotrack_rounded,
                  title: strings.player.defaultAudioLang,
                  value: playerPrefs.defaultAudioLang,
                  items: [
                    ..._kAudioLangOptions.entries.map(
                      (e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ),
                    if (!_kAudioLangOptions.containsKey(
                      playerPrefs.defaultAudioLang,
                    ))
                      DropdownMenuItem(
                        value: playerPrefs.defaultAudioLang,
                        child: Text(playerPrefs.defaultAudioLang.toUpperCase()),
                      ),
                    DropdownMenuItem(
                      value: '__custom__',
                      child: Text(strings.player.customOption),
                    ),
                  ],
                  onChanged: (val) {
                    if (val == '__custom__') {
                      _showCustomInputDialog(
                        context,
                        title: strings.player.customAudioLangTitle,
                        hint: strings.player.customAudioLangHint,
                        initialValue: playerPrefs.defaultAudioLang,
                        onSubmitted: (l) => updateProfile(
                          'audio',
                          l,
                          () => prefsNotifier.setDefaultAudioLang(l),
                        ),
                      );
                    } else if (val != null) {
                      updateProfile(
                        'audio',
                        val,
                        () => prefsNotifier.setDefaultAudioLang(val),
                      );
                    }
                  },
                ),
                SettingsDropdownTile<String>(
                  icon: Icons.subtitles_rounded,
                  title: strings.player.defaultSubtitleLang,
                  value: playerPrefs.defaultSubtitleLang,
                  items: [
                    ..._kSubtitleLangOptions.entries.map(
                      (e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ),
                    if (!_kSubtitleLangOptions.containsKey(
                      playerPrefs.defaultSubtitleLang,
                    ))
                      DropdownMenuItem(
                        value: playerPrefs.defaultSubtitleLang,
                        child: Text(
                          playerPrefs.defaultSubtitleLang.toUpperCase(),
                        ),
                      ),
                    DropdownMenuItem(
                      value: '__custom__',
                      child: Text(strings.player.customOption),
                    ),
                  ],
                  onChanged: (val) {
                    if (val == '__custom__') {
                      _showCustomInputDialog(
                        context,
                        title: strings.player.customSubtitleLangTitle,
                        hint: strings.player.customSubtitleLangHint,
                        initialValue: playerPrefs.defaultSubtitleLang,
                        onSubmitted: (l) => updateProfile(
                          'subtitle',
                          l,
                          () => prefsNotifier.setDefaultSubtitleLang(l),
                        ),
                      );
                    } else if (val != null) {
                      updateProfile(
                        'subtitle',
                        val,
                        () => prefsNotifier.setDefaultSubtitleLang(val),
                      );
                    }
                  },
                ),
                SettingsSwitchTile(
                  icon: Icons.skip_next_rounded,
                  title: strings.player.autoSwitchNextEpisode,
                  subtitle: strings.player.autoSwitchNextEpisodeSubtitle,
                  value: playerPrefs.autoNext,
                  onChanged: (val) => updateProfile(
                    'autoNext',
                    val,
                    () => prefsNotifier.setAutoNext(val),
                  ),
                ),
                SettingsSwitchTile(
                  icon: Icons.notifications_paused_rounded,
                  title: strings.player.pauseOnInactive,
                  subtitle: strings.player.pauseOnInactiveSubtitle,
                  value: playerPrefs.pauseOnInactive,
                  onChanged: (val) => prefsNotifier.setPauseOnInactive(val),
                ),
              ],
            ),
          if (category == _PlayerSettingsCategory.playback)
            SettingsSection(
              title: 'Aniskip',
              children: SkipType.values
                  .map(
                    (s) => SettingsDropdownTile(
                      icon: _icon(s),
                      title: _capitalize(s.name),
                      value: aniskipPrefs.mode(s),
                      items: SkipMode.values
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(_capitalize(m.name)),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          aniskipPrefsNotifier.setMode(s, value);
                        }
                      },
                    ),
                  )
                  .toList(),
            ),
          if (category == _PlayerSettingsCategory.playback)
            SettingsSection(
              title: strings.player.autoNextQuickSkipSection,
              children: [
                SettingsDropdownTile<int>(
                  icon: Icons.timer_outlined,
                  title: strings.player.nextEpisodePromptThreshold,
                  value:
                      [
                        30,
                        45,
                        60,
                        85,
                        90,
                        120,
                      ].contains(playerPrefs.nextEpisodeThreshold)
                      ? playerPrefs.nextEpisodeThreshold
                      : 85,
                  items: [30, 45, 60, 85, 90, 120]
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(
                            strings.player.secondsBeforeEnd(
                              seconds: s.toString(),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) prefsNotifier.setNextEpisodeThreshold(val);
                  },
                ),
                SettingsSwitchTile(
                  icon: Icons.fast_forward_rounded,
                  title: strings.player.showQuickSkip,
                  subtitle: strings.player.showQuickSkipSubtitle,
                  value: playerPrefs.showSkipButton,
                  onChanged: (val) => prefsNotifier.setShowSkipButton(val),
                ),
                if (playerPrefs.showSkipButton)
                  SettingsDropdownTile<int>(
                    icon: Icons.forward_10_rounded,
                    title: strings.player.quickSkipDuration,
                    value:
                        [
                          15,
                          30,
                          45,
                          60,
                          85,
                          90,
                          120,
                        ].contains(playerPrefs.skipDuration)
                        ? playerPrefs.skipDuration
                        : 85,
                    items: [15, 30, 45, 60, 85, 90, 120]
                        .map(
                          (s) =>
                              DropdownMenuItem(value: s, child: Text('+${s}s')),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) prefsNotifier.setSkipDuration(val);
                    },
                  ),
              ],
            ),
          if (category == _PlayerSettingsCategory.playback)
            SettingsSection(
              title: context.t.player.pipTitle,
              children: [
                SettingsDropdownTile<PipBehavior>(
                  icon: Icons.picture_in_picture_alt_rounded,
                  title: context.t.player.pipBehavior,
                  value: playerPrefs.pipBehavior,
                  items: [
                    DropdownMenuItem(
                      value: PipBehavior.both,
                      child: Text(context.t.settings.inAppOnExitSystemOnLeave),
                    ),
                    DropdownMenuItem(
                      value: PipBehavior.inAppOnExit,
                      child: Text(context.t.settings.inAppMiniPlayerOnExit),
                    ),
                    DropdownMenuItem(
                      value: PipBehavior.systemOnLeave,
                      child: Text(context.t.settings.systemPiPOnLeaveAndroid),
                    ),
                    DropdownMenuItem(
                      value: PipBehavior.disabled,
                      child: Text(context.t.common.disabled),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) prefsNotifier.setPipBehavior(val);
                  },
                ),
                if (playerPrefs.pipBehavior != PipBehavior.disabled)
                  SettingsDropdownTile<double>(
                    icon: Icons.subtitles_outlined,
                    title: context.t.settings.pipSubtitleScale,
                    value:
                        const [
                          0.5,
                          0.65,
                          0.75,
                          0.85,
                          1.0,
                        ].contains(playerPrefs.pipSubtitleScale)
                        ? playerPrefs.pipSubtitleScale
                        : 0.65,
                    items: const [0.5, 0.65, 0.75, 0.85, 1.0]
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text('${(s * 100).round()}%'),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) prefsNotifier.setPipSubtitleScale(val);
                    },
                  ),
              ],
            ),
          if (category == _PlayerSettingsCategory.subtitles)
            SettingsSection(
              title: strings.player.subtitlePreferences,
              children: [
                SettingsActionTile(
                  icon: Icons.subtitles_rounded,
                  title: strings.player.subtitlePreferences,
                  subtitle: strings.player.subtitlePreferencesSubtitle,
                  onTap: () {
                    AppSheet.showContent(
                      context: context,
                      useRootNavigator: false,
                      maxWidth: double.infinity,
                      builder: (context) => const SubtitleSettingsSheet(),
                    );
                  },
                ),
                SettingsActionTile(
                  icon: Icons.translate_rounded,
                  title: strings.player.subtitleTranslation,
                  subtitle: strings.player.subtitleTranslationSubtitle,
                  onTap: () {
                    SubtitleTranslationSettingsSheet.show(context);
                  },
                ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _showCustomInputDialog(
    BuildContext context, {
    required String title,
    required String hint,
    required String initialValue,
    required ValueChanged<String> onSubmitted,
  }) async {
    final controller = TextEditingController(text: initialValue);
    await AppDialog.show(
      context: context,
      title: title,
      maxWidth: 420,
      child: AppTextField(
        controller: controller,
        autofocus: true,
        decoration: InputDecoration(
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onSubmitted: (val) {
          final trimmed = val.trim();
          if (trimmed.isNotEmpty) {
            onSubmitted(trimmed);
            Navigator.of(context).pop();
          }
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.t.common.cancel),
        ),
        FilledButton(
          onPressed: () {
            final trimmed = controller.text.trim();
            if (trimmed.isNotEmpty) {
              onSubmitted(trimmed);
              Navigator.of(context).pop();
            }
          },
          child: Text(context.t.common.save),
        ),
      ],
    );
  }

  IconData _icon(SkipType type) {
    switch (type) {
      case SkipType.opening:
        return Icons.skip_next_outlined;
      case SkipType.ending:
        return Icons.skip_next_outlined;
      case SkipType.mixedOpening:
        return Icons.skip_next_outlined;
      case SkipType.mixedEnding:
        return Icons.skip_next_outlined;
      case SkipType.recap:
        return Icons.skip_next_outlined;
    }
  }

  String _capitalize(String str) {
    return str.replaceFirst(
      str.substring(0, 1),
      str.substring(0, 1).toUpperCase(),
    );
  }
}

const Map<String, String> _kQualityOptions = {
  'Auto': 'Auto',
  '4K': '4K',
  '1440p': '1440p',
  '1080p': '1080p',
  '720p': '720p',
  '480p': '480p',
  '360p': '360p',
  '240p': '240p',
};

const Map<String, String> _kAudioLangOptions = {
  'Auto': 'Auto',
  'eng': 'ENG',
  'jpn': 'JPN',
  'spa': 'SPA',
  'fre': 'FRE',
  'ger': 'GER',
  'por': 'POR',
  'ita': 'ITA',
  'rus': 'RUS',
  'ara': 'ARA',
  'hin': 'HIN',
  'ind': 'IND',
  'tur': 'TUR',
  'vie': 'VIE',
  'tha': 'THA',
  'chi': 'CHI',
  'kor': 'KOR',
};

const Map<String, String> _kSubtitleLangOptions = {
  'Off': 'OFF (Disabled)',
  'eng': 'ENG (English)',
  'en': 'ENG (English)',
  'spa': 'SPA (Spanish)',
  'es': 'SPA (Spanish)',
  'fre': 'FRE (French)',
  'fr': 'FRE (French)',
  'ger': 'GER (German)',
  'de': 'GER (German)',
  'por': 'POR (Portuguese)',
  'pt': 'POR (Portuguese)',
  'ita': 'ITA (Italian)',
  'it': 'ITA (Italian)',
  'rus': 'RUS (Russian)',
  'ru': 'RUS (Russian)',
  'ara': 'ARA (Arabic)',
  'ar': 'ARA (Arabic)',
  'hin': 'HIN (Hindi)',
  'hi': 'HIN (Hindi)',
  'ind': 'IND (Indonesian)',
  'id': 'IND (Indonesian)',
  'tur': 'TUR (Turkish)',
  'tr': 'TUR (Turkish)',
  'vie': 'VIE (Vietnamese)',
  'vi': 'VIE (Vietnamese)',
  'tha': 'THA (Thai)',
  'th': 'THA (Thai)',
  'pol': 'POL (Polish)',
  'pl': 'POL (Polish)',
  'chi': 'CHI (Chinese)',
  'zh': 'CHI (Chinese)',
  'yue': 'YUE (Cantonese)',
  'kor': 'KOR (Korean)',
  'ko': 'KOR (Korean)',
  'ja': 'JPN (Japanese)',
  'nl': 'DUT (Dutch)',
  'fil': 'TGL (Filipino)',
  'ms': 'MAY (Malay)',
  'sv': 'SWE (Swedish)',
  'uk': 'UKR (Ukrainian)',
  'ro': 'RON (Romanian)',
  'el': 'ELL (Greek)',
  'hu': 'HUN (Hungarian)',
  'cs': 'CES (Czech)',
  'da': 'DAN (Danish)',
  'fi': 'FIN (Finnish)',
  'no': 'NOR (Norwegian)',
  'he': 'HEB (Hebrew)',
  'bn': 'BEN (Bengali)',
  'ta': 'TAM (Tamil)',
  'te': 'TEL (Telugu)',
  'fa': 'FAS (Persian)',
  'ur': 'URD (Urdu)',
};

class _AndroidMpvEngineStatusTile extends ConsumerWidget {
  const _AndroidMpvEngineStatusTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mpvState = ref.watch(mpvEngineProvider);
    final notifier = ref.read(mpvEngineProvider.notifier);

    if (mpvState.isBundled) return const SizedBox.shrink();

    final String subtitle;
    switch (mpvState.status) {
      case MpvEngineStatus.checking:
        subtitle = 'Checking installed engine...';
      case MpvEngineStatus.notDownloaded:
        subtitle = 'Not downloaded • Required when using MediaKit';
      case MpvEngineStatus.downloading:
        final receivedMb = (mpvState.downloadedBytes / (1024 * 1024))
            .toStringAsFixed(1);
        final totalMb = mpvState.totalBytes > 0
            ? ' / ${(mpvState.totalBytes / (1024 * 1024)).toStringAsFixed(1)} MB'
            : ' MB';
        subtitle = 'Downloading... $receivedMb$totalMb';
      case MpvEngineStatus.extracting:
        subtitle = 'Extracting libmpv...';
      case MpvEngineStatus.ready:
        final sizeMb = mpvState.sizeBytes != null
            ? ' (${(mpvState.sizeBytes! / (1024 * 1024)).toStringAsFixed(1)} MB)'
            : '';
        subtitle = 'Downloaded and ready$sizeMb';
      case MpvEngineStatus.error:
        subtitle = mpvState.errorMessage ?? 'Download failed';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.memory_rounded, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.t.settings.mpvNativeEngine,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: mpvState.status == MpvEngineStatus.error
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (mpvState.status == MpvEngineStatus.notDownloaded ||
                  mpvState.status == MpvEngineStatus.error)
                FilledButton.tonalIcon(
                  onPressed: notifier.downloadEngine,
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(
                    mpvState.status == MpvEngineStatus.error
                        ? 'Retry'
                        : 'Download',
                  ),
                )
              else if (mpvState.status == MpvEngineStatus.ready)
                TextButton.icon(
                  onPressed: notifier.deleteEngine,
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: Text(context.t.common.delete),
                ),
            ],
          ),
          if (mpvState.status == MpvEngineStatus.downloading ||
              mpvState.status == MpvEngineStatus.extracting) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(value: mpvState.progress),
          ],
        ],
      ),
    );
  }
}
