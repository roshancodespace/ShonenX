import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/router/app_router.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/discord/models/discord_rpc_custom_settings.dart';
import 'package:shonenx/features/discord/models/discord_rpc_mode.dart';
import 'package:shonenx/features/discord/presentation/widgets/discord_rpc_prompt_dialog.dart';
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

final discordRpcPromptHandlerProvider = Provider<DiscordRpcPromptHandler>(
  (ref) => (request) async {
    final context = rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) {
      return DiscordRpcPromptDecision.unavailable;
    }
    final result = await showDiscordRpcPromptDialog(context, request);
    return result == true
        ? DiscordRpcPromptDecision.allow
        : DiscordRpcPromptDecision.deny;
  },
);

final discordRpcServiceFactoryProvider =
    Provider<DiscordRpcService Function(Ref)>(
      (_) => (ref) => DiscordRpcService(
        socialRpc: ref.read(discordSocialRpcClientProvider),
        connectSocialOAuth: () =>
            ref.read(discordSocialSdkProvider.notifier).connectWithSavedToken(),
      ),
    );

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
  late final DiscordRpcService _rpcService = ref.read(
    discordRpcServiceFactoryProvider,
  )(ref);

  final Map<String, bool> _policyDecisions = {};
  final Map<String, Future<bool>> _pendingPrompts = {};
  final Set<String> _knownAdultMediaKeys = {};
  String? _lastBroadcastMediaKey;
  int _policyEpoch = 0;
  bool _disposed = false;

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  DiscordRpcState build() {
    _disposed = false;
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() {
      _disposed = true;
      _policyEpoch++;
      _pendingPrompts.clear();
      WidgetsBinding.instance.removeObserver(this);
    });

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
    _resetPolicySession(clearDecisions: false);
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
      _resetPolicySession();
      await _rpcService.clearPresence();
      await _rpcService.disconnect();
      state = state.copyWith(isConnected: false);
    }
  }

  Future<void> updateCustomSettings(
    DiscordRpcCustomSettings newSettings,
  ) async {
    _log.i('Updating custom RPC settings');
    final policyChanged =
        state.customSettings.updatePolicy != newSettings.updatePolicy;
    state = state.copyWith(customSettings: newSettings);
    if (policyChanged) {
      _resetPolicySession();
    }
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
    if (_disposed || !state.isEnabled) return;
    _lastBroadcastMediaKey = null;
    await _rpcService.updateBrowsingPresence(
      activity: activity ?? state.customSettings.idleActivity,
      details: details ?? state.customSettings.idleDetails,
    );
    state = state.copyWith(isConnected: _rpcService.isConnected);
  }

  void _resetPolicySession({bool clearDecisions = true}) {
    _policyEpoch++;
    _pendingPrompts.clear();
    _lastBroadcastMediaKey = null;
    if (clearDecisions) {
      _policyDecisions.clear();
    }
  }

  String _mediaPolicyKey(UnifiedMedia media) => media.storageKey;

  String _promptCacheKey(String mediaKey, {required bool isAdult}) =>
      '$mediaKey:${isAdult ? 'adult' : 'general'}';

  bool _resolveIsAdult(UnifiedMedia media, bool? isAdultOverride) {
    final mediaKey = _mediaPolicyKey(media);
    if (media.isAdult == true) {
      _knownAdultMediaKeys.add(mediaKey);
    }
    return isAdultOverride ??
        (media.isAdult == true || _knownAdultMediaKeys.contains(mediaKey));
  }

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

  Future<bool> _authorizeMediaPresence({
    required UnifiedMedia media,
    required String activityLabel,
    required bool Function() isFeatureEnabled,
    bool? isAdultOverride,
  }) async {
    if (_disposed || !state.isEnabled || !isFeatureEnabled()) return false;

    final mediaKey = _mediaPolicyKey(media);
    final isAdult = _resolveIsAdult(media, isAdultOverride);

    if (_isBlockedByPolicy(media, isAdultOverride)) {
      if (_lastBroadcastMediaKey == mediaKey) {
        await updateBrowsingPresence();
      }
      return false;
    }

    final adultKey = _promptCacheKey(mediaKey, isAdult: true);
    final generalKey = _promptCacheKey(mediaKey, isAdult: false);
    if (state.customSettings.updatePolicy !=
            DiscordRpcUpdatePolicy.alwaysUpdate &&
        (_policyDecisions[adultKey] == false ||
            _policyDecisions[generalKey] == false)) {
      if (_lastBroadcastMediaKey == mediaKey) {
        await updateBrowsingPresence();
      }
      return false;
    }

    if (!shouldPromptForPresence(
      media: media,
      isAdultOverride: isAdultOverride,
    )) {
      return true;
    }

    final cacheKey = _promptCacheKey(mediaKey, isAdult: isAdult);
    final cached = _policyDecisions[cacheKey];
    if (cached != null) {
      if (!cached && _lastBroadcastMediaKey == mediaKey) {
        await updateBrowsingPresence();
      }
      return cached;
    }

    final epoch = _policyEpoch;
    final pending = _pendingPrompts[cacheKey];
    final allowed = pending != null
        ? await pending
        : await _runPrompt(
            cacheKey: cacheKey,
            epoch: epoch,
            request: DiscordRpcPromptRequest(
              media: media,
              activityLabel: activityLabel,
              isAdult: isAdult,
            ),
          );

    if (_disposed ||
        _policyEpoch != epoch ||
        !state.isEnabled ||
        !isFeatureEnabled()) {
      return false;
    }

    if (_isBlockedByPolicy(media, isAdultOverride)) {
      if (_lastBroadcastMediaKey == mediaKey) {
        await updateBrowsingPresence();
      }
      return false;
    }

    if (!allowed && _lastBroadcastMediaKey == mediaKey) {
      await updateBrowsingPresence();
    }
    return allowed;
  }

  Future<bool> _runPrompt({
    required String cacheKey,
    required int epoch,
    required DiscordRpcPromptRequest request,
  }) {
    final future = () async {
      DiscordRpcPromptDecision decision;
      try {
        decision = await ref.read(discordRpcPromptHandlerProvider)(request);
      } catch (e, s) {
        _log.w('Discord RPC prompt failed', e, s);
        decision = DiscordRpcPromptDecision.unavailable;
      }
      if (_disposed || _policyEpoch != epoch) {
        return false;
      }
      return switch (decision) {
        DiscordRpcPromptDecision.allow => _policyDecisions[cacheKey] = true,
        DiscordRpcPromptDecision.deny => _policyDecisions[cacheKey] = false,
        DiscordRpcPromptDecision.unavailable => false,
      };
    }();

    _pendingPrompts[cacheKey] = future;
    future.whenComplete(() {
      if (identical(_pendingPrompts[cacheKey], future)) {
        _pendingPrompts.remove(cacheKey);
      }
    });
    return future;
  }

  Future<void> updateMediaPresence(
    UnifiedMedia media, {
    bool? isAdultOverride,
  }) async {
    final typeLabel = switch (media.type) {
      MediaType.MANGA => 'Manga',
      MediaType.NOVEL => 'Novel',
      _ => 'Anime',
    };
    final epoch = _policyEpoch;
    final allowed = await _authorizeMediaPresence(
      media: media,
      activityLabel: 'Viewing $typeLabel Details',
      isFeatureEnabled: () => state.customSettings.enableDetailsPresence,
      isAdultOverride: isAdultOverride,
    );
    if (!allowed) return;
    await _ensureConnected();
    if (_disposed ||
        _policyEpoch != epoch ||
        !state.isEnabled ||
        !state.customSettings.enableDetailsPresence ||
        _isBlockedByPolicy(media, isAdultOverride)) {
      return;
    }
    _lastBroadcastMediaKey = _mediaPolicyKey(media);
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
    final activityLabel = isPlaying
        ? 'Watching Episode $episodeNumber'
        : 'Watching Episode $episodeNumber (Paused)';
    final epoch = _policyEpoch;
    final allowed = await _authorizeMediaPresence(
      media: anime,
      activityLabel: activityLabel,
      isFeatureEnabled: () => state.customSettings.enablePlayerPresence,
      isAdultOverride: isAdultOverride,
    );
    if (!allowed) return;
    await _ensureConnected();
    if (_disposed ||
        _policyEpoch != epoch ||
        !state.isEnabled ||
        !state.customSettings.enablePlayerPresence ||
        _isBlockedByPolicy(anime, isAdultOverride)) {
      return;
    }
    _lastBroadcastMediaKey = _mediaPolicyKey(anime);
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
    final activityLabel = chapterNumber != null
        ? 'Reading Chapter $chapterNumber'
        : 'Reading Manga';
    final epoch = _policyEpoch;
    final allowed = await _authorizeMediaPresence(
      media: manga,
      activityLabel: activityLabel,
      isFeatureEnabled: () => state.customSettings.enableReaderPresence,
      isAdultOverride: isAdultOverride,
    );
    if (!allowed) return;
    await _ensureConnected();
    if (_disposed ||
        _policyEpoch != epoch ||
        !state.isEnabled ||
        !state.customSettings.enableReaderPresence ||
        _isBlockedByPolicy(manga, isAdultOverride)) {
      return;
    }
    _lastBroadcastMediaKey = _mediaPolicyKey(manga);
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
    _lastBroadcastMediaKey = null;
    await _rpcService.clearPresence();
  }
}
