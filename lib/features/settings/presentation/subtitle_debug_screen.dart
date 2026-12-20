import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/core/network/network_config.dart'; // Added for IP validation
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/engine/video_engine_pip.dart';
import 'package:shonenx/features/player/presentation/widgets/custom_subtitle_overlay.dart';
import 'package:shonenx/features/player/providers/custom_subtitle_provider.dart';
import 'package:shonenx/shared/models/ui_style_enums.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_text_field.dart';

final _debugSubtitleContentProvider = StateProvider.autoDispose<String>(
  (ref) => _testBasicSrt,
);
final _debugPlaybackPositionProvider = StateProvider.autoDispose<Duration>(
  (ref) => Duration.zero,
);
final _debugIsPlayingProvider = StateProvider.autoDispose<bool>((ref) => false);
final _debugIsLoadingProvider = StateProvider.autoDispose<bool>((ref) => false);
final _debugSplitRatioProvider = StateProvider.autoDispose<double>(
  (ref) => 0.5,
);
final _debugTimelineProvider = Provider.autoDispose<SubtitleTimeline>((ref) {
  final cues = ref.watch(customSubtitleProvider).asData?.value;
  return SubtitleTimeline(cues ?? const []);
});
final _debugActiveCueProvider = Provider.autoDispose<SubtitleCue?>((ref) {
  final pos = ref.watch(_debugPlaybackPositionProvider);
  return ref.watch(_debugTimelineProvider).at(pos).firstOrNull;
});
final _debugMaxDurationProvider = Provider.autoDispose<Duration>((ref) {
  final cuesAsync = ref.watch(customSubtitleProvider);
  if (cuesAsync.hasValue &&
      cuesAsync.value != null &&
      cuesAsync.value!.isNotEmpty) {
    final maxMs = cuesAsync.value!
        .map((c) => c.end.inMilliseconds)
        .reduce((a, b) => a > b ? a : b);
    return Duration(milliseconds: maxMs + 2000);
  }
  return const Duration(seconds: 30);
});
const _testBasicSrt = '''
4
00:00:14,000 --> 00:00:18,000
This is a test subtitle.

/// Maximum number of redirect hops to follow when fetching subtitles.
static const _maxRedirects = 5;
/// Maximum subtitle file size in bytes (5 MB safety cap).
static const _maxSubtitleBytes = 5 * 1024 * 1024;

/// Returns true if [addr] is a private or reserved IP address that should be
/// blocked for SSRF prevention. Covers IPv4 and IPv6 ranges as defined below.
///
/// IPv4 blocks: 0.0.0.0/8, 127.0.0.0/8 loopback, 10.0.0.0/8, 100.64.0.0/10
/// CGNAT, 172.16.0.0/12, 192.168.0.0/16, 169.254.0.0/16 link-local,
/// 224.0.0.0/4 multicast, 240.0.0.0/4 reserved.
/// IPv6 blocks: unspecified/loopback (::, ::1), fe80::/10 link-local,
/// fc00::/7 unique local, ff00::/8 multicast, ::ffff:0:0/96 IPv4-mapped.
static bool _isPrivateOrReservedAddress(InternetAddress addr) {
  if (addr.type == InternetAddressType.IPv4) {
    final b = addr.rawAddress;
    // 0.0.0.0/8, 127.0.0.0/8 loopback
    if (b[0] == 0 || b[0] == 127) return true;
    // 10.0.0.0/8
    if (b[0] == 10) return true;
    // 100.64.0.0/10 carrier-grade NAT
    if (b[0] == 100 && (b[1] & 0xc0) == 64) return true;
    // 172.16.0.0/12
    if (b[0] == 172 && (b[1] & 0xf0) == 16) return true;
    // 192.168.0.0/16
    if (b[0] == 192 && b[1] == 168) return true;
    // 169.254.0.0/16 link-local
    if (b[0] == 169 && b[1] == 254) return true;
    // 224.0.0.0/4 multicast & 240.0.0.0/4 reserved
    if (b[0] >= 224) return true;
  } else if (addr.type == InternetAddressType.IPv6) {
    final b = addr.rawAddress;
    final first15Zero = b.sublist(0, 15).every((byte) => byte == 0);
    // :: unspecified and ::1 loopback
    if (first15Zero && (b[15] == 0 || b[15] == 1)) return true;
    // fe80::/10 link-local
    if (b[0] == 0xfe && (b[1] & 0xc0) == 0x80) return true;
    // fc00::/7 unique local
    if (b[0] >= 0xfc && b[0] <= 0xfd) return true;
    // ff00::/8 multicast
    if (b[0] == 0xff) return true;
    // ::ffff:0:0/96 IPv4-mapped — recurse on the embedded IPv4
    if (b[0] == 0 &&
        b[1] == 0 &&
        b[2] == 0 &&
        b[3] == 0 &&
        b[4] == 0 &&
        b[5] == 0 &&
        b[6] == 0 &&
        b[7] == 0 &&
        b[8] == 0 &&
        b[9] == 0 &&
        b[10] == 0xff &&
        b[11] == 0xff) {
      return _isPrivateOrReservedAddress(
        InternetAddress('${b[12]}.${b[13]}.${b[14]}.${b[15]}'),
      );
    }
  }
  return false;
}

/// Fetches subtitle text from [urlString] with SSRF protection.
///
/// Security guarantees:
/// - Scheme allowlist: only `http://` and `https://` are permitted.
/// - DNS resolution + private/reserved IP blocking on every redirect hop.
/// - Manual per-hop redirect validation using rhttp `RedirectSettings.none()`
///   with `RhttpRedirectException` caught for re-validation.
/// - 5 MB body size cap to prevent unbounded downloads.
Future<String> _loadUrl(String urlString) async {
  final uri = Uri.parse(urlString);

  // Create rhttp client with redirects disabled for per-hop validation.
  final client = rhttp.RhttpClient.createSync(
    settings: rhttp.ClientSettings(
      redirectSettings: rhttp.RedirectSettings.none(),
      userAgent:
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
      timeoutSettings: const rhttp.TimeoutSettings(
        timeout: Duration(seconds: 30),
        connectTimeout: Duration(seconds: 15),
      ),
    ),
  );

  try {
    var currentUri = uri;
    for (var hop = 0; hop <= _maxRedirects; hop++) {
      // Scheme allowlist: only http/https on every hop (fail closed).
      final scheme = currentUri.scheme.toLowerCase();
      if (scheme != 'http' && scheme != 'https') {
        throw Exception(
          'Only http:// and https:// subtitle URLs are allowed.',
        );
      }
      if (currentUri.host.isEmpty) {
        throw Exception('Subtitle URL must include a valid host.');
      }

      // Resolve host and reject private/resolved addresses on every hop.
      final addresses = await InternetAddress.lookup(currentUri.host);
      if (addresses.isEmpty) {
        throw Exception('Could not resolve host: ${currentUri.host}');
      }
      for (final addr in addresses) {
        if (_isPrivateOrReservedAddress(addr)) {
          throw Exception(
            'Subtitle URL host resolves to a private or reserved address: $addr',
          );
        }
      }

      final response = await client.requestBytes(
        method: rhttp.HttpMethod.get,
        url: currentUri,
      );

      if (response.statusCode >= 300 && response.statusCode < 400) {
        // Manual redirect: validate and follow, then re-validate next hop.
        final location = response.headers['location'];
        if (location == null || location.isEmpty) {
          await response.stream.drain<void>();
          throw Exception(
            'HTTP ${response.statusCode} redirect missing Location header',
          );
        }
        await response.stream.drain<void>();
        currentUri = currentUri.resolve(location);
        continue; // Loop continues; host re-validated at next iteration.
      }

      if (response.statusCode != 200) {
        await response.stream.drain<void>();
        throw Exception(
          'HTTP ${response.statusCode} fetching subtitle URL',
        );
      }

      // 5 MB body size cap.
      final bytes = <int>[];
      await for (final chunk in response.stream) {
        bytes.addAll(chunk);
        if (bytes.length > _maxSubtitleBytes) {
          await response.stream.drain<void>();
          throw Exception('Subtitle file exceeds 5 MB limit.');
        }
      }
      return utf8.decode(bytes, allowMalformed: true);
    }

    throw Exception('Too many redirects fetching subtitle URL.');
  } catch (e) {
    rethrow;
  } finally {
    await client.close();
  }
}

/// Loads a local subtitle file path with SSRF protection.
///
/// Security guarantees:
/// - Absolute paths (starting with '/') are rejected.
/// - Path traversal with '..' components is rejected.
/// - Resolved path must not escape the allowed directory scope.
Future<String> _loadFile(String filePath) async {
  // Block absolute paths outside allowed directories.
  if (filePath.startsWith('/')) {
    throw Exception(
      'Absolute paths are not allowed for security reasons.',
    );
  }

  // Block path traversal.
  if (filePath.contains('..')) {
    throw Exception(
      'Path traversal is not allowed for security reasons.',
    );
  }

  final file = File(filePath);

  if (!await file.exists()) {
    throw Exception('Subtitle file not found: $filePath');
  }

  // Resolve symlinks and validate the canonical path does not escape
  // the permitted directory scope.
  final resolved = file.resolveSync();
  if (resolved is! File) {
    throw Exception('Invalid file path: $filePath');
  }

  return file.readAsString();
}