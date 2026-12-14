import 'dart:convert';

import 'package:shonenx/core/network/http_client.dart';

extension HttpX on HTTP {
  Future<bool> isHLS(String url, {Map<String, String>? headers}) async {
    final path = url.split('?').first.split('#').first.toLowerCase();

    if (path.endsWith('.m3u8') || path.endsWith('.m3u')) {
      return true;
    }

    try {
      final response = await head(url, headers: headers);
      return response.headers?['content-type']?.toLowerCase().contains(
            'mpegurl',
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<List<M3U8Quality>> splitM3U8(
    String url, {
    Map<String, String>? headers,
  }) async {
    final uri = Uri.tryParse(url);

    if (uri == null ||
        uri.host == 'localhost' ||
        uri.host == '127.0.0.1' ||
        !await isHLS(url, headers: headers)) {
      return [];
    }

    try {
      final response = await get(url, headers: headers);

      if (response.statusCode != 200) return [];

      final lines = LineSplitter.split(response.body).toList();

      // Only process master playlists.
      if (!lines.any((line) => line.trim().startsWith('#EXT-X-STREAM-INF'))) {
        return [];
      }

      // Skip playlists with separate audio renditions.
      if (lines.any(
        (line) =>
            line.trim().toUpperCase().startsWith('#EXT-X-MEDIA:') &&
            RegExp(
              r'\bTYPE\s*=\s*"?AUDIO"?\b',
              caseSensitive: false,
            ).hasMatch(line),
      )) {
        return [];
      }

      // A variant with an AUDIO group or explicitly video-only CODECS
      // cannot safely be opened without its master playlist.
      final hasDependentVariant = lines.any((raw) {
        final line = raw.trim();
        if (!line.startsWith('#EXT-X-STREAM-INF:')) return false;
        if (RegExp(r'(?:^|[:,])\s*AUDIO\s*=', caseSensitive: false)
            .hasMatch(line)) {
          return true;
        }
        final codecs = _extract(line, r'CODECS\s*=\s*"([^"]+)"');
        if (codecs == null) return false;
        final entries = codecs.split(',').map((c) => c.trim().toLowerCase());
        return entries.isNotEmpty &&
            entries.every((c) => RegExp(
              r'^(avc[13]|hev1|hvc1|vp0[89]|av01|dvhe|dvh1|mp4v)(\.|$)',
            ).hasMatch(c));
      });
      if (hasDependentVariant) return [];

      return _parseQualities(lines, uri);
    } catch (_) {
      return [];
    }
  }

  List<M3U8Quality> _parseQualities(List<String> lines, Uri baseUri) {
    final qualities = <M3U8Quality>[];

    for (var i = 0; i < lines.length - 1; i++) {
      final line = lines[i].trim();

      if (!line.startsWith('#EXT-X-STREAM-INF')) continue;

      final streamUrl = lines[i + 1].trim();
      if (streamUrl.isEmpty || streamUrl.startsWith('#')) continue;

      final bandwidth = _extract(line, r'BANDWIDTH=(\d+)');
      final resolution = _extract(line, r'RESOLUTION=\d+x(\d+)');

      final name =
          _extract(line, r'NAME="([^"]+)"') ??
          (resolution != null ? '${resolution}p' : null) ??
          (bandwidth != null
              ? '${(int.tryParse(bandwidth)! / 1000).round()} kbps'
              : 'Quality ${qualities.length + 1}');

      final size = bandwidth == null
          ? null
          : _estimateSize(int.tryParse(bandwidth) ?? 0);

      qualities.add(
        M3U8Quality(
          quality: name,
          url: _resolveUrl(baseUri, streamUrl),
          size: size,
        ),
      );
    }

    return qualities;
  }

  String? _extract(String source, String pattern) {
    return RegExp(pattern, caseSensitive: false).firstMatch(source)?.group(1);
  }

  String? _estimateSize(int bandwidth) {
    if (bandwidth <= 0) return null;

    // Estimated size for a 24-minute episode.
    final bytes = bandwidth * 180; // (bandwidth / 8) * 1440
    return '~${_formatBytes(bytes)}';
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }

    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(0)} MB';
    }

    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  String _resolveUrl(Uri baseUri, String url) {
    final parsed = Uri.parse(url);
    if (parsed.hasScheme) return url;

    final resolved = baseUri.resolve(url);

    if (baseUri.hasQuery && !parsed.hasQuery) {
      return resolved.replace(query: baseUri.query).toString();
    }

    return resolved.toString();
  }
}

class M3U8Quality {
  final String quality;
  final String url;
  final String? size;

  const M3U8Quality({required this.quality, required this.url, this.size});
}
