import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/features/player/domain/aniskip_prefs.dart';
import 'package:shonenx/features/player/domain/gesture_prefs.dart';
import 'package:shonenx/features/player/presentation/widgets/media_kit/media_kit_settings.dart';
import 'package:shonenx/features/player/providers/aniskip_prefs_provider.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/gesture_settings_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/subtitle_settings_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/subtitle_translation_settings_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/models/video_server.dart';
import 'package:shonenx/core/utils/stream_cleaner.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';

class PlayerSettingsScreen extends ConsumerWidget {
  const PlayerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerPrefs = ref.watch(playerPrefsProvider);
    final prefsNotifier = ref.read(playerPrefsProvider.notifier);

    final aniskipPrefs = ref.watch(aniskipPrefsProvider);
    final aniskipPrefsNotifier = ref.read(aniskipPrefsProvider.notifier);

    final cleanQuality = StreamCleaner.sanitizeDefaultQuality(
      playerPrefs.defaultQuality,
    );
    if (cleanQuality != playerPrefs.defaultQuality) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        prefsNotifier.setDefaultQuality(cleanQuality);
      });
    }

    final l10n = context.l10n;

    return AppScaffold(
      title: l10n.settingsPlayer,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 50),
        children: [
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
          SettingsSection(
            title: l10n.playerVideoEngineSection,
            children: [
              SettingsSelectionTile(
                title: l10n.playerMediaKitTitle,
                subtitle: l10n.playerMediaKitSubtitle,
                isSelected: playerPrefs.playerType == PlayerType.mediakit,
                onSelect: () => prefsNotifier.changePlayer(PlayerType.mediakit),
                customizeLabel: l10n.settingsAdvancedSettings,
                customizeIcon: Icons.settings_outlined,
                onCustomize: () {
                  AppBottomSheet.show(
                    context: context,
                    title: l10n.playerMediaKitTitle,
                    titleIcon: Icons.tune_rounded,
                    child: const MediaKitAdvancedSettings(),
                  );
                },
              ),
              if (Platform.isAndroid)
                SettingsSelectionTile(
                  title: l10n.playerBetterPlayerTitle,
                  subtitle: l10n.playerBetterPlayerSubtitle,
                  isSelected: playerPrefs.playerType == PlayerType.betterPlayer,
                  onSelect: () =>
                      prefsNotifier.changePlayer(PlayerType.betterPlayer),
                ),
            ],
          ),
          SettingsSection(
            title: l10n.playerPlaybackDefaultsSection,
            children: [
              SettingsDropdownTile<ServerType>(
                icon: Icons.translate_rounded,
                title: l10n.playerDefaultServerType,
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
                                  ? l10n.playerServerAny
                                  : t.displayName,
                            ),
                          ),
                        )
                        .toList(),
                onChanged: (val) {
                  if (val != null) prefsNotifier.setDefaultServerType(val);
                },
              ),
              SettingsDropdownTile<String>(
                icon: Icons.high_quality_rounded,
                title: l10n.playerDefaultVideoQuality,
                value: cleanQuality,
                items: [
                  ..._kQualityOptions.entries.map(
                    (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ),
                  if (!_kQualityOptions.containsKey(cleanQuality))
                    DropdownMenuItem(
                      value: cleanQuality,
                      child: Text(cleanQuality),
                    ),
                  DropdownMenuItem(
                    value: '__custom__',
                    child: Text(l10n.playerCustomOption),
                  ),
                ],
                onChanged: (val) {
                  if (val == '__custom__') {
                    _showCustomInputDialog(
                      context,
                      title: l10n.playerCustomVideoQualityTitle,
                      hint: l10n.playerCustomVideoQualityHint,
                      initialValue: cleanQuality,
                      onSubmitted: (q) => prefsNotifier.setDefaultQuality(
                        StreamCleaner.sanitizeDefaultQuality(q),
                      ),
                    );
                  } else if (val != null) {
                    prefsNotifier.setDefaultQuality(
                      StreamCleaner.sanitizeDefaultQuality(val),
                    );
                  }
                },
              ),
              SettingsDropdownTile<String>(
                icon: Icons.audiotrack_rounded,
                title: l10n.playerDefaultAudioLang,
                value: playerPrefs.defaultAudioLang,
                items: [
                  ..._kAudioLangOptions.entries.map(
                    (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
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
                    child: Text(l10n.playerCustomOption),
                  ),
                ],
                onChanged: (val) {
                  if (val == '__custom__') {
                    _showCustomInputDialog(
                      context,
                      title: l10n.playerCustomAudioLangTitle,
                      hint: l10n.playerCustomAudioLangHint,
                      initialValue: playerPrefs.defaultAudioLang,
                      onSubmitted: (l) => prefsNotifier.setDefaultAudioLang(l),
                    );
                  } else if (val != null) {
                    prefsNotifier.setDefaultAudioLang(val);
                  }
                },
              ),
              SettingsDropdownTile<String>(
                icon: Icons.subtitles_rounded,
                title: l10n.playerDefaultSubtitleLang,
                value: playerPrefs.defaultSubtitleLang,
                items: [
                  ..._kSubtitleLangOptions.entries.map(
                    (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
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
                    child: Text(l10n.playerCustomOption),
                  ),
                ],
                onChanged: (val) {
                  if (val == '__custom__') {
                    _showCustomInputDialog(
                      context,
                      title: l10n.playerCustomSubtitleLangTitle,
                      hint: l10n.playerCustomSubtitleLangHint,
                      initialValue: playerPrefs.defaultSubtitleLang,
                      onSubmitted: (l) =>
                          prefsNotifier.setDefaultSubtitleLang(l),
                    );
                  } else if (val != null) {
                    prefsNotifier.setDefaultSubtitleLang(val);
                  }
                },
              ),
              SettingsSwitchTile(
                icon: Icons.notifications_paused_rounded,
                title: l10n.playerPauseOnInactive,
                subtitle: l10n.playerPauseOnInactiveSubtitle,
                value: playerPrefs.pauseOnInactive,
                onChanged: (val) => prefsNotifier.setPauseOnInactive(val),
              ),
            ],
          ),
          SettingsSection(
            title: l10n.playerAutoNextQuickSkipSection,
            children: [
              SettingsSwitchTile(
                icon: Icons.skip_next_rounded,
                title: l10n.playerAutoSwitchNextEpisode,
                subtitle: l10n.playerAutoSwitchNextEpisodeSubtitle,
                value: playerPrefs.autoNext,
                onChanged: (val) => prefsNotifier.setAutoNext(val),
              ),
              SettingsDropdownTile<int>(
                icon: Icons.timer_outlined,
                title: l10n.playerNextEpisodePromptThreshold,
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
                        child: Text(l10n.playerSecondsBeforeEnd(s.toString())),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) prefsNotifier.setNextEpisodeThreshold(val);
                },
              ),
              SettingsSwitchTile(
                icon: Icons.fast_forward_rounded,
                title: l10n.playerShowQuickSkip,
                subtitle: l10n.playerShowQuickSkipSubtitle,
                value: playerPrefs.showSkipButton,
                onChanged: (val) => prefsNotifier.setShowSkipButton(val),
              ),
              if (playerPrefs.showSkipButton)
                SettingsDropdownTile<int>(
                  icon: Icons.forward_10_rounded,
                  title: l10n.playerQuickSkipDuration,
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
          SettingsSection(
            title: 'Picture-in-Picture',
            children: [
              SettingsDropdownTile<PipBehavior>(
                icon: Icons.picture_in_picture_alt_rounded,
                title: 'PiP Behavior',
                value: playerPrefs.pipBehavior,
                items: const [
                  DropdownMenuItem(
                    value: PipBehavior.both,
                    child: Text('In-App on Exit + System on Leave'),
                  ),
                  DropdownMenuItem(
                    value: PipBehavior.inAppOnExit,
                    child: Text('In-App Mini Player on Exit'),
                  ),
                  DropdownMenuItem(
                    value: PipBehavior.systemOnLeave,
                    child: Text('System PiP on Leave (Android)'),
                  ),
                  DropdownMenuItem(
                    value: PipBehavior.disabled,
                    child: Text('Disabled'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) prefsNotifier.setPipBehavior(val);
                },
              ),
              if (playerPrefs.pipBehavior != PipBehavior.disabled)
                SettingsDropdownTile<double>(
                  icon: Icons.subtitles_outlined,
                  title: 'PiP Subtitle Scale',
                  value:
                      const [0.5, 0.65, 0.75, 0.85, 1.0].contains(
                        playerPrefs.pipSubtitleScale,
                      )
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
          SettingsSection(
            title: l10n.playerSubtitlesGesturesSection,
            children: [
              SettingsActionTile(
                icon: Icons.subtitles_rounded,
                title: l10n.playerSubtitlePreferences,
                subtitle: l10n.playerSubtitlePreferencesSubtitle,
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    backgroundColor: Colors.transparent,
                    constraints: const BoxConstraints(
                      maxWidth: double.infinity,
                    ),
                    builder: (context) => const SubtitleSettingsSheet(),
                  );
                },
              ),
              SettingsActionTile(
                icon: Icons.translate_rounded,
                title: l10n.playerSubtitleTranslation,
                subtitle: l10n.playerSubtitleTranslationSubtitle,
                onTap: () {
                  SubtitleTranslationSettingsSheet.show(context);
                },
              ),
              SettingsActionTile(
                icon: Icons.gesture_rounded,
                title: l10n.playerGestureArea,
                subtitle: l10n.playerGestureAreaSubtitle,
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    constraints: const BoxConstraints(maxWidth: 1200),
                    isScrollControlled: true,
                    builder: (context) => const GestureSettingsSheet(),
                  );
                },
              ),
              SettingsSwitchTile(
                icon: Icons.touch_app_rounded,
                title: l10n.playerEnableGestures,
                subtitle: l10n.playerEnableGesturesSubtitle,
                value: playerPrefs.gesturePrefs.enableGestures,
                onChanged: (val) {
                  prefsNotifier.updateGesturePrefs(
                    playerPrefs.gesturePrefs.copyWith(enableGestures: val),
                  );
                },
              ),
              if (playerPrefs.gesturePrefs.enableGestures) ...[
                SettingsSwitchTile(
                  icon: Icons.vibration_rounded,
                  title: 'Haptic Feedback',
                  subtitle: 'Subtle vibration on seek, speed change, and pinch',
                  value: playerPrefs.gesturePrefs.enableHaptics,
                  onChanged: (val) => prefsNotifier.updateGesturePrefs(
                    playerPrefs.gesturePrefs.copyWith(enableHaptics: val),
                  ),
                ),
                SettingsSwitchTile(
                  icon: Icons.pinch_rounded,
                  title: 'Pinch to Toggle Fit',
                  subtitle: 'Pinch in or out to cycle screen fit mode',
                  value: playerPrefs.gesturePrefs.enablePinchZoom,
                  onChanged: (val) => prefsNotifier.updateGesturePrefs(
                    playerPrefs.gesturePrefs.copyWith(enablePinchZoom: val),
                  ),
                ),
                SettingsActionTile(
                  icon: Icons.restart_alt_rounded,
                  title: 'Reset Gesture Defaults',
                  subtitle: 'Restore all gesture zones and settings',
                  onTap: () => prefsNotifier.updateGesturePrefs(
                    const GesturePrefs(),
                  ),
                ),
              ],
            ],
          ),
          if (playerPrefs.gesturePrefs.enableGestures) ...[
            SettingsSection(
              title: 'Tap & Seek Gestures',
              children: [
                SettingsSwitchTile(
                  icon: Icons.touch_app_outlined,
                  title: 'Double-Tap Seek',
                  subtitle: 'Double-tap left or right side to skip',
                  value: playerPrefs.gesturePrefs.enableDoubleTapSeek,
                  onChanged: (val) => prefsNotifier.updateGesturePrefs(
                    playerPrefs.gesturePrefs.copyWith(enableDoubleTapSeek: val),
                  ),
                ),
                if (playerPrefs.gesturePrefs.enableDoubleTapSeek) ...[
                  SettingsDropdownTile<int>(
                    icon: Icons.replay_10_rounded,
                    title: 'Seek Backward',
                    value:
                        const [5, 10, 15, 20, 30].contains(
                          playerPrefs.gesturePrefs.seekBackwardSeconds,
                        )
                        ? playerPrefs.gesturePrefs.seekBackwardSeconds
                        : 10,
                    items: const [5, 10, 15, 20, 30]
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text('${s}s'),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        prefsNotifier.updateGesturePrefs(
                          playerPrefs.gesturePrefs.copyWith(
                            seekBackwardSeconds: val,
                          ),
                        );
                      }
                    },
                  ),
                  SettingsDropdownTile<int>(
                    icon: Icons.forward_10_rounded,
                    title: 'Seek Forward',
                    value:
                        const [5, 10, 15, 20, 30].contains(
                          playerPrefs.gesturePrefs.seekForwardSeconds,
                        )
                        ? playerPrefs.gesturePrefs.seekForwardSeconds
                        : 10,
                    items: const [5, 10, 15, 20, 30]
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text('${s}s'),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        prefsNotifier.updateGesturePrefs(
                          playerPrefs.gesturePrefs.copyWith(
                            seekForwardSeconds: val,
                          ),
                        );
                      }
                    },
                  ),
                ],
                SettingsDropdownTile<CenterDoubleTapAction>(
                  icon: Icons.play_circle_outline_rounded,
                  title: 'Center Double-Tap',
                  value: playerPrefs.gesturePrefs.centerDoubleTapAction,
                  items: const [
                    DropdownMenuItem(
                      value: CenterDoubleTapAction.togglePlayPause,
                      child: Text('Play / Pause'),
                    ),
                    DropdownMenuItem(
                      value: CenterDoubleTapAction.toggleControls,
                      child: Text('Toggle Controls'),
                    ),
                    DropdownMenuItem(
                      value: CenterDoubleTapAction.none,
                      child: Text('Disabled'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      prefsNotifier.updateGesturePrefs(
                        playerPrefs.gesturePrefs.copyWith(
                          centerDoubleTapAction: val,
                        ),
                      );
                    }
                  },
                ),
                SettingsDropdownTile<int>(
                  icon: Icons.timer_outlined,
                  title: 'Double-Tap Window',
                  value:
                      const [180, 240, 300, 400].contains(
                        playerPrefs.gesturePrefs.doubleTapTimeoutMs,
                      )
                      ? playerPrefs.gesturePrefs.doubleTapTimeoutMs
                      : 240,
                  items: const [180, 240, 300, 400]
                      .map(
                        (ms) => DropdownMenuItem(
                          value: ms,
                          child: Text('${ms}ms'),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      prefsNotifier.updateGesturePrefs(
                        playerPrefs.gesturePrefs.copyWith(
                          doubleTapTimeoutMs: val,
                        ),
                      );
                    }
                  },
                ),
                SettingsSwitchTile(
                  icon: Icons.swipe_rounded,
                  title: 'Horizontal Swipe Seek',
                  subtitle: 'Drag horizontally to scrub timeline',
                  value: playerPrefs.gesturePrefs.enableHorizontalSeek,
                  onChanged: (val) => prefsNotifier.updateGesturePrefs(
                    playerPrefs.gesturePrefs.copyWith(
                      enableHorizontalSeek: val,
                    ),
                  ),
                ),
                if (playerPrefs.gesturePrefs.enableHorizontalSeek)
                  SettingsDropdownTile<double>(
                    icon: Icons.tune_rounded,
                    title: 'Swipe Seek Range',
                    value:
                        const [45.0, 60.0, 90.0, 120.0, 180.0].contains(
                          playerPrefs.gesturePrefs.horizontalSeekSensitivity,
                        )
                        ? playerPrefs.gesturePrefs.horizontalSeekSensitivity
                        : 90.0,
                    items: const [45.0, 60.0, 90.0, 120.0, 180.0]
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text('${s.toInt()}s / screen'),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        prefsNotifier.updateGesturePrefs(
                          playerPrefs.gesturePrefs.copyWith(
                            horizontalSeekSensitivity: val,
                          ),
                        );
                      }
                    },
                  ),
              ],
            ),
            SettingsSection(
              title: 'Volume & Brightness Gestures',
              children: [
                SettingsSwitchTile(
                  icon: Icons.light_mode_rounded,
                  title: 'Brightness Swipe',
                  subtitle: 'Swipe vertically to adjust screen brightness',
                  value: playerPrefs.gesturePrefs.enableBrightnessSwipe,
                  onChanged: (val) => prefsNotifier.updateGesturePrefs(
                    playerPrefs.gesturePrefs.copyWith(
                      enableBrightnessSwipe: val,
                    ),
                  ),
                ),
                SettingsSwitchTile(
                  icon: Icons.volume_up_rounded,
                  title: 'Volume Swipe',
                  subtitle: 'Swipe vertically to adjust system volume',
                  value: playerPrefs.gesturePrefs.enableVolumeSwipe,
                  onChanged: (val) => prefsNotifier.updateGesturePrefs(
                    playerPrefs.gesturePrefs.copyWith(enableVolumeSwipe: val),
                  ),
                ),
                SettingsSwitchTile(
                  icon: Icons.swap_horiz_rounded,
                  title: l10n.playerSwapVolumeBrightness,
                  subtitle: l10n.playerSwapVolumeBrightnessSubtitle,
                  value: playerPrefs.gesturePrefs.swapVolumeAndBrightness,
                  onChanged: (val) => prefsNotifier.updateGesturePrefs(
                    playerPrefs.gesturePrefs.copyWith(
                      swapVolumeAndBrightness: val,
                    ),
                  ),
                ),
                if (playerPrefs.gesturePrefs.enableBrightnessSwipe)
                  SettingsDropdownTile<double>(
                    icon: Icons.brightness_medium_rounded,
                    title: 'Brightness Sensitivity',
                    value:
                        const [1.0, 1.5, 2.0, 2.5].contains(
                          playerPrefs.gesturePrefs.brightnessSensitivity,
                        )
                        ? playerPrefs.gesturePrefs.brightnessSensitivity
                        : 1.5,
                    items: const [1.0, 1.5, 2.0, 2.5]
                        .map(
                          (v) => DropdownMenuItem(
                            value: v,
                            child: Text('${v}x'),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        prefsNotifier.updateGesturePrefs(
                          playerPrefs.gesturePrefs.copyWith(
                            brightnessSensitivity: val,
                          ),
                        );
                      }
                    },
                  ),
                if (playerPrefs.gesturePrefs.enableVolumeSwipe)
                  SettingsDropdownTile<double>(
                    icon: Icons.volume_down_rounded,
                    title: 'Volume Sensitivity',
                    value:
                        const [1.0, 1.5, 2.0, 2.5].contains(
                          playerPrefs.gesturePrefs.volumeSensitivity,
                        )
                        ? playerPrefs.gesturePrefs.volumeSensitivity
                        : 1.5,
                    items: const [1.0, 1.5, 2.0, 2.5]
                        .map(
                          (v) => DropdownMenuItem(
                            value: v,
                            child: Text('${v}x'),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        prefsNotifier.updateGesturePrefs(
                          playerPrefs.gesturePrefs.copyWith(
                            volumeSensitivity: val,
                          ),
                        );
                      }
                    },
                  ),
                SettingsSwitchTile(
                  icon: Icons.brightness_auto_rounded,
                  title: 'Restore Brightness on Exit',
                  subtitle: 'Reset brightness when leaving the player',
                  value: playerPrefs.gesturePrefs.restoreBrightnessOnExit,
                  onChanged: (val) => prefsNotifier.updateGesturePrefs(
                    playerPrefs.gesturePrefs.copyWith(
                      restoreBrightnessOnExit: val,
                    ),
                  ),
                ),
                SettingsSwitchTile(
                  icon: Icons.volume_off_outlined,
                  title: 'Restore Volume on Exit',
                  subtitle: 'Reset system volume when leaving the player',
                  value: playerPrefs.gesturePrefs.restoreSystemVolumeOnExit,
                  onChanged: (val) => prefsNotifier.updateGesturePrefs(
                    playerPrefs.gesturePrefs.copyWith(
                      restoreSystemVolumeOnExit: val,
                    ),
                  ),
                ),
              ],
            ),
            SettingsSection(
              title: 'Hold-to-Speed Gesture',
              children: [
                SettingsSwitchTile(
                  icon: Icons.fast_forward_outlined,
                  title: 'Hold-to-Speed',
                  subtitle: 'Long-press to temporarily boost playback speed',
                  value: playerPrefs.gesturePrefs.enableHoldSpeed,
                  onChanged: (val) => prefsNotifier.updateGesturePrefs(
                    playerPrefs.gesturePrefs.copyWith(enableHoldSpeed: val),
                  ),
                ),
                if (playerPrefs.gesturePrefs.enableHoldSpeed) ...[
                  SettingsDropdownTile<HoldSpeedZone>(
                    icon: Icons.crop_free_rounded,
                    title: 'Trigger Zone',
                    value: playerPrefs.gesturePrefs.holdSpeedZone,
                    items: const [
                      DropdownMenuItem(
                        value: HoldSpeedZone.rightOnly,
                        child: Text('Right Side'),
                      ),
                      DropdownMenuItem(
                        value: HoldSpeedZone.leftAndRight,
                        child: Text('Left & Right'),
                      ),
                      DropdownMenuItem(
                        value: HoldSpeedZone.anywhere,
                        child: Text('Anywhere'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        prefsNotifier.updateGesturePrefs(
                          playerPrefs.gesturePrefs.copyWith(holdSpeedZone: val),
                        );
                      }
                    },
                  ),
                  SettingsDropdownTile<double>(
                    icon: Icons.shutter_speed_rounded,
                    title: 'Default Hold Speed',
                    value:
                        const [1.5, 1.75, 2.0, 2.5, 3.0].contains(
                          playerPrefs.gesturePrefs.defaultHoldSpeed,
                        )
                        ? playerPrefs.gesturePrefs.defaultHoldSpeed
                        : 2.0,
                    items: const [1.5, 1.75, 2.0, 2.5, 3.0]
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text('${s}x'),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        prefsNotifier.updateGesturePrefs(
                          playerPrefs.gesturePrefs.copyWith(
                            defaultHoldSpeed: val,
                          ),
                        );
                      }
                    },
                  ),
                  SettingsSwitchTile(
                    icon: Icons.unfold_more_rounded,
                    title: 'Drag to Adjust Speed',
                    subtitle: 'Slide up/down while holding to scrub speed',
                    value: playerPrefs.gesturePrefs.enableHoldSpeedDragAdjust,
                    onChanged: (val) => prefsNotifier.updateGesturePrefs(
                      playerPrefs.gesturePrefs.copyWith(
                        enableHoldSpeedDragAdjust: val,
                      ),
                    ),
                  ),
                  if (playerPrefs.gesturePrefs.enableHoldSpeedDragAdjust)
                    SettingsDropdownTile<double>(
                      icon: Icons.linear_scale_rounded,
                      title: 'Speed Step',
                      value:
                          const [0.1, 0.25].contains(
                            playerPrefs.gesturePrefs.holdSpeedStep,
                          )
                          ? playerPrefs.gesturePrefs.holdSpeedStep
                          : 0.25,
                      items: const [0.1, 0.25]
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text('${s}x'),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          prefsNotifier.updateGesturePrefs(
                            playerPrefs.gesturePrefs.copyWith(
                              holdSpeedStep: val,
                            ),
                          );
                        }
                      },
                    ),
                ],
              ],
            ),
          ],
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
      child: TextField(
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
