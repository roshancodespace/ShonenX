import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/domain/aniskip_prefs.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/shared/widgets/app_slider.dart';
import 'package:shonenx/features/player/domain/player_layout.dart';

class ProgressBar extends StatefulWidget {
  final List<AniSkipStamp> aniSkips;
  final VideoEngine engine;
  final double trackHeight;
  final PlayerLayout? layout;

  const ProgressBar({
    super.key,
    required this.aniSkips,
    required this.engine,
    this.trackHeight = 8,
    this.layout,
  });

  @override
  State<ProgressBar> createState() => _ProgressBarState();
}

class _ProgressBarState extends State<ProgressBar> {
  double? _dragPosition;
  int _seekRequest = 0;
  Timer? _seekTimeout;
  Timer? _thumbnailDelay;
  Uint8List? _thumbnail;
  int _thumbnailRequest = 0;
  bool _waitingForPosition = false;

  @override
  void initState() {
    super.initState();
    widget.engine.positionNotifier.addListener(_onPosition);
  }

  @override
  void didUpdateWidget(covariant ProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.engine != widget.engine) {
      oldWidget.engine.positionNotifier.removeListener(_onPosition);
      widget.engine.positionNotifier.addListener(_onPosition);
      ++_seekRequest;
      _seekTimeout?.cancel();
      _waitingForPosition = false;
      _dragPosition = null;
      _resetThumbnail();
    }
  }

  @override
  void dispose() {
    _seekTimeout?.cancel();
    _resetThumbnail();
    widget.engine.positionNotifier.removeListener(_onPosition);
    super.dispose();
  }

  void _resetThumbnail() {
    ++_thumbnailRequest;
    _thumbnailDelay?.cancel();
    _thumbnail = null;
  }

  void _preview(double position) {
    ++_seekRequest;
    _seekTimeout?.cancel();
    _waitingForPosition = false;
    _resetThumbnail();
    setState(() => _dragPosition = position);
    final engine = widget.engine;
    if (engine is VideoSeekPreview &&
        engine.supports(PlayerCapability.seekPreview)) {
      final request = _thumbnailRequest;
      _thumbnailDelay = Timer(const Duration(milliseconds: 220), () async {
        final bytes = await (engine as VideoSeekPreview).previewFrame(
          Duration(seconds: position.floor()),
        );
        if (mounted && request == _thumbnailRequest && _dragPosition != null) {
          setState(() => _thumbnail = bytes);
        }
      });
    }
  }

  void _clearPreview() {
    _seekTimeout?.cancel();
    _waitingForPosition = false;
    _resetThumbnail();
    if (mounted) setState(() => _dragPosition = null);
  }

  void _onPosition() {
    final target = _dragPosition;
    if (!_waitingForPosition || target == null) return;
    final actual = widget.engine.positionNotifier.value.inMilliseconds / 1000;
    if ((actual - target).abs() <= 0.75) _clearPreview();
  }

  Future<void> _seek(double position) async {
    final request = ++_seekRequest;
    _seekTimeout?.cancel();
    _waitingForPosition = false;
    setState(() => _dragPosition = position);
    try {
      await widget.engine.seekTo(
        Duration(milliseconds: (position * 1000).round()),
      );
      if (!mounted || request != _seekRequest) return;
      _waitingForPosition = true;
      _seekTimeout = Timer(const Duration(seconds: 2), _clearPreview);
      _onPosition();
    } catch (_) {
      if (mounted && request == _seekRequest) _clearPreview();
    }
  }

  @override
  Widget build(BuildContext context) {
    final engine = widget.engine;

    return ListenableBuilder(
      listenable: Listenable.merge([
        engine.positionNotifier,
        engine.durationNotifier,
        engine.bufferNotifier,
      ]),
      builder: (context, _) {
        final position = engine.positionNotifier.value;
        final duration = engine.durationNotifier.value;
        final buffer = engine.bufferNotifier.value;

        final dur = duration.inMilliseconds / 1000.0;
        final safeMax = dur > 0 ? dur : 1.0;
        final pos = (position.inMilliseconds / 1000.0).clamp(0.0, safeMax);
        final bfr = (buffer.inMilliseconds / 1000.0).clamp(0.0, safeMax);
        final current = (_dragPosition ?? pos).clamp(0.0, safeMax);

        final markers = dur > 0
            ? widget.aniSkips
                  .map(
                    (s) => AppSliderMarker(
                      start: s.startTime / safeMax,
                      end: s.endTime / safeMax,
                      color: _skipColor(s.type).withValues(alpha: 0.75),
                    ),
                  )
                  .toList()
            : const <AppSliderMarker>[];

        final timeline = PlayerTimeline(
          value: current,
          buffer: bfr,
          max: safeMax,
          trackHeight: widget.trackHeight,
          layout: widget.layout,
          markers: markers,
          onChangeStart: dur > 0 ? _preview : null,
          onChanged: dur > 0 ? _preview : null,
          onChangeEnd: dur > 0 ? _seek : null,
        );
        if (_dragPosition == null ||
            !engine.supports(PlayerCapability.seekPreview))
          return timeline;
        return LayoutBuilder(
          builder: (context, constraints) {
            const width = 144.0;
            final left =
                (16 +
                        (constraints.maxWidth - 32) * current / safeMax -
                        width / 2)
                    .clamp(
                      0.0,
                      (constraints.maxWidth - width).clamp(
                        0.0,
                        double.infinity,
                      ),
                    )
                    .toDouble();
            return Stack(
              clipBehavior: Clip.none,
              children: [
                timeline,
                Positioned(
                  left: left,
                  bottom: 38,
                  child: IgnorePointer(
                    child: Material(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(8),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_thumbnail != null)
                            Image.memory(
                              _thumbnail!,
                              width: width,
                              height: 81,
                              fit: BoxFit.contain,
                            ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            child: Text(
                              Duration(seconds: current.floor())
                                  .toString()
                                  .split('.')
                                  .first,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class PlayerTimeline extends StatelessWidget {
  const PlayerTimeline({
    super.key,
    required this.value,
    required this.buffer,
    required this.max,
    required this.trackHeight,
    this.layout,
    this.markers = const [],
    this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
  });
  final double value, buffer, max, trackHeight;
  final PlayerLayout? layout;
  final List<AppSliderMarker> markers;
  final ValueChanged<double>? onChanged, onChangeStart, onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accent = layout?.accent == null
        ? cs.primaryContainer
        : Color(layout!.accent!);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 36,
        child: AppSlider(
          value: value,
          secondaryTrackValue: buffer,
          max: max,
          trackHeight: trackHeight,
          classicTrackHeight: layout == null ? null : trackHeight,
          style: layout == null
              ? AppSliderStyle.adaptive
              : layout!.expressiveTimeline
              ? AppSliderStyle.expressive
              : AppSliderStyle.classic,
          trackGap: 6,
          thumbHeight: 24,
          activeTrackColor: accent,
          secondaryActiveTrackColor: accent.withValues(alpha: 0.5),
          inactiveTrackColor: accent.withValues(alpha: 0.2),
          thumbColor: layout == null ? cs.onPrimaryContainer : accent,
          showStopIndicator: false,
          padding: EdgeInsets.zero,
          markers: markers,
          onChangeStart: onChangeStart,
          onChanged: onChanged,
          onChangeEnd: onChangeEnd,
        ),
      ),
    );
  }
}

Color _skipColor(SkipType type) {
  switch (type) {
    case SkipType.opening:
      return const Color(0x664CD964);
    case SkipType.ending:
      return const Color(0x66BA68C8);
    case SkipType.mixedOpening:
      return const Color(0x664FC3F7);
    case SkipType.mixedEnding:
      return const Color(0x66FF6B6B);
    case SkipType.recap:
      return const Color(0x66FFD54F);
  }
}
