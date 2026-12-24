import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/network/auth/authenticator.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/core/router/app_router.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

import 'package:shonenx/shared/widgets/app_text_field.dart';

class KitsuAuthenticator implements Authenticator {
  @override
  String get providerName => TrackerType.kitsu.name;

  @override
  List<String> get apiHosts => ['kitsu.io'];

  @override
  String get redirectUri => '';

  @override
  String get callbackScheme => '';

  @override
  Future<String> performLogin() async =>
      (await performLoginBundle()).accessToken;

  @override
  Future<AuthTokenBundle> performLoginBundle() async {
    final context = rootNavigatorKey.currentContext;
    if (context == null) {
      throw Exception('Kitsu Auth Error: No UI context available for login.');
    }

    final result = await AppDialog.show<AuthTokenBundle>(
      context: context,
      barrierDismissible: false,
      title: 'Login to Kitsu',
      showCloseButton: true,
      child: const _KitsuLoginForm(),
    );

    if (result == null || result.accessToken.isEmpty) {
      throw Exception('Kitsu login cancelled.');
    }

    return result;
  }

  @override
  Future<AuthTokenBundle?> refreshToken(AuthTokenBundle current) async {
    if (!current.canRefresh) return null;
    final res = await HTTP().post(
      'https://kitsu.io/api/oauth/token',
      body: {
        'grant_type': 'refresh_token',
        'refresh_token': current.refreshToken,
      },
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
    final accessToken = res.json['access_token']?.toString();
    if (accessToken == null || accessToken.isEmpty) return null;
    final expiresIn = (res.json['expires_in'] as num?)?.toInt();
    return AuthTokenBundle(
      accessToken: accessToken,
      refreshToken:
          res.json['refresh_token']?.toString() ?? current.refreshToken,
      expiresAt: expiresIn != null
          ? DateTime.now().add(Duration(seconds: expiresIn))
          : null,
    );
  }
}

class _KitsuLoginForm extends StatefulWidget {
  const _KitsuLoginForm();

  @override
  State<_KitsuLoginForm> createState() => _KitsuLoginFormState();
}

class _KitsuLoginFormState extends State<_KitsuLoginForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Please enter both email/username and password.');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final http = HTTP();
      final response = await http.post(
        'https://kitsu.io/api/oauth/token',
        body: {
          "grant_type": "password",
          "username": email,
          "password": password,
        },
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
      );

      final json = response.json;
      final String? accessToken = json['access_token'];

      if (accessToken != null && accessToken.isNotEmpty) {
        final expiresIn = (json['expires_in'] as num?)?.toInt();
        final bundle = AuthTokenBundle(
          accessToken: accessToken,
          refreshToken: json['refresh_token']?.toString(),
          expiresAt: expiresIn != null
              ? DateTime.now().add(Duration(seconds: expiresIn))
              : null,
        );
        if (mounted) Navigator.of(context).pop(bundle);
      } else {
        throw Exception('Failed to retrieve access token.');
      }
    } catch (e) {
      String msg = 'Failed to login. Please check your credentials.';
      final str = e.toString();
      if (str.contains('invalid_grant') ||
          str.contains('Invalid credentials')) {
        msg = 'Invalid email/username or password.';
      } else if (str.isNotEmpty) {
        msg = str
            .replaceAll('Exception: ', '')
            .replaceAll('HttpException: ', '');
      }
      if (mounted) {
        setState(() {
          _error = msg;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.t.tracking.enterKitsuEmailUsernamePassword,
          style: TextStyle(fontSize: 13, color: Colors.grey),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _emailController,
          decoration: InputDecoration(
            labelText: context.t.tracking.emailOrUsername,
            prefixIcon: Icon(Icons.person_outline),
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          enabled: !_isLoading,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            labelText: context.t.tracking.password,
            prefixIcon: const Icon(Icons.lock_outline),
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
            ),
          ),
          onSubmitted: (_) => _login(),
          enabled: !_isLoading,
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            style: TextStyle(color: theme.colorScheme.error, fontSize: 13),
          ),
        ],
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: _isLoading
                  ? null
                  : () => Navigator.of(context).pop(null),
              child: Text(context.t.common.cancel),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _isLoading ? null : _login,
              child: _isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: AppProgressIndicator(
                        type: AppProgressType.circular,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(context.t.tracking.login),
            ),
          ],
        ),
      ],
    );
  }
}
