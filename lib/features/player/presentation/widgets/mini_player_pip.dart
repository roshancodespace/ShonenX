import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screenshot/screenshot.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/custom_subtitle_overlay.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';

const _controlsHideDelay = Duration(seconds: 3);
const _subtitleScaleMultiplier = 0.72;

class MiniPlayerPip extends ConsumerStatefulWidget {
  final VideoEngine engine;
  final ScreenshotController screenshotController;
  final VoidCallback onExpand;
  final Future<void> Function() onClose;

  const MiniPlayerPip({
    super.key,
    required this.engine,
    required this.screenshotController,
    required this.onExpand,
    required this.onClose,
  });

  @override
  ConsumerState<MiniPlayerPip> createState() => _MiniPlayerPipState();
}

class _MiniPlayerPipState extends ConsumerState<MiniPlayerPip> {
  final _controlsVisible = ValueNotifier<bool>(false);
  Timer? _hideTimer;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    // Keep the autoDispose playerControllerProvider alive while PiP is active.
    ref.listenManual(playerControllerProvider, (_, __) {});
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _controlsVisible.dispose();
    super.dispose();
  }

  void _showControls() {
    _hideTimer?.cancel();
    _controlsVisible.value = true;
    if (!_hovered) {
      _hideTimer = Timer(
        _controlsHideDelay,
        () => _controlsVisible.value = false,
      );
    }
  }

  void _toggleControls() {
    if (_controlsVisible.value && !_hovered) {
      _hideTimer?.cancel();
      _controlsVisible.value = false;
    } else {
      _showControls();
    }
  }

  @override
  Widget build(BuildContext context) {
    final engine = widget.engine;

    return MouseRegion(
      onEnter: (_) {
        _hovered = true;
        _showControls();
      },
      onExit: (_) {
        _hovered = false;
        _controlsVisible.value = false;
      },
      child: GestureDetector(
        onTap: _toggleControls,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Screenshot(
              controller: widget.screenshotController,
              child: engine.buildVideoView(
                fit: BoxFit.contain,
                filterQuality: FilterQuality.none,
                inAppPip: true,
              ),
            ),
            Consumer(
              builder: (context, ref, _) {
                final scale = ref.watch(
                  playerPrefsProvider.select((s) => s.pipSubtitleScale),
                );
                return CustomSubtitleOverlay(
                  engine: engine,
                  scaleFactor: scale * _subtitleScaleMultiplier,
                );
              },
            ),
            InAppPipControls(
              visible: _controlsVisible,
              engine: engine,
              onClose: widget.onClose,
              onExpand: widget.onExpand,
            ),
          ],
        ),
      ),
    );
  }
}

class InAppPipControls extends StatelessWidget {
  final ValueListenable<bool> visible;
  final VideoEngine engine;
  final VoidCallback onClose;
  final VoidCallback onExpand;

  const InAppPipControls({
    super.key,
    required this.visible,
    required this.engine,
    required this.onClose,
    required this.onExpand,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ValueListenableBuilder<bool>(
        valueListenable: visible,
        builder: (context, isVisible, child) =>
            isVisible ? child! : const SizedBox.shrink(),
        child: RepaintBoundary(
          child: Material(
            color: const Color(0xD9000000),
            surfaceTintColor: Colors.transparent,
            shape: const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            child: ValueListenableBuilder<PlaybackControlState>(
              valueListenable: engine.playbackNotifier,
              builder: (context, playback, _) {
                final playing = playback.playWhenReady;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _control(
                      playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      playing ? 'Pause' : 'Play',
                      engine.togglePlayback,
                    ),
                    _control(
                      Icons.open_in_full_rounded,
                      'Expand player',
                      onExpand,
                    ),
                    _control(
                      Icons.close_rounded,
                      MaterialLocalizations.of(context).closeButtonTooltip,
                      onClose,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _control(IconData icon, String label, VoidCallback onPressed) {
    return Semantics(
      label: label,
      button: true,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon),
        style: IconButton.styleFrom(
          foregroundColor: Colors.white,
          hoverColor: Colors.white12,
          highlightColor: Colors.white24,
          minimumSize: const Size.square(36),
          maximumSize: const Size.square(36),
          padding: EdgeInsets.zero,
          iconSize: 18,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}
