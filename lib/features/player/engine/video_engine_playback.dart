import 'package:flutter/foundation.dart';
import 'package:shonenx/features/player/engine/playback_coordinator.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';

/// One transport command path for full screen, PiP and lifecycle controls.
mixin VideoEnginePlaybackMixin implements VideoEngine, VideoSeekActivity {
  late final _playback = PlaybackCoordinator(
    status: statusNotifier,
    apply: (playing) => playing ? playNative() : pauseNative(),
    sync: syncState,
  );

  @override
  final ValueNotifier<bool> activitySeeking = ValueNotifier(false);
  int _activitySeekCount = 0;
  bool _activityDisposed = false;

  @protected
  Future<void> activitySeek(Future<void> Function() seek) async {
    if (_activityDisposed) return;
    _activitySeekCount++;
    activitySeeking.value = true;
    try {
      await seek();
    } finally {
      if (--_activitySeekCount == 0 && !_activityDisposed) {
        activitySeeking.value = false;
      }
    }
  }

  @override
  ValueListenable<PlaybackControlState> get playbackNotifier => _playback.state;

  @override
  Future<void> play() => _playback.setPlaying(true);

  @override
  Future<void> pause() => _playback.setPlaying(false);

  @override
  Future<void> togglePlayback() => _playback.toggle();

  @protected
  Future<void> playNative();

  @protected
  Future<void> pauseNative();

  @protected
  Future<void> settlePlayback() => _playback.settle();

  @protected
  void disposePlayback() {
    _activityDisposed = true;
    _playback.dispose();
    activitySeeking.dispose();
  }
}
