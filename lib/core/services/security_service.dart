import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shonenx/core/network/secure_storage.dart';
import 'package:shonenx/core/utils/app_logger.dart';

class BiometricCapability {
  final bool isSupported;
  final bool canCheckBiometrics;
  final List<BiometricType> enrolledTypes;

  const BiometricCapability({
    required this.isSupported,
    required this.canCheckBiometrics,
    required this.enrolledTypes,
  });

  bool get canAuthenticate =>
      isSupported && (canCheckBiometrics || enrolledTypes.isNotEmpty);

  String get hardwareDescription {
    if (!isSupported) return 'Not supported on this device';
    if (enrolledTypes.isEmpty) return 'No biometrics enrolled on device';

    final names = enrolledTypes
        .map((type) {
          switch (type) {
            case BiometricType.fingerprint:
              return 'Fingerprint';
            case BiometricType.face:
              return 'Face ID';
            case BiometricType.iris:
              return 'Iris';
            case BiometricType.strong:
              return 'Biometrics';
            case BiometricType.weak:
              return 'Device Credentials';
          }
        })
        .toSet()
        .toList();

    return names.join(' / ');
  }
}

class SecurityService {
  final LocalAuthentication _localAuth;
  final FlutterSecureStorage _secureStorage;
  static final _log = AppLogger.scope('SecurityService');

  static const _pinSaltKey = 'security_pin_salt';
  static const _pinHashKey = 'security_pin_hash';

  // PBKDF2 parameters - can be increased over time
  static const _pbkdf2Iterations = 100000;
  static const _pbkdf2KeyLength = 32;

  bool _isAuthenticating = false;
  bool get isAuthenticating => _isAuthenticating;

  DateTime? _lastAuthSuccessAt;
  DateTime? get lastAuthSuccessAt => _lastAuthSuccessAt;

  SecurityService({
    LocalAuthentication? localAuth,
    FlutterSecureStorage? secureStorage,
  }) : _localAuth = localAuth ?? LocalAuthentication(),
       _secureStorage = secureStorage ?? const FlutterSecureStorage();

  Future<BiometricCapability> getBiometricCapability() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return const BiometricCapability(
        isSupported: false,
        canCheckBiometrics: false,
        enrolledTypes: [],
      );
    }

    try {
      final isSupported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      final types = isSupported
          ? await _localAuth.getAvailableBiometrics()
          : <BiometricType>[];

      return BiometricCapability(
        isSupported: isSupported,
        canCheckBiometrics: canCheck,
        enrolledTypes: types,
      );
    } catch (e, st) {
      _log.e('Failed to get biometric capability: $e', e, st);
      return const BiometricCapability(
        isSupported: false,
        canCheckBiometrics: false,
        enrolledTypes: [],
      );
    }
  }

  Future<bool> authenticateBiometrics({
    String reason = 'Authenticate to unlock ShonenX',
    bool biometricOnly = true,
  }) async {
    if (!Platform.isAndroid && !Platform.isIOS) return false;

    try {
      final canAuth =
          await _localAuth.canCheckBiometrics ||
          await _localAuth.isDeviceSupported();
      if (!canAuth) return false;

      _isAuthenticating = true;
      final result = await _localAuth.authenticate(
        localizedReason: reason,
        biometricOnly: biometricOnly,
        persistAcrossBackgrounding: true,
      );
      if (result) {
        _lastAuthSuccessAt = DateTime.now();
      }
      return result;
    } catch (e, st) {
      _log.e('Biometric authentication error: $e', e, st);
      return false;
    } finally {
      _isAuthenticating = false;
    }
  }

  Future<void> cancelBiometricAuthentication() async {
    try {
      await _localAuth.stopAuthentication();
    } catch (_) {}
  }

  Future<bool> hasPin() async {
    try {
      final hash = await _secureStorage.read(key: _pinHashKey);
      return hash != null && hash.isNotEmpty;
    } catch (e) {
      _log.e('Error checking PIN presence: $e');
      return false;
    }
  }

  /// Derive a key from PIN using PBKDF2-HMAC-SHA256.
  /// Returns base64-encoded derived key.
  String _deriveKeyPbkdf2(String pin, String saltB64) {
    final salt = base64Decode(saltB64);
    final key = _pbkdf2HmacSha256(
      password: utf8.encode(pin),
      salt: salt,
      iterations: _pbkdf2Iterations,
      keyLengthBytes: _pbkdf2KeyLength,
    );
    return base64Encode(key);
  }

  /// PBKDF2-HMAC-SHA256 (RFC 2898 §5.2) built on the HMAC primitive from
  /// `package:crypto`, which does not ship a PBKDF2 function.
  ///
  /// 100k iterations of a 32-byte HMAC-SHA256 is ~3.2 million hash rounds on
  /// a phone — well past the ~100k threshold where brute-force timing
  /// attacks stop paying off, without making app launch feel slow.
  static List<int> _pbkdf2HmacSha256({
    required List<int> password,
    required List<int> salt,
    required int iterations,
    required int keyLengthBytes,
  }) {
    final keyBytes = Uint8List(keyLengthBytes);
    var offset = 0;
    var blockIndex = 1;
    while (offset < keyLengthBytes) {
      // PRF(salt || INT_32_BE(i))
      final prf = Uint8List.fromList(
        Hmac(sha256, password)
            .convert(<int>[
              ...salt,
              (blockIndex >> 24) & 0xff,
              (blockIndex >> 16) & 0xff,
              (blockIndex >> 8) & 0xff,
              blockIndex & 0xff,
            ])
            .bytes,
      );
      // U2 = H(U1), ..., Ui = H(Ui-1); fold with XOR
      var block = Uint8List.fromList(Hmac(sha256, password).convert(prf).bytes);
      for (var i = 2; i <= iterations; i++) {
        block = Uint8List.fromList(Hmac(sha256, password).convert(block).bytes);
        for (var b = 0; b < block.length; b++) {
          prf[b] ^= block[b];
        }
      }
      final chunk = keyLengthBytes - offset;
      for (var b = 0; b < chunk; b++) {
        keyBytes[offset + b] = prf[b];
      }
      offset += chunk;
      blockIndex++;
    }
    return keyBytes;
  }

  /// Legacy SHA-256 hash for backward compatibility with existing PINs.
  /// Returns hex-encoded hash.
  String _hashPinLegacy(String pin, String saltB64) {
    final bytes = utf8.encode('$saltB64:$pin');
    return sha256.convert(bytes).toString();
  }

  /// Check if a stored hash uses the legacy SHA-256 format (64 hex chars)
  bool _isLegacyHash(String hash) {
    return hash.length == 64 && RegExp(r'^[0-9a-f]+$').hasMatch(hash);
  }

  /// Check if a stored hash uses the new PBKDF2 format (base64, 44 chars for 32 bytes)
  bool _isPbkdf2Hash(String hash) {
    // base64 encoded 32 bytes = 44 chars (with padding) or 43 without
    return hash.length >= 43 && hash.length <= 44 && !RegExp(r'^[0-9a-f]+$').hasMatch(hash);
  }

  Future<bool> setPin(String pin) async {
    try {
      if (pin.length < 4) return false;
      final random = Random.secure();
      final saltBytes = List<int>.generate(16, (_) => random.nextInt(256));
      final salt = base64Encode(saltBytes);
      final hash = _deriveKeyPbkdf2(pin, salt);

      await _secureStorage.write(key: _pinSaltKey, value: salt);
      await _secureStorage.write(key: _pinHashKey, value: hash);
      return true;
    } catch (e, st) {
      _log.e('Failed to set PIN: $e', e, st);
      return false;
    }
  }

  Future<bool> verifyPin(String pin) async {
    try {
      final salt = await _secureStorage.read(key: _pinSaltKey);
      final storedHash = await _secureStorage.read(key: _pinHashKey);

      if (salt == null || storedHash == null) return false;

      // Detect hash format and verify accordingly
      if (_isPbkdf2Hash(storedHash)) {
        final calculatedHash = _deriveKeyPbkdf2(pin, salt);
        return calculatedHash == storedHash;
      } else if (_isLegacyHash(storedHash)) {
        final calculatedHash = _hashPinLegacy(pin, salt);
        if (calculatedHash == storedHash) {
          // Legacy PIN verified - upgrade to PBKDF2 transparently
          final newHash = _deriveKeyPbkdf2(pin, salt);
          await _secureStorage.write(key: _pinHashKey, value: newHash);
          _log.i('Upgraded PIN hash from legacy SHA-256 to PBKDF2');
          return true;
        }
        return false;
      } else {
        _log.w('Unknown PIN hash format, length: ${storedHash.length}');
        return false;
      }
    } catch (e) {
      _log.e('Error verifying PIN: $e');
      return false;
    }
  }

  Future<void> removePin() async {
    try {
      await _secureStorage.delete(key: _pinSaltKey);
      await _secureStorage.delete(key: _pinHashKey);
    } catch (e) {
      _log.e('Error removing PIN: $e');
    }
  }
}

final securityServiceProvider = Provider.autoDispose<SecurityService>((ref) {
  final secureStorage = ref.watch(secureStorageProvider);
  return SecurityService(
    localAuth: LocalAuthentication(),
    secureStorage: secureStorage,
  );
});

final biometricCapabilityProvider =
    FutureProvider.autoDispose<BiometricCapability>((ref) async {
      final securityService = ref.watch(securityServiceProvider);
      return securityService.getBiometricCapability();
    });
