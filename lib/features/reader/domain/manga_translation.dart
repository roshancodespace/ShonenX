import 'dart:convert';

/// A translated text block placed on a manga page.
///
/// Coordinates are normalized to the full page image (0.0 to 1.0) with the
/// origin at the top-left corner.
class TranslatedTextRegion {
  final double x;
  final double y;
  final double width;
  final double height;
  final String text;

  const TranslatedTextRegion({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.text,
  });

  Map<String, dynamic> toJson() => {
    'x': x,
    'y': y,
    'width': width,
    'height': height,
    'text': text,
  };

  factory TranslatedTextRegion.fromJson(Map<String, dynamic> json) {
    return TranslatedTextRegion(
      x: ((json['x'] as num?) ?? 0).toDouble(),
      y: ((json['y'] as num?) ?? 0).toDouble(),
      width: ((json['width'] as num?) ?? 0).toDouble(),
      height: ((json['height'] as num?) ?? 0).toDouble(),
      text: (json['text'] ?? '').toString(),
    );
  }
}

/// The result of translating one manga page.
class MangaPageTranslation {
  final List<TranslatedTextRegion> regions;
  final String providerName;

  const MangaPageTranslation({
    required this.regions,
    required this.providerName,
  });

  bool get hasText => regions.isNotEmpty;

  Map<String, dynamic> toJson() => {
    'providerName': providerName,
    'regions': regions.map((r) => r.toJson()).toList(),
  };

  factory MangaPageTranslation.fromJson(Map<String, dynamic> json) {
    final rawRegions = json['regions'];
    final regions = <TranslatedTextRegion>[];
    if (rawRegions is List) {
      for (final item in rawRegions) {
        if (item is Map) {
          final region = TranslatedTextRegion.fromJson(
            Map<String, dynamic>.from(item),
          );
          if (region.text.trim().isNotEmpty &&
              region.width > 0 &&
              region.height > 0) {
            regions.add(region);
          }
        }
      }
    }
    return MangaPageTranslation(
      regions: List.unmodifiable(regions),
      providerName: (json['providerName'] ?? '').toString(),
    );
  }
}

/// Parses the JSON returned by vision models into normalized page regions.
///
/// Supports both Gemini-style `box_2d` coordinates
/// (`[ymin, xmin, ymax, xmax]`) and plain `box` rectangles
/// (`[x, y, width, height]`). Coordinates may be 0..1 or 0..1000.
List<TranslatedTextRegion> parseMangaTranslationRegions(String raw) {
  final cleaned = _stripCodeFence(raw.trim());
  final dynamic decoded = _decodeJsonPayload(cleaned);
  final List<dynamic>? list = switch (decoded) {
    Map() => _regionsFromMap(decoded),
    List() => decoded,
    _ => null,
  };
  if (list == null) {
    throw const FormatException('Manga translation response has no regions');
  }

  final regions = <TranslatedTextRegion>[];
  for (final item in list) {
    if (item is! Map) continue;
    final text =
        (item['text'] ??
                item['translated_text'] ??
                item['translation'] ??
                item['translated'] ??
                '')
            .toString()
            .trim();
    if (text.isEmpty) continue;

    final region = _parseRegionBox(item, text);
    if (region != null) regions.add(region);
    if (regions.length >= _maxRegions) break;
  }
  return List.unmodifiable(regions);
}

const int _maxRegions = 120;
const int _maxRegionTextLength = 600;

List<dynamic>? _regionsFromMap(Map<dynamic, dynamic> map) {
  for (final key in const ['regions', 'items', 'texts', 'blocks']) {
    final value = map[key];
    if (value is List) return value;
  }
  if (map.containsKey('text') || map.containsKey('box_2d')) {
    return [map];
  }
  return null;
}

TranslatedTextRegion? _parseRegionBox(Map<dynamic, dynamic> item, String text) {
  final rawBox = item['box_2d'] ?? item['box'] ?? item['bbox'] ?? item['rect'];
  final bool isBox2d = item['box_2d'] != null;

  double x, y, width, height;
  if (rawBox is List && rawBox.length == 4) {
    final values = rawBox.map(_toDouble).toList();
    if (values.any((v) => v == null || !v.isFinite)) return null;
    final nums = values.cast<double>();
    final scale = nums.any((v) => v.abs() > 1.5) ? 1000.0 : 1.0;
    if (isBox2d) {
      final yMin = nums[0] / scale;
      final xMin = nums[1] / scale;
      final yMax = nums[2] / scale;
      final xMax = nums[3] / scale;
      x = xMin;
      y = yMin;
      width = xMax - xMin;
      height = yMax - yMin;
    } else {
      x = nums[0] / scale;
      y = nums[1] / scale;
      width = nums[2] / scale;
      height = nums[3] / scale;
    }
  } else if (rawBox is Map) {
    final x1 = _toDouble(rawBox['x'] ?? rawBox['left']);
    final y1 = _toDouble(rawBox['y'] ?? rawBox['top']);
    final w = _toDouble(rawBox['width'] ?? rawBox['w']);
    final h = _toDouble(rawBox['height'] ?? rawBox['h']);
    if (x1 == null || y1 == null || w == null || h == null) return null;
    final scale = [x1, y1, w, h].any((v) => v.abs() > 1.5) ? 1000.0 : 1.0;
    x = x1 / scale;
    y = y1 / scale;
    width = w / scale;
    height = h / scale;
  } else {
    return null;
  }

  if (!x.isFinite || !y.isFinite || !width.isFinite || !height.isFinite) {
    return null;
  }

  x = x.clamp(0.0, 1.0);
  y = y.clamp(0.0, 1.0);
  width = width.clamp(0.0, 1.0 - x);
  height = height.clamp(0.0, 1.0 - y);
  if (width < 0.005 || height < 0.005) return null;

  final clippedText = text.length > _maxRegionTextLength
      ? text.substring(0, _maxRegionTextLength)
      : text;

  return TranslatedTextRegion(
    x: x,
    y: y,
    width: width,
    height: height,
    text: clippedText,
  );
}

double? _toDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}

String _stripCodeFence(String input) {
  var text = input;
  if (text.startsWith('```')) {
    text = text.replaceFirst(RegExp(r'^```[a-zA-Z0-9_-]*\s*'), '');
    if (text.endsWith('```')) {
      text = text.substring(0, text.length - 3);
    }
  }
  return text.trim();
}

dynamic _decodeJsonPayload(String text) {
  try {
    return _jsonDecodeOrNull(text) ?? _decodeEmbeddedJson(text);
  } catch (_) {
    return _decodeEmbeddedJson(text);
  }
}

dynamic _jsonDecodeOrNull(String text) {
  try {
    return _jsonDecode(text);
  } catch (_) {
    return null;
  }
}

dynamic _decodeEmbeddedJson(String text) {
  for (final pair in const [('{', '}'), ('[', ']')]) {
    final start = text.indexOf(pair.$1);
    final end = text.lastIndexOf(pair.$2);
    if (start >= 0 && end > start) {
      final candidate = text.substring(start, end + 1);
      final decoded = _jsonDecodeOrNull(candidate);
      if (decoded != null) return decoded;
    }
  }
  throw const FormatException('Manga translation response is not valid JSON');
}

dynamic _jsonDecode(String source) => jsonDecode(source);
