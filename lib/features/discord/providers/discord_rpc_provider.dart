import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/discord/models/discord_rpc_custom_settings.dart';
import 'package:shonenx/features/discord/providers/discord_provider.dart';
import 'package:shonenx/features/discord/services/discord_rpc_service.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

class DiscordRpcState {
  final bool isEnabled;
  final bool isConnected;
  final bool isAuthorizingSocialSdk;
  final Map<String, String>? socialUser;
  final DiscordRpcCustomSettings customSettings;

  const DiscordRpcState({
    this.isEnabled = true,
    this.isConnected = false,
    this.isAuthorizingSocialSdk = false,
    this.socialUser,
    this.customSettings = const DiscordRpcCustomSettings(),
  });

  DiscordRpcState copyWith({
    bool? isEnabled,
    bool? isConnected,
    bool? isAuthorizingSocialSdk,
    Map<String, String>? socialUser,
    bool clearSocialUser = false,
    DiscordRpcCustomSettings? customSettings,
  }) {
    return DiscordRpcState(
      isEnabled: isEnabled ?? this.isEnabled,
      isConnected: isConnected ?? this.isConnected,
      isAuthorizingSocialSdk:
          isAuthorizingSocialSdk ?? this.isAuthorizingSocialSdk,
      socialUser: clearSocialUser ? null : (socialUser ?? this.socialUser),
      customSettings: customSettings ?? this.customSettings,
    );
  }
}

final discordRpcProvider =
    NotifierProvider.autoDispose<DiscordRpcNotifier, DiscordRpcState>(
      DiscordRpcNotifier.new,
    );

class DiscordRpcNotifier extends Notifier<DiscordRpcState>
    with WidgetsBindingObserver {
  static const _enabledKey = 'discord_rpc_enabled';
  static const _customSettingsKey = 'discord_rpc_custom_settings';

  final _log = AppLogger.scope(DiscordRpcNotifier);
  final _rpcService = DiscordRpcService();

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  DiscordRpcState build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));

    ref.listen<DiscordState>(discordProvider, (previous, next) {
      if (next.isLoggedIn && state.isEnabled) {
        _log.i('Discord user logged in, initiating RPC connection');
        _connect(next.token);
      } else if (!next.isLoggedIn &&
          !_rpcService.isDesktopPlatform &&
          state.socialUser == null) {
        _log.i('Discord user logged out, disconnecting Gateway RPC');
        _rpcService.disconnect();
        state = state.copyWith(isConnected: false);
      }
    });

    final isEnabled = _prefs.getBool(_enabledKey) ?? true;
    final rawCustomSettings = _prefs.getString(_customSettingsKey);
    DiscordRpcCustomSettings customSettings = const DiscordRpcCustomSettings();

    if (rawCustomSettings != null) {
      try {
        customSettings = DiscordRpcCustomSettings.fromJson(
          jsonDecode(rawCustomSettings) as Map<String, dynamic>,
        );
      } catch (e, s) {
        _log.w('Failed to parse custom RPC settings', e, s);
      }
    }

    _rpcService.setAndroidSocialConnectedListener(() async {
      for (var i = 0; i < 6; i++) {
        final user = await _rpcService.getAndroidSocialUser();
        if (user != null) {
          state = state.copyWith(
            isConnected: true,
            isAuthorizingSocialSdk: false,
            socialUser: user,
          );
          await updateBrowsingPresence();
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    });

    _initConnection(isEnabled);

    return DiscordRpcState(
      isEnabled: isEnabled,
      customSettings: customSettings,
    );
  }

  Future<void> _initConnection(bool enabled) async {
    if (!enabled) return;
    _rpcService.resetPresenceState();
    final discordState = ref.read(discordProvider);
    await _connect(discordState.token);
    await updateBrowsingPresence();
  }

  Future<void> _connect([String? token, bool force = false]) async {
    try {
      await _rpcService.connect(token, force);
    } catch (e) {
      _log.d('Discord RPC connect suppressed: $e');
    }
    var user = state.socialUser;
    if (_rpcService.isConnected && user == null) {
      for (var i = 0; i < 4; i++) {
        user = await _rpcService.getAndroidSocialUser();
        if (user != null) break;
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }
    state = state.copyWith(isConnected: _rpcService.isConnected, socialUser: user);
  }

  Future<void> _ensureConnected() async {
    if (_rpcService.isConnected) return;
    final discordState = ref.read(discordProvider);
    await _connect(discordState.token);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!this.state.isEnabled) return;
    final discordState = ref.read(discordProvider);

    if (state == AppLifecycleState.resumed) {
      if (!_rpcService.isConnected) {
        _log.d('App resumed, checking Discord RPC connection');
        _connect(discordState.token, true);
      } else if (this.state.socialUser == null) {
        () async {
          for (var i = 0; i < 6; i++) {
            final user = await _rpcService.getAndroidSocialUser();
            if (user != null) {
              this.state = this.state.copyWith(socialUser: user);
              break;
            }
            await Future<void>.delayed(const Duration(seconds: 1));
          }
        }();
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _log.d('App backgrounded, clearing Discord RPC presence');
      _rpcService.clearPresence();
    } else if (state == AppLifecycleState.detached) {
      _log.d('App detached, disconnecting Discord RPC');
      _rpcService.disconnect();
    }
  }

  Future<void> authorizeWithSocialSdk() async {
    state = state.copyWith(isAuthorizingSocialSdk: true);
    await _rpcService.authorizeAndroidSocialSdk();
    var user = await _rpcService.getAndroidSocialUser();
    state = state.copyWith(
      isConnected: _rpcService.isConnected,
      isAuthorizingSocialSdk: user == null,
      socialUser: user,
    );
    await updateBrowsingPresence();
    if (user == null) {
      for (var i = 0; i < 10; i++) {
        await Future<void>.delayed(const Duration(seconds: 1));
        user = await _rpcService.getAndroidSocialUser();
        if (user != null) {
          state = state.copyWith(
            isAuthorizingSocialSdk: false,
            socialUser: user,
          );
          break;
        }
      }
      if (user == null) {
        state = state.copyWith(isAuthorizingSocialSdk: false);
      }
    }
  }

  Future<void> disconnectSocialSdk() async {
    await _rpcService.disconnect();
    state = state.copyWith(
      isConnected: false,
      isAuthorizingSocialSdk: false,
      clearSocialUser: true,
    );
  }

  Future<void> toggleEnabled(bool value) async {
    _log.i('Toggled Discord RPC enabled: $value');
    await _prefs.setBool(_enabledKey, value);
    state = state.copyWith(isEnabled: value);

    if (value) {
      final discordState = ref.read(discordProvider);
      await _connect(discordState.token, true);
    } else {
      await _rpcService.clearPresence();
      await _rpcService.disconnect();
      state = state.copyWith(isConnected: false);
    }
  }

  Future<void> updateCustomSettings(
    DiscordRpcCustomSettings newSettings,
  ) async {
    _log.i('Updating custom RPC settings');
    state = state.copyWith(customSettings: newSettings);
    await _prefs.setString(
      _customSettingsKey,
      jsonEncode(newSettings.toJson()),
    );
    if (state.isConnected) {
      await updateBrowsingPresence();
    }
  }

  Future<void> updateBrowsingPresence({
    String? activity,
    String? details,
  }) async {
    if (!state.isEnabled) return;
    await _ensureConnected();
    await _rpcService.updateBrowsingPresence(
      activity: activity ?? state.customSettings.idleActivity,
      details: details ?? state.customSettings.idleDetails,
    );
    state = state.copyWith(isConnected: _rpcService.isConnected);
  }

  Future<void> updateMediaPresence(UnifiedMedia media) async {
    if (!state.isEnabled) return;
    if (!state.customSettings.enableDetailsPresence) return;
    await _ensureConnected();
    await _rpcService.updateMediaPresence(
      media: media,
      showMediaImage: state.customSettings.showMediaImage,
      showButtons: state.customSettings.showButtons,
    );
    state = state.copyWith(isConnected: _rpcService.isConnected);
  }

  Future<void> updateAnimePresence({
    required UnifiedMedia anime,
    required int episodeNumber,
    String? episodeTitle,
    int? positionMs,
    int? durationMs,
    int? timeStampMs,
    int? totalEpisodes,
    bool isPlaying = true,
  }) async {
    if (!state.isEnabled) return;
    if (!state.customSettings.enablePlayerPresence) return;
    await _ensureConnected();
    await _rpcService.updateAnimePresence(
      anime: anime,
      episodeNumber: episodeNumber,
      episodeTitle: episodeTitle,
      positionMs: positionMs ?? timeStampMs,
      durationMs: durationMs,
      totalEpisodes: totalEpisodes,
      isPlaying: isPlaying,
      showEpisodeNumber: state.customSettings.showEpisodeNumber,
      showProgress: state.customSettings.showProgress,
      showMediaImage: state.customSettings.showMediaImage,
      showButtons: state.customSettings.showButtons,
    );
    state = state.copyWith(isConnected: _rpcService.isConnected);
  }

  Future<void> updateAnimePresencePaused({
    required UnifiedMedia anime,
    required int episodeNumber,
    int? positionMs,
    int? durationMs,
    int? timeStampMs,
  }) async {
    await updateAnimePresence(
      anime: anime,
      episodeNumber: episodeNumber,
      positionMs: positionMs ?? timeStampMs,
      durationMs: durationMs,
      isPlaying: false,
    );
  }

  Future<void> updateMangaPresence({
    required UnifiedMedia manga,
    int? chapterNumber,
    String? chapterTitle,
    int? currentPage,
    int? totalPages,
    int? totalChapters,
  }) async {
    if (!state.isEnabled) return;
    if (!state.customSettings.enableReaderPresence) return;
    await _ensureConnected();
    await _rpcService.updateMangaPresence(
      manga: manga,
      chapterNumber: chapterNumber,
      chapterTitle: chapterTitle,
      currentPage: currentPage,
      totalPages: totalPages,
      totalChapters: totalChapters,
      showEpisodeNumber: state.customSettings.showEpisodeNumber,
      showProgress: state.customSettings.showProgress,
      showMediaImage: state.customSettings.showMediaImage,
      showButtons: state.customSettings.showButtons,
    );
    state = state.copyWith(isConnected: _rpcService.isConnected);
  }

  Future<void> clearPresence() async {
    await _rpcService.clearPresence();
  }
}
