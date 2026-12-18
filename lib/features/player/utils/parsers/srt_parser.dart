import 'package:shonenx/features/player/utils/subtitle_cue.dart';
import 'package:shonenx/features/player/utils/parsers/subtitle_markup.dart';
import 'package:shonenx/features/player/utils/parsers/subtitle_parser_base.dart';
import 'package:flutter/rendering.dart';

final subtitleTiming = RegExp(
  r'^\s*(?:(\d+):)?(\d{1,2}):(\d{1,2})[.,](\d{1,3})[ \t]*-->[ \t]*(?:(\d+):)?(\d{1,2}):(\d{1,2})[.,](\d{1,3})(?:[ \t]+(.*))?$',
);
final subtitleBlockBreak = RegExp(r'\n(?:[ \t]*\n)+');
final _alignmentTag = RegExp(r'\{\\an([1-9])\}');
final _assTags = RegExp(r'\{\\[^}]*\}');

Alignment subtitleAlignment(int value) => Alignment(
  ((value - 1) % 3 - 1).toDouble(),
  (1 - (value - 1) ~/ 3).toDouble(),
);

class SrtParser extends BaseSubtitleParser {
  const SrtParser();

  @override
  List<SubtitleCue> parse(String content) {
    final cues = <SubtitleCue>[];
    for (final block in content.split(subtitleBlockBreak)) {
      final lines = block.split('\n');
      final first = lines.indexWhere((line) => line.trim().isNotEmpty);
      if (first < 0) continue;
      final index = int.tryParse(lines[first].trim()) == null
          ? first
          : first + 1;
      if (index >= lines.length - 1) continue;
      final timing = subtitleTiming.firstMatch(lines[index]);
      if (timing == null) continue;
      final (start, end) = cueTimes(timing);
      if (start >= end) continue;

      final raw = lines.skip(index + 1).join('\n').trimRight();
      final alignment = _alignmentTag.firstMatch(raw)?[1];
      final body = parseCueText(
        raw
            .replaceAll(_assTags, '')
            .replaceAll(r'\N', '\n')
            .replaceAll(r'\n', '\n'),
      );
      if (body.text.trim().isEmpty) continue;
      cues.add(
        SubtitleCue(
          start: start,
          end: end,
          text: body.text,
          runs: body.runs,
          alignment: alignment == null
              ? Alignment.bottomCenter
              : subtitleAlignment(int.parse(alignment)),
        ),
      );
    }
    return cues;
  }
}
