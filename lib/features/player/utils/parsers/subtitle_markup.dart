import 'package:flutter/rendering.dart';
import 'package:html/parser.dart' as html;
import 'package:shonenx/features/player/utils/subtitle_cue.dart';

final _tags = RegExp(r'<(/?)([a-zA-Z][\w-]*|\d[^>]*)\b([^>]*)>');
final _entities = RegExp(r'&(?:#\d+|#[xX][\da-fA-F]+|[a-zA-Z]\w*);');
final _classes = RegExp(r'^((?:\.[\w-]+)+)');
final _comments = RegExp(r'/\*[\s\S]*?\*/');
final _cueRule = RegExp(r'::cue(?:\(([\w.-]+)\))?\s*\{([^{}]*)\}');
final _hexColor = RegExp(r'^#(?:[\da-f]{6}|[\da-f]{3})$');
const _colors = {
  'white': Color(0xffffffff),
  'lime': Color(0xff00ff00),
  'cyan': Color(0xff00ffff),
  'red': Color(0xffff0000),
  'yellow': Color(0xffffff00),
  'magenta': Color(0xffff00ff),
  'blue': Color(0xff0000ff),
  'black': Color(0xff000000),
};

typedef CueText = ({String text, List<SubtitleRun> runs});

void readCueStyles(String css, Map<String, TextStyle> styles) {
  for (final rule in _cueRule.allMatches(css.replaceAll(_comments, ''))) {
    final selector = rule[1] ?? '';
    var style = styles[selector] ?? const TextStyle();
    for (final declaration in rule[2]!.split(';')) {
      final colon = declaration.indexOf(':');
      if (colon < 0) continue;
      final value = declaration.substring(colon + 1).trim().toLowerCase();
      switch (declaration.substring(0, colon).trim().toLowerCase()) {
        case 'color':
          style = style.copyWith(color: _color(value));
        case 'background' || 'background-color':
          style = style.copyWith(backgroundColor: _color(value));
        case 'font-weight':
          if (value == 'bold' || value == 'normal') {
            style = style.copyWith(
              fontWeight: value == 'bold' ? FontWeight.bold : FontWeight.normal,
            );
          }
        case 'font-style':
          if (value == 'italic' || value == 'normal') {
            style = style.copyWith(
              fontStyle: value == 'italic'
                  ? FontStyle.italic
                  : FontStyle.normal,
            );
          }
        case 'text-decoration':
          if (value == 'underline' || value == 'none') {
            style = style.copyWith(
              decoration: value == 'underline'
                  ? TextDecoration.underline
                  : TextDecoration.none,
            );
          }
      }
    }
    styles[selector] = style;
  }
}

CueText parseCueText(String input, {Map<String, TextStyle> styles = const {}}) {
  if (styles.isEmpty && !input.contains('<') && !input.contains('&')) {
    return (text: input, runs: const []);
  }
  final baseStyle = styles[''] ?? const TextStyle();
  final runs = <SubtitleRun>[];
  final stack = <(String, TextStyle)>[];
  final plain = StringBuffer();
  var hasStyle = false;

  void addText(String part) {
    if (part.isEmpty) return;
    final text = part.replaceAllMapped(_entities, (match) {
      final entity = match[0]!;
      return html.parseFragment(entity).text ?? entity;
    });
    final style = stack.isEmpty ? baseStyle : stack.last.$2;
    hasStyle |= style != const TextStyle();
    plain.write(text);
    runs.add(SubtitleRun(text, style));
  }

  var offset = 0;
  for (final tag in _tags.allMatches(input)) {
    addText(input.substring(offset, tag.start));
    offset = tag.end;
    final name = tag[2]!.toLowerCase();
    if (tag[1] == '/') {
      final index = stack.lastIndexWhere((entry) => entry.$1 == name);
      if (index >= 0) stack.removeRange(index, stack.length);
      continue;
    }
    final attributes = tag[3]!;
    if (name == 'br') addText('\n');
    final classes =
        _classes.firstMatch(attributes)?[1]?.substring(1).split('.') ??
        const <String>[];
    var style = switch (name) {
      'b' => const TextStyle(fontWeight: FontWeight.bold),
      'i' => const TextStyle(fontStyle: FontStyle.italic),
      'u' => const TextStyle(decoration: TextDecoration.underline),
      'c' => _classStyle(classes),
      'font' => _fontStyle(attributes),
      _ => null,
    };
    if (styles.isNotEmpty) {
      final tagStyle = styles[name];
      if (tagStyle != null) {
        style = (style ?? const TextStyle()).merge(tagStyle);
      }
      for (final className in classes) {
        final classStyle = styles['.$className'];
        final tagClassStyle = styles['$name.$className'];
        if (classStyle != null || tagClassStyle != null) {
          style = (style ?? const TextStyle())
              .merge(classStyle)
              .merge(tagClassStyle);
        }
      }
    }
    if (style != null) {
      final parent = stack.isEmpty ? baseStyle : stack.last.$2;
      stack.add((name, parent.merge(style)));
    }
  }
  addText(input.substring(offset));
  return (text: plain.toString(), runs: hasStyle ? runs : const []);
}

TextStyle _classStyle(List<String> names) {
  Color? foreground;
  Color? background;
  for (final name in names) {
    if (name.startsWith('bg_')) {
      background = _colors[name.substring(3)] ?? background;
    } else {
      foreground = _colors[name] ?? foreground;
    }
  }
  return TextStyle(color: foreground, backgroundColor: background);
}

final _fontColor = RegExp(
  r'''\bcolor\s*=\s*["']?(#[\da-f]{6}|#[\da-f]{3}|[a-z]+)\b''',
  caseSensitive: false,
);

TextStyle _fontStyle(String attributes) => TextStyle(
  color: _color(_fontColor.firstMatch(attributes)?[1]?.toLowerCase()),
);

Color? _color(String? value) {
  if (value == 'transparent') return const Color(0x00000000);
  if (value == null || !_hexColor.hasMatch(value)) return _colors[value];
  var digits = value.substring(1);
  if (digits.length == 3) digits = digits.split('').map((d) => d + d).join();
  return Color(0xff000000 | int.parse(digits, radix: 16));
}
