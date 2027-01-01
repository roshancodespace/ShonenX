import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/features/player/domain/gesture_prefs.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';

class GestureCustomizationScreen extends ConsumerStatefulWidget {
  const GestureCustomizationScreen({super.key, this.asSheet = false});

  final bool asSheet;

  static void show(BuildContext context) {
    AppSheet.showContent<void>(
      context: context,
      maxWidth: 650,
      maxHeightFactor: 0.93,
      builder: (_) => const GestureCustomizationScreen(asSheet: true),
    );
  }

  @override
  ConsumerState<GestureCustomizationScreen> createState() =>
      _GestureCustomizationScreenState();
}

class _GestureCustomizationScreenState
    extends ConsumerState<GestureCustomizationScreen> {
  bool _portrait = false;
  bool _advanced = false;

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(playerPrefsProvider.select((p) => p.gesturePrefs));
    final notifier = ref.read(playerPrefsProvider.notifier);

    final content = LayoutBuilder(
        builder: (context, constraints) {
          final previewHeight = math.min(constraints.maxHeight * 0.4, 300.0);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 12, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        prefs.enableGestures
                            ? 'Drag the edges to resize zones'
                            : 'Gestures are off',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    ),
                    _OrientationToggle(
                      portrait: _portrait,
                      onChanged: (value) => setState(() => _portrait = value),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: previewHeight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  child: _GesturePreview(
                    prefs: prefs,
                    portrait: _portrait,
                    onChanged: notifier.updateGesturePrefs,
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: _GestureSettingsList(
                  prefs: prefs,
                  advanced: _advanced,
                  onChanged: notifier.updateGesturePrefs,
                  onReset: notifier.resetGesturePrefs,
                  onToggleAdvanced: () =>
                      setState(() => _advanced = !_advanced),
                ),
              ),
            ],
          );
        },
    );

    if (widget.asSheet) {
      return AppSheet(
        title: context.t.settings.gestureControls,
        child: content,
      );
    }
    return AppScaffold(
      title: context.t.settings.gestureControls,
      subtitle: context.t.settings.adjustAndPreviewPlayerGestures,
      body: content,
    );
  }
}

class _OrientationToggle extends StatelessWidget {
  final bool portrait;
  final ValueChanged<bool> onChanged;

  const _OrientationToggle({required this.portrait, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget segment(bool selected, IconData icon, String tooltip, bool value) {
      return Tooltip(
        message: tooltip,
        child: GestureDetector(
          onTap: () => onChanged(value),
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: selected ? scheme.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 16,
              color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          segment(!portrait, Icons.crop_landscape_rounded, 'Landscape', false),
          segment(portrait, Icons.crop_portrait_rounded, 'Portrait', true),
        ],
      ),
    );
  }
}

enum _Edge { leftBand, rightBand, top, bottom, left, right }

class _GesturePreview extends StatefulWidget {
  final GesturePrefs prefs;
  final bool portrait;
  final ValueChanged<GesturePrefs> onChanged;

  const _GesturePreview({
    required this.prefs,
    required this.portrait,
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
    final aspect = widget.portrait ? 9 / 16 : 16 / 9;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final maxHeight = constraints.maxHeight;
        if (!maxWidth.isFinite || maxWidth <= 0) return const SizedBox.shrink();

        var width = maxWidth;
        var height = width / aspect;
        if (maxHeight.isFinite && height > maxHeight) {
          height = maxHeight;
          width = height * aspect;
        }
        if (width <= 0 || height <= 0) return const SizedBox.shrink();

        return Center(
          child: SizedBox(
            width: width,
            height: height,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: _surface(context, Size(width, height)),
            ),
          ),
        );
      },
    );
  }

  Widget _surface(BuildContext context, Size size) {
    final scheme = Theme.of(context).colorScheme;
    final p = _prefs;
    final width = size.width;
    final height = size.height;

    if (!p.enableGestures) {
      return ColoredBox(
        color: const Color(0xFF101014),
        child: Center(
          child: Icon(
            Icons.touch_app_rounded,
            color: Colors.white.withValues(alpha: 0.15),
            size: 40,
          ),
        ),
      );
    }

    final left = p.leftMargin * width;
    final right = p.rightMargin * width;
    final top = p.topMargin * height;
    final bottom = p.bottomMargin * height;
    final safeWidth = math.max(1.0, width - left - right);
    final safeHeight = math.max(1.0, height - top - bottom);
    final leftBand = p.leftWidth * safeWidth;
    final rightBand = p.rightWidth * safeWidth;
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
      color: const Color(0xFF101014),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: left,
            top: top,
            width: safeWidth,
            height: safeHeight,
            child: ColoredBox(color: Colors.white.withValues(alpha: 0.03)),
          ),
          Positioned(
            left: left,
            top: top,
            width: leftBand,
            height: safeHeight,
            child: _ZoneBand(
              color: leftIsVolume ? scheme.primary : scheme.tertiary,
              icon: leftIsVolume
                  ? Icons.volume_up_rounded
                  : Icons.light_mode_rounded,
              enabled: leftEnabled,
              highlighted: _active == _Edge.leftBand,
            ),
          ),
          Positioned(
            right: right,
            top: top,
            width: rightBand,
            height: safeHeight,
            child: _ZoneBand(
              color: leftIsVolume ? scheme.tertiary : scheme.primary,
              icon: leftIsVolume
                  ? Icons.light_mode_rounded
                  : Icons.volume_up_rounded,
              enabled: rightEnabled,
              highlighted: _active == _Edge.rightBand,
            ),
          ),
          if (p.enableDoubleTapSeek) ...[
            Positioned(
              left: left + 8,
              bottom: bottom + 8,
              child: _SeekHint('-${p.seekBackwardSeconds}s'),
            ),
            Positioned(
              right: right + 8,
              bottom: bottom + 8,
              child: _SeekHint('+${p.seekForwardSeconds}s'),
            ),
          ],
          IgnorePointer(
            child: CustomPaint(
              size: size,
              painter: _SafeAreaPainter(
                Rect.fromLTWH(left, top, safeWidth, safeHeight),
                _active == null ? 0.18 : 0.35,
              ),
            ),
          ),
          handle(
            _Edge.leftBand,
            Rect.fromLTWH(left + leftBand - 14, top, 28, safeHeight),
            Axis.horizontal,
          ),
          handle(
            _Edge.rightBand,
            Rect.fromLTWH(width - right - rightBand - 14, top, 28, safeHeight),
            Axis.horizontal,
          ),
          handle(
            _Edge.top,
            Rect.fromLTWH(width / 2 - 24, math.max(0, top - 14), 48, 28),
            Axis.vertical,
          ),
          handle(
            _Edge.bottom,
            Rect.fromLTWH(
              width / 2 - 24,
              math.min(height - 28, height - bottom - 14),
              48,
              28,
            ),
            Axis.vertical,
          ),
          handle(
            _Edge.left,
            Rect.fromLTWH(math.max(0, left - 14), height / 2 - 24, 28, 48),
            Axis.horizontal,
          ),
          handle(
            _Edge.right,
            Rect.fromLTWH(
              math.min(width - 28, width - right - 14),
              height / 2 - 24,
              28,
              48,
            ),
            Axis.horizontal,
          ),
          Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 120),
                opacity: _active == null ? 0 : 1,
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      child: Text(
                        _active == null ? '' : _readout(_active!),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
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

class _SafeAreaPainter extends CustomPainter {
  final Rect safe;
  final double alpha;

  const _SafeAreaPainter(this.safe, this.alpha);

  @override
  void paint(Canvas canvas, Size size) {
    final shade = Paint()..color = const Color(0x55000000);
    final path = Path()
      ..addRect(Offset.zero & size)
      ..addRect(safe)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, shade);

    final border = Paint()
      ..color = Colors.white.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRect(safe, border);
  }

  @override
  bool shouldRepaint(_SafeAreaPainter old) =>
      old.safe != safe || old.alpha != alpha;
}

class _ZoneBand extends StatelessWidget {
  final Color color;
  final IconData icon;
  final bool enabled;
  final bool highlighted;

  const _ZoneBand({
    required this.color,
    required this.icon,
    required this.enabled,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    final base = enabled ? 0.14 : 0.05;
    return IgnorePointer(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        color: color.withValues(alpha: highlighted ? base + 0.12 : base),
        child: Center(
          child: Icon(
            icon,
            size: 18,
            color: Colors.white.withValues(alpha: enabled ? 0.5 : 0.18),
          ),
        ),
      ),
    );
  }
}

class _SeekHint extends StatelessWidget {
  final String label;

  const _SeekHint(this.label);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.4),
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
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
  final GesturePrefs prefs;
  final bool advanced;
  final ValueChanged<GesturePrefs> onChanged;
  final VoidCallback onReset;
  final VoidCallback onToggleAdvanced;

  const _GestureSettingsList({
    required this.prefs,
    required this.advanced,
    required this.onChanged,
    required this.onReset,
    required this.onToggleAdvanced,
  });

  static const _seekSteps = [5, 10, 15, 20, 30];
  static const _tapWindows = [180, 240, 300, 400];
  static const _seekRanges = [45.0, 60.0, 90.0, 120.0, 180.0];
  static const _sensitivities = [1.0, 1.5, 2.0, 2.5];
  static const _holdSpeeds = [1.5, 1.75, 2.0, 2.5, 3.0];
  static const _speedSteps = [0.1, 0.25];

  static T _snap<T>(List<T> options, T value, T fallback) =>
      options.contains(value) ? value : fallback;

  static String _x(double v) =>
      v == v.roundToDouble() ? '${v.toInt()}x' : '${v}x';

  Widget _dropdown<T>({
    required IconData icon,
    required String title,
    required T value,
    required List<T> options,
    required T fallback,
    required String Function(T) label,
    required GesturePrefs Function(T) apply,
  }) {
    return SettingsDropdownTile<T>(
      icon: icon,
      title: title,
      value: _snap(options, value, fallback),
      items: [
        for (final o in options)
          DropdownMenuItem(value: o, child: Text(label(o))),
      ],
      onChanged: (v) {
        if (v != null) onChanged(apply(v));
      },
    );
  }

  Widget _switch(
    IconData icon,
    String title,
    String subtitle,
    bool value,
    GesturePrefs Function(bool) apply,
  ) {
    return SettingsSwitchTile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      value: value,
      onChanged: (v) => onChanged(apply(v)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final p = prefs;

    return ListView(
      padding: const EdgeInsets.only(bottom: 40),
      children: [
        SettingsSection(
          title: context.t.settings.gestures,
          children: [
            SettingsSwitchTile(
              icon: Icons.touch_app_rounded,
              title: t.player.enableGestures,
              subtitle: t.player.enableGesturesSubtitle,
              value: p.enableGestures,
              onChanged: (v) => onChanged(p.copyWith(enableGestures: v)),
            ),
            if (p.enableGestures) ...[
              _switch(
                Icons.vibration_rounded,
                'Haptic Feedback',
                'Vibrate on seek, speed change, and pinch',
                p.enableHaptics,
                (v) => p.copyWith(enableHaptics: v),
              ),
              _switch(
                Icons.pinch_rounded,
                'Pinch to Toggle Fit',
                'Pinch in or out to cycle screen fit',
                p.enablePinchZoom,
                (v) => p.copyWith(enablePinchZoom: v),
              ),
            ],
          ],
        ),
        if (p.enableGestures) ...[
          SettingsSection(
            title: context.t.settings.tapSeek,
            children: [
              _switch(
                Icons.touch_app_outlined,
                'Double-Tap Seek',
                'Double-tap left or right side to skip',
                p.enableDoubleTapSeek,
                (v) => p.copyWith(enableDoubleTapSeek: v),
              ),
              if (p.enableDoubleTapSeek) ...[
                _dropdown<int>(
                  icon: Icons.replay_10_rounded,
                  title: context.t.settings.seekBackward,
                  value: p.seekBackwardSeconds,
                  options: _seekSteps,
                  fallback: 10,
                  label: (s) => '${s}s',
                  apply: (v) => p.copyWith(seekBackwardSeconds: v),
                ),
                _dropdown<int>(
                  icon: Icons.forward_10_rounded,
                  title: context.t.settings.seekForward,
                  value: p.seekForwardSeconds,
                  options: _seekSteps,
                  fallback: 10,
                  label: (s) => '${s}s',
                  apply: (v) => p.copyWith(seekForwardSeconds: v),
                ),
              ],
              SettingsDropdownTile<CenterDoubleTapAction>(
                icon: Icons.play_circle_outline_rounded,
                title: context.t.settings.centerDoubleTap,
                value: p.centerDoubleTapAction,
                items: [
                  DropdownMenuItem(
                    value: CenterDoubleTapAction.togglePlayPause,
                    child: Text(context.t.settings.playPause),
                  ),
                  DropdownMenuItem(
                    value: CenterDoubleTapAction.toggleControls,
                    child: Text(context.t.settings.toggleControls),
                  ),
                  DropdownMenuItem(
                    value: CenterDoubleTapAction.none,
                    child: Text(context.t.common.disabled),
                  ),
                ],
                onChanged: (v) {
                  if (v != null)
                    onChanged(p.copyWith(centerDoubleTapAction: v));
                },
              ),
              if (advanced) ...[
                if (p.enableDoubleTapSeek)
                  SettingsSliderTile(
                    icon: Icons.horizontal_split_rounded,
                    title: context.t.settings.doubleTapZoneWidth,
                    value: p.doubleTapWidth,
                    min: 0.15,
                    max: 0.5,
                    divisions: 14,
                    label: '${(p.doubleTapWidth * 100).round()}%',
                    onChanged: (v) => onChanged(p.copyWith(doubleTapWidth: v)),
                  ),
                _dropdown<int>(
                  icon: Icons.timer_outlined,
                  title: context.t.settings.doubleTapWindow,
                  value: p.doubleTapTimeoutMs,
                  options: _tapWindows,
                  fallback: 240,
                  label: (ms) => '${ms}ms',
                  apply: (v) => p.copyWith(doubleTapTimeoutMs: v),
                ),
              ],
            ],
          ),
          SettingsSection(
            title: context.t.settings.swipe,
            children: [
              _switch(
                Icons.swipe_rounded,
                'Horizontal Swipe Seek',
                'Drag horizontally to scrub the timeline',
                p.enableHorizontalSeek,
                (v) => p.copyWith(enableHorizontalSeek: v),
              ),
              _switch(
                Icons.light_mode_rounded,
                'Brightness Swipe',
                'Swipe vertically to adjust brightness',
                p.enableBrightnessSwipe,
                (v) => p.copyWith(enableBrightnessSwipe: v),
              ),
              _switch(
                Icons.volume_up_rounded,
                'Volume Swipe',
                'Swipe vertically to adjust volume',
                p.enableVolumeSwipe,
                (v) => p.copyWith(enableVolumeSwipe: v),
              ),
              if (p.enableBrightnessSwipe || p.enableVolumeSwipe)
                SettingsSwitchTile(
                  icon: Icons.swap_horiz_rounded,
                  title: t.player.swapVolumeBrightness,
                  subtitle: t.player.swapVolumeBrightnessSubtitle,
                  value: p.swapVolumeAndBrightness,
                  onChanged: (v) =>
                      onChanged(p.copyWith(swapVolumeAndBrightness: v)),
                ),
              if (advanced) ...[
                if (p.enableHorizontalSeek)
                  _dropdown<double>(
                    icon: Icons.tune_rounded,
                    title: context.t.settings.swipeSeekRange,
                    value: p.horizontalSeekSensitivity,
                    options: _seekRanges,
                    fallback: 90.0,
                    label: (s) => '${s.toInt()}s / screen',
                    apply: (v) => p.copyWith(horizontalSeekSensitivity: v),
                  ),
                if (p.enableBrightnessSwipe)
                  _dropdown<double>(
                    icon: Icons.brightness_medium_rounded,
                    title: context.t.settings.brightnessSensitivity,
                    value: p.brightnessSensitivity,
                    options: _sensitivities,
                    fallback: 1.5,
                    label: _x,
                    apply: (v) => p.copyWith(brightnessSensitivity: v),
                  ),
                if (p.enableVolumeSwipe)
                  _dropdown<double>(
                    icon: Icons.volume_down_rounded,
                    title: context.t.settings.volumeSensitivity,
                    value: p.volumeSensitivity,
                    options: _sensitivities,
                    fallback: 1.5,
                    label: _x,
                    apply: (v) => p.copyWith(volumeSensitivity: v),
                  ),
                if (p.enableBrightnessSwipe)
                  _switch(
                    Icons.brightness_auto_rounded,
                    'Restore Brightness on Exit',
                    'Reset brightness when leaving the player',
                    p.restoreBrightnessOnExit,
                    (v) => p.copyWith(restoreBrightnessOnExit: v),
                  ),
                if (p.enableVolumeSwipe)
                  _switch(
                    Icons.volume_off_outlined,
                    'Restore Volume on Exit',
                    'Reset system volume when leaving the player',
                    p.restoreSystemVolumeOnExit,
                    (v) => p.copyWith(restoreSystemVolumeOnExit: v),
                  ),
              ],
            ],
          ),
          SettingsSection(
            title: context.t.settings.holdToSpeed,
            children: [
              _switch(
                Icons.fast_forward_outlined,
                'Hold-to-Speed',
                'Long-press to temporarily boost playback speed',
                p.enableHoldSpeed,
                (v) => p.copyWith(enableHoldSpeed: v),
              ),
              if (p.enableHoldSpeed) ...[
                SettingsDropdownTile<HoldSpeedZone>(
                  icon: Icons.crop_free_rounded,
                  title: context.t.settings.triggerZone,
                  value: p.holdSpeedZone,
                  items: [
                    DropdownMenuItem(
                      value: HoldSpeedZone.rightOnly,
                      child: Text(context.t.settings.rightSide),
                    ),
                    DropdownMenuItem(
                      value: HoldSpeedZone.leftAndRight,
                      child: Text(context.t.settings.leftRight),
                    ),
                    DropdownMenuItem(
                      value: HoldSpeedZone.anywhere,
                      child: Text(context.t.settings.anywhere),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) onChanged(p.copyWith(holdSpeedZone: v));
                  },
                ),
                _dropdown<double>(
                  icon: Icons.shutter_speed_rounded,
                  title: context.t.settings.defaultHoldSpeed,
                  value: p.defaultHoldSpeed,
                  options: _holdSpeeds,
                  fallback: 2.0,
                  label: _x,
                  apply: (v) => p.copyWith(defaultHoldSpeed: v),
                ),
                if (advanced) ...[
                  _switch(
                    Icons.unfold_more_rounded,
                    'Drag to Adjust Speed',
                    'Slide up or down while holding to change speed',
                    p.enableHoldSpeedDragAdjust,
                    (v) => p.copyWith(enableHoldSpeedDragAdjust: v),
                  ),
                  if (p.enableHoldSpeedDragAdjust)
                    _dropdown<double>(
                      icon: Icons.linear_scale_rounded,
                      title: context.t.settings.speedStep,
                      value: p.holdSpeedStep,
                      options: _speedSteps,
                      fallback: 0.25,
                      label: _x,
                      apply: (v) => p.copyWith(holdSpeedStep: v),
                    ),
                ],
              ],
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onToggleAdvanced,
                icon: Icon(
                  advanced
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                ),
                label: Text(advanced ? 'Hide fine tuning' : 'Show fine tuning'),
              ),
            ),
          ),
        ],
        SettingsSection(
          title: context.t.common.reset,
          children: [
            SettingsActionTile(
              icon: Icons.restart_alt_rounded,
              title: context.t.settings.resetGestureDefaults,
              subtitle: context.t.settings.restoreEveryGestureZoneAndPreference,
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
      title: context.t.settings.resetGestureDefaults2,
      maxWidth: 420,
      child: Text(context.t.settings.restoresEveryGestureZonePreference),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.t.common.cancel),
        ),
        FilledButton(
          onPressed: () {
            onReset();
            Navigator.of(context).pop();
          },
          child: Text(context.t.common.reset),
        ),
      ],
    );
  }
}
