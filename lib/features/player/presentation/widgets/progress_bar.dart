import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/domain/aniskip_prefs.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/shared/widgets/app_slider.dart';

class ProgressBar extends StatefulWidget {
  final List<AniSkipStamp> aniSkips;
  final VideoEngine engine;

  const ProgressBar({super.key, required this.aniSkips, required this.engine});

  @override
  State<ProgressBar> createState() => _ProgressBarState();
}

class _ProgressBarState extends State<ProgressBar> {
  double? _dragPosition;
  int _seekRequest = 0;

  void _preview(double position) {
    ++_seekRequest;
    setState(() => _dragPosition = position);
  }

  Future<void> _seek(double position) async {
    final request = ++_seekRequest;
    try {
      await widget.engine.seekTo(
        Duration(milliseconds: (position * 1000).round()),
      );
    } catch (_) {
      // The stream may have changed while a seek was pending.
    } finally {
      if (mounted && request == _seekRequest) {
        setState(() => _dragPosition = null);
      }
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
              trackHeight: 8.0,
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
