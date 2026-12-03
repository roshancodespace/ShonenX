import 'dart:io';

import 'package:flutter/services.dart';

abstract final class PlayerOrientation {
  static const _channel = MethodChannel('com.roshancodespace.shonenx/orientation');

  static Future<void> setLandscape() async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await _invokeAndroid('setSensorLandscape');
  }

  static Future<void> setPortrait() async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    await _invokeAndroid('setPortrait');
  }

  static Future<void> reset() async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await _invokeAndroid('reset');
  }

  static Future<void> _invokeAndroid(String method) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>(method);
    } on PlatformException {
      // Ignore if native handler is unavailable (e.g., tests).
    } on MissingPluginException {
      // Ignore in non-Android test environments.
    }
  }
}
