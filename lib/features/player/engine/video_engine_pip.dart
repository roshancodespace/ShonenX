import 'dart:async';
import 'dart:io';

import 'package:floating/floating.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/presentation/widgets/in_app_pip_host.dart';
import 'package:shonenx/features/player/presentation/widgets/mini_player_pip.dart';

/// Shared Picture-in-Picture implementation for [VideoEngine]s.
mixin VideoEnginePipMixin implements VideoEngine {
  static const _pipPollInterval = Duration(milliseconds: 350);

  final ValueNotifier<bool> _isInSystemPipNotifier = ValueNotifier(false);
  Timer? _pipPollTimer;
  bool _pipPollInFlight = false;
  bool? _isPipAvailable;
  bool _autoSystemPip = false;
  bool _inAppPipActive = false;
  bool _lastAnyPipActive = false;
  bool _pipDisposed = false;

  @override
  ValueListenable<bool> get isInSystemPipNotifier => _isInSystemPipNotifier;

  @override
  bool get isInSystemPip => _isInSystemPipNotifier.value;

  @override
  bool get isInAppPip => _inAppPipActive;

  @override
  bool get isAutoSystemPipEnabled => _autoSystemPip;

  @protected
  void onPipVisibilityChanged(bool inPip) {}

  void _notifyPipVisibility() {
    final anyPip = _inAppPipActive || _isInSystemPipNotifier.value;
    if (anyPip != _lastAnyPipActive) {
      _lastAnyPipActive = anyPip;
      onPipVisibilityChanged(anyPip);
    }
  }

  @protected
  void setSystemPipState(bool inPip) {
    if (_pipDisposed) return;
    if (inPip != _isInSystemPipNotifier.value) {
      _isInSystemPipNotifier.value = inPip;
      _notifyPipVisibility();
    }
  }

  Future<bool> _checkPipAvailable(Floating floating) async {
    return _isPipAvailable ??= await floating.isPipAvailable;
  }

  void _startPipPolling(Floating floating) {
    if (_pipDisposed || !Platform.isAndroid || _pipPollTimer != null) return;
    // Poll pipStatus at a low frequency instead of using floating.pipStatusStream,
    // which spawns an un-cancellable 10ms (100Hz) MethodChannel timer.
    _pipPollTimer = Timer.periodic(_pipPollInterval, (_) async {
      if (_pipDisposed || _pipPollInFlight) return;
      _pipPollInFlight = true;
      try {
        final status = await floating.pipStatus;
        if (_pipDisposed) return;
        final inPip = status == PiPStatus.enabled;
        setSystemPipState(inPip);
        if (!inPip && (!_autoSystemPip || _inAppPipActive)) {
          _stopPipPolling();
        }
      } catch (_) {
        // Ignore transient platform errors.
      } finally {
        _pipPollInFlight = false;
      }
    });
  }

  void _stopPipPolling() {
    _pipPollTimer?.cancel();
    _pipPollTimer = null;
  }

  @override
  Future<void> configurePip({required bool autoSystemPip}) async {
    _autoSystemPip = autoSystemPip;
    if (_pipDisposed || !Platform.isAndroid) return;

    try {
      final floating = Floating();
      if (!await _checkPipAvailable(floating)) return;

      if (autoSystemPip && !_inAppPipActive) {
        _startPipPolling(floating);
        await floating.enable(
          const OnLeavePiP(aspectRatio: Rational.landscape()),
        );
      } else {
        await floating.cancelOnLeavePiP();
        if (!_isInSystemPipNotifier.value) {
          _stopPipPolling();
        }
      }
    } catch (_) {}
  }

  @override
  Future<bool> enterSystemPip() async {
    if (_pipDisposed || !Platform.isAndroid) return false;
    try {
      final floating = Floating();
      if (await _checkPipAvailable(floating)) {
        _startPipPolling(floating);
        await floating.enable(
          const ImmediatePiP(aspectRatio: Rational.landscape()),
        );
        return true;
      }
    } catch (_) {}
    return false;
  }

  @override
  void enterInAppPip(
    BuildContext context, {
    required VoidCallback onExpand,
    required Future<void> Function() onClose,
  }) {
    if (_pipDisposed) return;
    _inAppPipActive = true;
    _notifyPipVisibility();
    if (Platform.isAndroid && _autoSystemPip) {
      if (!_isInSystemPipNotifier.value) {
        _stopPipPolling();
      }
      unawaited(Floating().cancelOnLeavePiP().catchError((_) {}));
    }
    InAppPipManager.instance.show(
      buildPipView(onExpand: onExpand, onClose: onClose),
    );
  }

  @override
  void hideInAppPip() {
    _inAppPipActive = false;
    _notifyPipVisibility();
    if (InAppPipManager.instance.isVisible) {
      InAppPipManager.instance.hide();
    }
    if (!_pipDisposed && Platform.isAndroid && _autoSystemPip) {
      unawaited(configurePip(autoSystemPip: true));
    }
  }

  @override
  Widget buildPipView({
    required VoidCallback onExpand,
    required Future<void> Function() onClose,
  }) {
    return MiniPlayerPip(engine: this, onExpand: onExpand, onClose: onClose);
  }

  Future<void> disposePip() async {
    if (_pipDisposed) return;
    _pipDisposed = true;
    _stopPipPolling();
    if (Platform.isAndroid) {
      unawaited(Floating().cancelOnLeavePiP().catchError((_) {}));
    }
    _isInSystemPipNotifier.dispose();
  }
}
