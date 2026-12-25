import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/discord/models/discord_rpc_custom_settings.dart';
import 'package:shonenx/features/discord/models/discord_rpc_mode.dart';
import 'package:shonenx/features/discord/providers/discord_provider.dart';
import 'package:shonenx/features/discord/providers/discord_social_sdk_provider.dart';
import 'package:shonenx/features/discord/services/discord_rpc_service.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

class DiscordRpcState {
  final bool isEnabled;
  final bool isConnected;
  final DiscordRpcMode mode;
  final DiscordRpcCustomSettings customSettings;

  const DiscordRpcState({
    this.isEnabled = true,
    this.isConnected = false,
    this.mode = DiscordRpcMode.socialSdk,
    this.customSettings = const DiscordRpcCustomSettings(),
  });

  DiscordRpcState copyWith({
    bool? isEnabled,
    bool? isConnected,
    DiscordRpcMode? mode,
    DiscordRpcCustomSettings? customSettings,
  }) {
    return DiscordRpcState(
      isEnabled: isEnabled ?? this.isEnabled,
      isConnected: isConnected ?? this.isConnected,
      mode: mode ?? this.mode,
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
  static const _modeKey = 'discord_rpc_mode';
  static const _customSettingsKey = 'discord_rpc_custom_settings';

  final _log = AppLogger.scope(DiscordRpcNotifier);
  late final DiscordRpcService _rpcService = DiscordRpcService(
    socialRpc: ref.read(discordSocialRpcClientProvider),
    connectSocialOAuth: () =>
        ref.read(discordSocialSdkProvider.notifier).connectWithSavedToken(),
  );

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  DiscordRpcState build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));

    ref.listen<DiscordState>(discordProvider, (previous, next) {
      final usingGateway =
          _rpcService.isDesktopPlatform || state.mode == DiscordRpcMode.gateway;
      if (!usingGateway) return;

      if (next.isLoggedIn && state.isEnabled) {
        _log.i('Discord user logged in, initiating RPC connection');
        _connect(next.token);
      } else if (!next.isLoggedIn && !_rpcService.isDesktopPlatform) {
        _log.i('Discord user logged out, disconnecting Gateway RPC');
        _rpcService.disconnect();
        state = state.copyWith(isConnected: false);
      }
    });

    final isEnabled = _prefs.getBool(_enabledKey) ?? true;
    final rawMode = _prefs.getString(_modeKey);
    final savedToken = ref.read(discordProvider).token;
    final mode = switch (rawMode) {
      'socialSdk' => DiscordRpcMode.socialSdk,
      'gateway' => DiscordRpcMode.gateway,
      _ =>
        (savedToken != null && savedToken.isNotEmpty)
            ? DiscordRpcMode.gateway
            : DiscordRpcMode.socialSdk,
    };
    _rpcService.setMode(mode);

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

    _initConnection(isEnabled);

    return DiscordRpcState(
      isEnabled: isEnabled,
      mode: mode,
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
    state = state.copyWith(isConnected: _rpcService.isConnected);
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

    if (state == AppLifecycleState.resumed && !_rpcService.isConnected) {
      _log.d('App resumed, checking Discord RPC connection');
      _connect(discordState.token, true);
    } else if (state == AppLifecycleState.detached) {
      _log.d('App detached, disconnecting Discord RPC');
      _rpcService.disconnect();
    }
  }

  Future<void> setMode(DiscordRpcMode mode) async {
    if (state.mode == mode) return;
    await _prefs.setString(_modeKey, mode.name);
    await _rpcService.clearPresence();
    await _rpcService.disconnect();
    _rpcService.setMode(mode);
    state = state.copyWith(mode: mode, isConnected: false);

    if (state.isEnabled) {
      final discordState = ref.read(discordProvider);
      await _connect(discordState.token, true);
      if (_rpcService.isConnected) {
        await updateBrowsingPresence();
      }
    }
  }

  Future<void> reconnect() async {
    if (!state.isEnabled) return;
    final discordState = ref.read(discordProvider);
    await _connect(discordState.token, true);
    if (_rpcService.isConnected) {
      await updateBrowsingPresence();
    }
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

  bool _resolveIsAdult(UnifiedMedia media, bool? isAdultOverride) =>
      isAdultOverride ?? (media.isAdult == true);

  bool shouldPromptForPresence({
    required UnifiedMedia media,
    bool? isAdultOverride,
  }) {
    final isAdult = _resolveIsAdult(media, isAdultOverride);
    return switch (state.customSettings.updatePolicy) {
      DiscordRpcUpdatePolicy.alwaysUpdate => false,
      DiscordRpcUpdatePolicy.ignoreAdult => false,
      DiscordRpcUpdatePolicy.askAdultOnly => isAdult,
      DiscordRpcUpdatePolicy.askAlways => true,
    };
  }

  bool _isBlockedByPolicy(UnifiedMedia media, bool? isAdultOverride) =>
      state.customSettings.updatePolicy ==
          DiscordRpcUpdatePolicy.ignoreAdult &&
      _resolveIsAdult(media, isAdultOverride);

  Future<void> updateMediaPresence(
    UnifiedMedia media, {
    bool? isAdultOverride,
  }) async {
    if (!state.isEnabled) return;
    if (!state.customSettings.enableDetailsPresence) return;
    if (_isBlockedByPolicy(media, isAdultOverride)) return;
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
    bool? isAdultOverride,
  }) async {
    if (!state.isEnabled) return;
    if (!state.customSettings.enablePlayerPresence) return;
    if (_isBlockedByPolicy(anime, isAdultOverride)) return;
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
    bool? isAdultOverride,
  }) async {
    await updateAnimePresence(
      anime: anime,
      episodeNumber: episodeNumber,
      positionMs: positionMs ?? timeStampMs,
      durationMs: durationMs,
      isPlaying: false,
      isAdultOverride: isAdultOverride,
    );
  }

  Future<void> updateMangaPresence({
    required UnifiedMedia manga,
    int? chapterNumber,
    String? chapterTitle,
    int? currentPage,
    int? totalPages,
    int? totalChapters,
    bool? isAdultOverride,
  }) async {
    if (!state.isEnabled) return;
    if (!state.customSettings.enableReaderPresence) return;
    if (_isBlockedByPolicy(manga, isAdultOverride)) return;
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
