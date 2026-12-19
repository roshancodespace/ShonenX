import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screenshot/screenshot.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/custom_subtitle_overlay.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';

const _controlsHideDelay = Duration(seconds: 3);
const _controlsFadeDuration = Duration(milliseconds: 160);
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
            _PipControls(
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
      child: Center(
        child: DecoratedBox(
          decoration: const ShapeDecoration(
            color: Color(0xC9000000),
            shape: StadiumBorder(),
          ),
          child: ValueListenableBuilder<PlayerStatus>(
            valueListenable: engine.statusNotifier,
            builder: (context, status, _) {
              final isPlaying = status == PlayerStatus.playing;
              return AppActionButtonGroup(
                outlined: false,
                height: 34,
                gap: 0,
                iconSize: 17,
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                borderColor: Colors.transparent,
                items: [
                  AppActionItem(
                    icon: isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    tooltip: isPlaying ? 'Pause' : 'Play',
                    onTap: isPlaying ? engine.pause : engine.play,
                  ),
                  AppActionItem(
                    icon: Icons.open_in_full_rounded,
                    tooltip: 'Expand player',
                    onTap: onExpand,
                  ),
                  AppActionItem(
                    icon: Icons.close_rounded,
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onTap: onClose,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
