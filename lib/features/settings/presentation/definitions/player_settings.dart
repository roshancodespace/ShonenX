import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/player/domain/aniskip_prefs.dart';
import 'package:shonenx/features/player/presentation/widgets/better_player/better_player_settings.dart';
import 'package:shonenx/features/player/presentation/widgets/media_kit/media_kit_settings.dart';
import 'package:shonenx/features/player/providers/aniskip_prefs_provider.dart';
import 'package:shonenx/features/player/providers/mpv_engine_provider.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/subtitle_settings_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/subtitle_translation_settings_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/models/video_server.dart';
import 'package:shonenx/core/utils/stream_cleaner.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';

import 'package:shonenx/shared/widgets/app_text_field.dart';

import 'package:shonenx/features/settings/presentation/widgets/settings_definition.dart';

final _player = SettingsSource(
  playerPrefsProvider,
  playerPrefsProvider.notifier,
);
final _aniskip = SettingsSource(
  aniskipPrefsProvider,
  aniskipPrefsProvider.notifier,
);
const _nextThresholds = [30, 45, 60, 85, 90, 120];
const _skipDurations = [15, ..._nextThresholds];
const _pipScales = [0.5, 0.65, 0.75, 0.85, 1.0];

final playerSettings = SettingsPageDefinition(
  title: (l10n) => l10n.settingsPlayer,
  sections: [
    SettingsSectionDefinition(
      id: 'playback-defaults',
      title: (l10n) => l10n.playerPlaybackDefaultsSection,
      settings: [
        SettingDefinition.select(
          id: 'player-server-type',
          title: (l10n) => l10n.playerDefaultServerType,
          icon: Icons.translate_rounded,
          binding: _player.bind(
            (p) => p.defaultServerType,
            (n, v) => n.setDefaultServerType(v),
          ),
          options: const [
            ServerType.sub,
            ServerType.dub,
            ServerType.raw,
            ServerType.unknown,
          ],
          optionLabel: (value, l10n) => value == ServerType.unknown
              ? l10n.playerServerAny
              : value.displayName,
        ),
        _customStringSetting(
          id: 'player-quality',
          title: (l10n) => l10n.playerDefaultVideoQuality,
          dialogTitle: (l10n) => l10n.playerCustomVideoQualityTitle,
          hint: (l10n) => l10n.playerCustomVideoQualityHint,
          icon: Icons.high_quality_rounded,
          options: _kQualityOptions,
          keywords: 'resolution 1080p 720p quality playback',
          normalize: StreamCleaner.sanitizeDefaultQuality,
          binding: _player.bind(
            (p) => p.defaultQuality,
            (n, v) => n.setDefaultQuality(v),
          ),
        ),
        _customStringSetting(
          id: 'player-audio-language',
          title: (l10n) => l10n.playerDefaultAudioLang,
          dialogTitle: (l10n) => l10n.playerCustomAudioLangTitle,
          hint: (l10n) => l10n.playerCustomAudioLangHint,
          icon: Icons.audiotrack_rounded,
          options: _kAudioLangOptions,
          binding: _player.bind(
            (p) => p.defaultAudioLang,
            (n, v) => n.setDefaultAudioLang(v),
          ),
        ),
        _customStringSetting(
          id: 'player-subtitle-language',
          title: (l10n) => l10n.playerDefaultSubtitleLang,
          dialogTitle: (l10n) => l10n.playerCustomSubtitleLangTitle,
          hint: (l10n) => l10n.playerCustomSubtitleLangHint,
          icon: Icons.subtitles_rounded,
          options: _kSubtitleLangOptions,
          binding: _player.bind(
            (p) => p.defaultSubtitleLang,
            (n, v) => n.setDefaultSubtitleLang(v),
          ),
        ),
        SettingDefinition.toggle(
          id: 'player-pause-inactive',
          title: (l10n) => l10n.playerPauseOnInactive,
          subtitle: (l10n) => l10n.playerPauseOnInactiveSubtitle,
          icon: Icons.notifications_paused_rounded,
          binding: _player.bind(
            (p) => p.pauseOnInactive,
            (n, v) => n.setPauseOnInactive(v),
          ),
        ),
      ],
    ),
    SettingsSectionDefinition(
      id: 'player-next-and-skip',
      title: (l10n) => l10n.playerAutoNextQuickSkipSection,
      settings: [
        SettingDefinition.toggle(
          id: 'player-auto-next',
          title: (l10n) => l10n.playerAutoSwitchNextEpisode,
          subtitle: (l10n) => l10n.playerAutoSwitchNextEpisodeSubtitle,
          icon: Icons.skip_next_rounded,
          keywords: 'autoplay',
          binding: _player.bind((p) => p.autoNext, (n, v) => n.setAutoNext(v)),
        ),
        SettingDefinition.select(
          id: 'player-next-threshold',
          title: (l10n) => l10n.playerNextEpisodePromptThreshold,
          icon: Icons.timer_outlined,
          binding: _player.bind(
            (p) => _nextThresholds.contains(p.nextEpisodeThreshold)
                ? p.nextEpisodeThreshold
                : 85,
            (n, v) => n.setNextEpisodeThreshold(v),
          ),
          options: _nextThresholds,
          optionLabel: (value, l10n) =>
              l10n.playerSecondsBeforeEnd(value.toString()),
        ),
        SettingDefinition.toggle(
          id: 'player-quick-skip',
          title: (l10n) => l10n.playerShowQuickSkip,
          subtitle: (l10n) => l10n.playerShowQuickSkipSubtitle,
          icon: Icons.fast_forward_rounded,
          binding: _player.bind(
            (p) => p.showSkipButton,
            (n, v) => n.setShowSkipButton(v),
          ),
        ),
        SettingDefinition.select(
          id: 'player-skip-duration',
          title: (l10n) => l10n.playerQuickSkipDuration,
          icon: Icons.forward_10_rounded,
          binding: _player.bind(
            (p) =>
                _skipDurations.contains(p.skipDuration) ? p.skipDuration : 85,
            (n, v) => n.setSkipDuration(v),
          ),
          options: _skipDurations,
          optionLabel: (value, _) => '+${value}s',
          visibleWhen: (ref) =>
              ref.watch(playerPrefsProvider.select((p) => p.showSkipButton)),
        ),
      ],
    ),
    SettingsSectionDefinition(
      id: 'player-pip',
      title: (_) => 'Picture-in-Picture',
      settings: [
        SettingDefinition.select(
          id: 'player-pip-behavior',
          title: (_) => 'PiP Behavior',
          icon: Icons.picture_in_picture_alt_rounded,
          keywords: 'picture in picture floating player mini player',
          binding: _player.bind(
            (p) => p.pipBehavior,
            (n, v) => n.setPipBehavior(v),
          ),
          options: const [
            PipBehavior.both,
            PipBehavior.inAppOnExit,
            PipBehavior.systemOnLeave,
            PipBehavior.disabled,
          ],
          optionLabel: (value, _) => switch (value) {
            PipBehavior.both => 'In-App on Exit + System on Leave',
            PipBehavior.inAppOnExit => 'In-App Mini Player on Exit',
            PipBehavior.systemOnLeave => 'System PiP on Leave (Android)',
            PipBehavior.disabled => 'Disabled',
          },
        ),
        SettingDefinition.select(
          id: 'player-pip-subtitle-scale',
          title: (_) => 'PiP Subtitle Scale',
          icon: Icons.subtitles_outlined,
          binding: _player.bind(
            (p) => _pipScales.contains(p.pipSubtitleScale)
                ? p.pipSubtitleScale
                : 0.65,
            (n, v) => n.setPipSubtitleScale(v),
          ),
          options: _pipScales,
          optionLabel: (value, _) => '${(value * 100).round()}%',
          visibleWhen: (ref) => ref.watch(
            playerPrefsProvider.select(
              (p) => p.pipBehavior != PipBehavior.disabled,
            ),
          ),
        ),
      ],
    ),
    SettingsSectionDefinition(
      id: 'player-subtitles-and-gestures',
      title: (l10n) => l10n.playerSubtitlesGesturesSection,
      settings: [
        SettingDefinition.action(
          id: 'player-subtitles',
          title: (l10n) => l10n.playerSubtitlePreferences,
          subtitle: (l10n) => l10n.playerSubtitlePreferencesSubtitle,
          icon: Icons.subtitles_rounded,
          onTap: (context, _) => AppSheet.showContent(
            context: context,
            useRootNavigator: false,
            maxWidth: double.infinity,
            builder: (_) => const SubtitleSettingsSheet(),
          ),
        ),
        SettingDefinition.action(
          id: 'player-subtitle-translation',
          title: (l10n) => l10n.playerSubtitleTranslation,
          subtitle: (l10n) => l10n.playerSubtitleTranslationSubtitle,
          icon: Icons.translate_rounded,
          keywords: 'translate captions srt font subtitle language',
          onTap: (context, _) => SubtitleTranslationSettingsSheet.show(context),
        ),
        SettingDefinition.action(
          id: 'player-gestures',
          title: (l10n) => l10n.playerGestureArea,
          subtitle: (l10n) => l10n.playerGestureAreaSubtitle,
          icon: Icons.gesture_rounded,
          keywords: 'touch tap seek volume brightness',
          subpage: 'player/gestures',
          onTap: (context, _) => context.pushSettingsPlayerGestures(),
        ),
      ],
    ),
    SettingsSectionDefinition(
      id: 'player-aniskip',
      title: (_) => 'AniSkip',
      advanced: true,
      settings: [
        for (final type in SkipType.values)
          SettingDefinition.select(
            id: 'player-aniskip-${type.name}',
            title: (_) => _capitalize(type.name),
            icon: Icons.skip_next_outlined,
            keywords: 'aniskip',
            binding: _aniskip.bind(
              (p) => p.mode(type),
              (n, v) => n.setMode(type, v),
            ),
            options: SkipMode.values,
            optionLabel: (value, _) => _capitalize(value.name),
          ),
      ],
    ),
    SettingsSectionDefinition(
      id: 'player-engine',
      title: (l10n) => l10n.playerVideoEngineSection,
      advanced: true,
      settings: [
        _engine(
          id: 'player-mediakit',
          type: PlayerType.mediakit,
          title: (l10n) => l10n.playerMediaKitTitle,
          subtitle: (l10n) => l10n.playerMediaKitSubtitle,
          settings: const MediaKitAdvancedSettings(),
          keywords: 'video engine mpv mediakit decoder hardware',
        ),
        if (Platform.isAndroid) ...[
          _engine(
            id: 'player-better-player',
            type: PlayerType.betterPlayer,
            title: (l10n) => l10n.playerBetterPlayerTitle,
            subtitle: (l10n) => l10n.playerBetterPlayerSubtitle,
            settings: const SingleChildScrollView(
              child: BetterPlayerSettingsContent(),
            ),
            keywords: 'video engine exoplayer decoder hardware',
          ),
          SettingDefinition(
            id: 'player-mpv',
            title: (_) => 'MPV Native Engine',
            visibleWhen: (ref) =>
                !ref.watch(mpvEngineProvider.select((p) => p.isBundled)),
            builder: (_, _, _) => const _AndroidMpvEngineStatusTile(),
          ),
        ],
      ],
    ),
  ],
);

SettingDefinition _engine({
  required String id,
  required PlayerType type,
  required SettingsLabel title,
  required SettingsLabel subtitle,
  required Widget settings,
  required String keywords,
}) => SettingDefinition(
  id: id,
  title: title,
  subtitle: subtitle,
  keywords: keywords,
  builder: (context, ref, label) => SettingsSelectionTile(
    title: label,
    subtitle: subtitle(context.l10n),
    isSelected: ref.watch(
      playerPrefsProvider.select((p) => p.playerType == type),
    ),
    onSelect: () => ref.read(playerPrefsProvider.notifier).changePlayer(type),
    customizeLabel: context.l10n.settingsAdvancedSettings,
    customizeIcon: Icons.settings_outlined,
    onCustomize: () => AppSheet.show(
      context: context,
      title: label,
      titleIcon: Icons.tune_rounded,
      child: settings,
    ),
  ),
);

SettingDefinition _customStringSetting({
  required String id,
  required SettingsLabel title,
  required SettingsLabel dialogTitle,
  required SettingsLabel hint,
  required IconData icon,
  required Map<String, String> options,
  required SettingBinding<String> binding,
  String Function(String)? normalize,
  String keywords = '',
}) => SettingDefinition(
  id: id,
  title: title,
  keywords: keywords,
  builder: (context, ref, label) {
    final storedValue = binding.watch(ref);
    final value = normalize?.call(storedValue) ?? storedValue;
    if (value != storedValue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) binding.write(ref, value);
      });
    }
    void setValue(String next) =>
        binding.write(ref, normalize?.call(next) ?? next);

    return SettingsDropdownTile<String>(
      icon: icon,
      title: label,
      value: value,
      items: [
        for (final entry in options.entries)
          DropdownMenuItem(value: entry.key, child: Text(entry.value)),
        if (!options.containsKey(value))
          DropdownMenuItem(value: value, child: Text(value.toUpperCase())),
        DropdownMenuItem(
          value: '__custom__',
          child: Text(context.l10n.playerCustomOption),
        ),
      ],
      onChanged: (next) {
        if (next == '__custom__') {
          _showCustomInputDialog(
            context,
            title: dialogTitle(context.l10n),
            hint: hint(context.l10n),
            initialValue: value,
            onSubmitted: setValue,
          );
        } else if (next != null) {
          setValue(next);
        }
      },
    );
  },
);

String _capitalize(String name) => name[0].toUpperCase() + name.substring(1);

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
        child: Text(context.l10n.commonCancel),
      ),
      FilledButton(
        onPressed: () {
          final trimmed = controller.text.trim();
          if (trimmed.isNotEmpty) {
            onSubmitted(trimmed);
            Navigator.of(context).pop();
          }
        },
        child: Text(context.l10n.commonSave),
      ),
    ],
  );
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
                      'MPV Native Engine',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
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
                  label: const Text('Delete'),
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
