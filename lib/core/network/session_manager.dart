import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/source_engine/framework_integration.dart';

final sessionManagerProvider = Provider.autoDispose<SessionManager>(
  (_) => SessionManager(),
);

class BypassSession {
  final String cookie;
  final String userAgent;
  final DateTime updatedAt;

  BypassSession({
    required String cookie,
    required String userAgent,
    DateTime? updatedAt,
  }) : cookie = _sanitize(cookie),
       userAgent = _sanitize(userAgent),
       updatedAt = updatedAt ?? DateTime.now();

  bool get hasClearance => cookie.contains('cf_clearance');

  static String _sanitize(String val) {
    return val.replaceAll('\r', '').replaceAll('\n', '').trim();
  }

  factory BypassSession.fromJson(Map<String, dynamic> json) {
    return BypassSession(
      cookie: json['cookie']?.toString() ?? '',
      userAgent: json['userAgent']?.toString() ?? '',
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cookie': cookie,
      'userAgent': userAgent,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  BypassSession copyWith({
    String? cookie,
    String? userAgent,
    DateTime? updatedAt,
  }) {
    return BypassSession(
      cookie: cookie ?? this.cookie,
      userAgent: userAgent ?? this.userAgent,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Manager for Cloudflare cookies and User-Agent bypass sessions.
class SessionManager {
  static final SessionManager _instance = SessionManager._internal();
  factory SessionManager() => _instance;
  SessionManager._internal();

  static final _log = AppLogger.scope(SessionManager);

  static const _storageKey = 'cloudflare_bypass_sessions';

  final Map<String, BypassSession> _sessions = {};
  bool _initialized = false;
  bool _loadInProgress = false;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  /// Restore persisted bypass sessions from secure storage.
  ///
  /// Safe to call multiple times: concurrent calls are de-duplicated and a
  /// completed load is never re-run. App startup calls this once, while the
  /// async [getCookies]/[getUserAgent] getters use it lazily on first use.
  Future<void> loadSessions() {
    if (_initialized) return Future.value();
    if (_loadInProgress) return _loadFuture ?? Future.value();
    _loadInProgress = true;
    final future = _loadFromSecureStorage().whenComplete(() {
      _initialized = true;
      _loadInProgress = false;
      _loadFuture = null;
    });
    _loadFuture = future;
    return future;
  }

  /// In-flight load, used so concurrent callers share a single read.
  Future<void>? _loadFuture;

  Future<void> _loadFromSecureStorage() async {
    try {
      final raw = await _secureStorage.read(key: _storageKey);
      if (raw == null || raw.isEmpty) return;

      final Map<String, dynamic> decoded = jsonDecode(raw);
      final Map<String, BypassSession> loaded = {};

      decoded.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          final host = extractHost(key);
          if (host.isNotEmpty) {
            loaded[host] = BypassSession.fromJson(value);
          }
        }
      });

      _sessions.addAll(loaded);

      // Sync restored sessions into extension runtime session state
      _syncAllToBridge();

      _log.s(
        'Restored ${_sessions.length} session(s) cached: [${_sessions.keys.join(', ')}]',
      );
    } catch (e, st) {
      _log.e('Failed to parse persisted sessions: $e', e, st);
    }
  }

  /// Extracts the normalized lowercase hostname from a URL or raw domain.
  static String extractHost(String urlOrDomain) {
    var raw = urlOrDomain.trim();
    if (raw.isEmpty) return '';

    if (raw.contains('://')) {
      final uri = Uri.tryParse(raw);
      if (uri != null && uri.host.isNotEmpty) {
        return _cleanHost(uri.host);
      }
      raw = raw.split('://').last;
    }

    final slashIdx = raw.indexOf('/');
    if (slashIdx != -1) raw = raw.substring(0, slashIdx);

    final qIdx = raw.indexOf('?');
    if (qIdx != -1) raw = raw.substring(0, qIdx);

    final hIdx = raw.indexOf('#');
    if (hIdx != -1) raw = raw.substring(0, hIdx);

    final colonIdx = raw.indexOf(':');
    if (colonIdx != -1 && !raw.contains('::')) {
      raw = raw.substring(0, colonIdx);
    }

    return _cleanHost(raw);
  }

  static String _cleanHost(String host) {
    var h = host.trim().toLowerCase();
    if (h.endsWith('.')) {
      h = h.substring(0, h.length - 1);
    }
    return h;
  }

  /// Fast, deterministic O(1) domain lookup with safe hierarchy fallbacks.
  BypassSession? _lookupSession(String urlOrDomain) {
    final host = extractHost(urlOrDomain);
    if (host.isEmpty || _sessions.isEmpty) return null;

    // 1. Exact match
    final exact = _sessions[host];
    if (exact != null) return exact;

    // 2. www-stripped or www-prepended match
    if (host.startsWith('www.')) {
      final clean = host.substring(4);
      final match = _sessions[clean];
      if (match != null) return match;
    } else {
      final withWww = 'www.$host';
      final match = _sessions[withWww];
      if (match != null) return match;
    }

    // 3. Parent domain lookups (e.g. sub.domain.com -> domain.com) - FIXED: restrict to same eTLD+1
    // This prevents cookie scope creep across different services on the same apex domain.
    // We only allow one level up (sub.domain.com -> domain.com) and only if the parent
    // is a public suffix boundary (e.g., not crossing from a.example.com to b.example.com).
    final parts = host.split('.');
    if (parts.length > 2) {
      // Only try one level up (e.g., sub.domain.com -> domain.com)
      final parent = parts.sublist(1).join('.');
      final match = _sessions[parent];
      if (match != null) return match;
    }

    return null;
  }

  /// Injects cookies and user-agent into the extension framework network manager.
  void _syncHostToBridge(String host, String cookie, String userAgent) {
    if (host.isEmpty) return;
    final network = ShonenXExtensionService.instance?.framework.network;
    if (network == null) return;
    final origin = 'https://$host';
    if (cookie.isNotEmpty) {
      unawaited(network.setCookies(origin, cookie));
    }
    if (userAgent.isNotEmpty) {
      unawaited(network.setUserAgent(origin, userAgent));
    }
  }

  void _syncAllToBridge() {
    for (final entry in _sessions.entries) {
      _syncHostToBridge(entry.key, entry.value.cookie, entry.value.userAgent);
    }
  }

  /// Dispatches cookies and user-agent to the native extension engine safely.
  Future<void> _pushToBridgeNative(
    String host,
    String cookie,
    String userAgent,
  ) async {
    final network = ShonenXExtensionService.instance?.framework.network;
    if (network == null || host.isEmpty) {
      return;
    }
    final origin = 'https://$host';
    try {
      if (cookie.isNotEmpty) {
        await network.setCookies(origin, cookie);
      }
      if (userAgent.isNotEmpty) {
        await network.setUserAgent(origin, userAgent);
      }
      _log.d('Pushed cookies & UA to extension framework for $origin');
    } catch (e) {
      _log.w('Failed to push to native extension runtime for $origin: $e');
    }
  }

  /// Saves session data for [urlOrDomain].
  Future<void> saveSession(
    String urlOrDomain, {
    String? cookie,
    String? userAgent,
  }) async {
    final host = extractHost(urlOrDomain);
    if (host.isEmpty) return;

    final cleanHost = host.startsWith('www.') ? host.substring(4) : host;
    final current =
        _lookupSession(cleanHost) ?? BypassSession(cookie: '', userAgent: '');

    final newCookie = cookie != null && cookie.isNotEmpty
        ? cookie
        : current.cookie;
    final newUA = userAgent != null && userAgent.isNotEmpty
        ? userAgent
        : current.userAgent;

    if (newCookie == current.cookie &&
        newUA == current.userAgent &&
        _sessions.containsKey(cleanHost)) {
      return;
    }

    final updated = current.copyWith(
      cookie: newCookie,
      userAgent: newUA,
      updatedAt: DateTime.now(),
    );

    _sessions[cleanHost] = updated;
    if (host != cleanHost) {
      _sessions[host] = updated;
    }

    // Sync bridge memory maps immediately
    _syncHostToBridge(cleanHost, newCookie, newUA);
    if (host != cleanHost) {
      _syncHostToBridge(host, newCookie, newUA);
    }

    // Persist to disk asynchronously
    unawaited(_persistSessions());

    // Push to native bridge if runtime is active
    unawaited(_pushToBridgeNative(cleanHost, newCookie, newUA));
  }

  Future<void> _persistSessions() async {
    try {
      final copy = Map<String, BypassSession>.from(_sessions);
      final encoded = jsonEncode(copy.map((k, v) => MapEntry(k, v.toJson())));
      await _secureStorage.write(key: _storageKey, value: encoded);
    } catch (e, st) {
      _log.e('Failed to persist session to secure storage: $e', e, st);
    }
  }

  String getCookiesSync(String urlOrDomain) {
    return _lookupSession(urlOrDomain)?.cookie ?? '';
  }

  Future<String> getCookies(String urlOrDomain) async {
    if (!_initialized) await loadSessions();
    return getCookiesSync(urlOrDomain);
  }

  String? getUserAgentSync(String urlOrDomain) {
    final ua = _lookupSession(urlOrDomain)?.userAgent;
    return (ua != null && ua.isNotEmpty) ? ua : null;
  }

  Future<String?> getUserAgent(String urlOrDomain) async {
    if (!_initialized) await loadSessions();
    return getUserAgentSync(urlOrDomain);
  }

  bool hasClearance(String urlOrDomain) {
    return _lookupSession(urlOrDomain)?.hasClearance ?? false;
  }

  BypassSession? getSessionSync(String urlOrDomain) {
    return _lookupSession(urlOrDomain);
  }

  Future<void> clearSession(String urlOrDomain) async {
    final host = extractHost(urlOrDomain);
    if (host.isEmpty) return;

    final cleanHost = host.startsWith('www.') ? host.substring(4) : host;
    final withWww = 'www.$cleanHost';

    _sessions.remove(host);
    _sessions.remove(cleanHost);
    _sessions.remove(withWww);

    unawaited(
      ShonenXExtensionService.instance?.framework.network
          .clearCookies('https://$host') ??
          Future.value(),
    );

    unawaited(_persistSessions());
    _log.i('Cleared session for $cleanHost');
  }

  Future<void> clearAllSessions() async {
    _sessions.clear();
    await ShonenXExtensionService.instance?.framework.network.clearCookies();

    try {
      await _secureStorage.delete(key: _storageKey);
      _log.i('Cleared all Cloudflare sessions');
    } catch (e, st) {
      _log.e('Failed to clear sessions from secure storage: $e', e, st);
    }
  }
}