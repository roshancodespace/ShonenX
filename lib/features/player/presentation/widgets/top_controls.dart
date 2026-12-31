import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/utils/formatting.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/player/domain/player_layout.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/player_controls.dart';
import 'package:shonenx/features/player/presentation/widgets/playback_settings_sheet.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:shonenx/features/player/providers/player_layout_provider.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';

class TopControls extends ConsumerWidget {
  final bool showControls;
  final PlayerMode mode;
  final VideoEngine engine;
  final PlayerState playerState;
  final PlayerController controller;
  final VoidCallback onBack;
  final VoidCallback? onComments;
  final VoidCallback? onEnterPip;

  final Widget Function(Map<PlayerControl, AppActionItem>, Widget)?
  customBuilder;

  const TopControls({
    super.key,
    required this.showControls,
    required this.mode,
    required this.engine,
    required this.playerState,
    required this.controller,
    required this.onBack,
    this.onComments,
    this.onEnterPip,
    this.customBuilder,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = ref.watch(playerLayoutProvider);
    final mediaQuery = MediaQuery.of(context);
    final isCompact = mediaQuery.size.width < 600;

    final animeTitle = mode is PlayerModeOnline
        ? (mode as PlayerModeOnline).media.title.getPreferedTitle
        : (mode as PlayerModeOffline).media?.title.getPreferedTitle ??
              (mode as PlayerModeOffline).title ??
              'Local Media';

    final episodeNumber = playerState.activeEpisode?.number;
    final formattedEp = formatEpisodeNumber(episodeNumber);
    final episodeTitle = playerState.activeEpisode?.title;

    final String subtitleText;
    if (episodeTitle != null && episodeTitle.isNotEmpty) {
      subtitleText = formattedEp != null
          ? 'Episode $formattedEp • $episodeTitle'
          : episodeTitle;
    } else if (formattedEp != null) {
      subtitleText = 'Episode $formattedEp';
    } else {
      subtitleText = mode is PlayerModeOffline ? 'Offline File' : 'Episode 1';
    }

    final titleColumn = PlayerTitle(title: animeTitle, subtitle: subtitleText);

    final showQuality =
        mode is PlayerModeOnline && playerState.qualities.length > 1;
    final showComments = mode is PlayerModeOnline && onComments != null;

    void openQuality() {
      AppSheet.showSelector<VideoStream>(
        context: context,
        title: context.t.player.selectQuality,
        items: playerState.qualities,
        selectedValue: playerState.activeQuality,
        itemLabel: (s) => s.displayQuality,
        onChanged: (v) {
          controller.changeQuality(v);
        },
      );
    }

    final actions = <PlayerControl, AppActionItem>{
      if (showComments && (!isCompact || customBuilder != null))
        PlayerControl.comments: AppActionItem(
          icon: Icons.comment_outlined,
          tooltip: context.t.common.comments,
          onTap: onComments!,
        ),
      if (!isCompact || customBuilder != null) ...{
        PlayerControl.fit: AppActionItem(
          icon: switch (ref.watch(playerPrefsProvider.select((s) => s.fit))) {
            BoxFit.contain => Icons.fit_screen_rounded,
            BoxFit.cover => Icons.aspect_ratio_rounded,
            _ => Icons.fullscreen_exit_rounded,
          },
          tooltip: context.t.player.aspectRatio,
          onTap: () {
            ref.read(playerPrefsProvider.notifier).cycleFit();
            final newFit = ref.read(playerPrefsProvider).fit;
            final label = switch (newFit) {
              BoxFit.contain => 'Fit Screen (Contain)',
              BoxFit.cover => 'Fill Screen (Cover)',
              _ => 'Stretch (Fill)',
            };
            ScaffoldMessenger.of(context).clearSnackBars();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Video Fit: $label'),
                duration: const Duration(milliseconds: 1200),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        ),
        PlayerControl.screenshot: AppActionItem(
          icon: Icons.camera_alt_outlined,
          tooltip: context.t.common.screenshot,
          onTap: () async {
            final result = await ref
                .read(playerControllerProvider.notifier)
                .takeAndShareScreenshot();
            if (context.mounted && result.message != 'Save cancelled') {
              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(result.message),
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 3),
                ),
              );
            }
          },
        ),
      },
      if (onEnterPip != null)
        PlayerControl.pip: AppActionItem(
          icon: Icons.picture_in_picture_alt_rounded,
          tooltip: context.t.player.pipTitle,
          onTap: onEnterPip!,
        ),
      PlayerControl.settings: AppActionItem(
        icon: Icons.settings_outlined,
        tooltip: context.t.player.playerSettings,
        onTap: () => showPlaybackSettings(
          context,
          engine: engine,
          controller: controller,
          state: playerState,
          showQuality: showQuality,
          onComments: showComments ? onComments : null,
          showQuickActions: isCompact,
        ),
      ),
    };
    if (customBuilder != null) {
      return customBuilder!({
        PlayerControl.back: AppActionItem(
          icon: Icons.arrow_back_ios_new_outlined,
          onTap: onBack,
        ),
        if (showQuality)
          PlayerControl.quality: AppActionItem(
            icon: Icons.hd_outlined,
            label: playerState.activeQuality?.resolution ?? 'Auto',
            onTap: openQuality,
          ),
        ...actions,
      }, titleColumn);
    }
    final actionButtons = <Widget>[
      if (showQuality) ...[
        PlayerQualityButton(
          qualityText: playerState.activeQuality?.resolution ?? 'Auto',
          onTap: openQuality,
        ),
        const SizedBox(width: 8),
      ],
      AppActionButtonGroup(
        outlined: true,
        height: 36,
        foregroundColor: Colors.white,
        borderColor: Colors.white30,
        items: actions.values.toList(),
      ),
    ];

    return AnimatedPositioned(
      duration: Durations.medium2,
      curve: Curves.fastEaseInToSlowEaseOut,
      top: showControls ? 0 : -100,
      left: 0,
      right: 0,
      child: AnimatedOpacity(
        duration: Durations.short4,
        opacity: showControls ? 1 : 0,
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(
                          alpha: 0.35 * layout.overlayStrength,
                        ),
                        Colors.black.withValues(
                          alpha: 0.85 * layout.overlayStrength,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(
                bottom: 24,
                top: 8,
                left: 14,
                right: 14,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  PlayerIconButton(
                    icon: Icons.arrow_back_ios_new_outlined,
                    size: 24,
                    padding: const EdgeInsets.all(8.0),
                    tooltip: 'Back',
                    onTap: onBack,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: layout.showTitle
                        ? titleColumn
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(width: 12),
                  Row(mainAxisSize: MainAxisSize.min, children: actionButtons),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
