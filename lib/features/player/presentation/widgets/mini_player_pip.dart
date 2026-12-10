import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/custom_subtitle_overlay.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';

const _controlsHideDelay = Duration(seconds: 3);
const _controlsFadeDuration = Duration(milliseconds: 160);
const _subtitleScaleMultiplier = 0.72;
const _overlayColor = Color(0x73000000);

class MiniPlayerPip extends ConsumerStatefulWidget {
  final VideoEngine engine;
  final VoidCallback onExpand;
  final Future<void> Function() onClose;

  const MiniPlayerPip({
    super.key,
    required this.engine,
    required this.onExpand,
    required this.onClose,
  });

  @override
  ConsumerState<MiniPlayerPip> createState() => _MiniPlayerPipState();
}

class _MiniPlayerPipState extends ConsumerState<MiniPlayerPip> {
  final _controlsVisible = ValueNotifier<bool>(false);
  Timer? _hideTimer;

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

  void _toggleControls() {
    _hideTimer?.cancel();
    final show = !_controlsVisible.value;
    _controlsVisible.value = show;
    if (show) {
      _hideTimer = Timer(
        _controlsHideDelay,
        () => _controlsVisible.value = false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final engine = widget.engine;

    return GestureDetector(
      onTap: _toggleControls,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: engine.buildVideoView(
              fit: BoxFit.contain,
              filterQuality: FilterQuality.none,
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
          _PipControls(
            visible: _controlsVisible,
            engine: engine,
            onClose: widget.onClose,
            onExpand: widget.onExpand,
          ),
        ],
      ),
    );
  }
}

class _PipControls extends StatelessWidget {
  final ValueListenable<bool> visible;
  final VideoEngine engine;
  final VoidCallback onClose;
  final VoidCallback onExpand;

  const _PipControls({
    required this.visible,
    required this.engine,
    required this.onClose,
    required this.onExpand,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: visible,
      builder: (context, isVisible, child) => AnimatedOpacity(
        opacity: isVisible ? 1.0 : 0.0,
        duration: _controlsFadeDuration,
        child: IgnorePointer(ignoring: !isVisible, child: child),
      ),
      child: ColoredBox(
        color: _overlayColor,
        child: Stack(
          children: [
            _CornerButton(
              alignment: Alignment.topLeft,
              icon: Icons.close_rounded,
              onPressed: onClose,
            ),
            _CornerButton(
              alignment: Alignment.topRight,
              icon: Icons.open_in_full_rounded,
              onPressed: onExpand,
            ),
            Center(child: _PlayPauseButton(engine: engine)),
          ],
        ),
      ),
    );
  }
}

class _CornerButton extends StatelessWidget {
  final Alignment alignment;
  final IconData icon;
  final VoidCallback onPressed;

  const _CornerButton({
    required this.alignment,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: IconButton(
          iconSize: 18,
          visualDensity: VisualDensity.compact,
          color: Colors.white,
          icon: Icon(icon),
          onPressed: onPressed,
        ),
      ),
    );
  }
}

class _PlayPauseButton extends StatelessWidget {
  final VideoEngine engine;

  const _PlayPauseButton({required this.engine});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PlayerStatus>(
      valueListenable: engine.statusNotifier,
      builder: (context, status, _) {
        final isPlaying = status == PlayerStatus.playing;
        return IconButton(
          iconSize: 34,
          color: Colors.white,
          icon: Icon(
            isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          ),
          onPressed: isPlaying ? engine.pause : engine.play,
        );
      },
    );
  }
}
