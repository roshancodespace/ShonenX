import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/features/player/domain/gesture_prefs.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';

final _isMobile = Platform.isAndroid || Platform.isIOS;

const _previewBackdrop = Color(0xFF0F1116);
const _previewSafe = Color(0xFF1B1F28);
const _previewDead = Color(0xFFFF3B30);
const _previewVolume = Color(0xFF2DD4BF);
const _previewBrightness = Color(0xFFFBBF24);

Rect _safeRect(GesturePrefs p, Size s) => Rect.fromLTRB(
  p.leftMargin * s.width,
  p.topMargin * s.height,
  s.width - p.rightMargin * s.width,
  s.height - p.bottomMargin * s.height,
);

String _formatSpeed(double v) =>
    v == v.roundToDouble() ? '${v.toInt()}x' : '${v}x';

class GestureCustomizationScreen extends ConsumerStatefulWidget {
  const GestureCustomizationScreen({super.key});

  @override
  ConsumerState<GestureCustomizationScreen> createState() =>
      _GestureCustomizationScreenState();
}

class _GestureCustomizationScreenState
    extends ConsumerState<GestureCustomizationScreen> {
  static const _panelWidth = 360.0;
  static const _slide = Duration(milliseconds: 220);

  bool _panelOpen = true;
  bool _advanced = false;

  @override
  void initState() {
    super.initState();
    if (_isMobile) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
  }

  @override
  void dispose() {
    if (_isMobile) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    super.dispose();
  }

  Widget _settings(
    GesturePrefs prefs,
    PlayerPrefsNotifier notifier, {
    bool sheet = false,
    ScrollController? controller,
  }) {
    return _GestureSettingsList(
      prefs: prefs,
      advanced: _advanced,
      sheet: sheet,
      controller: controller,
      onChanged: notifier.updateGesturePrefs,
      onReset: notifier.resetGesturePrefs,
      onToggleAdvanced: () => setState(() => _advanced = !_advanced),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(playerPrefsProvider.select((p) => p.gesturePrefs));
    final notifier = ref.read(playerPrefsProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: _previewBackdrop,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 720;
          final preview = _GesturePreview(
            prefs: prefs,
            fill: true,
            onChanged: notifier.updateGesturePrefs,
          );

          return Stack(
            children: [
              Positioned.fill(child: preview),
              if (wide)
                Positioned(
                  top: 12,
                  bottom: 12,
                  right: 12,
                  child: IgnorePointer(
                    ignoring: !_panelOpen,
                    child: AnimatedSlide(
                      duration: _slide,
                      curve: Curves.easeOutCubic,
                      offset: _panelOpen ? Offset.zero : const Offset(1.1, 0),
                      child: AnimatedOpacity(
                        duration: _slide,
                        opacity: _panelOpen ? 1 : 0,
                        child: SizedBox(
                          width: _panelWidth,
                          child: Material(
                            color: scheme.surface,
                            elevation: 12,
                            borderRadius: BorderRadius.circular(24),
                            clipBehavior: Clip.antiAlias,
                            child: SafeArea(
                              left: false,
                              top: false,
                              child: _settings(prefs, notifier),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (!wide && _panelOpen)
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                    child: DraggableScrollableSheet(
                      initialChildSize: 0.42,
                      minChildSize: 0.14,
                      maxChildSize: 0.94,
                      builder: (context, controller) => DecoratedBox(
                        decoration: BoxDecoration(
                          color: scheme.surface,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                          boxShadow: const [
                            BoxShadow(blurRadius: 28, color: Color(0x99000000)),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                          child: _settings(
                            prefs,
                            notifier,
                            sheet: true,
                            controller: controller,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: 0,
                left: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: _RoundButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      tooltip: 'Back',
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: _slide,
                curve: Curves.easeOutCubic,
                top: 0,
                right: wide && _panelOpen ? _panelWidth + 28 : 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: _RoundButton(
                      icon: _panelOpen
                          ? Icons.close_rounded
                          : Icons.tune_rounded,
                      tooltip: _panelOpen ? 'Hide settings' : 'Show settings',
                      onTap: () => setState(() => _panelOpen = !_panelOpen),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Theme.of(
            context,
          ).colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black.withValues(alpha: 0.55),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(icon, size: 20, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

enum _Edge { leftBand, rightBand, top, bottom, left, right }

class _GesturePreview extends StatefulWidget {
  final GesturePrefs prefs;
  final bool fill;
  final ValueChanged<GesturePrefs> onChanged;

  const _GesturePreview({
    required this.prefs,
    required this.fill,
    required this.onChanged,
  });

  @override
  State<_GesturePreview> createState() => _GesturePreviewState();
}

class _GesturePreviewState extends State<_GesturePreview> {
  GesturePrefs? _draft;
  _Edge? _active;

  GesturePrefs get _prefs => _draft ?? widget.prefs;

  void _start(_Edge edge) {
    HapticFeedback.selectionClick();
    setState(() {
      _active = edge;
      _draft = widget.prefs;
    });
  }

  void _drag(_Edge edge, Offset delta, Size size) {
    final p = _prefs;
    final safeWidth = math.max(
      1.0,
      size.width * (1 - p.leftMargin - p.rightMargin),
    );
    double clamp(double v, double max, [double min = 0.0]) =>
        v.clamp(min, max).toDouble();

    final next = switch (edge) {
      _Edge.leftBand => p.copyWith(
        leftWidth: clamp(p.leftWidth + delta.dx / safeWidth, 0.45, 0.1),
      ),
      _Edge.rightBand => p.copyWith(
        rightWidth: clamp(p.rightWidth - delta.dx / safeWidth, 0.45, 0.1),
      ),
      _Edge.top => p.copyWith(
        topMargin: clamp(p.topMargin + delta.dy / size.height, 0.25),
      ),
      _Edge.bottom => p.copyWith(
        bottomMargin: clamp(p.bottomMargin - delta.dy / size.height, 0.25),
      ),
      _Edge.left => p.copyWith(
        leftMargin: clamp(p.leftMargin + delta.dx / size.width, 0.25),
      ),
      _Edge.right => p.copyWith(
        rightMargin: clamp(p.rightMargin - delta.dx / size.width, 0.25),
      ),
    };
    setState(() => _draft = next);
  }

  void _end() {
    final draft = _draft;
    setState(() {
      _active = null;
      _draft = null;
    });
    if (draft != null) widget.onChanged(draft);
  }

  String _readout(_Edge edge) {
    final p = _prefs;
    final value = switch (edge) {
      _Edge.leftBand => p.leftWidth,
      _Edge.rightBand => p.rightWidth,
      _Edge.top => p.topMargin,
      _Edge.bottom => p.bottomMargin,
      _Edge.left => p.leftMargin,
      _Edge.right => p.rightMargin,
    };
    final label = switch (edge) {
      _Edge.leftBand => 'Left zone',
      _Edge.rightBand => 'Right zone',
      _ => 'Margin',
    };
    return '$label ${(value * 100).round()}%';
  }

  @override
  Widget build(BuildContext context) {
    final fill = widget.fill;

    return Padding(
      padding: fill
          ? EdgeInsets.zero
          : const EdgeInsets.fromLTRB(24, 72, 24, 24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          var width = constraints.maxWidth;
          var height = constraints.maxHeight;
          if (!width.isFinite ||
              !height.isFinite ||
              width <= 0 ||
              height <= 0) {
            return const SizedBox.shrink();
          }

          if (!fill) {
            const aspect = 16 / 9;
            if (width / height > aspect) {
              width = height * aspect;
            } else {
              height = width / aspect;
            }
          }

          return Center(
            child: SizedBox(
              width: width,
              height: height,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(fill ? 0 : 16),
                child: _surface(Size(width, height)),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _surface(Size size) {
    final p = _prefs;

    if (!p.enableGestures) {
      return ColoredBox(
        color: _previewBackdrop,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.touch_app_rounded,
                color: Colors.white.withValues(alpha: 0.18),
                size: 40,
              ),
              const SizedBox(height: 8),
              Text(
                'Gestures are off',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final width = size.width;
    final height = size.height;
    final safe = _safeRect(p, size);
    final leftBand = p.leftWidth * safe.width;
    final rightBand = p.rightWidth * safe.width;
    final leftIsVolume = p.swapVolumeAndBrightness;
    final leftEnabled = leftIsVolume
        ? p.enableVolumeSwipe
        : p.enableBrightnessSwipe;
    final rightEnabled = leftIsVolume
        ? p.enableBrightnessSwipe
        : p.enableVolumeSwipe;

    Widget handle(_Edge edge, Rect rect, Axis axis) {
      return Positioned.fromRect(
        rect: rect,
        child: _Handle(
          axis: axis,
          active: _active == edge,
          onStart: () => _start(edge),
          onDrag: (d) => _drag(edge, d, size),
          onEnd: _end,
        ),
      );
    }

    return ColoredBox(
      color: _previewBackdrop,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fromRect(
            rect: safe,
            child: const ColoredBox(color: _previewSafe),
          ),
          Positioned(
            left: safe.left,
            top: safe.top,
            width: leftBand,
            height: safe.height,
            child: _ZoneBand(
              color: leftIsVolume ? _previewVolume : _previewBrightness,
              enabled: leftEnabled,
              highlighted: _active == _Edge.leftBand,
              edge: Alignment.centerRight,
            ),
          ),
          Positioned(
            right: width - safe.right,
            top: safe.top,
            width: rightBand,
            height: safe.height,
            child: _ZoneBand(
              color: leftIsVolume ? _previewBrightness : _previewVolume,
              enabled: rightEnabled,
              highlighted: _active == _Edge.rightBand,
              edge: Alignment.centerLeft,
            ),
          ),
          Positioned.fill(
            child: _DemoLayer(prefs: p, size: size),
          ),
          IgnorePointer(
            child: CustomPaint(
              size: size,
              painter: _SafeAreaPainter(
                safe,
                _previewDead,
                Colors.white.withValues(alpha: _active == null ? 0.35 : 0.7),
              ),
            ),
          ),
          handle(
            _Edge.leftBand,
            Rect.fromLTWH(safe.left + leftBand - 14, safe.top, 28, safe.height),
            Axis.horizontal,
          ),
          handle(
            _Edge.rightBand,
            Rect.fromLTWH(
              safe.right - rightBand - 14,
              safe.top,
              28,
              safe.height,
            ),
            Axis.horizontal,
          ),
          handle(
            _Edge.top,
            Rect.fromLTWH(width / 2 - 24, math.max(0, safe.top - 14), 48, 28),
            Axis.vertical,
          ),
          handle(
            _Edge.bottom,
            Rect.fromLTWH(
              width / 2 - 24,
              math.min(height - 28, safe.bottom - 14),
              48,
              28,
            ),
            Axis.vertical,
          ),
          handle(
            _Edge.left,
            Rect.fromLTWH(math.max(0, safe.left - 14), height / 2 - 24, 28, 48),
            Axis.horizontal,
          ),
          handle(
            _Edge.right,
            Rect.fromLTWH(
              math.min(width - 28, safe.right - 14),
              height / 2 - 24,
              28,
              48,
            ),
            Axis.horizontal,
          ),
          Positioned(
            top: 12,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 120),
                opacity: _active == null ? 0 : 1,
                child: Center(
                  child: _Pill(text: _active == null ? '' : _readout(_active!)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _Mode { idle, seek, left, right, ignore }

class _DemoLayer extends StatefulWidget {
  final GesturePrefs prefs;
  final Size size;

  const _DemoLayer({required this.prefs, required this.size});

  @override
  State<_DemoLayer> createState() => _DemoLayerState();
}

class _DemoLayerState extends State<_DemoLayer> {
  double _volume = 0.5;
  double _brightness = 0.5;
  _Mode _mode = _Mode.idle;
  Offset _start = Offset.zero;
  Offset _travel = Offset.zero;
  Offset _tapPos = Offset.zero;
  double _seekSeconds = 0;
  double? _holdSpeed;
  String? _flash;
  Alignment _flashAlign = Alignment.center;
  bool _touched = false;
  Timer? _flashTimer;

  GesturePrefs get _p => widget.prefs;
  Rect get _safe => _safeRect(_p, widget.size);
  bool get _leftIsVolume => _p.swapVolumeAndBrightness;

  @override
  void dispose() {
    _flashTimer?.cancel();
    super.dispose();
  }

  bool _barEnabled(bool left) =>
      left == _leftIsVolume ? _p.enableVolumeSwipe : _p.enableBrightnessSwipe;

  void _tick() {
    if (_p.enableHaptics) HapticFeedback.selectionClick();
  }

  void _show(String text, Alignment align) {
    _flashTimer?.cancel();
    setState(() {
      _touched = true;
      _flash = text;
      _flashAlign = align;
    });
    _flashTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _flash = null);
    });
  }

  _Mode _decide() {
    if (_travel.dx.abs() > _travel.dy.abs()) {
      return _p.enableHorizontalSeek ? _Mode.seek : _Mode.ignore;
    }
    final rel = (_start.dx - _safe.left) / _safe.width;
    if (rel <= _p.leftWidth && _barEnabled(true)) return _Mode.left;
    if (rel >= 1 - _p.rightWidth && _barEnabled(false)) return _Mode.right;
    return _Mode.ignore;
  }

  void _panStart(DragStartDetails d) {
    _start = d.localPosition;
    _travel = Offset.zero;
    _mode = _safe.contains(_start) ? _Mode.idle : _Mode.ignore;
  }

  void _panUpdate(DragUpdateDetails d) {
    if (_mode == _Mode.ignore) return;
    if (_mode == _Mode.idle) {
      _travel += d.delta;
      if (_travel.distance < 6) return;
      _mode = _decide();
      if (_mode == _Mode.ignore) return;
    }

    final safe = _safe;
    setState(() {
      _touched = true;
      if (_mode == _Mode.seek) {
        _seekSeconds += d.delta.dx / safe.width * _p.horizontalSeekSensitivity;
        return;
      }
      final volume = (_mode == _Mode.left) == _leftIsVolume;
      final sensitivity = volume
          ? _p.volumeSensitivity
          : _p.brightnessSensitivity;
      final delta = -d.delta.dy / safe.height * sensitivity;
      if (volume) {
        _volume = (_volume + delta).clamp(0.0, 1.0).toDouble();
      } else {
        _brightness = (_brightness + delta).clamp(0.0, 1.0).toDouble();
      }
    });
  }

  void _panEnd() {
    if (_mode == _Mode.seek) _tick();
    setState(() {
      _mode = _Mode.idle;
      _seekSeconds = 0;
    });
  }

  void _doubleTap() {
    final safe = _safe;
    if (!safe.contains(_tapPos)) return;
    final rel = (_tapPos.dx - safe.left) / safe.width;

    if (_p.enableDoubleTapSeek && rel <= _p.doubleTapWidth) {
      _tick();
      _show('-${_p.seekBackwardSeconds}s', const Alignment(-0.6, 0));
      return;
    }
    if (_p.enableDoubleTapSeek && rel >= 1 - _p.doubleTapWidth) {
      _tick();
      _show('+${_p.seekForwardSeconds}s', const Alignment(0.6, 0));
      return;
    }
    switch (_p.centerDoubleTapAction) {
      case CenterDoubleTapAction.togglePlayPause:
        _show('Play / Pause', Alignment.center);
      case CenterDoubleTapAction.toggleControls:
        _show('Controls', Alignment.center);
      case CenterDoubleTapAction.none:
        break;
    }
  }

  void _holdStart(LongPressStartDetails d) {
    if (!_p.enableHoldSpeed) return;
    final safe = _safe;
    if (!safe.contains(d.localPosition)) return;
    final rel = (d.localPosition.dx - safe.left) / safe.width;
    final allowed = switch (_p.holdSpeedZone) {
      HoldSpeedZone.rightOnly => rel >= 2 / 3,
      HoldSpeedZone.leftAndRight => rel <= 1 / 3 || rel >= 2 / 3,
      _ => true,
    };
    if (!allowed) return;
    if (_p.enableHaptics) HapticFeedback.mediumImpact();
    setState(() {
      _touched = true;
      _holdSpeed = _p.defaultHoldSpeed;
    });
  }

  void _holdMove(LongPressMoveUpdateDetails d) {
    if (_holdSpeed == null || !_p.enableHoldSpeedDragAdjust) return;
    final steps = (-d.localOffsetFromOrigin.dy / 28).round();
    final speed = (_p.defaultHoldSpeed + steps * _p.holdSpeedStep)
        .clamp(0.25, 4.0)
        .toDouble();
    if (speed == _holdSpeed) return;
    _tick();
    setState(() => _holdSpeed = speed);
  }

  void _holdEnd() {
    if (_holdSpeed != null) setState(() => _holdSpeed = null);
  }

  String get _seekText {
    final s = _seekSeconds.round();
    return '${s >= 0 ? '+' : '-'}${s.abs()}s';
  }

  Widget _bar(bool left, Rect safe) {
    final volume = left == _leftIsVolume;
    final level = volume ? _volume : _brightness;
    final active = _mode == (left ? _Mode.left : _Mode.right);
    final trackHeight = math.min(safe.height * 0.55, 150.0);
    final icon = !volume
        ? Icons.light_mode_rounded
        : level == 0
        ? Icons.volume_off_rounded
        : level < 0.5
        ? Icons.volume_down_rounded
        : Icons.volume_up_rounded;

    return Positioned(
      left: left ? safe.left + 12 : null,
      right: left ? null : widget.size.width - safe.right + 12,
      top: safe.center.dy - (trackHeight + 44) / 2,
      child: IgnorePointer(
        child: _LevelBar(
          level: level,
          color: volume ? _previewVolume : _previewBrightness,
          icon: icon,
          active: active,
          trackHeight: trackHeight,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final safe = _safe;
    final showBars = safe.height >= 100 && safe.width >= 180;
    final seeking = _mode == _Mode.seek;
    final flash = seeking ? _seekText : _flash;
    final flashAlign = seeking ? Alignment.center : _flashAlign;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: _panStart,
      onPanUpdate: _panUpdate,
      onPanEnd: (_) => _panEnd(),
      onPanCancel: _panEnd,
      onDoubleTapDown: (d) => _tapPos = d.localPosition,
      onDoubleTap: _doubleTap,
      onLongPressStart: _holdStart,
      onLongPressMoveUpdate: _holdMove,
      onLongPressEnd: (_) => _holdEnd(),
      onLongPressCancel: _holdEnd,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (showBars)
            for (final left in const [true, false])
              if (_barEnabled(left)) _bar(left, safe),
          Positioned.fromRect(
            rect: safe,
            child: IgnorePointer(
              child: Align(
                alignment: flashAlign,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 120),
                  child: flash == null
                      ? const SizedBox.shrink()
                      : _Pill(key: ValueKey(flash), text: flash, large: true),
                ),
              ),
            ),
          ),
          if (_holdSpeed != null)
            Positioned(
              top: safe.top + 12,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Center(child: _Pill(text: _formatSpeed(_holdSpeed!))),
              ),
            ),
          Positioned.fromRect(
            rect: safe,
            child: IgnorePointer(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _touched ? 0 : 1,
                    child: const _Pill(text: 'Swipe, double-tap or hold here'),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelBar extends StatelessWidget {
  final double level;
  final Color color;
  final IconData icon;
  final bool active;
  final double trackHeight;

  const _LevelBar({
    required this.level,
    required this.color,
    required this.icon,
    required this.active,
    required this.trackHeight,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 140),
      opacity: active ? 1 : 0.45,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(height: 6),
          Container(
            width: active ? 8 : 6,
            height: trackHeight,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              heightFactor: level.clamp(0.02, 1.0),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 12,
            child: Text(
              active ? '${(level * 100).round()}' : '',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final bool large;

  const _Pill({super.key, required this.text, this.large = false});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: large ? 16 : 10,
          vertical: large ? 8 : 4,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: Colors.white,
            fontSize: large ? 15 : 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SafeAreaPainter extends CustomPainter {
  final Rect safe;
  final Color margin;
  final Color border;

  const _SafeAreaPainter(this.safe, this.margin, this.border);

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRect(Offset.zero & size)
      ..addRect(safe)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, Paint()..color = margin);

    canvas.drawRect(
      safe,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_SafeAreaPainter old) =>
      old.safe != safe || old.margin != margin || old.border != border;
}

class _ZoneBand extends StatelessWidget {
  final Color color;
  final bool enabled;
  final bool highlighted;
  final Alignment edge;

  const _ZoneBand({
    required this.color,
    required this.enabled,
    required this.highlighted,
    required this.edge,
  });

  @override
  Widget build(BuildContext context) {
    final base = enabled ? 0.2 : 0.05;
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            color: color.withValues(alpha: highlighted ? base + 0.16 : base),
          ),
          Align(
            alignment: edge,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 3,
              height: double.infinity,
              color: color.withValues(alpha: enabled ? 0.9 : 0.25),
            ),
          ),
        ],
      ),
    );
  }
}

class _Handle extends StatelessWidget {
  final Axis axis;
  final bool active;
  final VoidCallback onStart;
  final ValueChanged<Offset> onDrag;
  final VoidCallback onEnd;

  const _Handle({
    required this.axis,
    required this.active,
    required this.onStart,
    required this.onDrag,
    required this.onEnd,
  });

  @override
  Widget build(BuildContext context) {
    final horizontal = axis == Axis.horizontal;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (_) => onStart(),
      onPanUpdate: (d) => onDrag(d.delta),
      onPanEnd: (_) => onEnd(),
      onPanCancel: onEnd,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: horizontal ? (active ? 4 : 3) : 24,
          height: horizontal ? 24 : (active ? 4 : 3),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: active ? 0.95 : 0.35),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

class _GestureSettingsList extends StatelessWidget {
  static const _seekSteps = [5, 10, 15, 20, 30];
  static const _seekRanges = [45.0, 60.0, 90.0, 120.0, 180.0];
  static const _sensitivities = [1.0, 1.5, 2.0, 2.5];
  static const _holdSpeeds = [1.5, 1.75, 2.0, 2.5, 3.0];
  static const _speedSteps = [0.1, 0.25];
  static const _tapWindows = [180, 240, 300, 400];

  final GesturePrefs prefs;
  final bool advanced;
  final bool sheet;
  final ScrollController? controller;
  final ValueChanged<GesturePrefs> onChanged;
  final VoidCallback onReset;
  final VoidCallback onToggleAdvanced;

  const _GestureSettingsList({
    required this.prefs,
    required this.advanced,
    required this.sheet,
    required this.controller,
    required this.onChanged,
    required this.onReset,
    required this.onToggleAdvanced,
  });

  List<DropdownMenuItem<T>> _menu<T>(
    List<T> values,
    String Function(T value) label,
  ) {
    return values
        .map(
          (value) => DropdownMenuItem(value: value, child: Text(label(value))),
        )
        .toList();
  }

  T _select<T>(List<T> values, T current, T fallback) =>
      values.contains(current) ? current : fallback;

  String _percent(double value) => '${(value * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    final enabled = prefs.enableGestures;

    return ListView(
      controller: controller,
      padding: const EdgeInsets.only(top: 8, bottom: 32),
      children: [
        if (sheet) const _SheetHandle(),
        SettingsSection(
          title: 'Gestures',
          children: [
            SettingsSwitchTile(
              icon: Icons.touch_app_rounded,
              title: 'Enable Gestures',
              subtitle: 'Swipe on the player to control playback',
              value: prefs.enableGestures,
              onChanged: (value) =>
                  onChanged(prefs.copyWith(enableGestures: value)),
            ),
            if (enabled) ...[
              SettingsSwitchTile(
                icon: Icons.vibration_rounded,
                title: 'Haptic Feedback',
                subtitle: 'Subtle vibration on gesture changes',
                value: prefs.enableHaptics,
                onChanged: (value) =>
                    onChanged(prefs.copyWith(enableHaptics: value)),
              ),
              SettingsSwitchTile(
                icon: Icons.pinch_rounded,
                title: 'Pinch to Toggle Fit',
                subtitle: 'Pinch in or out to cycle screen fit',
                value: prefs.enablePinchZoom,
                onChanged: (value) =>
                    onChanged(prefs.copyWith(enablePinchZoom: value)),
              ),
              SettingsSwitchTile(
                icon: Icons.tune_rounded,
                title: 'More Options',
                subtitle: 'Show sensitivity and zone fine tuning',
                value: advanced,
                onChanged: (_) => onToggleAdvanced(),
              ),
            ],
          ],
        ),
        if (enabled) ...[
          SettingsSection(
            title: 'Double Tap',
            children: [
              SettingsSwitchTile(
                icon: Icons.touch_app_outlined,
                title: 'Double-Tap Seek',
                subtitle: 'Double-tap the sides to skip around',
                value: prefs.enableDoubleTapSeek,
                onChanged: (value) =>
                    onChanged(prefs.copyWith(enableDoubleTapSeek: value)),
              ),
              if (prefs.enableDoubleTapSeek) ...[
                SettingsDropdownTile<int>(
                  icon: Icons.replay_10_rounded,
                  title: 'Seek Backward',
                  value: _select(_seekSteps, prefs.seekBackwardSeconds, 10),
                  items: _menu(_seekSteps, (value) => '${value}s'),
                  onChanged: (value) {
                    if (value != null) {
                      onChanged(prefs.copyWith(seekBackwardSeconds: value));
                    }
                  },
                ),
                SettingsDropdownTile<int>(
                  icon: Icons.forward_10_rounded,
                  title: 'Seek Forward',
                  value: _select(_seekSteps, prefs.seekForwardSeconds, 10),
                  items: _menu(_seekSteps, (value) => '${value}s'),
                  onChanged: (value) {
                    if (value != null) {
                      onChanged(prefs.copyWith(seekForwardSeconds: value));
                    }
                  },
                ),
              ],
              SettingsDropdownTile<CenterDoubleTapAction>(
                icon: Icons.play_circle_outline_rounded,
                title: 'Center Double-Tap',
                value: prefs.centerDoubleTapAction,
                items: _menu(
                  CenterDoubleTapAction.values,
                  (value) => switch (value) {
                    CenterDoubleTapAction.togglePlayPause => 'Play / Pause',
                    CenterDoubleTapAction.toggleControls => 'Toggle Controls',
                    CenterDoubleTapAction.none => 'Disabled',
                  },
                ),
                onChanged: (value) {
                  if (value != null) {
                    onChanged(prefs.copyWith(centerDoubleTapAction: value));
                  }
                },
              ),
              if (advanced) ...[
                SettingsSliderTile(
                  icon: Icons.horizontal_split_rounded,
                  title: 'Double-Tap Zone Width',
                  subtitle: 'How far from each edge a double-tap seeks',
                  value: prefs.doubleTapWidth,
                  min: 0.15,
                  max: 0.5,
                  divisions: 14,
                  label: _percent(prefs.doubleTapWidth),
                  onChanged: (value) =>
                      onChanged(prefs.copyWith(doubleTapWidth: value)),
                ),
                SettingsDropdownTile<int>(
                  icon: Icons.timer_outlined,
                  title: 'Double-Tap Window',
                  value: _select(_tapWindows, prefs.doubleTapTimeoutMs, 240),
                  items: _menu(_tapWindows, (value) => '${value}ms'),
                  onChanged: (value) {
                    if (value != null) {
                      onChanged(prefs.copyWith(doubleTapTimeoutMs: value));
                    }
                  },
                ),
              ],
            ],
          ),
          SettingsSection(
            title: 'Swipe',
            children: [
              SettingsSwitchTile(
                icon: Icons.swipe_rounded,
                title: 'Horizontal Swipe Seek',
                subtitle: 'Drag horizontally to scrub the timeline',
                value: prefs.enableHorizontalSeek,
                onChanged: (value) =>
                    onChanged(prefs.copyWith(enableHorizontalSeek: value)),
              ),
              if (advanced && prefs.enableHorizontalSeek)
                SettingsDropdownTile<double>(
                  icon: Icons.tune_rounded,
                  title: 'Swipe Seek Range',
                  value: _select(
                    _seekRanges,
                    prefs.horizontalSeekSensitivity,
                    90.0,
                  ),
                  items: _menu(
                    _seekRanges,
                    (value) => '${value.toInt()}s / screen',
                  ),
                  onChanged: (value) {
                    if (value != null) {
                      onChanged(
                        prefs.copyWith(horizontalSeekSensitivity: value),
                      );
                    }
                  },
                ),
              SettingsSwitchTile(
                icon: Icons.volume_up_rounded,
                title: 'Volume Swipe',
                subtitle: 'Swipe vertically to adjust system volume',
                value: prefs.enableVolumeSwipe,
                onChanged: (value) =>
                    onChanged(prefs.copyWith(enableVolumeSwipe: value)),
              ),
              if (advanced && prefs.enableVolumeSwipe)
                SettingsDropdownTile<double>(
                  icon: Icons.volume_down_rounded,
                  title: 'Volume Sensitivity',
                  value: _select(_sensitivities, prefs.volumeSensitivity, 1.5),
                  items: _menu(_sensitivities, (value) => '${value}x'),
                  onChanged: (value) {
                    if (value != null) {
                      onChanged(prefs.copyWith(volumeSensitivity: value));
                    }
                  },
                ),
              SettingsSwitchTile(
                icon: Icons.light_mode_rounded,
                title: 'Brightness Swipe',
                subtitle: 'Swipe vertically to adjust screen brightness',
                value: prefs.enableBrightnessSwipe,
                onChanged: (value) =>
                    onChanged(prefs.copyWith(enableBrightnessSwipe: value)),
              ),
              if (advanced && prefs.enableBrightnessSwipe)
                SettingsDropdownTile<double>(
                  icon: Icons.brightness_medium_rounded,
                  title: 'Brightness Sensitivity',
                  value: _select(
                    _sensitivities,
                    prefs.brightnessSensitivity,
                    1.5,
                  ),
                  items: _menu(_sensitivities, (value) => '${value}x'),
                  onChanged: (value) {
                    if (value != null) {
                      onChanged(prefs.copyWith(brightnessSensitivity: value));
                    }
                  },
                ),
              SettingsSwitchTile(
                icon: Icons.swap_horiz_rounded,
                title: 'Swap Volume & Brightness',
                subtitle: 'Flip which side controls which level',
                value: prefs.swapVolumeAndBrightness,
                onChanged: (value) =>
                    onChanged(prefs.copyWith(swapVolumeAndBrightness: value)),
              ),
              if (advanced) ...[
                SettingsSwitchTile(
                  icon: Icons.brightness_auto_rounded,
                  title: 'Restore Brightness on Exit',
                  subtitle: 'Reset brightness when leaving the player',
                  value: prefs.restoreBrightnessOnExit,
                  onChanged: (value) =>
                      onChanged(prefs.copyWith(restoreBrightnessOnExit: value)),
                ),
                SettingsSwitchTile(
                  icon: Icons.volume_off_outlined,
                  title: 'Restore Volume on Exit',
                  subtitle: 'Reset system volume when leaving the player',
                  value: prefs.restoreSystemVolumeOnExit,
                  onChanged: (value) => onChanged(
                    prefs.copyWith(restoreSystemVolumeOnExit: value),
                  ),
                ),
              ],
            ],
          ),
          SettingsSection(
            title: 'Hold to Speed',
            children: [
              SettingsSwitchTile(
                icon: Icons.fast_forward_outlined,
                title: 'Hold-to-Speed',
                subtitle: 'Long-press to temporarily boost playback speed',
                value: prefs.enableHoldSpeed,
                onChanged: (value) =>
                    onChanged(prefs.copyWith(enableHoldSpeed: value)),
              ),
              if (prefs.enableHoldSpeed) ...[
                SettingsDropdownTile<HoldSpeedZone>(
                  icon: Icons.crop_free_rounded,
                  title: 'Trigger Zone',
                  value: prefs.holdSpeedZone,
                  items: _menu(
                    HoldSpeedZone.values,
                    (value) => switch (value) {
                      HoldSpeedZone.rightOnly => 'Right Side',
                      HoldSpeedZone.leftAndRight => 'Left & Right',
                      HoldSpeedZone.anywhere => 'Anywhere',
                    },
                  ),
                  onChanged: (value) {
                    if (value != null) {
                      onChanged(prefs.copyWith(holdSpeedZone: value));
                    }
                  },
                ),
                SettingsDropdownTile<double>(
                  icon: Icons.shutter_speed_rounded,
                  title: 'Default Hold Speed',
                  value: _select(_holdSpeeds, prefs.defaultHoldSpeed, 2.0),
                  items: _menu(_holdSpeeds, (value) => '${value}x'),
                  onChanged: (value) {
                    if (value != null) {
                      onChanged(prefs.copyWith(defaultHoldSpeed: value));
                    }
                  },
                ),
                SettingsSwitchTile(
                  icon: Icons.unfold_more_rounded,
                  title: 'Drag to Adjust Speed',
                  subtitle: 'Slide up or down while holding to scrub speed',
                  value: prefs.enableHoldSpeedDragAdjust,
                  onChanged: (value) => onChanged(
                    prefs.copyWith(enableHoldSpeedDragAdjust: value),
                  ),
                ),
                if (prefs.enableHoldSpeedDragAdjust)
                  SettingsDropdownTile<double>(
                    icon: Icons.linear_scale_rounded,
                    title: 'Speed Step',
                    value: _select(_speedSteps, prefs.holdSpeedStep, 0.25),
                    items: _menu(_speedSteps, (value) => '${value}x'),
                    onChanged: (value) {
                      if (value != null) {
                        onChanged(prefs.copyWith(holdSpeedStep: value));
                      }
                    },
                  ),
                if (advanced && prefs.enableHoldSpeedDragAdjust)
                  SettingsSliderTile(
                    icon: Icons.speed_rounded,
                    title: 'Speed Drag Sensitivity',
                    subtitle: 'Less distance per step feels faster',
                    value: prefs.holdSpeedSensitivity,
                    min: 60,
                    max: 200,
                    divisions: 14,
                    label: '${prefs.holdSpeedSensitivity.round()}px',
                    onChanged: (value) =>
                        onChanged(prefs.copyWith(holdSpeedSensitivity: value)),
                  ),
              ],
            ],
          ),
          if (advanced)
            SettingsSection(
              title: 'Zone Layout',
              children: [
                SettingsSliderTile(
                  icon: Icons.vertical_align_top_rounded,
                  title: 'Top Margin',
                  subtitle: 'Keep gestures away from the top edge',
                  value: prefs.topMargin,
                  max: 0.25,
                  divisions: 25,
                  label: _percent(prefs.topMargin),
                  onChanged: (value) =>
                      onChanged(prefs.copyWith(topMargin: value)),
                ),
                SettingsSliderTile(
                  icon: Icons.vertical_align_bottom_rounded,
                  title: 'Bottom Margin',
                  subtitle: 'Keep gestures away from the bottom edge',
                  value: prefs.bottomMargin,
                  max: 0.25,
                  divisions: 25,
                  label: _percent(prefs.bottomMargin),
                  onChanged: (value) =>
                      onChanged(prefs.copyWith(bottomMargin: value)),
                ),
                SettingsSliderTile(
                  icon: Icons.format_align_left_rounded,
                  title: 'Left Margin',
                  subtitle: 'Keep gestures away from the left edge',
                  value: prefs.leftMargin,
                  max: 0.25,
                  divisions: 25,
                  label: _percent(prefs.leftMargin),
                  onChanged: (value) =>
                      onChanged(prefs.copyWith(leftMargin: value)),
                ),
                SettingsSliderTile(
                  icon: Icons.format_align_right_rounded,
                  title: 'Right Margin',
                  subtitle: 'Keep gestures away from the right edge',
                  value: prefs.rightMargin,
                  max: 0.25,
                  divisions: 25,
                  label: _percent(prefs.rightMargin),
                  onChanged: (value) =>
                      onChanged(prefs.copyWith(rightMargin: value)),
                ),
                SettingsSliderTile(
                  icon: Icons.border_left_rounded,
                  title: 'Left Zone Width',
                  subtitle: 'How far the left swipe zone reaches',
                  value: prefs.leftWidth,
                  min: 0.1,
                  max: 0.45,
                  divisions: 14,
                  label: _percent(prefs.leftWidth),
                  onChanged: (value) =>
                      onChanged(prefs.copyWith(leftWidth: value)),
                ),
                SettingsSliderTile(
                  icon: Icons.border_right_rounded,
                  title: 'Right Zone Width',
                  subtitle: 'How far the right swipe zone reaches',
                  value: prefs.rightWidth,
                  min: 0.1,
                  max: 0.45,
                  divisions: 14,
                  label: _percent(prefs.rightWidth),
                  onChanged: (value) =>
                      onChanged(prefs.copyWith(rightWidth: value)),
                ),
              ],
            ),
        ],
        SettingsSection(
          title: 'Reset',
          children: [
            SettingsActionTile(
              icon: Icons.restart_alt_rounded,
              title: 'Reset Gesture Defaults',
              subtitle: 'Restore every gesture zone and preference',
              isDestructive: true,
              onTap: () => _confirmReset(context),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    await AppDialog.show(
      context: context,
      title: 'Reset gesture defaults?',
      maxWidth: 420,
      child: const Text(
        'This restores every gesture zone and preference to its default value.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () {
            onReset();
            Navigator.of(context).pop();
          },
          child: const Text('Reset'),
        ),
      ],
    );
  }
}
