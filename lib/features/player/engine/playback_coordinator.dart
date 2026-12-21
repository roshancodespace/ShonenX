import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';

/// Keeps the latest user intent independent of native playback events.
class PlaybackCoordinator {
  PlaybackCoordinator({
    required ValueListenable<PlayerStatus> status,
    required Future<void> Function(bool playing) apply,
    required VoidCallback sync,
  }) : _status = status,
       _apply = apply,
       _sync = sync,
       state = ValueNotifier((
         status: status.value,
         playWhenReady: status.value.playWhenReady,
       )) {
    _status.addListener(_onStatus);
  }

  final ValueListenable<PlayerStatus> _status;
  final Future<void> Function(bool) _apply;
  final VoidCallback _sync;
  final ValueNotifier<PlaybackControlState> state;
  Completer<void>? _operation;
  Completer<void>? _changed;
  bool _disposed = false;

  void _publish(bool playing) {
    if (!_disposed) {
      state.value = (status: _status.value, playWhenReady: playing);
    }
  }

  void _onStatus() {
    _publish(
      _operation == null
          ? _status.value.playWhenReady
          : state.value.playWhenReady,
    );
    _wake();
  }

  void _wake() {
    final changed = _changed;
    if (changed != null && !changed.isCompleted) changed.complete();
  }

  Future<void> setPlaying(bool playing) {
    if (_disposed) return Future.value();
    final operation = _operation;
    if (operation == null && _status.value.playWhenReady == playing) {
      return Future.value();
    }
    final next = operation ?? Completer<void>();
    _operation = next;
    _publish(playing);
    _wake();
    if (operation == null) unawaited(_drain(next));
    return next.future;
  }

  Future<void> toggle() => setPlaying(!state.value.playWhenReady);

  Future<void> _drain(Completer<void> operation) async {
    try {
      while (!_disposed) {
        final requested = state.value.playWhenReady;
        try {
          await _apply(requested);
          if (_disposed) break;
          _sync();
          if (state.value.playWhenReady != requested) continue;

          // A native command may return before its state notification arrives.
          var expired = false;
          final timeout = Timer(const Duration(seconds: 2), () {
            expired = true;
            _wake();
          });
          try {
            while (!_disposed &&
                !expired &&
                state.value.playWhenReady == requested &&
                _status.value.playWhenReady != requested) {
              final changed = _changed = Completer<void>();
              await changed.future;
              _changed = null;
            }
          } finally {
            timeout.cancel();
          }
        } catch (error) {
          debugPrint('Playback command failed: $error');
        }
        if (_disposed || state.value.playWhenReady == requested) break;
      }
    } finally {
      _operation = null;
      // The native state is authoritative once the command is settled.
      _publish(_status.value.playWhenReady);
      operation.complete();
    }
  }

  Future<void> settle() => _operation?.future ?? Future.value();

  void dispose() {
    _disposed = true;
    _status.removeListener(_onStatus);
    _wake();
    state.dispose();
  }
}
