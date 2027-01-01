import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/player/domain/media_kit_prefs.dart';
import 'package:shonenx/shared/models/performance_profile.dart';
import 'package:shonenx/features/player/presentation/widgets/media_kit/mpv_shader_settings.dart';
import 'package:shonenx/shared/utils/text_file_picker.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/features/player/providers/media_kit_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/raw_config_override_sheet.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';

class MediaKitAdvancedSettings extends ConsumerWidget {
  const MediaKitAdvancedSettings({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(mediaKitPrefsProvider);
    final notifier = ref.read(mediaKitPrefsProvider.notifier);

    final content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SettingsSection(
            title: context.t.player.decoder,
            children: [
              SettingsSwitchTile(
                icon: Icons.video_settings_outlined,
                title: context.t.player.hardwareAcceleration,
                value: prefs.enableHardwareAcceleration,
                onChanged: (v) => notifier.updatePrefs(
                  prefs.copyWith(enableHardwareAcceleration: v),
                ),
              ),
              SettingsDropdownTile<String>(
                icon: Icons.memory_outlined,
                title: context.t.player.decoderMode,
                value: prefs.hwdec,
                items: [
                  DropdownMenuItem(
                    value: 'auto',
                    child: Text(context.t.player.hwDecoderPerformance),
                  ),
                  DropdownMenuItem(
                    value: 'auto-copy',
                    child: Text(context.t.player.hwDecoderStandard),
                  ),
                  DropdownMenuItem(
                    value: 'auto-safe',
                    child: Text(context.t.player.hwDecoderSafeMode),
                  ),
                  DropdownMenuItem(
                    value: 'no',
                    child: Text(context.t.player.swDecoderSoftware),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) notifier.updatePrefs(prefs.copyWith(hwdec: v));
                },
              ),
              SettingsDropdownTile<String>(
                icon: Icons.tv_rounded,
                title: context.t.player.videoOutput,
                value: prefs.vo,
                items: [
                  DropdownMenuItem(
                    value: 'auto',
                    child: Text(context.t.player.autoPlatformDefault),
                  ),
                  DropdownMenuItem(
                    value: 'libmpv',
                    child: Text(context.t.player.libmpvDesktop),
                  ),
                  DropdownMenuItem(
                    value: 'gpu',
                    child: Text(context.t.player.gpuAndroid),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) notifier.updatePrefs(prefs.copyWith(vo: v));
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          SettingsSection(
            title: context.t.player.buffering2,
            children: [
              SettingsDropdownTile<PerformanceProfile>(
                icon: Icons.speed_outlined,
                title: 'Performance profile',
                value: prefs.performanceProfile,
                items: [
                  for (final profile in PerformanceProfile.values)
                    DropdownMenuItem(
                    value: profile,
                    enabled: profile != PerformanceProfile.custom,
                    child: Text(profile.label),
                  ),
                ],
                onChanged: (profile) {
                  if (profile != null) {
                    notifier.updatePrefs(prefs.withPerformanceProfile(profile));
                  }
                },
              ),
              SettingsDropdownTile<Duration>(
                icon: Icons.speed_rounded,
                title: context.t.player.minPreBuffer,
                value: prefs.minBuffer,
                items: const [
                  DropdownMenuItem(
                    value: Duration(seconds: 3),
                    child: Text('3 seconds'),
                  ),
                  DropdownMenuItem(
                    value: Duration(seconds: 5),
                    child: Text('5 seconds'),
                  ),
                  DropdownMenuItem(
                    value: Duration(seconds: 10),
                    child: Text('10 seconds'),
                  ),
                  DropdownMenuItem(
                    value: Duration(seconds: 15),
                    child: Text('15 seconds'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) {
                    notifier.updatePrefs(prefs.copyWith(minBuffer: v));
                  }
                },
              ),
              SettingsDropdownTile<Duration>(
                icon: Icons.all_inclusive_rounded,
                title: context.t.player.maxBuffer,
                value: prefs.maxBuffer,
                items: const [
                  DropdownMenuItem(
                    value: Duration(seconds: 15),
                    child: Text('15 seconds'),
                  ),
                  DropdownMenuItem(
                    value: Duration(seconds: 30),
                    child: Text('30 seconds'),
                  ),
                  DropdownMenuItem(
                    value: Duration(seconds: 60),
                    child: Text('60 seconds'),
                  ),
                  DropdownMenuItem(
                    value: Duration(seconds: 120),
                    child: Text('120 seconds'),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) {
                    notifier.updatePrefs(prefs.copyWith(maxBuffer: v));
                  }
                },
              ),
              SettingsSwitchTile(
                icon: Icons.timeline,
                title: context.t.player.lowLatencyMode,
                value: prefs.enableLowLatency,
                onChanged: (v) =>
                    notifier.updatePrefs(prefs.copyWith(enableLowLatency: v)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SettingsSection(
            title: context.t.common.audio,
            children: [
              SettingsDropdownTile<MediaKitAudioChannel>(
                icon: Icons.audiotrack,
                title: context.t.player.audioChannel,
                value: prefs.audioChannel,
                items: MediaKitAudioChannel.values
                    .map(
                      (e) => DropdownMenuItem(value: e, child: Text(e.value)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    notifier.updatePrefs(prefs.copyWith(audioChannel: v));
                  }
                },
              ),
              SettingsSwitchTile(
                icon: Icons.volume_up_outlined,
                title: context.t.player.boostVolume,
                value: prefs.boostVolume,
                onChanged: (v) =>
                    notifier.updatePrefs(prefs.copyWith(boostVolume: v)),
              ),
              SettingsDropdownTile<MediaKitAudioNormalizePreset>(
                icon: Icons.graphic_eq_rounded,
                title: context.t.player.volumeStabilization,
                value: prefs.audioNormalizePreset,
                items: MediaKitAudioNormalizePreset.values
                    .map(
                      (p) => DropdownMenuItem(value: p, child: Text(p.label)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    notifier.updatePrefs(
                      prefs.copyWith(audioNormalizePreset: v),
                    );
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          SettingsSection(
            title: context.t.player.subtitleEngine,
            child: SettingsSwitchTile(
              icon: Icons.closed_caption_outlined,
              title: context.t.player.nativeLibassRendering,
              value: prefs.libassEnabled,
              onChanged: (v) =>
                  notifier.updatePrefs(prefs.copyWith(libassEnabled: v)),
            ),
          ),
          const SizedBox(height: 12),
          SettingsSection(
            title: 'MPV configuration',
            subtitle: 'Runtime options only. Named profiles and startup-only options are not applied.',
            children: [
              SettingsActionTile(
                icon: Icons.code_rounded,
                title: 'Edit mpv.conf',
                subtitle: prefs.rawConfiguration.isEmpty
                    ? 'No custom options'
                    : 'Custom options enabled',
                onTap: () {
                  RawConfigOverrideSheet.show(
                    context: context,
                    title: context.t.player.mpvRawConfiguration,
                    initialValue: prefs.rawConfiguration,
                    hintText: 'demuxer-max-bytes=100M\ncache=yes',
                    onSave: (val) => notifier.updatePrefs(
                      prefs.copyWith(rawConfiguration: val),
                    ),
                  );
                },
              ),
              SettingsActionTile(
                icon: Icons.file_download_outlined,
                title: 'Import mpv.conf',
                onTap: () async {
                  try {
                    final content = await TextFilePicker.read(['conf']);
                    if (context.mounted && content != null) {
                      await AppSheet.showSelector<bool>(
                        context: context,
                        title: 'Replace custom configuration?',
                        items: const [true, false],
                        selectedValue: false,
                        itemLabel: (value) => value ? 'Replace' : 'Cancel',
                        onChanged: (value) {
                          if (value) notifier.updatePrefs(
                            ref.read(mediaKitPrefsProvider).copyWith(rawConfiguration: content),
                          );
                        },
                      );
                    }
                  } catch (_) {
                    if (context.mounted) AppSnackbar.error(context, 'Could not import configuration');
                  }
                },
              ),
              SettingsActionTile(
                icon: Icons.file_upload_outlined,
                title: 'Export mpv.conf',
                onTap: () async {
                  try {
                    await TextFilePicker.write('mpv.conf', 'conf', prefs.rawConfiguration);
                  } catch (_) {
                    if (context.mounted) AppSnackbar.error(context, 'Could not export configuration');
                  }
                },
              ),
              SettingsActionTile(
                icon: Icons.layers_outlined,
                title: 'Shaders',
                subtitle: '${prefs.shaders.length - prefs.shaders.where(prefs.disabledShaders.contains).length} enabled',
                onTap: () => MpvShaderSettings.show(context),
              ),
              SettingsActionTile(
                icon: Icons.restart_alt,
                title: 'Clear custom configuration',
                onTap: () => AppSheet.showSelector<bool>(
                  context: context,
                  title: 'Clear custom configuration?',
                  items: const [true, false],
                  selectedValue: false,
                  itemLabel: (value) => value ? 'Clear' : 'Cancel',
                  onChanged: (value) {
                    if (value) notifier.updatePrefs(
                      ref.read(mediaKitPrefsProvider).copyWith(
                        rawConfiguration: '',
                        shaders: const [],
                        disabledShaders: const [],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
    );
    return embedded
        ? content
        : SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: content,
          );
  }
}
