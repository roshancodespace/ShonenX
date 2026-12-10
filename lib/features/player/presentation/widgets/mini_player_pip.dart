import 'dart:async';

import 'package:flutter_pip_view/flutter_pip_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_router.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/custom_subtitle_overlay.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';

class MiniPlayerPip extends ConsumerStatefulWidget {
  final PlayerMode mode;

  const MiniPlayerPip({super.key, required this.mode});

  @override
  ConsumerState<MiniPlayerPip> createState() => _MiniPlayerPipState();
}

class _MiniPlayerPipState extends ConsumerState<MiniPlayerPip> {
  bool _showControls = false;
  Timer? _hideTimer;

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  void _toggleControls() {
    _hideTimer?.cancel();
    setState(() => _showControls = !_showControls);
    if (_showControls) {
      _hideTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _showControls = false);
      });
    }
  }

  Future<void> _expandToFullPlayer() async {
    ref.read(routerProvider).push('/player', extra: widget.mode);
    // Give the route a frame to mount and attach its listener before hiding PiP
    await Future<void>.delayed(const Duration(milliseconds: 50));
    PiPController.hide();
  }

  Future<void> _closePip(
    VideoEngine engine,
    PlayerController controller,
  ) async {
    try {
      await engine.pause();
    } catch (_) {}
    await controller.saveExitProgress();
    PiPController.hide();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.read(playerControllerProvider.notifier);
    // Keep playerControllerProvider alive while MiniPlayerPip is mounted
    ref.watch(playerControllerProvider);
    final engine = controller.engine;
    final subScale = ref.watch(
      playerPrefsProvider.select((s) => s.pipSubtitleScale),
    );

    return GestureDetector(
      onTap: _toggleControls,
      child: Stack(
        fit: StackFit.expand,
        children: [
          engine.buildVideoView(fit: BoxFit.contain),
          CustomSubtitleOverlay(
            engine: engine,
            scaleFactor: subScale * 0.72,
          ),
          AnimatedOpacity(
            opacity: _showControls ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 160),
            child: IgnorePointer(
              ignoring: !_showControls,
              child: Container(
                color: Colors.black.withValues(alpha: 0.45),
                child: Stack(
                  children: [
                    Positioned(
                      top: 4,
                      left: 4,
                      child: IconButton(
                        iconSize: 18,
                        visualDensity: VisualDensity.compact,
                        color: Colors.white,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => _closePip(engine, controller),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton(
                        iconSize: 18,
                        visualDensity: VisualDensity.compact,
                        color: Colors.white,
                        icon: const Icon(Icons.open_in_full_rounded),
                        onPressed: _expandToFullPlayer,
                      ),
                    ),
                    Center(
                      child: ValueListenableBuilder<PlayerStatus>(
                        valueListenable: engine.statusNotifier,
                        builder: (context, status, _) {
                          final isPlaying = status == PlayerStatus.playing;
                          return IconButton(
                            iconSize: 34,
                            color: Colors.white,
                            icon: Icon(
                              isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                            onPressed: () {
                              if (isPlaying) {
                                engine.pause();
                              } else {
                                engine.play();
                              }
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
