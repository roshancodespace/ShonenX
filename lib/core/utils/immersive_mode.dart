import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';

/// Applies or restores app-wide immersive mode across mobile and desktop.
Future<void> applyAppImmersiveMode(bool enabled) async {
  if (kIsWeb) return;

  if (Platform.isAndroid || Platform.isIOS) {
    if (enabled) {
      await SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.immersiveSticky,
        overlays: [],
      );
    } else {
      await SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.edgeToEdge,
        overlays: SystemUiOverlay.values,
      );
    }
    return;
  }

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    try {
      final isFull = await windowManager.isFullScreen();
      if (enabled && !isFull) {
        if (Platform.isWindows) {
          await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
        }
        await windowManager.setFullScreen(true);
      } else if (!enabled && isFull) {
        await windowManager.setFullScreen(false);
        if (Platform.isWindows) {
          await windowManager.setTitleBarStyle(TitleBarStyle.normal);
        }
      }
    } catch (_) {}
  }
}
