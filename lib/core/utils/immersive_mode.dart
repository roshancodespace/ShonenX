import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shonenx/core/utils/desktop_fullscreen_controller.dart';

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

  if (isDesktopWindow) {
    await desktopFullscreenController.setFullscreen(enabled);
  }
}
