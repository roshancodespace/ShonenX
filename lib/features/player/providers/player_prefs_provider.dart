import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/features/player/domain/aniskip_prefs.dart';
import 'package:shonenx/features/player/domain/gesture_prefs.dart';
import 'package:shonenx/shared/models/video_server.dart';
import 'package:shonenx/shared/models/unified_media.dart';

enum PipBehavior { disabled, inAppOnExit, systemOnLeave, both }

enum PlayerType {
  mediakit,
  betterPlayer;

  factory PlayerType.fromString(String? value) {
    if (value == 'betterplayer' ||
        value == 'betterPlayer' ||
        value == 'videoPlayer') {
      return PlayerType.betterPlayer;
    }
    return PlayerType.mediakit;
  }
}

class PlaybackProfile {
  final String? quality;
  final String? audio;
  final String? subtitle;
  final ServerType? serverType;
  final bool? autoNext;

  const PlaybackProfile({
    this.quality,
    this.audio,
    this.subtitle,
    this.serverType,
    this.autoNext,
  });

  factory PlaybackProfile.fromMap(Map<String, dynamic> map) => PlaybackProfile(
    quality: map['quality'] is String ? map['quality'] as String : null,
    audio: map['audio'] is String ? map['audio'] as String : null,
    subtitle: map['subtitle'] is String ? map['subtitle'] as String : null,
    serverType: ServerType.values
        .where((type) => type.name == map['serverType'])
        .firstOrNull,
    autoNext: map['autoNext'] is bool ? map['autoNext'] as bool : null,
  );

  Map<String, dynamic> toMap() => {
    if (quality != null) 'quality': quality,
    if (audio != null) 'audio': audio,
    if (subtitle != null) 'subtitle': subtitle,
    if (serverType != null) 'serverType': serverType!.name,
    if (autoNext != null) 'autoNext': autoNext,
  };
}

class PlayerPrefsState {
  final Map<MediaType, PlaybackProfile> profiles;
  final PlayerType playerType;
  final GesturePrefs gesturePrefs;
  final bool showShortcutsSheetOnStart;
  final String defaultQuality;
  final bool rememberPerMedia;
  final String defaultAudioLang;
  final String defaultSubtitleLang;
  final ServerType defaultServerType;
  final bool autoNext;
  final int nextEpisodeThreshold;
  final bool showSkipButton;
  final int skipDuration;
  final BoxFit fit;
  final bool pauseOnInactive;
  final PipBehavior pipBehavior;
  final double pipSubtitleScale;

  const PlayerPrefsState({
    this.profiles = const {},
    this.playerType = PlayerType.mediakit,
    this.gesturePrefs = const GesturePrefs(),
    this.showShortcutsSheetOnStart = true,
    this.defaultQuality = '1080p',
    this.rememberPerMedia = false,
    this.defaultAudioLang = 'eng',
    this.defaultSubtitleLang = 'eng',
    this.defaultServerType = ServerType.sub,
    this.autoNext = true,
    this.nextEpisodeThreshold = 85,
    this.showSkipButton = true,
    this.skipDuration = 85,
    this.fit = BoxFit.contain,
    this.pauseOnInactive = false,
    this.pipBehavior = PipBehavior.both,
    this.pipSubtitleScale = 0.65,
  });

  PlayerPrefsState copyWith({
    AniSkipPrefs? aniSkipPrefs,
    Map<MediaType, PlaybackProfile>? profiles,
    PlayerType? playerType,
    GesturePrefs? gesturePrefs,
    bool? showShortcutsSheetOnStart,
    String? defaultQuality,
    bool? rememberPerMedia,
    String? defaultAudioLang,
    String? defaultSubtitleLang,
    ServerType? defaultServerType,
    bool? autoNext,
    int? nextEpisodeThreshold,
    bool? showSkipButton,
    int? skipDuration,
    BoxFit? fit,
    bool? pauseOnInactive,
    PipBehavior? pipBehavior,
    double? pipSubtitleScale,
  }) {
    return PlayerPrefsState(
      profiles: profiles ?? this.profiles,
      playerType: playerType ?? this.playerType,
      gesturePrefs: gesturePrefs ?? this.gesturePrefs,
      showShortcutsSheetOnStart:
          showShortcutsSheetOnStart ?? this.showShortcutsSheetOnStart,
      defaultQuality: defaultQuality ?? this.defaultQuality,
      rememberPerMedia: rememberPerMedia ?? this.rememberPerMedia,
      defaultAudioLang: defaultAudioLang ?? this.defaultAudioLang,
      defaultSubtitleLang: defaultSubtitleLang ?? this.defaultSubtitleLang,
      defaultServerType: defaultServerType ?? this.defaultServerType,
      autoNext: autoNext ?? this.autoNext,
      nextEpisodeThreshold: nextEpisodeThreshold ?? this.nextEpisodeThreshold,
      showSkipButton: showSkipButton ?? this.showSkipButton,
      skipDuration: skipDuration ?? this.skipDuration,
      fit: fit ?? this.fit,
      pauseOnInactive: pauseOnInactive ?? this.pauseOnInactive,
      pipBehavior: pipBehavior ?? this.pipBehavior,
      pipSubtitleScale: pipSubtitleScale ?? this.pipSubtitleScale,
    );
  }

  factory PlayerPrefsState.fromMap(Map<String, dynamic> map) {
    return PlayerPrefsState(
      profiles: {
        if (map['profiles'] case final Map profiles)
          for (final type in [MediaType.ANIME, MediaType.TV, MediaType.MOVIE])
            if (profiles[type.id] case final Map<String, dynamic> profile)
              type: PlaybackProfile.fromMap(profile),
      },
      playerType: PlayerType.fromString(map['playerType']),
      gesturePrefs: map['gesturePrefs'] != null
          ? GesturePrefs.fromMap(map['gesturePrefs'])
          : const GesturePrefs(),
      showShortcutsSheetOnStart: map['showShortcutsSheetOnStart'] ?? true,
      defaultQuality: map['defaultQuality'] ?? '1080p',
      rememberPerMedia: map['rememberPerMedia'] == true,
      defaultAudioLang: map['defaultAudioLang'] ?? 'eng',
      defaultSubtitleLang: map['defaultSubtitleLang'] ?? 'eng',
      defaultServerType: map['defaultServerType'] != null
          ? ServerType.values.firstWhere(
              (e) => e.name == map['defaultServerType'],
              orElse: () => ServerType.sub,
            )
          : ServerType.sub,
      autoNext: map['autoNext'] ?? true,
      nextEpisodeThreshold: map['nextEpisodeThreshold'] ?? 85,
      showSkipButton: map['showSkipButton'] ?? true,
      skipDuration: map['skipDuration'] ?? 85,
      fit: map['fit'] != null
          ? BoxFit.values.firstWhere(
              (e) => e.name == map['fit'],
              orElse: () => BoxFit.contain,
            )
          : BoxFit.contain,
      pauseOnInactive: map['pauseOnInactive'] ?? false,
      pipBehavior: map['pipBehavior'] != null
          ? PipBehavior.values.firstWhere(
              (e) => e.name == map['pipBehavior'],
              orElse: () => PipBehavior.both,
            )
          : PipBehavior.both,
      pipSubtitleScale: (map['pipSubtitleScale'] ?? 0.65).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'profiles': {
        for (final entry in profiles.entries) entry.key.id: entry.value.toMap(),
      },
      'playerType': playerType.name,
      'gesturePrefs': gesturePrefs.toMap(),
      'showShortcutsSheetOnStart': showShortcutsSheetOnStart,
      'defaultQuality': defaultQuality,
      'rememberPerMedia': rememberPerMedia,
      'defaultAudioLang': defaultAudioLang,
      'defaultSubtitleLang': defaultSubtitleLang,
      'defaultServerType': defaultServerType.name,
      'autoNext': autoNext,
      'nextEpisodeThreshold': nextEpisodeThreshold,
      'showSkipButton': showSkipButton,
      'skipDuration': skipDuration,
      'fit': fit.name,
      'pauseOnInactive': pauseOnInactive,
      'pipBehavior': pipBehavior.name,
      'pipSubtitleScale': pipSubtitleScale,
    };
  }

  PlayerPrefsState effectiveFor(MediaType? type) {
    final profile = profiles[type];
    if (profile == null) return this;
    return copyWith(
      defaultQuality: profile.quality,
      defaultAudioLang: profile.audio,
      defaultSubtitleLang: profile.subtitle,
      defaultServerType: profile.serverType,
      autoNext: profile.autoNext,
    );
  }

  factory PlayerPrefsState.fromJson(Map<String, dynamic> json) {
    return PlayerPrefsState.fromMap(json);
  }

  Map<String, dynamic> toJson() => toMap();
}

class PlayerPrefsNotifier extends Notifier<PlayerPrefsState> {
  static const _key = 'player_prefs';
  static const _saveDelay = Duration(milliseconds: 300);

  Timer? _debounce;
  PlayerPrefsState? _pending;

  @override
  PlayerPrefsState build() {
    final store = ref.read(sharedPreferencesProvider);

    ref.onDispose(() {
      _debounce?.cancel();
      _write(store);
    });

    final json = store.getString(_key);
    if (json != null) {
      try {
        return PlayerPrefsState.fromJson(
          jsonDecode(json) as Map<String, dynamic>,
        );
      } catch (_) {}
    }
    return PlayerPrefsState(playerType: PlayerType.mediakit);
  }

  void changePlayer(PlayerType playerType) {
    state = state.copyWith(playerType: playerType);
    _saveDb();
  }

  void updateGesturePrefs(GesturePrefs gesturePrefs) {
    if (identical(gesturePrefs, state.gesturePrefs)) return;
    state = state.copyWith(gesturePrefs: gesturePrefs);
    _saveDb();
  }

  void resetGesturePrefs() {
    state = state.copyWith(gesturePrefs: const GesturePrefs());
    _saveDb(immediate: true);
  }

  void toggleShowShortcutsSheetOnStart(bool value) {
    state = state.copyWith(showShortcutsSheetOnStart: value);
    _saveDb();
  }

  void setRememberPerMedia(bool value) {
    state = state.copyWith(rememberPerMedia: value);
    _saveDb();
  }

  void setProfileValue(MediaType type, String key, Object value) {
    final values = state.profiles[type]?.toMap() ?? <String, dynamic>{};
    values[key] = value;
    state = state.copyWith(
      profiles: {...state.profiles, type: PlaybackProfile.fromMap(values)},
    );
    _saveDb();
  }

  void resetProfile(MediaType type) {
    state = state.copyWith(profiles: {...state.profiles}..remove(type));
    _saveDb();
  }

  void setDefaultQuality(String quality) {
    state = state.copyWith(defaultQuality: quality);
    _saveDb();
  }

  void setDefaultAudioLang(String lang) {
    state = state.copyWith(defaultAudioLang: lang);
    _saveDb();
  }

  void setDefaultSubtitleLang(String lang) {
    state = state.copyWith(defaultSubtitleLang: lang);
    _saveDb();
  }

  void setDefaultServerType(ServerType type) {
    state = state.copyWith(defaultServerType: type);
    _saveDb();
  }

  void setAutoNext(bool value) {
    state = state.copyWith(autoNext: value);
    _saveDb();
  }

  void setNextEpisodeThreshold(int threshold) {
    state = state.copyWith(nextEpisodeThreshold: threshold);
    _saveDb();
  }

  void setShowSkipButton(bool value) {
    state = state.copyWith(showSkipButton: value);
    _saveDb();
  }

  void setSkipDuration(int duration) {
    state = state.copyWith(skipDuration: duration);
    _saveDb();
  }

  void setPauseOnInactive(bool value) {
    state = state.copyWith(pauseOnInactive: value);
    _saveDb();
  }

  void setPipBehavior(PipBehavior value) {
    state = state.copyWith(pipBehavior: value);
    _saveDb();
  }

  void setPipSubtitleScale(double value) {
    state = state.copyWith(pipSubtitleScale: value);
    _saveDb();
  }

  void cycleFit() {
    final nextFit = switch (state.fit) {
      BoxFit.contain => BoxFit.cover,
      BoxFit.cover => BoxFit.fill,
      _ => BoxFit.contain,
    };
    setFit(nextFit);
  }

  void setFit(BoxFit fit) {
    state = state.copyWith(fit: fit);
    _saveDb();
  }

  void _saveDb({bool immediate = false}) {
    _pending = state;
    _debounce?.cancel();

    if (immediate) {
      _write(ref.read(sharedPreferencesProvider));
      return;
    }

    _debounce = Timer(
      _saveDelay,
      () => _write(ref.read(sharedPreferencesProvider)),
    );
  }

  void _write(SharedPreferences store) {
    final pending = _pending;
    if (pending == null) return;
    _pending = null;

    final encoded = jsonEncode(pending.toJson());
    if (store.getString(_key) != encoded) store.setString(_key, encoded);
  }
}

final playerPrefsProvider =
    NotifierProvider.autoDispose<PlayerPrefsNotifier, PlayerPrefsState>(
      PlayerPrefsNotifier.new,
    );
