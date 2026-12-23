import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:shonenx/core/network/auth/authenticator.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/core/utils/env.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_auth_mode.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_credentials.dart';

class MangaBakaAuthenticator implements Authenticator {
  MangaBakaAuthenticator({
    this.customCredentials,
    required this.authMode,
    HTTP? http,
  }) : _http = http;

  final TrackerCredentials? customCredentials;
  final TrackerAuthMode authMode;
  final HTTP? _http;

  static const redirect =
      'https://roshancodespace.github.io/ShonenX/oauth/trakt/callback';

  String get _clientId => customCredentials?.clientId.trim().isNotEmpty == true
      ? customCredentials!.clientId.trim()
      : Env.MANGABAKA_CLIENT_ID.trim();
  String get _secret => customCredentials?.clientId.trim().isNotEmpty == true
      ? customCredentials!.clientSecret.trim()
      : '';

  bool get _webview => switch (authMode) {
    TrackerAuthMode.webview => true,
    TrackerAuthMode.browser => false,
    TrackerAuthMode.auto => !(Platform.isWindows || Platform.isLinux),
  };

  @override
  String get providerName => 'mangabaka';

  @override
  List<String> get apiHosts => ['api.mangabaka.org'];

  @override
  String get redirectUri => redirect;

  @override
  String get callbackScheme => _webview ? 'shonenx' : 'http://localhost:43824';

  static String _random() {
    final random = Random.secure();
    return base64UrlEncode(List.generate(48, (_) => random.nextInt(256)))
        .replaceAll('=', '');
  }

  @override
  Future<String> performLogin() async =>
      (await performLoginBundle()).accessToken;

  @override
  Future<AuthTokenBundle> performLoginBundle() async {
    final clientId = _clientId;
    final secret = _secret;
    if (clientId.isEmpty) {
      throw StateError('Configure the MangaBaka client ID first.');
    }
    final verifier = _random();
    final state = '${_webview ? 'mobile' : 'desktop'}_${_random()}';
    final url = Uri.https('mangabaka.org', '/auth/oauth2/authorize', {
      'response_type': 'code',
      'client_id': clientId,
      'redirect_uri': redirect,
      'scope': 'openid profile library.read library.write offline_access',
      'state': state,
      'code_challenge': base64UrlEncode(
        sha256.convert(utf8.encode(verifier)).bytes,
      ).replaceAll('=', ''),
      'code_challenge_method': 'S256',
    });
    final result = await FlutterWebAuth2.authenticate(
      url: url.toString(),
      callbackUrlScheme: callbackScheme,
      options: FlutterWebAuth2Options(useWebview: _webview),
    );
    final params = Uri.parse(result).queryParameters;
    if (params['state'] != state || params['code']?.isNotEmpty != true) {
      throw StateError(
        'MangaBaka authorization failed or state did not match.',
      );
    }
    return _exchange(
      {
        'grant_type': 'authorization_code',
        'code': params['code']!,
        'redirect_uri': redirect,
        'code_verifier': verifier,
      },
      clientId,
      secret,
    );
  }

  @override
  Future<AuthTokenBundle?> refreshToken(AuthTokenBundle current) async {
    if (!current.canRefresh) return null;
    return _exchange(
      {'grant_type': 'refresh_token', 'refresh_token': current.refreshToken!},
      current.clientId ?? _clientId,
      current.clientSecret ?? _secret,
    );
  }

  static String? _oauthError(String body) {
    try {
      final data = jsonDecode(body);
      final error = data is Map ? data['error'] : null;
      const knownErrors = {
        'invalid_request',
        'invalid_client',
        'invalid_grant',
        'unauthorized_client',
        'unsupported_grant_type',
        'invalid_scope',
        'server_error',
        'temporarily_unavailable',
      };
      return error is String && knownErrors.contains(error) ? error : null;
    } on FormatException {
      return null;
    }
  }

  Future<AuthTokenBundle> _exchange(
    Map<String, String> params,
    String clientId,
    String secret,
  ) async {
    final response = await (_http ?? HTTP()).post(
      'https://mangabaka.org/auth/oauth2/token',
      body: Uri(
        queryParameters: {
          ...params,
          'client_id': clientId,
          if (secret.isNotEmpty) 'client_secret': secret,
        },
      ).query,
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Accept': 'application/json',
      },
      suppressLogs: true,
    );
    if (response.statusCode != 200) {
      final error = _oauthError(response.body);
      if (params['grant_type'] == 'refresh_token' && error == 'invalid_grant') {
        throw const RefreshTokenRejected();
      }
      final detail = error == null ? '' : ': $error';
      final hint = error == 'invalid_client'
          ? ' Check the client ID and public application registration.'
          : '';
      throw StateError(
        'MangaBaka token exchange failed (${response.statusCode}$detail).$hint',
      );
    }
    final data = response.json as Map;
    final access = data['access_token'] as String?;
    final refresh = data['refresh_token'] as String?;
    if (access == null ||
        access.isEmpty ||
        refresh == null ||
        refresh.isEmpty) {
      throw StateError('MangaBaka did not return the requested tokens.');
    }
    final expires = (data['expires_in'] as num?)?.toInt();
    return AuthTokenBundle(
      accessToken: access,
      refreshToken: refresh,
      expiresAt: expires == null
          ? null
          : DateTime.now().add(Duration(seconds: expires)),
      clientId: clientId,
      clientSecret: secret,
      redirectUri: redirect,
    );
  }
}
