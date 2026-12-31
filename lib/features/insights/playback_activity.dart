import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';

import 'activity_recorder.dart';
import 'insights_repository.dart';

class PlaybackActivity {
  PlaybackActivity({
    required this.repository,
    required this.engine,
    required this.item,
    required this.speed,
  }) : _recorder = repository.createRecorder() {
    engine.positionNotifier.addListener(_position);
    engine.statusNotifier.addListener(_status);
    _seeking?.addListener(_seek);
    _lifecycle = AppLifecycleListener(onStateChange: (_) => _recorder.flush());
  }

  final InsightsRepository repository;
  final VideoEngine engine;
  final ActivityItem? Function() item;
  final double Function() speed;
  final ActivityRecorder _recorder;
  late final AppLifecycleListener _lifecycle;

  ValueListenable<bool>? get _seeking => engine is VideoSeekActivity
      ? (engine as VideoSeekActivity).activitySeeking
      : null;

  void _position() {
    if (!repository.enabled || _seeking?.value == true) return;
    if (engine.statusNotifier.value != PlayerStatus.playing) return;
    final current = item();
    if (current == null) {
      _recorder.pause();
      return;
    }
    _recorder.select(current);
    _recorder.video(
      positionMs: engine.positionNotifier.value.inMilliseconds,
      playing: true,
      speed: speed(),
    );
  }

  void _status() {
    switch (engine.statusNotifier.value) {
      case PlayerStatus.playing:
        _position();
      case PlayerStatus.ended:
        _recorder.videoEnded(
          engine.currentPosition.inMilliseconds,
          engine.currentDuration.inMilliseconds,
        );
      default:
        _recorder.pause();
    }
  }

  void _seek() {
    if (_seeking?.value == true) {
      if (!repository.enabled) return;
      final current = item();
      if (current == null) return;
      _recorder.select(current);
      _recorder.seek();
    } else {
      // The first position after a seek is only a new baseline.
      _recorder.pause();
    }
  }

  void flush() => _recorder.flush();
  void finish() => _recorder.finish();

  void dispose() {
    engine.positionNotifier.removeListener(_position);
    engine.statusNotifier.removeListener(_status);
    _seeking?.removeListener(_seek);
    _lifecycle.dispose();
    repository.release(_recorder);
  }
}
