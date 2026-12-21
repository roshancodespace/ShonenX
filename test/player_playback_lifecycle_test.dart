import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/player/engine/android_pip.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/providers/player_playback_lifecycle.dart';
import 'package:shonenx/features/player/providers/player_prefs_provider.dart';

class _Engine extends Fake implements VideoEngine {
  final automaticChanges = <bool>[];
  int pauses = 0;

  @override
  final ValueNotifier<PlayerStatus> statusNotifier = ValueNotifier(
    PlayerStatus.playing,
  );

  @override
  final ValueNotifier<bool> isInSystemPipNotifier = ValueNotifier(false);

  @override
  bool get isInSystemPip => isInSystemPipNotifier.value;

  @override
  bool isInAppPip = false;

  @override
  Future<void> configurePip({required bool autoSystemPip}) async {
    automaticChanges.add(autoSystemPip);
  }

  @override
  Future<void> pause() async {
    pauses++;
    statusNotifier.value = PlayerStatus.paused;
  }

  @override
  void syncState() {}

  void disposeNotifiers() {
    statusNotifier.dispose();
    isInSystemPipNotifier.dispose();
  }
}

void _background(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
}

void _resume(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

void main() {
  testWidgets('automatic PiP is armed only for the visible playing route', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final engine = _Engine();
    final lifecycle = PlayerPlaybackLifecycle(
      engine: engine,
      prefs: const PlayerPrefsState(),
      flushProgress: () async {},
    );
    addTearDown(engine.disposeNotifiers);
    addTearDown(lifecycle.dispose);
    final player = Object();

    lifecycle.setPlayerVisible(player, true);
    expect(engine.automaticChanges, [false, true]);

    engine.statusNotifier.value = PlayerStatus.buffering;
    expect(engine.automaticChanges.last, isTrue);
    engine.statusNotifier.value = PlayerStatus.paused;
    expect(engine.automaticChanges.last, isFalse);
    engine.statusNotifier.value = PlayerStatus.playing;
    expect(engine.automaticChanges.last, isTrue);

    lifecycle.setPlayerVisible(player, false);
    expect(engine.automaticChanges.last, isFalse);
    engine.isInAppPip = true;
    _background(tester);
    await tester.pump(const Duration(milliseconds: 300));
    expect(engine.pauses, 1);
    _resume(tester);
  });

  testWidgets('automatic PiP being armed does not permit background playback', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final engine = _Engine();
    final lifecycle = PlayerPlaybackLifecycle(
      engine: engine,
      prefs: const PlayerPrefsState(),
      flushProgress: () async {},
    );
    addTearDown(engine.disposeNotifiers);
    addTearDown(lifecycle.dispose);
    lifecycle.setPlayerVisible(Object(), true);

    _background(tester);
    await tester.pump(const Duration(milliseconds: 300));

    expect(engine.pauses, 1);
    expect(engine.automaticChanges.last, isFalse);
    _resume(tester);
  });

  testWidgets('system PiP only continues playback while the screen is on', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final engine = _Engine();
    final screenStates = StreamController<AndroidPipState>.broadcast();
    final lifecycle = PlayerPlaybackLifecycle(
      engine: engine,
      prefs: const PlayerPrefsState(),
      flushProgress: () async {},
      androidStates: screenStates.stream,
    );
    addTearDown(engine.disposeNotifiers);
    addTearDown(screenStates.close);
    addTearDown(lifecycle.dispose);
    lifecycle.setPlayerVisible(Object(), true);

    _background(tester);
    engine.isInSystemPipNotifier.value = true;
    await tester.pump(const Duration(milliseconds: 300));
    expect(engine.pauses, 0);

    screenStates.add((inPip: true, screenReady: false));
    await tester.pump();
    expect(engine.pauses, 1);
    expect(engine.statusNotifier.value, PlayerStatus.paused);

    screenStates.add((inPip: true, screenReady: true));
    await tester.pump();
    expect(engine.statusNotifier.value, PlayerStatus.paused);
    _resume(tester);
  });

  testWidgets('foreground playback can resume without an unlock broadcast', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final engine = _Engine();
    final screenStates = StreamController<AndroidPipState>.broadcast();
    final lifecycle = PlayerPlaybackLifecycle(
      engine: engine,
      prefs: const PlayerPrefsState(),
      flushProgress: () async {},
      androidStates: screenStates.stream,
    );
    addTearDown(engine.disposeNotifiers);
    addTearDown(screenStates.close);
    addTearDown(lifecycle.dispose);
    lifecycle.setPlayerVisible(Object(), true);

    _background(tester);
    screenStates.add((inPip: false, screenReady: false));
    await tester.pump();
    expect(engine.pauses, 1);

    _resume(tester);
    expect(engine.statusNotifier.value, PlayerStatus.paused);
    engine.statusNotifier.value = PlayerStatus.playing;
    await tester.pump();
    expect(engine.pauses, 1);
    expect(engine.statusNotifier.value, PlayerStatus.playing);
    expect(engine.automaticChanges.last, isTrue);
  });
}
