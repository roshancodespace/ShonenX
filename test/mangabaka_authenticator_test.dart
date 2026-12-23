import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/core/network/auth/authenticator.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_auth_mode.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_credentials.dart';
import 'package:shonenx/features/tracking/engine/trackers/mangabaka/mangabaka_authenticator.dart';

class _TokenHttp implements HTTP {
  _TokenHttp({this.status = 200, this.response = _success});

  static const _success =
      '{"access_token":"new-access","refresh_token":"new-refresh"}';
  final int status;
  final String response;
  late Map<String, String> form;

  @override
  Future<HttpResponse> post(
    String url, {
    Map<String, String>? headers,
    Map<String, String>? queryParameters,
    Object? body,
    Duration? cacheDuration,
    bool suppressLogs = false,
    String? Function(String)? cacheInterceptor,
  }) async {
    expect(url, 'https://mangabaka.org/auth/oauth2/token');
    expect(headers?['Content-Type'], 'application/x-www-form-urlencoded');
    expect(suppressLogs, isTrue);
    form = Uri.splitQueryString(body as String);
    return HttpResponse(status, Uint8List.fromList(utf8.encode(response)));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const current = AuthTokenBundle(
    accessToken: 'old-access',
    refreshToken: 'old-refresh',
    clientId: 'public-client',
  );

  MangaBakaAuthenticator authenticator(
    _TokenHttp http, {
    TrackerCredentials? credentials,
  }) => MangaBakaAuthenticator(
    authMode: TrackerAuthMode.auto,
    customCredentials: credentials,
    http: http,
  );

  test('bundled client refresh uses public client authentication', () async {
    final http = _TokenHttp();
    final tokens = await authenticator(http).refreshToken(current);
    expect(http.form, {
      'grant_type': 'refresh_token',
      'refresh_token': 'old-refresh',
      'client_id': 'public-client',
    });
    expect(tokens?.refreshToken, 'new-refresh');
    expect(tokens?.clientSecret, isEmpty);
  });

  test('existing confidential sessions retain their credentials', () async {
    final http = _TokenHttp();
    await authenticator(http).refreshToken(
      const AuthTokenBundle(
        accessToken: 'old-access',
        refreshToken: 'old-refresh',
        clientId: 'confidential-client',
        clientSecret: 'custom+secret&value',
      ),
    );
    expect(http.form['client_id'], 'confidential-client');
    expect(http.form['client_secret'], 'custom+secret&value');
  });

  test('custom public client uses no secret', () async {
    final http = _TokenHttp();
    await authenticator(
      http,
      credentials: const TrackerCredentials(
        clientId: ' custom-client ',
        clientSecret: '',
      ),
    ).refreshToken(
      const AuthTokenBundle(
        accessToken: 'old-access',
        refreshToken: 'old-refresh',
      ),
    );
    expect(http.form['client_id'], 'custom-client');
    expect(http.form.containsKey('client_secret'), isFalse);
  });

  test('invalid refresh grant requires a new login', () async {
    final http = _TokenHttp(status: 400, response: '{"error":"invalid_grant"}');
    await expectLater(
      authenticator(http).refreshToken(current),
      throwsA(isA<RefreshTokenRejected>()),
    );
  });

  test('OAuth failure exposes only the safe error code', () async {
    final http = _TokenHttp(
      status: 400,
      response:
          '{"error":"invalid_client","error_description":"secret-value"}',
    );
    await expectLater(
      authenticator(http).refreshToken(current),
      throwsA(
        isA<StateError>()
            .having((e) => e.message, 'message', contains('invalid_client'))
            .having(
              (e) => e.message,
              'message',
              isNot(contains('secret-value')),
            ),
      ),
    );
  });

  test('non-JSON token errors retain the HTTP status', () async {
    final http = _TokenHttp(status: 400, response: '<html>Bad request</html>');
    await expectLater(
      authenticator(http).refreshToken(current),
      throwsA(
        isA<StateError>().having((e) => e.message, 'message', contains('400')),
      ),
    );
  });
}
