import 'package:flutter/foundation.dart';
import 'package:shonenx/features/player/engine/playback_coordinator.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';

/// One transport command path for full screen, PiP and lifecycle controls.
mixin VideoEnginePlaybackMixin implements VideoEngine {
  late final _playback = PlaybackCoordinator(
    status: statusNotifier,
    apply: (playing) => playing ? playNative() : pauseNative(),
    sync: syncState,
  );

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
  void disposePlayback() => _playback.dispose();
}
