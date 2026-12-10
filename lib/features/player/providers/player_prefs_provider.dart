import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/features/player/domain/aniskip_prefs.dart';
import 'package:shonenx/features/player/domain/gesture_prefs.dart';
import 'package:shonenx/shared/models/video_server.dart';

enum PipBehavior {
  disabled,
  inAppOnExit,
  systemOnLeave,
  both,
}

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

class PlayerPrefsState {
  final PlayerType playerType;
  final GesturePrefs gesturePrefs;
  final bool showShortcutsSheetOnStart;
  final String defaultQuality;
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
    this.playerType = PlayerType.mediakit,
    this.gesturePrefs = const GesturePrefs(),
    this.showShortcutsSheetOnStart = true,
    this.defaultQuality = '1080p',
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
    PlayerType? playerType,
    GesturePrefs? gesturePrefs,
    bool? showShortcutsSheetOnStart,
    String? defaultQuality,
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
      playerType: playerType ?? this.playerType,
      gesturePrefs: gesturePrefs ?? this.gesturePrefs,
      showShortcutsSheetOnStart:
          showShortcutsSheetOnStart ?? this.showShortcutsSheetOnStart,
      defaultQuality: defaultQuality ?? this.defaultQuality,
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
      playerType: PlayerType.fromString(map['playerType']),
      gesturePrefs: map['gesturePrefs'] != null
          ? GesturePrefs.fromMap(map['gesturePrefs'])
          : const GesturePrefs(),
      showShortcutsSheetOnStart: map['showShortcutsSheetOnStart'] ?? true,
      defaultQuality: map['defaultQuality'] ?? '1080p',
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
      'playerType': playerType.name,
      'gesturePrefs': gesturePrefs.toMap(),
      'showShortcutsSheetOnStart': showShortcutsSheetOnStart,
      'defaultQuality': defaultQuality,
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

  factory PlayerPrefsState.fromJson(Map<String, dynamic> json) {
    return PlayerPrefsState.fromMap(json);
  }

  Map<String, dynamic> toJson() => toMap();
}

class PlayerPrefsNotifier extends Notifier<PlayerPrefsState> {
  static const _key = 'player_prefs';
  Timer? _debounce;

  @override
  PlayerPrefsState build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final json = prefs.getString(_key);
    if (json != null) {
      return PlayerPrefsState.fromJson(jsonDecode(json));
    }
    return PlayerPrefsState(
      playerType: Platform.isAndroid
          ? PlayerType.mediakit
          : PlayerType.mediakit,
    );
  }

  void changePlayer(PlayerType playerType) {
    state = state.copyWith(playerType: playerType);
    _saveDb();
  }

  void updateGesturePrefs(GesturePrefs gesturePrefs) {
    state = state.copyWith(gesturePrefs: gesturePrefs);
    _saveDb();
  }

  void toggleShowShortcutsSheetOnStart(bool value) {
    state = state.copyWith(showShortcutsSheetOnStart: value);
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
    state = state.copyWith(fit: nextFit);
    _saveDb();
  }

  void _saveDb() {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 300), () {
      final prefs = ref.read(sharedPreferencesProvider);
      final newValue = jsonEncode(state.toJson());

      if (prefs.getString(_key) != newValue) {
        prefs.setString(_key, newValue);
      }
    });
  }
}

final playerPrefsProvider =
    NotifierProvider<PlayerPrefsNotifier, PlayerPrefsState>(
      PlayerPrefsNotifier.new,
    );
