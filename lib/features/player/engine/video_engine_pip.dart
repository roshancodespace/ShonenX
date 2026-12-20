import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:screenshot/screenshot.dart';
import 'package:shonenx/features/player/engine/android_pip.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/in_app_pip_host.dart';
import 'package:shonenx/features/player/presentation/widgets/mini_player_pip.dart';

mixin VideoEnginePipMixin implements VideoEngine {
  final _systemPip = ValueNotifier(false);
  StreamSubscription<AndroidPipState>? _androidPipState;
  ScreenshotController? _pipScreenshot;
  final _inAppPipActive = ValueNotifier(false);

  bool _visibleInPip = false;
  bool _pipDisposed = false;

  @protected
  ValueListenable<bool> get inAppPipListenable => _inAppPipActive;

  @override
  ValueListenable<bool> get isInSystemPipNotifier => _systemPip;

  @override
  bool get isInSystemPip => _systemPip.value;

  @override
  bool get isInAppPip => _inAppPipActive.value;

  @protected
  void onPipVisibilityChanged(bool inPip) {}

  void _updateVisibility() {
    final visible = isInAppPip || isInSystemPip;
    if (visible == _visibleInPip) return;
    _visibleInPip = visible;
    onPipVisibilityChanged(visible);
  }

  @protected
  void setSystemPipState(bool inPip) {
    if (_pipDisposed || inPip == isInSystemPip) return;
    _systemPip.value = inPip;
    _updateVisibility();
  }

  void _listenForAndroidPip() {
    _androidPipState ??= AndroidPip.states.listen(
      (state) => setSystemPipState(state.inPip),
      onError: (Object _) {},
    );
  }

  @override
  Future<void> configurePip({required bool autoSystemPip}) async {
    if (_pipDisposed) return;
    _listenForAndroidPip();
    await AndroidPip.setAutomatic(autoSystemPip && !isInAppPip);
  }

  @override
  Future<bool> enterSystemPip() async {
    if (_pipDisposed || isInAppPip) return false;
    _listenForAndroidPip();
    return AndroidPip.enter();
  }

  @override
  Future<Uint8List?> captureFrame() async {
    return _pipScreenshot?.capture(pixelRatio: 1);
  }

  @override
  void enterInAppPip({
    required VoidCallback onExpand,
    required Future<void> Function() onClose,
  }) {
    if (_pipDisposed || isInAppPip) return;
    _inAppPipActive.value = true;
    final screenshot = _pipScreenshot = ScreenshotController();
    _updateVisibility();
    final manager = InAppPipManager.instance;
    manager.show(
      MiniPlayerPip(
        engine: this,
        screenshotController: screenshot,
        onExpand: onExpand,
        onClose: manager.dismiss,
      ),
      onDismiss: onClose,
    );
  }

  @override
  void hideInAppPip() {
    if (!isInAppPip) return;
    _inAppPipActive.value = false;
    _pipScreenshot = null;
    _updateVisibility();
    InAppPipManager.instance.hide();
  }

  Future<void> disposePip() async {
    if (_pipDisposed) return;
    _pipDisposed = true;
    hideInAppPip();
    final disable = AndroidPip.setAutomatic(false);
    await _androidPipState?.cancel();
    await disable;
    _systemPip.dispose();
    _inAppPipActive.dispose();
  }
}
