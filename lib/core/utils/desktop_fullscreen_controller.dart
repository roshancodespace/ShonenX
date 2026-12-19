import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:window_manager/window_manager.dart';

bool get isDesktopWindow =>
    !kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

final desktopFullscreenController = DesktopFullscreenController(
  readFullscreen: windowManager.isFullScreen,
  writeFullscreen: windowManager.setFullScreen,
);

/// Owns desktop fullscreen state and serializes native window requests.
class DesktopFullscreenController extends ValueNotifier<bool>
    with WindowListener {
  DesktopFullscreenController({
    required Future<bool> Function() readFullscreen,
    required Future<void> Function(bool) writeFullscreen,
  }) : _readFullscreen = readFullscreen,
       _writeFullscreen = writeFullscreen,
       super(false);

  final Future<bool> Function() _readFullscreen;
  final Future<void> Function(bool) _writeFullscreen;
  Future<void> _queue = Future<void>.value();
  int _pending = 0;
  int _revision = 0;
  bool _hasState = false;
  bool _attached = false;
  bool _disposed = false;
  Timer? _refreshTimer;

  void attach() {
    if (_attached) return;
    _attached = true;
    windowManager.addListener(this);
    unawaited(refresh());
  }

  void detach() {
    if (!_attached) return;
    _attached = false;
    _refreshTimer?.cancel();
    windowManager.removeListener(this);
  }

  void _publish(bool fullscreen) {
    if (_disposed) return;
    _revision++;
    _hasState = true;
    value = fullscreen;
  }

  Future<void> refresh() async {
    if (_pending > 0 || _disposed) return;
    final revision = _revision;
    try {
      final fullscreen = await _readFullscreen();
      if (_pending == 0 && revision == _revision) {
        _publish(fullscreen);
      }
    } catch (_) {}
  }

  Future<void> setFullscreen(bool enabled) => _enqueue(enabled);

  Future<void> toggle() => _enqueue(null);

  Future<void> _enqueue(bool? enabled) {
    _pending++;
    _revision++;
    final request = _queue.then((_) async {
      try {
        if (_disposed) return;
        if (!_hasState && enabled == null) {
          _publish(await _readFullscreen());
        }
        final target = enabled ?? !value;
        await _writeFullscreen(target);
        _publish(target);
      } catch (_) {
        try {
          _publish(await _readFullscreen());
        } catch (_) {}
      } finally {
        _pending--;
        if (_pending == 0) _scheduleRefresh();
      }
    });
    _queue = request;
    return request;
  }

  void _scheduleRefresh() {
    if (!_attached || _disposed) return;
    _refreshTimer?.cancel();
    _refreshTimer = Timer(const Duration(milliseconds: 350), () {
      unawaited(refresh());
    });
  }

  @override
  void onWindowEnterFullScreen() {
    _refreshTimer?.cancel();
    _publish(true);
  }

  @override
  void onWindowLeaveFullScreen() {
    _refreshTimer?.cancel();
    _publish(false);
  }

  @override
  void onWindowFocus() => _scheduleRefresh();

  @override
  void onWindowResize() => _scheduleRefresh();

  @override
  void onWindowMaximize() => _scheduleRefresh();

  @override
  void onWindowUnmaximize() => _scheduleRefresh();

  @override
  void onWindowRestore() => _scheduleRefresh();

  @override
  void dispose() {
    _disposed = true;
    detach();
    super.dispose();
  }
}
