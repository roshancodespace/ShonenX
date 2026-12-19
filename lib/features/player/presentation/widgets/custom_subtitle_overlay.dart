import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:shonenx/features/player/domain/subtitle_prefs.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/subtitle_layout.dart';
import 'package:shonenx/features/player/providers/custom_subtitle_provider.dart';
import 'package:shonenx/features/player/providers/subtitle_prefs_provider.dart';
import 'package:shonenx/features/player/utils/subtitle_cue.dart';
import 'package:shonenx/features/player/utils/subtitle_timeline.dart';

class CustomSubtitleOverlay extends ConsumerWidget {
  final VideoEngine engine;
  final double scaleFactor;
  final BoxFit fit;

  const CustomSubtitleOverlay({
    super.key,
    required this.engine,
    this.scaleFactor = 1.0,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(subtitlePrefsProvider);
    if (!prefs.useCustomSubtitle) return const SizedBox.shrink();

    final cues = ref.watch(customSubtitleProvider).asData?.value;
    if (cues == null || cues.isEmpty) return const SizedBox.shrink();

    return Positioned.fill(
      child: IgnorePointer(
        child: SubtitleCueView(
          engine: engine,
          cues: cues,
          prefs: prefs,
          scale: scaleFactor,
          fit: fit,
        ),
      ),
    );
  }
}

class SubtitleCueView extends StatefulWidget {
  final VideoEngine engine;
  final List<SubtitleCue> cues;
  final SubtitlePrefs prefs;
  final double scale;
  final BoxFit fit;

  const SubtitleCueView({
    super.key,
    required this.engine,
    required this.cues,
    required this.prefs,
    required this.scale,
    required this.fit,
  });

  @override
  State<SubtitleCueView> createState() => _SubtitleViewState();
}

class _SubtitleViewState extends State<SubtitleCueView> {
  late SubtitleTimeline _timeline;
  late List<SubtitleCue> _active;

  @override
  void initState() {
    super.initState();
    _timeline = SubtitleTimeline(widget.cues);
    _active = _timeline.at(widget.engine.positionNotifier.value);
    widget.engine.positionNotifier.addListener(_positionChanged);
  }

  @override
  void didUpdateWidget(SubtitleCueView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.engine != widget.engine) {
      oldWidget.engine.positionNotifier.removeListener(_positionChanged);
      widget.engine.positionNotifier.addListener(_positionChanged);
    }
    if (oldWidget.cues != widget.cues) {
      _timeline = SubtitleTimeline(widget.cues);
    }
    _active = _timeline.at(widget.engine.positionNotifier.value);
  }

  @override
  void dispose() {
    widget.engine.positionNotifier.removeListener(_positionChanged);
    super.dispose();
  }

  void _positionChanged() {
    final active = _timeline.at(widget.engine.positionNotifier.value);
    if (!listEquals(_active, active)) setState(() => _active = active);
  }

  @override
  Widget build(BuildContext context) {
    if (_active.isEmpty) return const SizedBox.shrink();
    final prefs = widget.prefs;
    final fontSize =
        getResponsiveSubtitleSize(
          MediaQuery.sizeOf(context).width,
          prefs.fontSize,
        ) *
        widget.scale;
    final appStyle = Theme.of(context).textTheme.bodyMedium;
    final fill = getSubtitleTextStyle(prefs, fontSize, appStyle: appStyle);
    final stroke = getSubtitleStrokeStyle(prefs, fontSize, appStyle: appStyle);
    final directions = [
      for (final cue in _active)
        Bidi.startsWithRtl(cue.text) ? TextDirection.rtl : TextDirection.ltr,
    ];
    final textScaler = MediaQuery.textScalerOf(context);
    final children = [
      for (var i = 0; i < _active.length; i++)
        LayoutId(
          id: i,
          child: _CueText(
            cue: _active[i],
            prefs: prefs,
            fill: fill,
            stroke: stroke,
            direction: directions[i],
            textScaler: textScaler,
          ),
        ),
    ];
    final frame = widget.engine;
    Widget layout(Size videoSize) => ClipRect(
      child: CustomMultiChildLayout(
        delegate: SubtitleLayout(
          cues: _active,
          directions: directions,
          fit: widget.fit,
          videoSize: videoSize,
          lineHeight: textScaler.scale(fontSize) * prefs.lineHeight,
          edgePadding: prefs.bottomPadding * widget.scale,
          sidePadding: 24 * widget.scale,
        ),
        children: children,
      ),
    );
    return RepaintBoundary(
      child: frame is VideoFrameGeometry
          ? ValueListenableBuilder<Size>(
              valueListenable: (frame as VideoFrameGeometry).videoSizeNotifier,
              builder: (context, size, child) => layout(size),
            )
          : layout(Size.zero),
    );
  }
}

class _CueText extends StatelessWidget {
  final SubtitleCue cue;
  final SubtitlePrefs prefs;
  final TextStyle fill;
  final TextStyle? stroke;
  final TextDirection direction;
  final TextScaler textScaler;

  const _CueText({
    required this.cue,
    required this.prefs,
    required this.fill,
    required this.stroke,
    required this.direction,
    required this.textScaler,
  });

  @override
  Widget build(BuildContext context) {
    final align =
        cue.vtt?.align ??
        switch (cue.alignment.x) {
          < 0 => TextAlign.left,
          > 0 => TextAlign.right,
          _ => TextAlign.center,
        };
    final isVtt = cue.vtt != null;
    final background = prefs.bg;
    final visibleBackground = background.a > 0;
    final textBackground = isVtt && visibleBackground ? background : null;
    final text = Stack(
      alignment: Alignment.topLeft,
      fit: StackFit.passthrough,
      children: [
        if (stroke case final style?)
          ExcludeSemantics(
            child: _text(
              style,
              align,
              outline: true,
              background: textBackground,
            ),
          ),
        _text(fill, align, background: stroke == null ? textBackground : null),
      ],
    );
    final child = isVtt || !visibleBackground
        ? text
        : DecoratedBox(
            decoration: BoxDecoration(
              color: background,
              borderRadius: const BorderRadius.all(Radius.circular(4)),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: prefs.padding * 1.5,
                vertical: prefs.padding * 0.5,
              ),
              child: text,
            ),
          );
    return switch (cue.vtt?.vertical) {
      VttVertical.rightToLeft ||
      VttVertical.leftToRight => RotatedBox(quarterTurns: 1, child: child),
      _ => child,
    };
  }

  Widget _text(
    TextStyle style,
    TextAlign align, {
    bool outline = false,
    Color? background,
  }) {
    return RichText(
      text: TextSpan(
        style: style.copyWith(backgroundColor: background),
        text: cue.runs.isEmpty ? cue.text : null,
        children: cue.runs.isEmpty
            ? null
            : [
                for (final run in cue.runs)
                  TextSpan(
                    text: run.text,
                    style: TextStyle(
                      color: outline ? null : run.style.color,
                      backgroundColor: outline || stroke == null
                          ? run.style.backgroundColor
                          : null,
                      fontWeight: run.style.fontWeight,
                      fontStyle: run.style.fontStyle,
                      decoration: run.style.decoration,
                    ),
                  ),
              ],
      ),
      textAlign: align,
      textDirection: direction,
      textScaler: textScaler,
      textWidthBasis: cue.vtt == null
          ? TextWidthBasis.longestLine
          : TextWidthBasis.parent,
    );
  }
}
