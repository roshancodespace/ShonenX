import 'package:flutter/rendering.dart';
import 'package:shonenx/features/player/utils/subtitle_cue.dart';
import 'package:shonenx/features/player/utils/parsers/srt_parser.dart';
import 'package:shonenx/features/player/utils/parsers/subtitle_parser_base.dart';

final _time = RegExp(r'^(\d+):(\d{2}):(\d{2})\.(\d{1,3})$');
final _overrides = RegExp(r'\{([^}]*)\}');
final _commands = RegExp(r'\\(an|a|b|i|u|p)(-?\d+)(?![\da-z])');
final _position = RegExp(
  r'\\pos\(\s*(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)\s*\)',
);

typedef _AssStyle = ({int alignment, TextStyle text});

class AssParser extends BaseSubtitleParser {
  const AssParser();

  @override
  List<SubtitleCue> parse(String content) {
    final cues = <SubtitleCue>[];
    final styles = <String, _AssStyle>{};
    var section = '';
    var fields = <String>[];
    double? xResolution;
    double? yResolution;

    for (final raw in content.split('\n')) {
      final line = raw.trimLeft();
      if (line.startsWith('[')) {
        section = line.trimRight().toLowerCase();
        fields = [];
        continue;
      }
      final colon = line.indexOf(':');
      if (colon < 0) continue;
      final key = line.substring(0, colon).trim().toLowerCase();
      final value = line.substring(colon + 1).trimLeft();
      if (section == '[script info]') {
        if (key == 'playresx') xResolution = double.tryParse(value.trim());
        if (key == 'playresy') yResolution = double.tryParse(value.trim());
        continue;
      }
      if (key == 'format') {
        fields = value.toLowerCase().split(',').map((s) => s.trim()).toList();
        continue;
      }
      final legacy = section == '[v4 styles]';
      if ((legacy || section == '[v4+ styles]') && key == 'style') {
        final columns = value.split(',').map((s) => s.trim()).toList();
        final name = _field(fields, columns, 'name');
        if (name.isEmpty) continue;
        final align = int.tryParse(_field(fields, columns, 'alignment')) ?? 2;
        styles[name] = (
          alignment: legacy ? _legacyAlignment(align) : align.clamp(1, 9),
          text: TextStyle(
            fontWeight: _field(fields, columns, 'bold') == '-1'
                ? FontWeight.bold
                : null,
            fontStyle: _field(fields, columns, 'italic') == '-1'
                ? FontStyle.italic
                : null,
            decoration: _field(fields, columns, 'underline') == '-1'
                ? TextDecoration.underline
                : null,
          ),
        );
        continue;
      }
      if (section != '[events]' || key != 'dialogue') continue;

      final format = fields.isEmpty
          ? const [
              'layer',
              'start',
              'end',
              'style',
              'name',
              'marginl',
              'marginr',
              'marginv',
              'effect',
              'text',
            ]
          : fields;
      if (format.last != 'text') continue;
      final columns = _dialogueFields(value, format.length);
      if (columns == null) continue;
      final start = _parseTime(_field(format, columns, 'start'));
      final end = _parseTime(_field(format, columns, 'end'));
      if (start == null || end == null || start >= end) continue;
      final style =
          styles[_field(format, columns, 'style')] ?? styles['Default'];
      var alignment = style?.alignment ?? 2;
      final textStyle = style?.text ?? const TextStyle();
      var inlineStyle = textStyle;
      var drawing = false;
      Offset? position;
      final parts = <SubtitleRun>[];
      final plain = StringBuffer();
      final body = columns.last.trimRight();

      void append(String value) {
        if (drawing || value.isEmpty) return;
        final text = value
            .replaceAll(r'\N', '\n')
            .replaceAll(r'\n', '\n')
            .replaceAll(r'\h', '\u00a0');
        plain.write(text);
        parts.add(SubtitleRun(text, inlineStyle));
      }

      var offset = 0;
      for (final block in _overrides.allMatches(body)) {
        append(body.substring(offset, block.start));
        offset = block.end;
        final tags = block[1]!;
        final point = _position.firstMatch(tags);
        if (point != null && position == null) {
          final width = xResolution ?? (yResolution ?? 288) * 4 / 3;
          final height = yResolution ?? width * 3 / 4;
          if (width > 0 && height > 0) {
            position = Offset(
              double.parse(point[1]!) / width,
              double.parse(point[2]!) / height,
            );
          }
        }

        for (final tag in _commands.allMatches(tags)) {
          final value = int.parse(tag[2]!);
          switch (tag[1]) {
            case 'an':
              if (value >= 1 && value <= 9) alignment = value;
            case 'a':
              alignment = _legacyAlignment(value);
            case 'p':
              drawing = value > 0;
            case 'b':
              inlineStyle = inlineStyle.copyWith(
                fontWeight: value == 0 ? FontWeight.normal : FontWeight.bold,
              );
            case 'i':
              inlineStyle = inlineStyle.copyWith(
                fontStyle: value == 0 ? FontStyle.normal : FontStyle.italic,
              );
            case 'u':
              inlineStyle = inlineStyle.copyWith(
                decoration: value == 0
                    ? TextDecoration.none
                    : TextDecoration.underline,
              );
          }
        }
      }
      append(body.substring(offset));
      final text = plain.toString();
      if (text.trim().isEmpty) continue;
      cues.add(
        SubtitleCue(
          start: start,
          end: end,
          text: text,
          runs: parts.any((part) => part.style != const TextStyle())
              ? parts
              : const [],
          alignment: subtitleAlignment(alignment),
          position: position,
        ),
      );
    }
    return cues;
  }

  Duration? _parseTime(String value) {
    final match = _time.firstMatch(value);
    return match == null
        ? null
        : parseDuration(match[1], match[2], match[3], match[4]);
  }
}

String _field(List<String> fields, List<String> columns, String name) {
  final index = fields.indexOf(name);
  return index < 0 || index >= columns.length ? '' : columns[index].trim();
}

List<String>? _dialogueFields(String value, int count) {
  final fields = <String>[];
  var offset = 0;
  for (var i = 1; i < count; i++) {
    final comma = value.indexOf(',', offset);
    if (comma < 0) return null;
    fields.add(value.substring(offset, comma));
    offset = comma + 1;
  }
  return fields..add(value.substring(offset));
}

int _legacyAlignment(int alignment) => switch (alignment) {
  1 || 2 || 3 => alignment,
  5 || 6 || 7 => alignment + 2,
  9 || 10 || 11 => alignment - 5,
  _ => 2,
};
