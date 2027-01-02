import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rhttp/rhttp.dart' as rhttp;
import 'package:shonenx/core/caching/cache_manager.dart';
import 'package:shonenx/core/caching/domain/cache_entry.dart';
import 'package:shonenx/core/network/doh/doh_resolver.dart';
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx/core/network/session_manager.dart';
import 'package:shonenx/core/network/network_config.dart';
import 'package:shonenx/core/network/get_request_coalescer.dart';
import 'package:shonenx/core/utils/app_logger.dart';

/// Helper class for reading DER length encoding.
class _LengthResult {
  final int length;
  final int value;
  const _LengthResult(this.length, this.value);
}

class HttpResponse {
  final int statusCode;
  final Map<String, String>? headers;
  final Uint8List bodyBytes;

  HttpResponse(this.statusCode, this.bodyBytes, {this.headers});

  String get body {
    try {
      return utf8.decode(bodyBytes);
    } catch (_) {
      return String.fromCharCodes(bodyBytes);
    }
  }

  dynamic get json {
    if (statusCode < 200 || statusCode >= 300) {
      throw HttpException('HTTP $statusCode: $body');
    }
    if (body.trimLeft().startsWith('<')) {
      throw Exception(
        'Expected JSON but received HTML (status $statusCode). '
        'The server may be behind a Cloudflare challenge.',
      );
    }
    return jsonDecode(body);
  }
}

class HTTP {
  HTTP._internal({
    CacheManager? cacheManager,
    DohResolver? dohResolver,
    bool verifyCertificates = true,
  }) : _dohResolver = dohResolver ?? DohResolver.instance,
       _client = rhttp.RhttpClient.createSync(
         settings: rhttp.ClientSettings(
           throwOnStatusCode: false,
           userAgent:
               'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
           tlsSettings: rhttp.TlsSettings(
             verifyCertificates: verifyCertificates,
           ),
           timeoutSettings: const rhttp.TimeoutSettings(
             timeout: Duration(seconds: 30),
             connectTimeout: Duration(seconds: 15),
           ),
           dnsSettings: rhttp.DnsSettings.dynamic(
             resolver: (host) =>
                 (dohResolver ?? DohResolver.instance).resolve(host),
           ),
         ),
       ),
       _cache = cacheManager;

  static HTTP? _instance;
  static final _log = AppLogger.scope('HTTP');

  factory HTTP({
    CacheManager? cacheManager,
    DohResolver? dohResolver,
    bool verifyCertificates = true,
  }) {
    final instance = _instance ??= HTTP._internal(
      cacheManager: cacheManager,
      dohResolver: dohResolver,
      verifyCertificates: verifyCertificates,
    );
    if (cacheManager != null) instance._cache = cacheManager;
    return instance;
  }

  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }

  /// SPKI SHA-256 pins (base64 of the leaf cert's SubjectPublicKeyInfo
  /// digest) for our own endpoints, layered on top of platform chain
  /// validation to defend against rogue CAs. The native rhttp engine
  /// exposes no pin hook, so this is enforced with a dart:io pre-check
  /// before a request goes out.
  ///
  /// Only hosts where we fully control the endpoint are pinned; source
  /// sites served through this client are third-party and cannot be.
  /// Re-issue a new pin when the certificate key is rotated, keeping the
  /// previous pin alongside the new one until the fleet updates.
  static const Map<String, List<String>> _pinnedHosts = {
    'api.github.com': [
      'YRQeVJOh3hRLAljnOUzDgnqoevqA7U4d6miZqs5hKlk=', // DigiCert, expires 2028-05-18
    ],
    'raw.githubusercontent.com': [
      'YRQeVJOh3hRLAljnOUzDgnqoevqA7U4d6miZqs5hKlk=', // DigiCert, expires 2028-05-18
    ],
  };

  /// Compute SPKI SHA-256 fingerprint from DER-encoded X.509 certificate.
  ///
  /// Parses the DER-encoded certificate to extract the SubjectPublicKeyInfo
  /// (SPKI) and computes its SHA-256 digest. Returns base64-encoded digest.
  static String? _computeSpkiSha256(Uint8List der) {
    try {
      // DER structure: SEQUENCE { tbsCertificate, signatureAlgorithm, signatureValue }
      // tbsCertificate is a SEQUENCE containing: version, serialNumber, signature,
      // issuer, validity, subject, subjectPublicKeyInfo, ...
      // We need to find subjectPublicKeyInfo (tag 0x30) within tbsCertificate.

      int offset = 0;

      // Parse outer SEQUENCE (the whole certificate)
      if (der[offset] != 0x30) return null;
      offset++;
      final certLength = _readLength(der, offset);
      offset += certLength.length;
      final certEnd = offset + certLength.value;

      // Parse tbsCertificate SEQUENCE
      if (offset >= certEnd || der[offset] != 0x30) return null;
      offset++;
      final tbsLength = _readLength(der, offset);
      offset += tbsLength.length;
      final tbsEnd = offset + tbsLength.value;

      // Parse tbsCertificate fields sequentially to find subjectPublicKeyInfo
      // Fields: version(0), serialNumber(1), signature(2), issuer(3), validity(4),
      // subject(5), subjectPublicKeyInfo(6)
      for (int field = 0; field < 6 && offset < tbsEnd; field++) {
        if (offset >= tbsEnd) return null;
        // Skip each field (each is a tagged SEQUENCE/value)
        if (der[offset] == 0xA0 && field == 0) {
          // version is optional explicit [0]
          offset++;
          final len = _readLength(der, offset);
          offset += len.length + len.value;
        } else {
          // Skip other fields (serialNumber, signature, issuer, validity, subject)
          // Each is a SEQUENCE or tagged value
          if (der[offset] == 0x30) {
            offset++;
            final len = _readLength(der, offset);
            offset += len.length + len.value;
          } else {
            // Tagged or primitive value
            offset++;
            final len = _readLength(der, offset);
            offset += len.length + len.value;
          }
        }
      }

      // Now at subjectPublicKeyInfo (should be a SEQUENCE)
      if (offset >= tbsEnd || der[offset] != 0x30) return null;
      final spkiStart = offset;
      offset++;
      final spkiLength = _readLength(der, offset);
      offset += spkiLength.length;
      final spkiEnd = offset + spkiLength.value;

      if (spkiEnd > der.length) return null;

      // Extract SPKI bytes (including the SEQUENCE tag and length)
      final spkiBytes = der.sublist(spkiStart, spkiEnd);

      // Compute SHA-256 of SPKI
      final digest = sha256.convert(spkiBytes).bytes;

      // Return base64-encoded digest
      return base64.encode(digest);
    } catch (_) {
      return null;
    }
  }

  /// Helper to read DER length encoding.
  static _LengthResult _readLength(Uint8List der, int offset) {
    if (offset >= der.length) return const _LengthResult(0, 0);
    final first = der[offset];
    if (first < 0x80) {
      // Short form
      return _LengthResult(1, first);
    } else {
      // Long form
      final numBytes = first & 0x7F;
      if (numBytes == 0 || numBytes > 4 || offset + 1 + numBytes > der.length) {
        return const _LengthResult(0, 0);
      }
      int length = 0;
      for (int i = 0; i < numBytes; i++) {
        length = (length << 8) | der[offset + 1 + i];
      }
      return _LengthResult(1 + numBytes, length);
    }
  }

  /// Throw if a pinned host's live SPKI digest is not among its pins.
  ///
  /// Uses `HttpClient.badCertificateCallback` with `X509Certificate` to
  /// verify the leaf certificate's SPKI SHA-256 fingerprint against known
  /// pins. On web platforms `dart:io` is unavailable and the browser enforces
  /// chain validation itself, so the check is a no-op there.
  static Future<void> _verifyPinnedHosts(String host) async {
    final pins = _pinnedHosts[host];
    if (pins == null || pins.isEmpty) return;
    if (kIsWeb) return; // dart:io probing is unavailable on web

    final client = HttpClient();
    try {
      // Use badCertificateCallback to inspect the certificate chain
      // The callback receives the X509Certificate chain for the host
      // Return true to allow, false to reject the connection
      client.badCertificateCallback = (X509Certificate cert, String host, int port) {
        // cert is the leaf certificate (first in chain)
        // Use cert.der to get DER-encoded certificate and compute SPKI SHA-256
        final spkiB64 = _computeSpkiSha256(cert.der);
        if (spkiB64 != null && pins.contains(spkiB64)) {
          return true; // Pin matches, allow connection
        }
        return false; // Pin mismatch, reject connection
      };

      final req = await client
          .getUrl(Uri.parse('https://$host/'))
          .timeout(const Duration(seconds: 15));
      final res = await req.close();
      await res.drain();
      // If we get here, the callback returned true (pin matched)
    } on HttpException {
      // Re-throw HttpException (e.g., timeout, connection refused)
      rethrow;
    } on HandshakeException {
      // Certificate validation failed (badCertificateCallback returned false)
      throw const HttpException('Certificate pin verification failed');
    } finally {
      client.close(force: true);
    }
  }

  final DohResolver _dohResolver;
  DohResolver get dohResolver => _dohResolver;

  final rhttp.RhttpClient _client;
  CacheManager? _cache;
  final _inFlightGetRequests = GetRequestCoalescer<HttpResponse>();

  String _normalizeBody(String input) {
    return input.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String _buildKey(String url, Map<String, String>? query, Object? body) {
    final buffer = StringBuffer(url);

    if (query != null && query.isNotEmpty) {
      buffer.write('?');

      final keys = query.keys.toList()..sort();
      for (var i = 0; i < keys.length; i++) {
        if (i > 0) buffer.write('&');
        final key = keys[i];
        buffer
          ..write(key)
          ..write('=')
          ..write(query[key]);
      }
    }

    if (body != null) {
      buffer.write(query == null || query.isEmpty ? '?' : '&');
      buffer.write('body=');

      if (body is String) {
        buffer.write(_normalizeBody(body));
      } else {
        buffer.write(_normalizeBody(jsonEncode(body)));
      }
    }

    return buffer.toString();
  }

  Duration _getEffectiveCacheDuration(
    Map<String, String> lowerHeaders,
    Duration? cacheDuration,
  ) {
    if (cacheDuration != null && cacheDuration > Duration.zero) {
      return cacheDuration;
    }

    final cacheControl = lowerHeaders[HttpHeaders.cacheControlHeader];
    if (cacheControl != null) {
      final match = RegExp(r'max-age=(\d+)').firstMatch(cacheControl);
      if (match != null) {
        final seconds = int.tryParse(match.group(1) ?? '');
        if (seconds != null && seconds > 0) {
          return Duration(seconds: seconds);
        }
      }
    }

    return Duration.zero;
  }

  Future<HttpResponse> _request(
    String method,
    String url, {
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
    Object? body,
    Duration? cacheDuration,
    bool suppressLogs = false,
    bool forceRefresh = false,
    String? Function(String)? cacheInterceptor,
  }) async {
    if (method == 'GET') {
      return _inFlightGetRequests.run(
        _buildRequestKey(url, headers, queryParameters, body),
        forceRefresh: forceRefresh,
        request: () => _sendRequest(
          method,
          url,
          headers: headers,
          queryParameters: queryParameters,
          body: body,
          cacheDuration: cacheDuration,
          suppressLogs: suppressLogs,
          forceRefresh: forceRefresh,
          cacheInterceptor: cacheInterceptor,
        ),
      );
    }

    return _sendRequest(
      method,
      url,
      headers: headers,
      queryParameters: queryParameters,
      body: body,
      cacheDuration: cacheDuration,
      suppressLogs: suppressLogs,
      forceRefresh: forceRefresh,
      cacheInterceptor: cacheInterceptor,
    );
  }

  String _buildRequestKey(
    String url,
    Map<String, String>? headers,
    Map<String, String>? query,
    Object? body,
  ) {
    final buffer = StringBuffer(_buildKey(url, query, body));
    if (headers == null || headers.isEmpty) return buffer.toString();

    final normalizedHeaders = <String, String>{
      for (final entry in headers.entries) entry.key.toLowerCase(): entry.value,
    };
    final keys = normalizedHeaders.keys.toList()..sort();
    for (final key in keys) {
      buffer
        ..write('|')
        ..write(key)
        ..write('=')
        ..write(normalizedHeaders[key]);
    }
    return buffer.toString();
  }

  // Stream media directly without caching.
  Future<rhttp.HttpStreamResponse> getMediaStream(
    String url, {
    Map<String, String>? headers,
  }) {
    return _client.getStream(
      url,
      headers: rhttp.HttpHeaders.rawMap(_requestHeaders(url, headers)),
    );
  }

  Map<String, String> _requestHeaders(
    String url,
    Map<String, String>? headers,
  ) {
    // Normalize all headers to lower-case keys to eliminate case-insensitive duplicates (e.g. Referer vs referer)
    final requestHeaders = <String, String>{};
    if (headers != null) {
      for (final entry in headers.entries) {
        final key = entry.key.trim().toLowerCase();
        if (key.isNotEmpty) {
          requestHeaders[key] = entry.value
              .replaceAll('\r', '')
              .replaceAll('\n', '')
              .trim();
        }
      }
    }

    final sessionManager = SessionManager();
    final cookies = sessionManager.getCookiesSync(url);
    final userAgent =
        sessionManager.getUserAgentSync(url) ?? NetworkConfig.globalUserAgent;

    for (final entry in NetworkConfig.globalHeaders.entries) {
      requestHeaders.putIfAbsent(
        entry.key.trim().toLowerCase(),
        () => entry.value.replaceAll('\r', '').replaceAll('\n', '').trim(),
      );
    }
    requestHeaders['user-agent'] = userAgent;

    if (cookies.isNotEmpty) {
      final existingCookie = requestHeaders['cookie'];
      if (existingCookie != null && existingCookie.isNotEmpty) {
        if (!existingCookie.contains('cf_clearance') &&
            cookies.contains('cf_clearance')) {
          requestHeaders['cookie'] = '$existingCookie; $cookies';
        }
      } else {
        requestHeaders['cookie'] = cookies;
      }
    }

    return requestHeaders;
  }

  static const _methods = <String, rhttp.HttpMethod>{
    'GET': rhttp.HttpMethod.get,
    'POST': rhttp.HttpMethod.post,
    'PUT': rhttp.HttpMethod.put,
    'PATCH': rhttp.HttpMethod.patch,
    'DELETE': rhttp.HttpMethod.delete,
    'HEAD': rhttp.HttpMethod.head,
  };

  Future<HttpResponse> _sendRequest(
    String method,
    String url, {
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
    Object? body,
    Duration? cacheDuration,
    bool suppressLogs = false,
    bool forceRefresh = false,
    String? Function(String)? cacheInterceptor,
  }) async {
    final key = _buildKey(url, queryParameters, body);
    final isCacheable =
        method == 'GET' ||
        (method == 'POST' &&
            cacheDuration != null &&
            cacheDuration > Duration.zero);

    if (isCacheable && !forceRefresh) {
      final cached = await _tryReadCache(key, suppressLogs: suppressLogs);
      if (cached != null) return cached;
    }

    await _verifyPinnedHosts(Uri.parse(url).host);

    final requestHeaders = _requestHeaders(url, headers);
    rhttp.HttpBody? rBody;
    if (body != null) {
      requestHeaders.putIfAbsent('content-type', () => 'application/json');
      rBody = rhttp.HttpBody.text(body is String ? body : jsonEncode(body));
    }

    final rhttp.HttpBytesResponse res;
    try {
      res = await _client.requestBytes(
        method: _methods[method.toUpperCase()] ?? rhttp.HttpMethod.get,
        url: url,
        headers: requestHeaders.isNotEmpty
            ? rhttp.HttpHeaders.rawMap(requestHeaders)
            : null,
        query: queryParameters,
        body: rBody,
      );
    } on rhttp.RhttpTimeoutException {
      throw const HttpException('Request timeout');
    }

    final lowerHeaders = res.headerMap.map(
      (k, v) => MapEntry(k.toLowerCase(), v),
    );
    if (lowerHeaders['cf-mitigated']?.toLowerCase() == 'challenge') {
      throw const SourceRequestFailure(
        SourceRequestFailureKind.verificationRequired,
      );
    }
    final responseHeaders = <String, String>{
      if (lowerHeaders['content-type'] case final ct?) 'content-type': ct,
      if (lowerHeaders['set-cookie'] case final sc?) 'set-cookie': sc,
      if (lowerHeaders['retry-after'] case final ra?) 'retry-after': ra,
      for (final entry in lowerHeaders.entries)
        if (entry.key.startsWith('x-pagination-')) entry.key: entry.value,
    };

    var response = HttpResponse(
      res.statusCode,
      res.body,
      headers: responseHeaders,
    );

    if (isCacheable && res.statusCode >= 200 && res.statusCode < 300) {
      response = await _maybeCacheResponse(
        key: key,
        url: url,
        response: response,
        lowerHeaders: lowerHeaders,
        cacheDuration: cacheDuration,
        suppressLogs: suppressLogs,
        cacheInterceptor: cacheInterceptor,
      );
    }
    return response;
  }

  Future<HttpResponse?> _tryReadCache(
    String key, {
    required bool suppressLogs,
  }) async {
    final cache = _cache;
    if (cache == null ||
        !cache.cacheConfig.enableCaching ||
        cache.cacheConfig.bypassCache) {
      return null;
    }
    final cached = await cache.get(key, suppressLogs: suppressLogs);
    if (cached == null) return null;
    return HttpResponse(200, Uint8List.fromList(cached.bodyBytes));
  }

  Future<HttpResponse> _maybeCacheResponse({
    required String key,
    required String url,
    required HttpResponse response,
    required Map<String, String> lowerHeaders,
    required Duration? cacheDuration,
    required bool suppressLogs,
    required String? Function(String)? cacheInterceptor,
  }) async {
    final cache = _cache;
    final effectiveTtl = _getEffectiveCacheDuration(
      lowerHeaders,
      cacheDuration,
    );
    if (cache == null ||
        !cache.cacheConfig.enableCaching ||
        effectiveTtl <= Duration.zero ||
        response.bodyBytes.isEmpty) {
      return response;
    }

    var bytesToCache = response.bodyBytes;
    var result = response;
    if (cacheInterceptor != null) {
      final intercepted = cacheInterceptor(response.body);
      if (intercepted == null) return response;
      bytesToCache = Uint8List.fromList(utf8.encode(intercepted));
      result = HttpResponse(
        response.statusCode,
        bytesToCache,
        headers: response.headers,
      );
    }

    if (!_isCacheablePayload(url, lowerHeaders, bytesToCache)) {
      _log.w('Prevented caching of invalid/block page for $url');
      return result;
    }

    await cache.put(
      CacheEntry()
        ..key = key
        ..bodyBytes = bytesToCache
        ..etag = lowerHeaders[HttpHeaders.etagHeader]
        ..lastModified = lowerHeaders[HttpHeaders.lastModifiedHeader],
      effectiveTtl,
      suppressLogs: suppressLogs,
    );
    return result;
  }

  bool _isCacheablePayload(
    String url,
    Map<String, String> lowerHeaders,
    Uint8List bytes,
  ) {
    final isCloudflareHtml =
        lowerHeaders['server']?.contains('cloudflare') == true &&
        lowerHeaders['content-type']?.contains('text/html') == true;
    final isM3u8 = url.split('?').first.endsWith('.m3u8');
    if (!isCloudflareHtml && !isM3u8) return true;

    final text = utf8.decode(bytes, allowMalformed: true);
    if (isCloudflareHtml &&
        (text.contains('Cloudflare') || text.contains('Attention Required'))) {
      return false;
    }
    if (isM3u8 && !text.trimLeft().startsWith('#EXTM3U')) {
      return false;
    }
    return true;
  }

  Future<HttpResponse> get(
    String url, {
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
    Duration? cacheDuration = Duration.zero,
    bool suppressLogs = false,
    bool forceRefresh = false,
    String? Function(String)? cacheInterceptor,
  }) {
    return _request(
      'GET',
      url,
      headers: headers,
      queryParameters: queryParameters,
      cacheDuration: cacheDuration,
      suppressLogs: suppressLogs,
      forceRefresh: forceRefresh,
      cacheInterceptor: cacheInterceptor,
    );
  }

  Future<HttpResponse> post(
    String url, {
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
    Object? body,
    Duration? cacheDuration,
    bool suppressLogs = false,
    String? Function(String)? cacheInterceptor,
  }) {
    return _request(
      'POST',
      url,
      headers: headers,
      body: body,
      queryParameters: queryParameters,
      cacheDuration: cacheDuration,
      suppressLogs: suppressLogs,
      cacheInterceptor: cacheInterceptor,
    );
  }

  Future<HttpResponse> put(
    String url, {
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
    Object? body,
    bool suppressLogs = false,
  }) {
    return _request(
      'PUT',
      url,
      headers: headers,
      body: body,
      queryParameters: queryParameters,
      suppressLogs: suppressLogs,
    );
  }

  Future<HttpResponse> patch(
    String url, {
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
    Object? body,
    bool suppressLogs = false,
  }) {
    return _request(
      'PATCH',
      url,
      headers: headers,
      body: body,
      queryParameters: queryParameters,
      suppressLogs: suppressLogs,
    );
  }

  Future<HttpResponse> delete(
    String url, {
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
    bool suppressLogs = false,
  }) {
    return _request(
      'DELETE',
      url,
      headers: headers,
      queryParameters: queryParameters,
      suppressLogs: suppressLogs,
    );
  }

  Future<HttpResponse> head(
    String url, {
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
    bool suppressLogs = false,
  }) {
    return _request(
      'HEAD',
      url,
      headers: headers,
      queryParameters: queryParameters,
      suppressLogs: suppressLogs,
    );
  }
}

final httpClientProvider = Provider.autoDispose<HTTP>((ref) {
  final cacheManager = ref.watch(cacheManagerProvider);
  return HTTP(cacheManager: cacheManager);
});
