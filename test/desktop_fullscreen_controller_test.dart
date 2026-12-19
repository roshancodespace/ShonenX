import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/core/utils/desktop_fullscreen_controller.dart';

void main() {
  test('Fullscreen toggles use the last successful transition', () async {
    final writes = <bool>[];
    final controller = DesktopFullscreenController(
      readFullscreen: () async => false,
      writeFullscreen: (enabled) async => writes.add(enabled),
    );
    addTearDown(controller.dispose);

    await controller.setFullscreen(true);
    expect(controller.value, isTrue);
    await controller.toggle();
    expect(controller.value, isFalse);
    expect(writes, [true, false]);
  });

  test('Rapid toggles are serialized', () async {
    final writes = <bool>[];
    final controller = DesktopFullscreenController(
      readFullscreen: () async => false,
      writeFullscreen: (enabled) async => writes.add(enabled),
    );
    addTearDown(controller.dispose);

    await Future.wait([controller.toggle(), controller.toggle()]);
    expect(writes, [true, false]);
    expect(controller.value, isFalse);
  });

  test('Native fullscreen events supersede stale state queries', () async {
    final read = Completer<bool>();
    final controller = DesktopFullscreenController(
      readFullscreen: () => read.future,
      writeFullscreen: (_) async {},
    );
    addTearDown(controller.dispose);

    final refreshing = controller.refresh();
    controller.onWindowEnterFullScreen();
    read.complete(false);
    await refreshing;
    expect(controller.value, isTrue);

    controller.onWindowLeaveFullScreen();
    expect(controller.value, isFalse);
  });

  test('A failed request retains actual native state', () async {
    final controller = DesktopFullscreenController(
      readFullscreen: () async => true,
      writeFullscreen: (_) async => throw StateError('Failed'),
    );
    addTearDown(controller.dispose);

    await controller.setFullscreen(false);
    expect(controller.value, isTrue);
  });
}
