import 'dart:io';

import 'package:flutter/services.dart';

typedef AndroidPipState = ({bool inPip, bool screenReady});

class AndroidPip {
  static const _methods = MethodChannel('shonenx/player_pip');
  static const _events = EventChannel('shonenx/player_pip/events');

  static final Stream<AndroidPipState> states = Platform.isAndroid
      ? _events.receiveBroadcastStream().map((event) {
          final state = event as Map;
          return (
            inPip: state['inPip'] == true,
            screenReady: state['screenReady'] == true,
          );
        })
      : const Stream.empty();

  static Future<void> setAutomatic(bool enabled) async {
    if (Platform.isAndroid) await _invoke<void>('setAutomatic', enabled);
  }

  static Future<bool> enter() async {
    return Platform.isAndroid && (await _invoke<bool>('enter') ?? false);
  }

  static Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    try {
      return await _methods.invokeMethod<T>(method, arguments);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
