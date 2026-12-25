import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:discord_social_rpc/discord_social_rpc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shonenx/core/network/secure_storage.dart';
import 'package:shonenx/features/discord/models/discord_user.dart';
import 'package:shonenx/features/discord/services/discord_rpc_service.dart';

final Map<Abi, DiscordRuntimeSpec> discordSocialSdkBundles = {};

final discordSocialRpcClientProvider = Provider<DiscordSocialRpc>((ref) {
  final client = DiscordSocialRpc(
    runtimeBundles: discordSocialSdkBundles.isEmpty
        ? null
        : discordSocialSdkBundles,
  );
  ref.onDispose(() => unawaited(client.dispose()));
  return client;
});

class DiscordSocialSdkState {
  final DiscordRuntimeState runtime;
  final DiscordRpcCapability capability;
  final int? estimatedSizeBytes;
  final bool isOAuthLinked;
  final bool isAuthenticating;
  final DiscordUserInfo? linkedUser;
  final String? authError;

  const DiscordSocialSdkState({
    this.runtime = const DiscordRuntimeState(),
    this.capability = const DiscordRpcCapability(),
    this.estimatedSizeBytes,
    this.isOAuthLinked = false,
    this.isAuthenticating = false,
    this.linkedUser,
    this.authError,
  });

  bool get isDiscordAppInstalled => capability.isDiscordInstalled;
  bool get isOfficialRpcAvailable => capability.isOfficialRpcAvailable;
  bool get isReady => runtime.isReady;
  bool get isBusy => runtime.isBusy || isAuthenticating;
  bool get isConfigured =>
      runtime.isBundled || runtime.status != DiscordRuntimeStatus.notConfigured;

  DiscordUser? get linkedDiscordUser {
    final user = linkedUser;
    if (user == null) return null;
    String? avatarHash;
    final url = user.avatarUrl;
    if (url != null && url.isNotEmpty) {
      final match = RegExp(
        r'/avatars/\d+/([a-zA-Z0-9_]+)\.',
      ).firstMatch(url);
      avatarHash = match?.group(1);
    }
    return DiscordUser(
      id: user.id,
      username: user.username,
      globalName: user.globalName ?? user.displayName,
      avatar: avatarHash,
    );
  }

  DiscordSocialSdkState copyWith({
    DiscordRuntimeState? runtime,
    DiscordRpcCapability? capability,
    int? estimatedSizeBytes,
    bool? isOAuthLinked,
    bool? isAuthenticating,
    DiscordUserInfo? linkedUser,
    bool clearLinkedUser = false,
    String? authError,
    bool clearAuthError = false,
  }) {
    return DiscordSocialSdkState(
      runtime: runtime ?? this.runtime,
      capability: capability ?? this.capability,
      estimatedSizeBytes: estimatedSizeBytes ?? this.estimatedSizeBytes,
      isOAuthLinked: isOAuthLinked ?? this.isOAuthLinked,
      isAuthenticating: isAuthenticating ?? this.isAuthenticating,
      linkedUser: clearLinkedUser ? null : (linkedUser ?? this.linkedUser),
      authError: clearAuthError ? null : (authError ?? this.authError),
    );
  }
}

final discordSocialSdkProvider =
    NotifierProvider.autoDispose<DiscordSocialSdkNotifier, DiscordSocialSdkState>(
      DiscordSocialSdkNotifier.new,
    );

class DiscordSocialSdkNotifier extends Notifier<DiscordSocialSdkState> {
  static const _accessTokenKey = 'discord_social_access_token';
  static const _refreshTokenKey = 'discord_social_refresh_token';
  static const _expiresAtKey = 'discord_social_expires_at';
  static const _userKey = 'discord_social_user';
  static Future<void>? _activeDownload;

  DiscordSocialRpc get _client => ref.read(discordSocialRpcClientProvider);
  FlutterSecureStorage get _storage => ref.read(secureStorageProvider);

  @override
  DiscordSocialSdkState build() {
    if (!Platform.isAndroid) {
      return const DiscordSocialSdkState(
        runtime: DiscordRuntimeState(status: DiscordRuntimeStatus.notConfigured),
      );
    }

    unawaited(refreshStatus());
    return const DiscordSocialSdkState(
      runtime: DiscordRuntimeState(status: DiscordRuntimeStatus.checking),
    );
  }

  void _setState(DiscordSocialSdkState next) {
    if (ref.mounted) {
      state = next;
    }
  }

  Future<DiscordUserInfo?> _readCachedUser() async {
    final raw = await _storage.read(key: _userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw);
      if (map is Map<String, dynamic>) {
        return DiscordUserInfo.fromMap(map);
      }
    } catch (_) {}
    return null;
  }

  Future<void> _saveUser(DiscordUserInfo? user) async {
    if (user == null) return;
    await _storage.write(
      key: _userKey,
      value: jsonEncode({
        'id': user.id,
        'username': user.username,
        'globalName': user.globalName,
        'displayName': user.displayName,
        'avatarUrl': user.avatarUrl,
      }),
    );
  }

  Future<void> refreshStatus() async {
    if (!Platform.isAndroid || _activeDownload != null) return;

    final capability = await _client.getRpcCapability();
    final savedAccess = await _storage.read(key: _accessTokenKey);
    final savedRefresh = await _storage.read(key: _refreshTokenKey);
    final hasSession =
        (savedAccess != null && savedAccess.isNotEmpty) ||
        (savedRefresh != null && savedRefresh.isNotEmpty);
    final liveUser = hasSession ? await _client.getCurrentUser() : null;
    if (liveUser != null) {
      await _saveUser(liveUser);
    }
    final user = liveUser ?? (hasSession ? await _readCachedUser() : null);

    if (capability.isBundled) {
      _setState(
        DiscordSocialSdkState(
          runtime: const DiscordRuntimeState(
            status: DiscordRuntimeStatus.ready,
            isBundled: true,
          ),
          capability: capability,
          isOAuthLinked: hasSession,
          linkedUser: user,
        ),
      );
      return;
    }

    final manager = _client.runtime;
    final spec = manager?.currentSpec;
    if (manager == null || spec == null) {
      _setState(
        DiscordSocialSdkState(
          runtime: const DiscordRuntimeState(
            status: DiscordRuntimeStatus.notConfigured,
          ),
          capability: capability,
          isOAuthLinked: hasSession,
          linkedUser: user,
        ),
      );
      return;
    }

    final path = await manager.getInstalledDirectoryPath();
    if (path != null) {
      final size = await manager.getInstalledSizeBytes();
      _setState(
        DiscordSocialSdkState(
          runtime: DiscordRuntimeState(
            status: DiscordRuntimeStatus.ready,
            directoryPath: path,
            sizeBytes: size,
          ),
          capability: capability,
          estimatedSizeBytes: spec.estimatedSizeBytes,
          isOAuthLinked: hasSession,
          linkedUser: user,
        ),
      );
    } else {
      _setState(
        DiscordSocialSdkState(
          runtime: const DiscordRuntimeState(
            status: DiscordRuntimeStatus.notDownloaded,
          ),
          capability: capability,
          estimatedSizeBytes: spec.estimatedSizeBytes,
          isOAuthLinked: hasSession,
          linkedUser: user,
        ),
      );
    }
  }

  Future<bool> hasSavedOAuthSession() async {
    final access = await _storage.read(key: _accessTokenKey);
    final refresh = await _storage.read(key: _refreshTokenKey);
    return (access != null && access.isNotEmpty) ||
        (refresh != null && refresh.isNotEmpty);
  }

  Future<void> _saveTokens(DiscordTokenBundle tokens) async {
    await _storage.write(key: _accessTokenKey, value: tokens.accessToken);
    if (tokens.refreshToken.isNotEmpty) {
      await _storage.write(key: _refreshTokenKey, value: tokens.refreshToken);
    }
    final expiresAtMs = tokens.expiresIn > 0
        ? DateTime.now().millisecondsSinceEpoch + (tokens.expiresIn * 1000)
        : 0;
    await _storage.write(key: _expiresAtKey, value: expiresAtMs.toString());
  }

  Future<DiscordUserInfo?> _fetchAndCacheUser() async {
    for (var attempt = 0; attempt < 3; attempt++) {
      final user = await _client.getCurrentUser();
      if (user != null) {
        await _saveUser(user);
        return user;
      }
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }
    return _readCachedUser();
  }

  Future<bool> connectWithSavedToken() async {
    if (!Platform.isAndroid) return false;
    final access = await _storage.read(key: _accessTokenKey);
    final refresh = await _storage.read(key: _refreshTokenKey);
    final rawExpiry = await _storage.read(key: _expiresAtKey);
    final expiresAtMs = int.tryParse(rawExpiry ?? '') ?? 0;
    final expired =
        expiresAtMs > 0 &&
        DateTime.now().millisecondsSinceEpoch >= (expiresAtMs - 60000);

    if (!_client.isInitialized &&
        !await _client.initialize(DiscordRpcService.applicationId)) {
      return false;
    }

    if ((access == null || access.isEmpty || expired) &&
        refresh != null &&
        refresh.isNotEmpty) {
      try {
        final refreshed = await _client.refreshToken(
          applicationId: DiscordRpcService.applicationId,
          refreshToken: refresh,
        );
        await _saveTokens(refreshed);
        final ok = await _client.connectWithToken(
          refreshed.accessToken,
          tokenType: refreshed.tokenType,
        );
        if (ok) {
          final user = await _fetchAndCacheUser();
          _setState(state.copyWith(isOAuthLinked: true, linkedUser: user));
        }
        return ok;
      } catch (e) {
        _setState(state.copyWith(authError: e.toString()));
        return false;
      }
    }

    if (access != null && access.isNotEmpty) {
      final ok = await _client.connectWithToken(access);
      if (ok) {
        final user = await _fetchAndCacheUser();
        _setState(state.copyWith(isOAuthLinked: true, linkedUser: user));
      }
      return ok;
    }

    return false;
  }

  Future<bool> linkAccount() async {
    if (!Platform.isAndroid || state.isAuthenticating) return false;
    _setState(state.copyWith(isAuthenticating: true, clearAuthError: true));

    try {
      final tokens = await _client.loginWithOAuth(
        DiscordRpcService.applicationId,
      );
      await _saveTokens(tokens);
      final user = await _fetchAndCacheUser();
      _setState(
        state.copyWith(
          isAuthenticating: false,
          isOAuthLinked: true,
          linkedUser: user,
          clearAuthError: true,
        ),
      );
      return true;
    } catch (e) {
      _setState(
        state.copyWith(isAuthenticating: false, authError: e.toString()),
      );
      return false;
    }
  }

  Future<void> unlinkAccount() async {
    final access = await _storage.read(key: _accessTokenKey);
    if (access != null && access.isNotEmpty) {
      await _client.revokeToken(
        applicationId: DiscordRpcService.applicationId,
        token: access,
      );
    }
    await _client.disconnect();
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _expiresAtKey);
    await _storage.delete(key: _userKey);
    _setState(
      state.copyWith(
        isOAuthLinked: false,
        clearLinkedUser: true,
        clearAuthError: true,
      ),
    );
  }

  Future<bool> download() async {
    final manager = _client.runtime;
    final spec = manager?.currentSpec;
    if (manager == null || spec == null) return false;

    if (_activeDownload != null) {
      await _activeDownload;
      return state.isReady;
    }

    final completer = Completer<void>();
    _activeDownload = completer.future;

    _setState(
      state.copyWith(
        runtime: const DiscordRuntimeState(
          status: DiscordRuntimeStatus.downloading,
          progress: 0,
        ),
      ),
    );

    try {
      final path = await manager.download(
        userAgent: 'ShonenX',
        onProgress: (received, total) {
          _setState(
            state.copyWith(
              runtime: state.runtime.copyWith(
                status: DiscordRuntimeStatus.downloading,
                downloadedBytes: received,
                totalBytes: total,
                progress: total > 0 ? (received / total).clamp(0.0, 1.0) : null,
              ),
            ),
          );
        },
        onExtracting: () {
          _setState(
            state.copyWith(
              runtime: state.runtime.copyWith(
                status: DiscordRuntimeStatus.extracting,
                clearProgress: true,
              ),
            ),
          );
        },
      );

      final loaded = await _client.ensureRuntimeLoaded();
      final size = await manager.getInstalledSizeBytes();
      _setState(
        state.copyWith(
          runtime: loaded
              ? DiscordRuntimeState(
                  status: DiscordRuntimeStatus.ready,
                  directoryPath: path,
                  sizeBytes: size,
                )
              : const DiscordRuntimeState(
                  status: DiscordRuntimeStatus.error,
                  errorMessage: 'Downloaded module could not be loaded.',
                ),
        ),
      );
      return loaded;
    } catch (e) {
      _setState(
        state.copyWith(
          runtime: DiscordRuntimeState(
            status: DiscordRuntimeStatus.error,
            errorMessage: e.toString(),
          ),
        ),
      );
      return false;
    } finally {
      completer.complete();
      _activeDownload = null;
    }
  }

  Future<void> delete() async {
    if (_activeDownload != null) return;
    await _client.dispose();
    await _client.runtime?.delete();
    await refreshStatus();
  }
}
