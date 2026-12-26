import 'dart:convert';
import 'dart:io';

import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/core/utils/app_logger.dart';

import 'hls_stream.dart';

class HlsPlaylist {
  static final _log = AppLogger.scope(HlsPlaylist);

  static Future<void> processPlaylist(
    HttpRequest request,
    HlsStream stream,
    HTTP httpClient,
    int serverPort,
  ) async {
    final response = request.response;

    // Check if there is an explicit upstream URL (for nested playlists)
    final urlStr = request.uri.queryParameters['url'];
    final upstreamUrl = urlStr != null
        ? utf8.decode(base64Url.decode(urlStr))
        : stream.upstreamUrl;

    try {
      final res = await httpClient.get(
        upstreamUrl,
        headers: stream.headers,
        forceRefresh: true, // Always get a fresh playlist
        suppressLogs: true,
      );

      final rewrittenBody = rewritePlaylist(
        res.body,
        Uri.parse(upstreamUrl),
        stream.id,
        serverPort,
      );
      response.headers.contentType = ContentType.parse(
        'application/vnd.apple.mpegurl',
      );
      response.statusCode = HttpStatus.ok;
      response.write(rewrittenBody);
      await response.close();
    } catch (e) {
      _log.e('Failed to process playlist', e);
      try {
        response.statusCode = HttpStatus.internalServerError;
        await response.close();
      } catch (_) {}
    }
  }

  static final RegExp _uriAttrRegex = RegExp(r'URI="([^"]+)"');
  static final RegExp _avMediaTypeRegex = RegExp(
    r'\bTYPE\s*=\s*"?(AUDIO|VIDEO)"?\b',
    caseSensitive: false,
  );

  static String rewritePlaylist(
    String body,
    Uri baseUri,
    String streamId,
    int serverPort,
  ) {
    final lines = LineSplitter.split(body).toList();
    final rewrittenLines = <String>[];

    String? currentKeyUrl;
    String? currentIvStr;
    int mediaSequence = 0;

    String proxySegmentUrl(String absoluteUrl) {
      final encodedUrl = base64Url.encode(utf8.encode(absoluteUrl));
      var localSegmentUrl =
          'http://127.0.0.1:$serverPort/stream/$streamId/segment?url=$encodedUrl';
      if (currentKeyUrl != null) {
        final encodedKeyUrl = base64Url.encode(utf8.encode(currentKeyUrl));
        final ivToPass = currentIvStr ?? mediaSequence.toString();
        localSegmentUrl += '&key=$encodedKeyUrl&iv=$ivToPass';
      }
      return localSegmentUrl;
    }

    String proxyPlaylistUrl(String absoluteUrl) {
      final encodedUrl = base64Url.encode(utf8.encode(absoluteUrl));
      return 'http://127.0.0.1:$serverPort/stream/$streamId/playlist.m3u8?url=$encodedUrl';
    }

    for (var line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        rewrittenLines.add(line);
        continue;
      }

      if (trimmed.startsWith('#EXT-X-MEDIA-SEQUENCE:')) {
        rewrittenLines.add(line);
        final match = RegExp(
          r'#EXT-X-MEDIA-SEQUENCE:(\d+)',
        ).firstMatch(trimmed);
        if (match != null) {
          mediaSequence = int.parse(match.group(1)!);
        }
      } else if (trimmed.startsWith('#EXT-X-KEY:')) {
        final methodMatch = RegExp(r'METHOD=([^,]+)').firstMatch(trimmed);
        if (methodMatch != null) {
          final method = methodMatch.group(1);
          if (method == 'NONE') {
            currentKeyUrl = null;
            currentIvStr = null;
          } else if (method == 'AES-128') {
            final uriMatch = _uriAttrRegex.firstMatch(trimmed);
            if (uriMatch != null) {
              currentKeyUrl = _resolveUrl(baseUri, uriMatch.group(1)!);
            }
            final ivMatch = RegExp(r'IV=([^,]+)').firstMatch(trimmed);
            if (ivMatch != null) {
              currentIvStr = ivMatch.group(1);
            }
          }
        }
        // Do NOT add #EXT-X-KEY to the rewritten playlist
      } else if (trimmed.startsWith('#EXT-X-MEDIA:') &&
          _avMediaTypeRegex.hasMatch(trimmed) &&
          _uriAttrRegex.hasMatch(trimmed)) {
        final rewritten = line.replaceFirstMapped(_uriAttrRegex, (match) {
          final absoluteUrl = _resolveUrl(baseUri, match.group(1)!);
          return 'URI="${proxyPlaylistUrl(absoluteUrl)}"';
        });
        rewrittenLines.add(rewritten);
      } else if (trimmed.startsWith('#EXT-X-MAP:') &&
          _uriAttrRegex.hasMatch(trimmed)) {
        final rewritten = line.replaceFirstMapped(_uriAttrRegex, (match) {
          final absoluteUrl = _resolveUrl(baseUri, match.group(1)!);
          return 'URI="${proxySegmentUrl(absoluteUrl)}"';
        });
        rewrittenLines.add(rewritten);
      } else if (trimmed.startsWith('#')) {
        rewrittenLines.add(line);
      } else {
        // It's a URI
        final absoluteUrl = _resolveUrl(baseUri, trimmed);
        if (absoluteUrl.toLowerCase().contains('.m3u8') ||
            absoluteUrl.toLowerCase().contains('.m3u')) {
          rewrittenLines.add(proxyPlaylistUrl(absoluteUrl));
        } else {
          rewrittenLines.add(proxySegmentUrl(absoluteUrl));
          mediaSequence++;
        }
      }
    }

    return rewrittenLines.join('\n');
  }

  static String _resolveUrl(Uri baseUri, String url) {
    final parsed = Uri.parse(url);
    if (parsed.hasScheme) return url;

    final resolved = baseUri.resolve(url);
    if (baseUri.hasQuery && !parsed.hasQuery) {
      return resolved.replace(query: baseUri.query).toString();
    }
    return resolved.toString();
  }
}
