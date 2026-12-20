import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shonenx/core/network/auth/authenticator.dart';
import 'package:shonenx/core/network/secure_storage.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/providers/tracker_profile_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

class AuthLoadingTrackerNotifier extends Notifier<TrackerType?> {
  @override
  TrackerType? build() => null;

  void setLoading(TrackerType? type) {
    state = type;
  }
}

final authLoadingTrackerProvider =
    NotifierProvider.autoDispose<AuthLoadingTrackerNotifier, TrackerType?>(
      AuthLoadingTrackerNotifier.new,
    );

final authTokensProvider =
    AsyncNotifierProvider.autoDispose<
      AuthTokensNotifier,
      Map<TrackerType, String>
    >(AuthTokensNotifier.new);

class AuthTokensNotifier extends AsyncNotifier<Map<TrackerType, String>> {
  static const _tokenPrefix = 'auth_token_';
  static const _bundlePrefix = 'auth_bundle_';

  FlutterSecureStorage get _storage => ref.read(secureStorageProvider);

  @override
  Future<Map<TrackerType, String>> build() async {
    // Trackers can read tokens without an active UI listener.
    ref.keepAlive();
    final prefs = ref.read(sharedPreferencesProvider);
    final onboardingComplete = prefs.getBool('onboarding_complete') ?? false;
    final allKeys = await _storage.readAll();

    if (!onboardingComplete) {
      for (final key in allKeys.keys) {
        if (key.startsWith(_tokenPrefix) || key.startsWith(_bundlePrefix)) {
          await _storage.delete(key: key);
        }
      }
      return {};
    }

    final tokens = <TrackerType, String>{};
    final bundles = <TrackerType, AuthTokenBundle>{};

    for (final entry in allKeys.entries) {
      if (entry.key.startsWith(_bundlePrefix)) {
        final type = TrackerType.tryFromId(
          entry.key.substring(_bundlePrefix.length),
        );
        final bundle = AuthTokenBundle.decode(entry.value);
        if (type != null && bundle != null) {
          bundles[type] = bundle;
        }
      }
    }

    for (final entry in allKeys.entries) {
      if (entry.key.startsWith(_tokenPrefix)) {
        final type = TrackerType.tryFromId(
          entry.key.substring(_tokenPrefix.length),
        );
        if (type != null &&
            !bundles.containsKey(type) &&
            entry.value.isNotEmpty) {
          bundles[type] = AuthTokenBundle(accessToken: entry.value);
        }
      }
    }

    for (final entry in bundles.entries) {
      final type = entry.key;
      var bundle = entry.value;

      if (bundle.isExpired && bundle.canRefresh) {
        try {
          final refreshed = await _tryRefresh(type, bundle);
          if (refreshed != null) {
            bundle = refreshed;
          }
        } on RefreshTokenRejected {
          continue;
        }
      }

      tokens[type] = bundle.accessToken;
    }

    return tokens;
  }

  Future<AuthTokenBundle?> _tryRefresh(
    TrackerType type,
    AuthTokenBundle bundle,
  ) async {
    try {
      final tracker = ref
          .read(availableTrackersProvider)
          .whereType<RemoteTracker>()
          .where((t) => t.type == type)
          .firstOrNull;
      if (tracker == null) return null;

      final refreshed = await tracker.authenticator.refreshToken(bundle);
      if (refreshed != null && refreshed.accessToken.isNotEmpty) {
        await _persistBundle(type, refreshed);
        return refreshed;
      }
    } on RefreshTokenRejected {
      await _storage.delete(key: '$_bundlePrefix${type.id}');
      await _storage.delete(key: '$_tokenPrefix${type.id}');
      rethrow;
    } catch (e) {
      AppLogger.w('AuthTokensNotifier', 'Refresh failed for ${type.id}: $e');
    }
    return null;
  }

  Future<void> _persistBundle(TrackerType type, AuthTokenBundle bundle) async {
    await _storage.write(
      key: '$_bundlePrefix${type.id}',
      value: bundle.encode(),
    );
    await _storage.write(
      key: '$_tokenPrefix${type.id}',
      value: bundle.accessToken,
    );
  }

  final _pendingRefreshes = <TrackerType, Future<String?>>{};

  Future<String?> refreshIfNeeded(
    TrackerType type, {
    bool force = false,
  }) {
    final pending = _pendingRefreshes[type];
    if (pending != null) return pending;
    final keepAlive = ref.keepAlive();
    final request = _refreshIfNeeded(type, force: force).whenComplete(() {
      _pendingRefreshes.remove(type);
      keepAlive.close();
    });
    _pendingRefreshes[type] = request;
    return request;
  }

  Future<String?> _refreshIfNeeded(
    TrackerType type, {
    bool force = false,
  }) async {
    final raw = await _storage.read(key: '$_bundlePrefix${type.id}');
    final bundle = AuthTokenBundle.decode(raw);
    if (bundle == null) return _current()[type];
    if (!force && !bundle.isExpired) return bundle.accessToken;
    if (!bundle.canRefresh) return bundle.accessToken;

    try {
      final refreshed = await _tryRefresh(type, bundle);
      if (refreshed != null) {
        state = AsyncData({..._current(), type: refreshed.accessToken});
        return refreshed.accessToken;
      }
    } on RefreshTokenRejected {
      state = AsyncData({..._current()}..remove(type));
    }
    return null;
  }

  Map<TrackerType, String> _current() => state.value ?? const {};

  Future<void> login(RemoteTracker tracker) async {
    ref.read(authLoadingTrackerProvider.notifier).setLoading(tracker.type);
    try {
      final bundle = await tracker.authenticator.performLoginBundle();
      if (bundle.accessToken.isEmpty) {
        throw Exception('Failed to get token from ${tracker.type.displayName}');
      }

      await _persistBundle(tracker.type, bundle);
      state = AsyncData({..._current(), tracker.type: bundle.accessToken});

      final profile = await tracker.fetchProfile();

      ref
          .read(trackerProfileProvider.notifier)
          .saveProfile(tracker.type, profile);

      tracker.toggleTracker(ref, true);
    } catch (e) {
      await _storage.delete(key: '$_bundlePrefix${tracker.type.id}');
      await _storage.delete(key: '$_tokenPrefix${tracker.type.id}');
      final updated = Map<TrackerType, String>.from(_current())
        ..remove(tracker.type);
      state = AsyncData(updated);
      rethrow;
    } finally {
      ref.read(authLoadingTrackerProvider.notifier).setLoading(null);
    }
  }

  Future<void> logout(RemoteTracker tracker) async {
    await _storage.delete(key: '$_bundlePrefix${tracker.type.id}');
    await _storage.delete(key: '$_tokenPrefix${tracker.type.id}');

    ref.read(trackerProfileProvider.notifier).removeProfile(tracker.type);

    tracker.toggleTracker(ref, false);

    final updated = Map<TrackerType, String>.from(_current())
      ..remove(tracker.type);

    state = AsyncData(updated);
  }
}
