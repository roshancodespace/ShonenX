import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/media_kit/video_adjustments.dart';
import 'package:shonenx/features/player/presentation/widgets/playback_info_sheet.dart';
import 'package:shonenx/features/player/presentation/widgets/subtitle_track_sheet.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/player_settings_screen.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';

Future<void> showPlaybackSettings(
  BuildContext context, {
  required VideoEngine engine,
  required PlayerController controller,
  required bool showQuality,
  required bool showQuickActions,
  VoidCallback? onComments,
}) async {
  final playerContext = context;
  final action = await AppSheet.showContent<VoidCallback>(
    context: context,
    maxWidth: 520,
    builder: (sheetContext) {
      void closeAndRun(VoidCallback callback) =>
          Navigator.of(sheetContext).pop(callback);

      return AppSheet(
        title: context.t.player.playerSettings,
        contentPadding: const EdgeInsets.only(bottom: 8),
        child: PlayerSettingsPanel(
          showEnhancements: engine.supports(PlayerCapability.videoEnhancement) ||
              engine.supports(PlayerCapability.audioEnhancement),
          currentPlayback: Consumer(
            builder: (context, ref, _) {
              final strings = context.t;
              final state = ref.watch(playerControllerProvider);
              final fit = ref.watch(playerPrefsProvider.select((prefs) => prefs.fit));
              final prefs = ref.read(playerPrefsProvider.notifier);
              final activeQuality = state.activeQuality;
              final qualityIndex = activeQuality == null
                  ? -1
                  : state.qualities.indexOf(activeQuality);
              final speeds = <double>{
                0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0,
                state.playbackSpeed,
              }.toList()..sort();
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingsGroup(
                    children: [
                      if (showQuality && state.qualities.isNotEmpty)
                        SettingsDropdownTile<int>(
                          icon: Icons.high_quality_rounded,
                          title: strings.player.videoQuality,
                          value: qualityIndex,
                          items: [
                            if (qualityIndex < 0)
                              const DropdownMenuItem(
                                value: -1,
                                enabled: false,
                                child: Text('Auto'),
                              ),
                            for (final (index, stream) in state.qualities.indexed)
                              DropdownMenuItem(
                                value: index,
                                child: Text(stream.displayQuality),
                              ),
                          ],
                          onChanged: (index) {
                            if (index != null && index >= 0) {
                              controller.changeQuality(state.qualities[index]);
                            }
                          },
                        ),
                      SettingsDropdownTile<double>(
                        icon: Icons.speed_rounded,
                        title: strings.player.playbackSpeed,
                        value: state.playbackSpeed,
                        items: [
                          for (final speed in speeds)
                            DropdownMenuItem(value: speed, child: Text('$speed×')),
                        ],
                        onChanged: (speed) {
                          if (speed != null) controller.changeSpeed(speed);
                        },
                      ),
                      if (engine.supports(PlayerCapability.audioTracks))
                        ValueListenableBuilder<List<AudioTrack>>(
                          valueListenable: engine.audioTracksNotifier,
                          builder: (context, tracks, _) {
                            if (!tracks.any((track) => track.id != 'auto' && track.id != 'no')) {
                              return const SizedBox.shrink();
                            }
                            return ValueListenableBuilder<AudioTrack?>(
                              valueListenable: engine.activeAudioNotifier,
                              builder: (context, active, _) => SettingsActionTile(
                                icon: Icons.audiotrack_rounded,
                                title: strings.common.audio,
                                subtitle: active?.label ?? 'Auto',
                                trailing: const Icon(Icons.expand_more_rounded),
                                onTap: () => AppSheet.showSelector<AudioTrack>(
                                  context: context,
                                  title: strings.common.audio,
                                  items: tracks,
                                  selectedValue: active,
                                  itemLabel: (track) => track.label,
                                  onChanged: controller.changeAudioTrack,
                                ),
                              ),
                            );
                          },
                        ),
                      if (engine.supports(PlayerCapability.subtitles))
                        SettingsActionTile(
                          icon: Icons.subtitles_outlined,
                          title: strings.player.subtitleTrack,
                          subtitle: state.activeSubtitle?.language ?? 'Off',
                          trailing: const Icon(Icons.expand_more_rounded),
                          onTap: () => SubtitleTrackSheet(state, controller).show(context),
                        ),
                      SettingsDropdownTile<BoxFit>(
                        icon: Icons.aspect_ratio_rounded,
                        title: strings.player.videoAspectRatio,
                        value: fit,
                        items: [
                          for (final option in {BoxFit.contain, BoxFit.cover, BoxFit.fill, fit})
                            DropdownMenuItem(value: option, child: Text(_fitLabel(option))),
                        ],
                        onChanged: (value) {
                          if (value != null) prefs.setFit(value);
                        },
                      ),
                      if (engine.supports(PlayerCapability.colorAdjustments))
                        SettingsActionTile(
                          icon: Icons.tune_rounded,
                          title: strings.player.colorAdjustments,
                          onTap: () => closeAndRun(() => VideoAdjustmentsOverlay.show(playerContext)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SettingsGroup(
                    children: [
                      if (showQuickActions && onComments != null)
                        SettingsNavTile(
                          icon: Icons.comment_outlined,
                          title: strings.player.discussionComments,
                          onTap: () => closeAndRun(onComments),
                        ),
                      if (showQuickActions)
                        SettingsActionTile(
                          icon: Icons.camera_alt_outlined,
                          title: strings.player.takeScreenshot,
                          onTap: () => closeAndRun(() async {
                            final result = await controller.takeAndShareScreenshot();
                            if (playerContext.mounted && result.message != 'Save cancelled') {
                              ScaffoldMessenger.of(playerContext).showSnackBar(
                                SnackBar(content: Text(result.message)),
                              );
                            }
                          }),
                        ),
                      SettingsNavTile(
                        icon: Icons.info_outline,
                        title: 'Playback information',
                        onTap: () => PlaybackInfoSheet.show(context, engine),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      );
    },
  );
  if (context.mounted) action?.call();
}

String _fitLabel(BoxFit fit) => switch (fit) {
  BoxFit.cover => 'Fill screen',
  BoxFit.fill => 'Stretch',
  _ => 'Fit screen',
};
