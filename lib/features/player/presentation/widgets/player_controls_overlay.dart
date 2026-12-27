import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/player/domain/player_layout.dart';
import 'package:shonenx/features/player/providers/player_layout_provider.dart';
import 'package:shonenx/features/player/presentation/widgets/player_layout_surface.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/providers/episodes_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/bottom_controls.dart';
import 'package:shonenx/features/player/presentation/widgets/center_controls.dart';
import 'package:shonenx/features/player/presentation/widgets/player_controls_viewport.dart';
import 'package:shonenx/features/player/presentation/widgets/top_controls.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';

/// Main player controls overlay that describes layout/composition and state delivery.
///
/// Composes top, center, and bottom controls within a responsive scaled stack.
class PlayerControlsOverlay extends ConsumerWidget {
  final bool showControls;
  final ValueListenable<bool> tapSequenceActive;
  final VideoEngine engine;
  final PlayerState playerState;
  final PlayerController controller;
  final PlayerMode mode;
  final String mediaTitle;
  final bool isFullScreen;
  final VoidCallback onBack;
  final VoidCallback? onComments;
  final VoidCallback? onEnterPip;
  final VoidCallback onToggleFullScreen;
  final VoidCallback onShowEpisodePanel;
  final VoidCallback onToggleLockControls;

  const PlayerControlsOverlay({
    super.key,
    required this.showControls,
    required this.tapSequenceActive,
    required this.engine,
    required this.playerState,
    required this.controller,
    required this.mode,
    required this.mediaTitle,
    required this.isFullScreen,
    required this.onBack,
    this.onComments,
    this.onEnterPip,
    required this.onToggleFullScreen,
    required this.onShowEpisodePanel,
    required this.onToggleLockControls,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = ref.watch(playerLayoutProvider);
    if (layout.regions != null) return PlayerControlsViewport(child: _custom(layout, ref));
    final controls = Stack(
      children: [
        TopControls(
          showControls: showControls,
          engine: engine,
          mode: mode,
          playerState: playerState,
          controller: controller,
          onBack: onBack,
          onComments: onComments,
          onEnterPip: onEnterPip,
        ),
        ValueListenableBuilder<bool>(
          valueListenable: tapSequenceActive,
          builder: (_, active, child) =>
              IgnorePointer(ignoring: active, child: child),
          child: CenterControls(
            showControls: showControls,
            playerState: playerState,
            controller: controller,
            mediaTitle: mediaTitle,
            engine: engine,
          ),
        ),
        BottomControls(
          showControls: showControls,
          engine: engine,
          playerState: playerState,
          controller: controller,
          mode: mode,
          isFullScreen: isFullScreen,
          onToggleFullScreen: onToggleFullScreen,
          onShowEpisodePanel: onShowEpisodePanel,
          onToggleLockControls: onToggleLockControls,
        ),
      ],
    );

    return PlayerControlsViewport(child: controls);
  }

  Widget _custom(PlayerLayout layout, WidgetRef ref) {
    final media = controller.media;
    if (media != null && controller.canSwitchToOnline) {
      ref.watch(episodesListProvider(MediaArgs.fromMedia(media)).select((s) => s.value?.episodes));
    }
    return Stack(
      children: [
        CenterControls(showControls: showControls, playerState: playerState,
          controller: controller, mediaTitle: mediaTitle, engine: engine,
          showPlaybackButtons: false),
        Positioned.fill(
          child: ValueListenableBuilder<bool>(
            valueListenable: tapSequenceActive,
            builder: (_, active, child) => IgnorePointer(
              ignoring: active || !showControls,
              child: AnimatedOpacity(opacity: showControls ? 1 : 0,
                duration: Durations.short4, child: child),
            ),
            child: TopControls(
              showControls: showControls, engine: engine, mode: mode,
              playerState: playerState, controller: controller, onBack: onBack,
              onComments: onComments, onEnterPip: onEnterPip,
              customBuilder: (top, title) => BottomControls(
                showControls: showControls, engine: engine, playerState: playerState,
                controller: controller, mode: mode, isFullScreen: isFullScreen,
                onToggleFullScreen: onToggleFullScreen, onShowEpisodePanel: onShowEpisodePanel,
                onToggleLockControls: onToggleLockControls,
                customBuilder: (bottom, specials, timeline) => ListenableBuilder(
                  listenable: engine.playbackNotifier,
                  builder: (_, _) {
                    final playing = engine.playbackNotifier.value.playWhenReady;
                    final ready = !playerState.isLoading && playerState.error == null;
                    return PlayerLayoutSurface(
                      layout: layout,
                      actions: {
                        ...top, ...bottom,
                        if (ready) ...{
                          PlayerControl.previous: AppActionItem(icon: Icons.skip_previous_rounded,
                            enabled: controller.hasPrevEpisode, onTap: () => controller.skipEpisode(forward: false)),
                          PlayerControl.next: AppActionItem(icon: Icons.skip_next_rounded,
                            enabled: controller.hasNextEpisode, onTap: () => controller.skipEpisode(forward: true)),
                          PlayerControl.playPause: AppActionItem(icon: playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            onTap: controller.togglePlayback),
                          PlayerControl.rewind: AppActionItem(icon: Icons.replay_10_rounded,
                            onTap: () => engine.seekRelative(const Duration(seconds: -10))),
                          PlayerControl.forward: AppActionItem(icon: Icons.forward_10_rounded,
                            onTap: () => engine.seekRelative(const Duration(seconds: 10))),
                        },
                      },
                      specials: {...specials, PlayerControl.title: SizedBox(width: 180, child: title)},
                      timeline: timeline,
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
