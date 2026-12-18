import 'package:flutter/rendering.dart';
import 'package:shonenx/features/player/utils/subtitle_cue.dart';
import 'package:shonenx/features/player/utils/parsers/srt_parser.dart';
import 'package:shonenx/features/player/utils/parsers/subtitle_markup.dart';
import 'package:shonenx/features/player/utils/parsers/subtitle_parser_base.dart';

final _whitespace = RegExp(r'\s+');
final _header = RegExp(r'^WEBVTT(?:[ \t]|$)');
final _note = RegExp(r'^NOTE(?:[ \t]|$)');

class VttParser extends BaseSubtitleParser {
  const VttParser();

  @override
  List<SubtitleCue> parse(String content) {
    final regions = <String, VttRegion>{};
    final cues = <SubtitleCue>[];
    final styles = <String, TextStyle>{};
    for (final block in content.split(subtitleBlockBreak)) {
      final lines = block.split('\n');
      final first = lines.first.trim();
      if (_header.hasMatch(first) || _note.hasMatch(first)) continue;
      if (first == 'STYLE') {
        if (cues.isEmpty) readCueStyles(lines.skip(1).join('\n'), styles);
        continue;
      }
      if (first == 'REGION') {
        final settings = _settings(lines.skip(1).join(' '));
        final id = settings['id'];
        if (id != null) {
          regions[id] = VttRegion(
            width: _percent(settings['width']) ?? 1,
            lines: (int.tryParse(settings['lines'] ?? '') ?? 3).clamp(1, 100),
            regionAnchor:
                _point(settings['regionanchor']) ?? const Offset(0, 1),
            viewportAnchor:
                _point(settings['viewportanchor']) ?? const Offset(0, 1),
          );
        }
        continue;
      }
      var index = 0;
      var timing = subtitleTiming.firstMatch(lines[index]);
      if (timing == null && lines.length > 1 && !first.contains('-->')) {
        timing = subtitleTiming.firstMatch(lines[++index]);
      }
      if (timing == null) continue;
      final (start, end) = cueTimes(timing);
      if (start >= end) continue;
      final body = parseCueText(
        lines.skip(index + 1).join('\n').trimRight(),
        styles: styles,
      );
      if (body.text.trim().isEmpty) continue;
      final settings = _settings(timing[9] ?? '');
      final line = (settings['line'] ?? '').split(',');
      final position = (settings['position'] ?? '').split(',');
      final vertical = switch (settings['vertical']) {
        'rl' => VttVertical.rightToLeft,
        'lr' => VttVertical.leftToRight,
        _ => VttVertical.horizontal,
      };
      final lineNumber = int.tryParse(line.first);
      final linePercent = _percent(line.first);
      final size = _percent(settings['size']);
      cues.add(
        SubtitleCue(
          start: start,
          end: end,
          text: body.text,
          runs: body.runs,
          vtt: VttCueSettings(
            align: switch (settings['align']) {
              'start' => TextAlign.start,
              'end' => TextAlign.end,
              'left' => TextAlign.left,
              'right' => TextAlign.right,
              _ => TextAlign.center,
            },
            position: _percent(position.first),
            positionAnchor: switch (position.last) {
              'line-left' || 'start' => 0,
              'center' || 'middle' => 0.5,
              'line-right' || 'end' => 1,
              _ => null,
            },
            lineNumber: lineNumber,
            linePercent: linePercent,
            lineAnchor: switch (line.last) {
              'center' || 'middle' => 0.5,
              'end' => 1,
              _ => 0,
            },
            size: size ?? 1,
            vertical: vertical,
            region:
                vertical == VttVertical.horizontal &&
                    lineNumber == null &&
                    linePercent == null &&
                    size == null
                ? regions[settings['region']]
                : null,
          ),
        ),
      );
    }
    return cues;
  }
}

Map<String, String> _settings(String value) => {
  for (final setting in value.split(_whitespace))
    if (setting.indexOf(':') case final split when split > 0)
      setting.substring(0, split): setting.substring(split + 1),
};

double? _percent(String? value) {
  if (value == null || !value.endsWith('%')) return null;
  final number = double.tryParse(value.substring(0, value.length - 1));
  return number != null && number >= 0 && number <= 100 ? number / 100 : null;
}

Offset? _point(String? value) {
  final parts = value?.split(',');
  if (parts == null || parts.length != 2) return null;
  final x = _percent(parts.first);
  final y = _percent(parts.last);
  return x == null || y == null ? null : Offset(x, y);
}
