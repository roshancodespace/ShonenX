import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/media_kit/video_adjustments.dart';
import 'package:shonenx/features/player/presentation/widgets/media_kit/enhancement_settings.dart';
import 'package:shonenx/features/player/providers/media_kit_prefs_provider.dart';
import 'package:shonenx/features/player/presentation/widgets/playback_info_sheet.dart';
import 'package:shonenx/features/player/presentation/widgets/subtitle_track_sheet.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/shared/widgets/app_card_grid.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';

Future<void> showPlaybackSettings(
  BuildContext context, {
  required VideoEngine engine,
  required PlayerController controller,
  required PlayerState state,
  required bool showQuality,
  required bool showQuickActions,
  VoidCallback? onComments,
}) async {
  final strings = context.t;
  final prefs = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(playerPrefsProvider.notifier);
  final fit = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(playerPrefsProvider).fit;
  String fitLabel(BoxFit fit) => switch (fit) {
    BoxFit.cover => 'Fill screen',
    BoxFit.fill => 'Stretch',
    _ => 'Fit screen',
  };
  final action = await AppSheet.showContent<VoidCallback>(
    context: context,
    maxWidth: 520,
    builder: (sheetContext) {
      void select(VoidCallback callback) =>
          Navigator.of(sheetContext).pop(callback);
      AppCardGridItem tile(
        IconData icon,
        String title,
        String value,
        VoidCallback callback,
      ) => AppCardGridItem(
        onTap: () => select(callback),
        child: SettingsGridTile(icon: icon, title: title, subtitle: value),
      );
      return AppSheet(
        title: strings.player.playback,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCardGrid.count(
                crossAxisCount: 2,
                items: [
                  if (showQuality)
                    tile(
                      Icons.high_quality_rounded,
                      strings.player.videoQuality,
                      state.activeQuality?.displayQuality ?? 'Auto',
                      () => AppSheet.showSelector<VideoStream>(
                        context: context,
                        title: strings.player.selectQuality,
                        items: state.qualities,
                        selectedValue: state.activeQuality,
                        itemLabel: (stream) => stream.displayQuality,
                        onChanged: controller.changeQuality,
                      ),
                    ),
                  tile(
                    Icons.speed_rounded,
                    strings.player.playbackSpeed,
                    '${state.playbackSpeed}×',
                    () => AppSheet.showSelector<double>(
                      context: context,
                      title: strings.player.playbackSpeed,
                      items: const [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0],
                      selectedValue: state.playbackSpeed,
                      itemLabel: (speed) => '${speed}×',
                      onChanged: controller.changeSpeed,
                    ),
                  ),
                  if (engine.supports(PlayerCapability.audioTracks) &&
                      engine.audioTracksNotifier.value.any(
                        (track) => track.id != 'auto' && track.id != 'no',
                      ))
                    tile(
                      Icons.audiotrack_rounded,
                      strings.common.audio,
                      engine.activeAudioNotifier.value?.label ?? 'Auto',
                      () => AppSheet.showSelector<AudioTrack>(
                        context: context,
                        title: strings.common.audio,
                        items: engine.audioTracksNotifier.value,
                        selectedValue: engine.activeAudioNotifier.value,
                        itemLabel: (track) => track.label,
                        onChanged: controller.changeAudioTrack,
                      ),
                    ),
                  if (engine.supports(PlayerCapability.subtitles) &&
                      state.subtitles.isNotEmpty)
                    tile(
                      Icons.subtitles_outlined,
                      strings.player.subtitleTrack,
                      state.activeSubtitle?.language ?? 'Off',
                      () => SubtitleTrackSheet(state, controller).show(context),
                    ),
                  tile(
                    Icons.aspect_ratio_rounded,
                    strings.player.videoAspectRatio,
                    fitLabel(fit),
                    () => AppSheet.showSelector<BoxFit>(
                      context: context,
                      title: strings.player.videoAspectRatio,
                      items: const [BoxFit.contain, BoxFit.cover, BoxFit.fill],
                      selectedValue: fit,
                      itemLabel: fitLabel,
                      onChanged: prefs.setFit,
                    ),
                  ),
                  if (engine.supports(PlayerCapability.videoEnhancement) ||
                      engine.supports(PlayerCapability.audioEnhancement))
                    tile(
                      Icons.auto_awesome_outlined,
                      'Enhancement',
                      engine.supports(PlayerCapability.videoEnhancement)
                          ? ProviderScope.containerOf(
                              context,
                              listen: false,
                            ).read(mediaKitPrefsProvider).enhancement.label
                          : 'Audio',
                      () => EnhancementSettings.show(context),
                    ),
                  if (engine.supports(PlayerCapability.colorAdjustments))
                    tile(
                      Icons.tune_rounded,
                      strings.player.colorAdjustments,
                      '',
                      () => VideoAdjustmentsOverlay.show(context),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              SettingsGroup(
                padding: EdgeInsets.zero,
                children: [
                  if (showQuickActions && onComments != null)
                    SettingsNavTile(
                      icon: Icons.comment_outlined,
                      title: strings.player.discussionComments,
                      onTap: () => select(onComments),
                    ),
                  if (showQuickActions)
                    SettingsActionTile(
                      icon: Icons.camera_alt_outlined,
                      title: strings.player.takeScreenshot,
                      onTap: () => select(() async {
                        final result = await controller
                            .takeAndShareScreenshot();
                        if (context.mounted &&
                            result.message != 'Save cancelled') {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(result.message)),
                          );
                        }
                      }),
                    ),
                  SettingsNavTile(
                    icon: Icons.info_outline,
                    title: 'Playback information',
                    onTap: () =>
                        select(() => PlaybackInfoSheet.show(context, engine)),
                  ),
                  SettingsNavTile(
                    icon: Icons.settings_outlined,
                    title: strings.player.playerSettings,
                    onTap: () => select(context.pushSettingsPlayer),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  if (context.mounted) action?.call();
}
