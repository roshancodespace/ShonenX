import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shonenx/features/player/engine/android_pip.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class PlayerPlaybackLifecycle {
  PlayerPlaybackLifecycle({
    required VideoEngine engine,
    required PlayerPrefsState prefs,
    required this.flushProgress,
    Stream<AndroidPipState>? androidStates,
  }) : _engine = engine,
       _prefs = prefs,
       _appState =
           WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed {
    _appListener = AppLifecycleListener(onStateChange: _onAppState);
    _engine.statusNotifier.addListener(_onPlaybackStatus);
    _engine.isInSystemPipNotifier.addListener(_onSystemPip);
    _androidSubscription = (androidStates ?? AndroidPip.states).listen((state) {
      if (_screenReady == state.screenReady) return;
      _screenReady = state.screenReady;
      _updateAutomaticPip();
      _updateWakelock();
      if (!_screenReady) _commitBackground();
    }, onError: (Object _) {});
    unawaited(_engine.configurePip(autoSystemPip: false));
  }

  final VideoEngine _engine;
  final Future<void> Function() flushProgress;
  late final AppLifecycleListener _appListener;
  late final StreamSubscription<AndroidPipState> _androidSubscription;
  PlayerPrefsState _prefs;
  AppLifecycleState _appState;
  Object? _visiblePlayer;
  Timer? _backgroundTimer;
  bool _screenReady = true;
  bool _automatic = false;
  bool _wakeLock = false;
  bool _pauseInFlight = false;
  bool _disposed = false;

  bool get canCaptureFrame => !_mustPause;

  bool get _playing => _engine.statusNotifier.value == PlayerStatus.playing;

  bool get _inBackground => switch (_appState) {
    AppLifecycleState.resumed => false,
    AppLifecycleState.inactive => _prefs.pauseOnInactive,
    _ => true,
  };

  bool get _mustPause =>
      !_screenReady || (_inBackground && !_engine.isInSystemPip);

  void setPlayerVisible(Object owner, bool visible) {
    if (_disposed) return;
    if (visible) {
      _visiblePlayer = owner;
    } else if (identical(_visiblePlayer, owner)) {
      _visiblePlayer = null;
    }
    _updateAutomaticPip();
  }

  void updatePrefs(PlayerPrefsState prefs) {
    _prefs = prefs;
    _updateAutomaticPip();
    if (_inBackground) _scheduleBackground();
  }

  void _onAppState(AppLifecycleState state) {
    _appState = state;
    if (state == AppLifecycleState.resumed) {
      // A focused Flutter activity is ready even if Android missed an unlock broadcast.
      _screenReady = true;
      _backgroundTimer?.cancel();
      _backgroundTimer = null;
      _engine.syncState();
    } else if (_inBackground) {
      _scheduleBackground();
    }
    _updateAutomaticPip();
    _updateWakelock();
  }

  void _onSystemPip() {
    _updateAutomaticPip();
    _updateWakelock();
    if (!_engine.isInSystemPip && _inBackground) _scheduleBackground();
  }

  void _onPlaybackStatus() {
    _updateAutomaticPip();
    _updateWakelock();
    if (_mustPause && _backgroundTimer == null) {
      unawaited(_pauseIfNeeded());
    }
  }

  void _scheduleBackground() {
    _backgroundTimer ??= Timer(
      const Duration(milliseconds: 250),
      _commitBackground,
    );
  }

  void _commitBackground() {
    _backgroundTimer?.cancel();
    _backgroundTimer = null;
    _updateWakelock();
    if (!_mustPause) return;
    unawaited(_pauseIfNeeded());
    unawaited(flushProgress().catchError((Object _) {}));
  }

  Future<void> _pauseIfNeeded() async {
    final status = _engine.statusNotifier.value;
    if (_disposed ||
        _pauseInFlight ||
        !_mustPause ||
        (status != PlayerStatus.playing && status != PlayerStatus.buffering)) {
      return;
    }
    _pauseInFlight = true;
    try {
      await _engine.pause();
    } catch (_) {
    } finally {
      _pauseInFlight = false;
    }
  }

  void _updateAutomaticPip() {
    final behavior = _prefs.pipBehavior;
    final automatic =
        (behavior == PipBehavior.systemOnLeave ||
            behavior == PipBehavior.both) &&
        _visiblePlayer != null &&
        _screenReady &&
        !_engine.isInAppPip &&
        !_engine.isInSystemPip &&
        _playing &&
        (_appState == AppLifecycleState.resumed || _automatic);
    if (automatic == _automatic) return;
    _automatic = automatic;
    unawaited(_engine.configurePip(autoSystemPip: automatic));
  }

  void _updateWakelock() {
    final wakeLock =
        _screenReady &&
        _appState == AppLifecycleState.resumed &&
        _playing &&
        !_engine.isInSystemPip;
    if (wakeLock == _wakeLock) return;
    _wakeLock = wakeLock;
    unawaited(WakelockPlus.toggle(enable: wakeLock).catchError((Object _) {}));
  }

  void dispose() {
    _disposed = true;
    _backgroundTimer?.cancel();
    _appListener.dispose();
    _engine.statusNotifier.removeListener(_onPlaybackStatus);
    _engine.isInSystemPipNotifier.removeListener(_onSystemPip);
    unawaited(_androidSubscription.cancel());
    if (_wakeLock) unawaited(WakelockPlus.disable().catchError((Object _) {}));
  }
}
