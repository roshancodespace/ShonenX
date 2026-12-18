import 'package:flutter/rendering.dart';

class SubtitleCue {
  final Duration start;
  final Duration end;
  final String text;
  final Alignment alignment;
  final Offset? position;
  final VttCueSettings? vtt;
  final List<SubtitleRun> runs;

  const SubtitleCue({
    required this.start,
    required this.end,
    required this.text,
    this.alignment = Alignment.bottomCenter,
    this.position,
    this.vtt,
    this.runs = const [],
  });

  SubtitleCue withText(String value) => value == text
      ? this
      : SubtitleCue(
          start: start,
          end: end,
          text: value,
          alignment: alignment,
          position: position,
          vtt: vtt,
        );
}

class SubtitleRun {
  final String text;
  final TextStyle style;

  const SubtitleRun(this.text, this.style);
}

enum VttVertical { horizontal, rightToLeft, leftToRight }

class VttCueSettings {
  final TextAlign align;
  final double? position;
  final double? positionAnchor;
  final double size;
  final int? lineNumber;
  final double? linePercent;
  final double lineAnchor;
  final VttVertical vertical;
  final VttRegion? region;

  const VttCueSettings({
    this.align = TextAlign.center,
    this.position,
    this.positionAnchor,
    this.size = 1,
    this.lineNumber,
    this.linePercent,
    this.lineAnchor = 0,
    this.vertical = VttVertical.horizontal,
    this.region,
  });
}

class VttRegion {
  final double width;
  final int lines;
  final Offset regionAnchor;
  final Offset viewportAnchor;

  const VttRegion({
    this.width = 1,
    this.lines = 3,
    this.regionAnchor = const Offset(0, 1),
    this.viewportAnchor = const Offset(0, 1),
  });
}
