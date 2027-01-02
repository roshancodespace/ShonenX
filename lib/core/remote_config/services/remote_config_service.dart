import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shonenx/core/remote_config/models/remote_config.dart';
import 'package:shonenx/features/updates/models/app_version.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/core/utils/env.dart';
import 'package:cryptography/cryptography.dart';

/// Exception thrown when remote config operations fail.
/// This includes signature verification failures, version mismatches,
/// and application disabled by remote config.
class RemoteConfigException implements Exception {
  final String message;

  const RemoteConfigException(this.message);

  @override
  String toString() => 'RemoteConfigException: $message';
}

class RemoteConfigService {
  static const String _configUrl =
      'https://raw.githubusercontent.com/roshancodespace/shonenx-config/refs/heads/main/remote_config.json';

  static const String _cacheKey = 'remote_config_cache';
  static const String _seenAnnouncementsKey =
      'remote_config_seen_announcements';

  // Ed25519 public key for verifying remote config signatures (Base64 encoded)
  // This key corresponds to the private key used to sign the remote_config.json
  static const String _publicKeyBase64 = Env.REMOTE_CONFIG_PUBLIC_KEY;

  final SharedPreferences _prefs;
  final _log = AppLogger.scope('RemoteConfigService');

  RemoteConfig? _currentConfig;

  RemoteConfigService(this._prefs);

  RemoteConfig? get config => _currentConfig;

  Future<void> init() async {
    _log.i('Initializing remote config...');
    final cachedData = _prefs.getString(_cacheKey);
    if (cachedData != null) {
      try {
        _currentConfig = RemoteConfig.fromJson(jsonDecode(cachedData));
        _log.s('Loaded config from cache');
      } catch (e) {
        _log.w('Failed to parse cached config', e);
      }
    }
    await fetchRemoteConfig();
  }

  /// Verifies the Ed25519 signature of the remote config payload.
  /// Returns the parsed JSON if verification succeeds, throws otherwise.
  Future<Map<String, dynamic>> _verifyAndParseConfig(String jsonStr) async {
    final jsonMap = jsonDecode(jsonStr) as Map<String, dynamic>;

    // Extract signature from the payload
    final signatureB64 = jsonMap.remove('signature') as String?;
    if (signatureB64 == null || signatureB64.isEmpty) {
      throw const RemoteConfigException('Missing signature in remote config');
    }

    // Re-serialize the payload without the signature field for verification
    // Use consistent JSON encoding (sorted keys, no whitespace)
    const encoder = JsonEncoder.withIndent(null);
    final payloadBytes = utf8.encode(encoder.convert(jsonMap));

    // Verify signature
    if (!await _verifySignature(payloadBytes, signatureB64)) {
      throw const RemoteConfigException('Invalid signature for remote config');
    }

    return jsonMap;
  }

  Future<bool> _verifySignature(Uint8List payload, String signatureB64) async {
    try {
      final publicKeyBytes = base64Decode(_publicKeyBase64);
      if (publicKeyBytes.length != 32) {
        _log.e('Invalid public key length: ${publicKeyBytes.length}');
        return false;
      }

      final signatureBytes = base64Decode(signatureB64);
      if (signatureBytes.length != 64) {
        _log.e('Invalid signature length: ${signatureBytes.length}');
        return false;
      }

      final algorithm = Ed25519();
      final publicKey = SimplePublicKey(publicKeyBytes, type: KeyPairType.ed25519);
      final signature = Signature(signatureBytes, publicKey: publicKey);
      return await algorithm.verify(payload, signature: signature);
    } catch (e, st) {
      _log.e('Signature verification error', e, st);
      return false;
    }
  }

  /// Checks if the current app version meets the minimum version requirement.
  /// Returns true if the app version is >= minimumVersion, false otherwise.
  Future<bool> _checkMinimumVersion(String minimumVersion) async {
    if (minimumVersion.isEmpty) {
      return true; // No minimum version enforced
    }

    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersionStr = '${packageInfo.version}+${packageInfo.buildNumber}';
      final currentVersion = AppVersion.parse(currentVersionStr);
      final minVersion = AppVersion.parse(minimumVersion);

      final cmp = currentVersion.compareTo(minVersion);
      _log.i(
        'Version check: current=$currentVersionStr ($currentVersion), '
        'minimum=$minimumVersion ($minVersion), result=${cmp >= 0}',
      );

      return cmp >= 0;
    } catch (e, st) {
      _log.e('Error checking minimum version', e, st);
      return false; // Fail closed on version check error
    }
  }

  Future<void> fetchRemoteConfig() async {
    final uri = Uri.parse(_configUrl).replace(
      queryParameters: {
        '_t': DateTime.now().millisecondsSinceEpoch.toString(),
      },
    );
    final response = await http.get(
      uri,
      headers: {'Cache-Control': 'no-cache', 'Pragma': 'no-cache'},
    );

    if (response.statusCode != 200) {
      throw RemoteConfigException(
        'Failed to fetch config. HTTP Status: ${response.statusCode}',
      );
    }

    final jsonStr = response.body;

    // Verify signature and parse
    final verifiedJson = await _verifyAndParseConfig(jsonStr);

    // Parse the verified config
    final parsedConfig = RemoteConfig.fromJson(verifiedJson);

    // Enforce minimum version
    final meetsMinimum = await _checkMinimumVersion(parsedConfig.minimumVersion);
    if (!meetsMinimum) {
      throw RemoteConfigException(
        'App version ${parsedConfig.minimumVersion} or higher is required. '
        'Please update ShonenX to continue.',
      );
    }

    // If application is disabled by remote config, respect it
    if (!parsedConfig.applicationEnabled) {
      throw const RemoteConfigException(
        'Application has been disabled by remote configuration.',
      );
    }

    _currentConfig = parsedConfig;
    await _prefs.setString(_cacheKey, jsonStr);
    _log.s('Successfully fetched, verified, and cached remote config');
  }

  // Announcement logic
  Announcement? getActiveAppAnnouncement() {
    if (_currentConfig == null) return null;

    final appAnnouncements = _currentConfig!.announcements.app;
    final seenIds = _prefs.getStringList(_seenAnnouncementsKey) ?? [];

    for (final ann in appAnnouncements) {
      if (ann.enabled && !seenIds.contains(ann.id.toString())) {
        return ann;
      }
    }

    return null;
  }

  Future<void> markAnnouncementAsSeen(int id) async {
    final seenIds = _prefs.getStringList(_seenAnnouncementsKey) ?? [];
    if (!seenIds.contains(id.toString())) {
      seenIds.add(id.toString());
      await _prefs.setStringList(_seenAnnouncementsKey, seenIds);
    }
  }

  // Source Status Logic
  bool isSourceDisabled(String sourceId) {
    if (_currentConfig == null) return false;
    final sourceConfig = _currentConfig!.sources[sourceId];
    return sourceConfig?.disabled ?? false;
  }
}