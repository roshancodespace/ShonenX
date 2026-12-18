import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/player/utils/parsers/ass_parser.dart';
import 'package:shonenx/features/player/utils/parsers/srt_parser.dart';
import 'package:shonenx/features/player/utils/parsers/vtt_parser.dart';
import 'package:shonenx/features/player/utils/subtitle_cue.dart';

export 'package:shonenx/features/player/utils/subtitle_cue.dart';

class SubtitleParser {
  static final _log = AppLogger.scope(SubtitleParser);
  static final _windowsPath = RegExp(r'^[a-zA-Z]:[\\/]');
  static final _ass = RegExp(
    r'^\s*\[(?:Script Info|V4\+? Styles|Events)\]\s*$',
    multiLine: true,
    caseSensitive: false,
  );
  static final _vtt = RegExp(r'^WEBVTT(?:\s|$)');

  static Future<List<SubtitleCue>> parseFromUrl(
    String url, {
    required HTTP httpClient,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.tryParse(url);
      final Uint8List bytes;
      if (uri?.scheme == 'file') {
        bytes = await File.fromUri(uri!).readAsBytes();
      } else if (uri?.hasScheme != true || _windowsPath.hasMatch(url)) {
        bytes = await File(url).readAsBytes();
      } else {
        final response = await httpClient.get(url, headers: headers);
        if (response.statusCode != 200) {
          _log.w('Failed to fetch subtitle. Status: ${response.statusCode}');
          return const [];
        }
        bytes = response.bodyBytes;
      }
      return await compute(_parseBytes, bytes);
    } catch (e, st) {
      _log.e('Error fetching subtitle', e, st);
      return const [];
    }
  }

  static List<SubtitleCue> _parseBytes(Uint8List bytes) {
    if (bytes.length >= 2) {
      final bom = (bytes[0] << 8) | bytes[1];
      if (bom == 0xfffe || bom == 0xfeff) {
        final data = ByteData.sublistView(bytes);
        final endian = bom == 0xfffe ? Endian.little : Endian.big;
        return parseString(
          String.fromCharCodes([
            for (var i = 2; i + 1 < bytes.length; i += 2)
              data.getUint16(i, endian),
          ]),
        );
      }
    }
    try {
      return parseString(utf8.decode(bytes));
    } on FormatException {
      return parseString(latin1.decode(bytes));
    }
  }

  static List<SubtitleCue> parseString(String content) {
    final normalized = content
        .replaceFirst('\ufeff', '')
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .trimLeft();
    final parser = _vtt.hasMatch(normalized)
        ? const VttParser()
        : _ass.hasMatch(normalized)
        ? const AssParser()
        : const SrtParser();
    final indexed = parser.parse(normalized).indexed.toList();
    indexed.sort((a, b) {
      final time = a.$2.start.compareTo(b.$2.start);
      return time == 0 ? a.$1.compareTo(b.$1) : time;
    });
    return List.unmodifiable(indexed.map((entry) => entry.$2));
  }
}
