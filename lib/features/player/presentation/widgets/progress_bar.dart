import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/domain/aniskip_prefs.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/shared/widgets/app_slider.dart';

class ProgressBar extends StatefulWidget {
  final List<AniSkipStamp> aniSkips;
  final VideoEngine engine;
  final double trackHeight;

  const ProgressBar({super.key, required this.aniSkips, required this.engine, this.trackHeight = 8});

  @override
  State<ProgressBar> createState() => _ProgressBarState();
}

class _ProgressBarState extends State<ProgressBar> {
  double? _dragPosition;
  int _seekRequest = 0;
  Timer? _seekTimeout;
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
    }
  }

  @override
  void dispose() {
    _seekTimeout?.cancel();
    widget.engine.positionNotifier.removeListener(_onPosition);
    super.dispose();
  }

  void _preview(double position) {
    ++_seekRequest;
    _seekTimeout?.cancel();
    _waitingForPosition = false;
    setState(() => _dragPosition = position);
  }

  void _clearPreview() {
    _seekTimeout?.cancel();
    _waitingForPosition = false;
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
    final cs = Theme.of(context).colorScheme;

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

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            height: 36,
            child: AppSlider(
              value: current,
              secondaryTrackValue: bfr,
              min: 0.0,
              max: safeMax,
              trackHeight: widget.trackHeight,
              trackGap: 6.0,
              thumbHeight: 24.0,
              activeTrackColor: cs.primaryContainer,
              secondaryActiveTrackColor: cs.primaryContainer.withValues(
                alpha: 0.5,
              ),
              inactiveTrackColor: cs.primaryContainer.withValues(alpha: 0.2),
              thumbColor: cs.onPrimaryContainer,
              showStopIndicator: false,
              padding: EdgeInsets.zero,
              markers: markers,
              onChangeStart: dur > 0 ? _preview : null,
              onChanged: dur > 0 ? _preview : null,
              onChangeEnd: dur > 0 ? _seek : null,
            ),
          ),
        );
      },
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
