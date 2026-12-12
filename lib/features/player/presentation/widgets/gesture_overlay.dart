import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:shonenx/features/player/domain/gesture_prefs.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:volume_controller/volume_controller.dart';

class PlayerGestureOverlay extends ConsumerStatefulWidget {
  final VoidCallback onToggleControls;
  final bool Function() controlsVisible;
  final VoidCallback onShowControls;
  final ValueChanged<bool> onTapSequenceChanged;
  final VoidCallback? onHideControls;
  final VoidCallback? onRightClick;
  final void Function(Duration) onSeek;
  final void Function(Duration)? onSeekTo;
  final void Function(double) onSetSpeed;
  final VoidCallback? onTogglePlayPause;
  final VoidCallback? onTogglePinchFit;
  final String? currentFitLabel;
  final Duration position;
  final Duration duration;
  final ValueGetter<Duration>? getPosition;
  final ValueGetter<Duration>? getDuration;
  final double baseSpeed;
  final bool isLocked;
  final VoidCallback? onToggleLockedIcon;

  const PlayerGestureOverlay({
    super.key,
    required this.onToggleControls,
    required this.controlsVisible,
    required this.onShowControls,
    required this.onTapSequenceChanged,
    this.onHideControls,
    this.onRightClick,
    required this.onSeek,
    this.onSeekTo,
    required this.onSetSpeed,
    this.onTogglePlayPause,
    this.onTogglePinchFit,
    this.currentFitLabel,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.getPosition,
    this.getDuration,
    this.baseSpeed = 1.0,
    this.isLocked = false,
    this.onToggleLockedIcon,
  });

  @override
  ConsumerState<PlayerGestureOverlay> createState() =>
      _PlayerGestureOverlayState();
}

class _PlayerGestureOverlayState extends ConsumerState<PlayerGestureOverlay> {
  // Tap & double-tap seek state
  Timer? _tapWindow;
  bool _controlsBeforeTap = false;
  int _accumulatedSeekSeconds = 0;
  Timer? _seekAccumulationTimer;
  late GesturePrefs _prefs;

  // Vertical swipe (volume / brightness) state
  bool _isDragging = false;
  bool _isLeftSwipe = false;
  double _brightness = 0.5;
  double _volume = 0.5;
  double? _initialVolume;
  bool _changedBrightness = false;
  bool _changedVolume = false;
  bool? _previousSystemVolumeUi;

  // Horizontal swipe seek state
  bool _isHorizontalSeeking = false;
  double _horizontalDragStartX = 0.0;
  int _horizontalSeekDeltaSeconds = 0;
  Duration _horizontalSeekStartPos = Duration.zero;

  // Hold-to-speed state
  bool _isSpeedScrubbing = false;
  double _currentSpeed = 2.0;
  double _speedDragStartY = 0.0;

  // Multi-touch pinch state
  final Map<int, Offset> _activePointers = {};
  double? _initialPinchDistance;
  bool _pinchTriggered = false;
  bool _multiTouchSequence = false;
  String? _fitHudMessage;
  Timer? _fitHudTimer;

  @override
  void initState() {
    super.initState();
    _prefs = ref.read(playerPrefsProvider).gesturePrefs;
    unawaited(_initializeSystemLevels());
  }

  Future<void> _initializeSystemLevels() async {
    final volumeController = VolumeController.instance;
    _previousSystemVolumeUi = volumeController.showSystemUI;
    volumeController.showSystemUI = false;
    final volume = await volumeController.getVolume().then<double?>(
      (value) => value,
      onError: (Object _) => null,
    );
    if (!mounted) return;
    _initialVolume = volume;
    if (!_changedVolume && volume != null) _volume = volume;
    if (!Platform.isAndroid && !Platform.isIOS) return;
    try {
      final brightness = await ScreenBrightness.instance.application;
      if (mounted && !_changedBrightness) _brightness = brightness;
    } catch (_) {}
  }

  void _handleTap(double x, double width, GesturePrefs prefs) {
    if (_multiTouchSequence) return;
    if (widget.isLocked) {
      _endTapSequence();
      widget.onToggleLockedIcon?.call();
      return;
    }

    final edgeSeek = !prefs.enableGestures || !prefs.enableDoubleTapSeek
        ? null
        : x < width * prefs.doubleTapWidth
        ? -prefs.seekBackwardSeconds
        : x > width * (1 - prefs.doubleTapWidth)
        ? prefs.seekForwardSeconds
        : null;
    if (edgeSeek != null && _accumulatedSeekSeconds != 0) {
      _endTapSequence();
      _triggerSeek(edgeSeek, prefs);
      return;
    }

    if (prefs.enableGestures && (_tapWindow?.isActive ?? false)) {
      _endTapSequence();
      if (edgeSeek != null) {
        _triggerSeek(edgeSeek, prefs);
        widget.onHideControls?.call();
      } else {
        switch (prefs.centerDoubleTapAction) {
          case CenterDoubleTapAction.togglePlayPause:
            _restoreControls();
            _haptic(prefs);
            widget.onTogglePlayPause?.call();
          case CenterDoubleTapAction.toggleControls:
            // The first tap already toggled the controls.
            break;
          case CenterDoubleTapAction.none:
            _restoreControls();
        }
      }
      return;
    }

    _controlsBeforeTap = widget.controlsVisible();
    widget.onToggleControls();
    if (prefs.enableGestures &&
        (prefs.enableDoubleTapSeek ||
            prefs.centerDoubleTapAction != CenterDoubleTapAction.none)) {
      // Keep the second tap on the video when the first reveals the controls.
      widget.onTapSequenceChanged(!_controlsBeforeTap);
      _tapWindow = Timer(
        Duration(milliseconds: prefs.doubleTapTimeoutMs),
        _endTapSequence,
      );
    }
  }

  void _endTapSequence() {
    if (_tapWindow == null) return;
    _tapWindow?.cancel();
    _tapWindow = null;
    widget.onTapSequenceChanged(false);
  }

  void _restoreControls() {
    if (_controlsBeforeTap) {
      widget.onShowControls();
    } else {
      widget.onHideControls?.call();
    }
  }

  void _haptic(GesturePrefs prefs) {
    if (prefs.enableHaptics) {
      HapticFeedback.selectionClick();
    }
  }

  void _triggerSeek(int seconds, GesturePrefs prefs) {
    widget.onSeek(Duration(seconds: seconds));
    _haptic(prefs);
    setState(() {
      _accumulatedSeekSeconds += seconds;
    });

    _seekAccumulationTimer?.cancel();
    _seekAccumulationTimer = Timer(const Duration(milliseconds: 650), () {
      if (mounted) {
        setState(() {
          _accumulatedSeekSeconds = 0;
        });
      }
    });
  }

  bool _isInsideSafeZone(
    Offset pos,
    double width,
    double height,
    GesturePrefs prefs,
  ) {
    return pos.dy >= height * prefs.topMargin &&
        pos.dy <= height * (1.0 - prefs.bottomMargin) &&
        pos.dx >= width * prefs.leftMargin &&
        pos.dx <= width * (1.0 - prefs.rightMargin);
  }

  bool _isInHoldSpeedZone(double dx, double width, GesturePrefs prefs) {
    return switch (prefs.holdSpeedZone) {
      HoldSpeedZone.rightOnly => dx > width * (1.0 - prefs.rightWidth),
      HoldSpeedZone.leftAndRight =>
        dx < width * prefs.leftWidth || dx > width * (1.0 - prefs.rightWidth),
      HoldSpeedZone.anywhere => true,
    };
  }

  void _endSpeedScrubbing() {
    if (!_isSpeedScrubbing) return;
    setState(() {
      _isSpeedScrubbing = false;
    });
    widget.onSetSpeed(widget.baseSpeed);
  }

  double _pinchDistance() {
    final points = _activePointers.values.iterator;
    points.moveNext();
    final first = points.current;
    points.moveNext();
    return (first - points.current).distance;
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (_activePointers.isEmpty) _multiTouchSequence = false;
    _activePointers[event.pointer] = event.localPosition;
    if (_activePointers.length > 1) {
      _multiTouchSequence = true;
      _endTapSequence();
    }
    if (_activePointers.length == 2) {
      _initialPinchDistance = _pinchDistance();
      _pinchTriggered = false;
    }
  }

  void _handlePointerMove(PointerMoveEvent event, GesturePrefs prefs) {
    if (!prefs.enableGestures ||
        !prefs.enablePinchZoom ||
        widget.isLocked ||
        widget.onTogglePinchFit == null) {
      return;
    }
    if (!_activePointers.containsKey(event.pointer)) return;
    _activePointers[event.pointer] = event.localPosition;
    if (_activePointers.length == 2 &&
        _initialPinchDistance != null &&
        _initialPinchDistance! > 20 &&
        !_pinchTriggered) {
      final current = _pinchDistance();
      final ratio = current / _initialPinchDistance!;
      if (ratio > 1.22 || ratio < 0.82) {
        _pinchTriggered = true;
        _haptic(prefs);
        widget.onTogglePinchFit?.call();
        _fitHudTimer?.cancel();
        setState(() {
          _fitHudMessage = widget.currentFitLabel ?? 'Fit Changed';
        });
        _fitHudTimer = Timer(const Duration(milliseconds: 900), () {
          if (mounted) {
            setState(() => _fitHudMessage = null);
          }
        });
      }
    }
  }

  void _handlePointerUpOrCancel(int pointer) {
    _activePointers.remove(pointer);
    if (_activePointers.length < 2) {
      _initialPinchDistance = null;
      _pinchTriggered = false;
    }
  }

  String _formatDuration(Duration d) {
    final totalSecs = math.max(0, d.inSeconds);
    final hours = totalSecs ~/ 3600;
    final mins = (totalSecs % 3600) ~/ 60;
    final secs = totalSecs % 60;
    final mm = mins.toString().padLeft(2, '0');
    final ss = secs.toString().padLeft(2, '0');
    return hours > 0 ? '$hours:$mm:$ss' : '$mm:$ss';
  }

  String _formatSpeed(double speed) {
    var text = speed.toStringAsFixed(2);
    if (text.endsWith('.00')) {
      text = text.substring(0, text.length - 3);
    } else if (text.endsWith('0')) {
      text = text.substring(0, text.length - 1);
    }
    return '${text}x';
  }

  @override
  void dispose() {
    _seekAccumulationTimer?.cancel();
    _fitHudTimer?.cancel();
    _tapWindow?.cancel();
    final volumeController = VolumeController.instance;
    final previousSystemVolumeUi = _previousSystemVolumeUi;
    if (previousSystemVolumeUi != null) {
      volumeController.showSystemUI = previousSystemVolumeUi;
    }
    if (_prefs.restoreBrightnessOnExit &&
        _changedBrightness &&
        (Platform.isAndroid || Platform.isIOS)) {
      unawaited(
        ScreenBrightness.instance.resetApplicationScreenBrightness().catchError(
          (Object _) {},
        ),
      );
    }
    final initialVolume = _initialVolume;
    if (_prefs.restoreSystemVolumeOnExit && initialVolume != null) {
      unawaited(
        volumeController.setVolume(initialVolume).catchError((Object _) {}),
      );
    }
    super.dispose();
  }

  Duration _seekPreview(Duration activeDuration) {
    return Duration(
      seconds: (_horizontalSeekStartPos.inSeconds + _horizontalSeekDeltaSeconds)
          .clamp(
            0,
            activeDuration.inSeconds > 0 ? activeDuration.inSeconds : 86400,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(playerPrefsProvider.select((s) => s.gesturePrefs));
    _prefs = prefs;
    final cs = Theme.of(context).colorScheme;
    final isDraggingVolume = prefs.swapVolumeAndBrightness
        ? _isLeftSwipe
        : !_isLeftSwipe;
    final dragValue = isDraggingVolume ? _volume : _brightness;
    final gesturesActive = prefs.enableGestures && !widget.isLocked;
    final activeDuration = _isHorizontalSeeking
        ? widget.getDuration?.call() ?? widget.duration
        : Duration.zero;
    final previewPos = _seekPreview(activeDuration);

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _handlePointerDown,
      onPointerMove: (e) => _handlePointerMove(e, prefs),
      onPointerUp: (e) => _handlePointerUpOrCancel(e.pointer),
      onPointerCancel: (e) => _handlePointerUpOrCancel(e.pointer),
      child: Stack(
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = constraints.maxHeight;

                final verticalSwipe =
                    gesturesActive &&
                    (prefs.enableVolumeSwipe || prefs.enableBrightnessSwipe);

                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onSecondaryTapUp: (_) => widget.onRightClick?.call(),
                  onTapUp: (details) =>
                      _handleTap(details.localPosition.dx, width, prefs),
                  onVerticalDragStart: !verticalSwipe
                      ? null
                      : (details) {
                          if (_multiTouchSequence) return;
                          if (!_isInsideSafeZone(
                            details.localPosition,
                            width,
                            height,
                            prefs,
                          )) {
                            return;
                          }

                          final dx = details.localPosition.dx;
                          final isLeft = dx < width * prefs.leftWidth;
                          final isRight = dx > width * (1.0 - prefs.rightWidth);
                          if (!isLeft && !isRight) return;

                          final wantsVolume = prefs.swapVolumeAndBrightness
                              ? isLeft
                              : isRight;
                          if (wantsVolume && !prefs.enableVolumeSwipe) return;
                          if (!wantsVolume && !prefs.enableBrightnessSwipe) {
                            return;
                          }

                          _endTapSequence();
                          widget.onHideControls?.call();
                          setState(() {
                            _isDragging = true;
                            _isLeftSwipe = isLeft;
                          });
                        },
                  onVerticalDragUpdate: !verticalSwipe
                      ? null
                      : (details) {
                          if (!_isDragging || _multiTouchSequence) {
                            return;
                          }

                          final sensitivity = isDraggingVolume
                              ? prefs.volumeSensitivity
                              : prefs.brightnessSensitivity;
                          final delta =
                              -details.delta.dy *
                              sensitivity /
                              MediaQuery.sizeOf(context).height;
                          if (isDraggingVolume) {
                            final volume = (_volume + delta).clamp(0.0, 1.0);
                            if (volume == _volume) return;
                            _changedVolume = true;
                            setState(() => _volume = volume);
                            unawaited(
                              VolumeController.instance
                                  .setVolume(volume)
                                  .catchError((Object _) {}),
                            );
                          } else {
                            final brightness = (_brightness + delta).clamp(
                              0.0,
                              1.0,
                            );
                            if (brightness == _brightness) return;
                            _changedBrightness = true;
                            setState(() => _brightness = brightness);
                            unawaited(
                              ScreenBrightness.instance
                                  .setApplicationScreenBrightness(brightness)
                                  .catchError((Object _) {}),
                            );
                          }
                        },
                  onVerticalDragEnd: !verticalSwipe
                      ? null
                      : (_) {
                          if (!_isDragging) return;
                          setState(() => _isDragging = false);
                        },
                  onVerticalDragCancel: !verticalSwipe
                      ? null
                      : () {
                          if (!_isDragging) return;
                          setState(() => _isDragging = false);
                        },
                  onHorizontalDragStart:
                      (!gesturesActive || !prefs.enableHorizontalSeek)
                      ? null
                      : (details) {
                          if (_multiTouchSequence) return;
                          if (!_isInsideSafeZone(
                            details.localPosition,
                            width,
                            height,
                            prefs,
                          )) {
                            return;
                          }
                          _endTapSequence();
                          widget.onHideControls?.call();
                          setState(() {
                            _isHorizontalSeeking = true;
                            _horizontalDragStartX = details.localPosition.dx;
                            _horizontalSeekStartPos =
                                widget.getPosition?.call() ?? widget.position;
                            _horizontalSeekDeltaSeconds = 0;
                          });
                        },
                  onHorizontalDragUpdate:
                      (!gesturesActive || !prefs.enableHorizontalSeek)
                      ? null
                      : (details) {
                          if (!_isHorizontalSeeking || _multiTouchSequence) {
                            return;
                          }
                          final dx =
                              details.localPosition.dx - _horizontalDragStartX;
                          final rawDelta =
                              ((dx / math.max(1.0, width)) *
                                      prefs.horizontalSeekSensitivity)
                                  .round();
                          if (rawDelta == _horizontalSeekDeltaSeconds) return;
                          setState(
                            () => _horizontalSeekDeltaSeconds = rawDelta,
                          );
                        },
                  onHorizontalDragEnd:
                      (!gesturesActive || !prefs.enableHorizontalSeek)
                      ? null
                      : (_) {
                          if (!_isHorizontalSeeking) return;
                          final delta = _horizontalSeekDeltaSeconds;
                          final target = _seekPreview(
                            widget.getDuration?.call() ?? widget.duration,
                          );
                          setState(() {
                            _isHorizontalSeeking = false;
                            _horizontalSeekDeltaSeconds = 0;
                          });
                          if (delta != 0) {
                            _haptic(prefs);
                            if (widget.onSeekTo != null) {
                              widget.onSeekTo!(target);
                            } else {
                              widget.onSeek(Duration(seconds: delta));
                            }
                          }
                        },
                  onHorizontalDragCancel:
                      (!gesturesActive || !prefs.enableHorizontalSeek)
                      ? null
                      : () {
                          if (!_isHorizontalSeeking) return;
                          setState(() {
                            _isHorizontalSeeking = false;
                            _horizontalSeekDeltaSeconds = 0;
                          });
                        },
                  onLongPressStart: (!gesturesActive || !prefs.enableHoldSpeed)
                      ? null
                      : (details) {
                          if (_multiTouchSequence) return;
                          if (!_isInsideSafeZone(
                            details.localPosition,
                            width,
                            height,
                            prefs,
                          )) {
                            return;
                          }
                          if (!_isInHoldSpeedZone(
                            details.localPosition.dx,
                            width,
                            prefs,
                          )) {
                            return;
                          }
                          _endTapSequence();
                          widget.onHideControls?.call();
                          _haptic(prefs);
                          setState(() {
                            _isSpeedScrubbing = true;
                            _currentSpeed = prefs.defaultHoldSpeed;
                            _speedDragStartY = details.localPosition.dy;
                          });
                          widget.onSetSpeed(_currentSpeed);
                        },
                  onLongPressMoveUpdate:
                      (!gesturesActive ||
                          !prefs.enableHoldSpeed ||
                          !prefs.enableHoldSpeedDragAdjust)
                      ? null
                      : (details) {
                          if (!_isSpeedScrubbing) return;
                          final delta =
                              _speedDragStartY - details.localPosition.dy;
                          final step = prefs.holdSpeedStep;
                          double newSpeed =
                              prefs.defaultHoldSpeed +
                              (delta / prefs.holdSpeedSensitivity);
                          newSpeed = (newSpeed / step).round() * step;
                          newSpeed = double.parse(
                            newSpeed.clamp(0.25, 4.0).toStringAsFixed(2),
                          );

                          if (newSpeed != _currentSpeed) {
                            _haptic(prefs);
                            setState(() => _currentSpeed = newSpeed);
                            widget.onSetSpeed(_currentSpeed);
                          }
                        },
                  onLongPressEnd: (!gesturesActive || !prefs.enableHoldSpeed)
                      ? null
                      : (_) => _endSpeedScrubbing(),
                  onLongPressCancel: (!gesturesActive || !prefs.enableHoldSpeed)
                      ? null
                      : _endSpeedScrubbing,
                );
              },
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Stack(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: _accumulatedSeekSeconds != 0
                        ? Align(
                            key: ValueKey(_accumulatedSeekSeconds < 0),
                            alignment: _accumulatedSeekSeconds < 0
                                ? Alignment.centerLeft
                                : Alignment.centerRight,
                            child: Container(
                              width: MediaQuery.of(context).size.width * 0.35,
                              height: double.infinity,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: _accumulatedSeekSeconds < 0
                                      ? Alignment.centerLeft
                                      : Alignment.centerRight,
                                  end: _accumulatedSeekSeconds < 0
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.35),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                              alignment: Alignment.center,
                              child: TweenAnimationBuilder<double>(
                                key: ValueKey(_accumulatedSeekSeconds),
                                tween: Tween<double>(begin: 0.84, end: 1.0),
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeOutBack,
                                builder: (context, scale, child) =>
                                    Transform.scale(scale: scale, child: child),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _accumulatedSeekSeconds < 0
                                          ? Icons.fast_rewind_rounded
                                          : Icons.fast_forward_rounded,
                                      size: 44,
                                      color: Colors.white.withValues(
                                        alpha: 0.95,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${_accumulatedSeekSeconds > 0 ? "+" : ""}${_accumulatedSeekSeconds}s',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.94,
                          end: 1.0,
                        ).animate(anim),
                        child: child,
                      ),
                    ),
                    child: _isDragging
                        ? Align(
                            key: ValueKey('drag_$_isLeftSwipe'),
                            alignment: _isLeftSwipe
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 36,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 56,
                                    child: Text(
                                      '${(dragValue * 100).round()}%',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    width: 44,
                                    height: 150,
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(
                                        alpha: 0.5,
                                      ),
                                      borderRadius: BorderRadius.circular(22),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    alignment: Alignment.bottomCenter,
                                    child: AnimatedFractionallySizedBox(
                                      duration: const Duration(
                                        milliseconds: 70,
                                      ),
                                      curve: Curves.easeOut,
                                      heightFactor: dragValue.clamp(0.0, 1.0),
                                      child: Container(color: cs.primary),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Icon(
                                    isDraggingVolume
                                        ? (_volume <= 0.0
                                              ? Icons.volume_mute_rounded
                                              : (_volume < 0.5
                                                    ? Icons.volume_down_rounded
                                                    : Icons.volume_up_rounded))
                                        : Icons.light_mode_rounded,
                                    color: Colors.white,
                                    size: 26,
                                  ),
                                ],
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.94,
                          end: 1.0,
                        ).animate(anim),
                        child: child,
                      ),
                    ),
                    child: _isHorizontalSeeking
                        ? Align(
                            key: const ValueKey('h_seek'),
                            alignment: Alignment.center,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(28),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _horizontalSeekDeltaSeconds < 0
                                            ? Icons.fast_rewind_rounded
                                            : Icons.fast_forward_rounded,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        '${_formatDuration(previewPos)}  (${_horizontalSeekDeltaSeconds >= 0 ? "+" : ""}${_horizontalSeekDeltaSeconds}s)',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (activeDuration.inSeconds > 0) ...[
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      width: 160,
                                      height: 4,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value:
                                              (previewPos.inSeconds /
                                                      activeDuration.inSeconds)
                                                  .clamp(0.0, 1.0),
                                          backgroundColor: Colors.white
                                              .withValues(alpha: 0.2),
                                          valueColor: AlwaysStoppedAnimation(
                                            cs.primary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    switchInCurve: Curves.easeOutBack,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.92,
                          end: 1.0,
                        ).animate(anim),
                        child: child,
                      ),
                    ),
                    child: _isSpeedScrubbing
                        ? Align(
                            key: const ValueKey('speed_hud'),
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 48),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.speed_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 8),
                                    AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 110,
                                      ),
                                      child: Text(
                                        _formatSpeed(_currentSpeed),
                                        key: ValueKey(_currentSpeed),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                    if (prefs.enableHoldSpeedDragAdjust) ...[
                                      const SizedBox(width: 6),
                                      Icon(
                                        Icons.unfold_more_rounded,
                                        color: Colors.white.withValues(
                                          alpha: 0.65,
                                        ),
                                        size: 18,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: _fitHudMessage != null
                        ? Align(
                            key: ValueKey(_fitHudMessage),
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 48),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.fit_screen_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _fitHudMessage!,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
