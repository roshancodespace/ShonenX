import 'dart:convert';

class AuthTokenBundle {
  final String accessToken;
  final String? refreshToken;
  final DateTime? expiresAt;
  final String? clientId;
  final String? clientSecret;
  final String? redirectUri;

  const AuthTokenBundle({
    required this.accessToken,
    this.refreshToken,
    this.expiresAt,
    this.clientId,
    this.clientSecret,
    this.redirectUri,
  });

  bool get isExpired =>
      expiresAt != null &&
      DateTime.now().isAfter(expiresAt!.subtract(const Duration(minutes: 2)));

  bool get canRefresh =>
      refreshToken != null && refreshToken!.trim().isNotEmpty;

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    if (refreshToken != null) 'refreshToken': refreshToken,
    if (expiresAt != null) 'expiresAt': expiresAt!.toIso8601String(),
    if (clientId != null) 'clientId': clientId,
    if (clientSecret != null) 'clientSecret': clientSecret,
    if (redirectUri != null) 'redirectUri': redirectUri,
  };

  factory AuthTokenBundle.fromJson(Map<String, dynamic> map) => AuthTokenBundle(
    accessToken: map['accessToken']?.toString() ?? '',
    refreshToken: map['refreshToken']?.toString(),
    expiresAt: DateTime.tryParse(map['expiresAt']?.toString() ?? ''),
    clientId: map['clientId']?.toString(),
    clientSecret: map['clientSecret']?.toString(),
    redirectUri: map['redirectUri']?.toString(),
  );

  String encode() => jsonEncode(toJson());

  static AuthTokenBundle? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is Map<String, dynamic>) {
        final bundle = AuthTokenBundle.fromJson(map);
        return bundle.accessToken.isEmpty ? null : bundle;
      }
    } catch (_) {}
    return null;
  }
}

abstract class Authenticator {
  String get providerName;

  List<String> get apiHosts;

  String get redirectUri;

  String get callbackScheme;

  Future<String> performLogin();

  Future<AuthTokenBundle> performLoginBundle() async =>
      AuthTokenBundle(accessToken: await performLogin());

  Future<AuthTokenBundle?> refreshToken(AuthTokenBundle current) async => null;
}

/// The refresh token is permanently invalid and requires a new login.
class RefreshTokenRejected implements Exception {
  const RefreshTokenRejected();
}
