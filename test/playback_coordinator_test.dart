import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/player/engine/playback_coordinator.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';

void main() {
  testWidgets('buffering can be paused immediately', (tester) async {
    final status = ValueNotifier(PlayerStatus.buffering);
    final commands = <bool>[];
    final coordinator = PlaybackCoordinator(
      status: status,
      apply: (playing) async => commands.add(playing),
      sync: () {},
    );
    addTearDown(status.dispose);
    addTearDown(coordinator.dispose);

    expect(coordinator.state.value.playWhenReady, isTrue);
    final pause = coordinator.toggle();
    expect(coordinator.state.value.playWhenReady, isFalse);
    await tester.pump();
    expect(commands, [false]);

    // Late buffering notifications must not undo the pending pause.
    status.value = PlayerStatus.playing;
    expect(coordinator.state.value.playWhenReady, isFalse);
    status.value = PlayerStatus.paused;
    await pause;
    expect(coordinator.state.value.playWhenReady, isFalse);
  });

  testWidgets('rapid input applies only the latest intent after a command', (
    tester,
  ) async {
    final status = ValueNotifier(PlayerStatus.paused);
    final commands = <bool>[];
    final firstCommand = Completer<void>();
    final coordinator = PlaybackCoordinator(
      status: status,
      apply: (playing) async {
        commands.add(playing);
        if (commands.length == 1) await firstCommand.future;
        status.value = playing ? PlayerStatus.playing : PlayerStatus.paused;
      },
      sync: () {},
    );
    addTearDown(status.dispose);
    addTearDown(coordinator.dispose);

    final done = coordinator.toggle();
    coordinator.toggle();
    coordinator.toggle();
    coordinator.toggle();
    expect(coordinator.state.value.playWhenReady, isFalse);
    expect(commands, [true]);

    firstCommand.complete();
    await done;
    expect(commands, [true, false]);
    expect(coordinator.state.value.playWhenReady, isFalse);
  });

  testWidgets('unacknowledged command reconciles with engine state', (
    tester,
  ) async {
    final status = ValueNotifier(PlayerStatus.paused);
    final coordinator = PlaybackCoordinator(
      status: status,
      apply: (_) async {},
      sync: () {},
    );
    addTearDown(status.dispose);
    addTearDown(coordinator.dispose);

    final play = coordinator.toggle();
    expect(coordinator.state.value.playWhenReady, isTrue);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await play;
    expect(coordinator.state.value.playWhenReady, isFalse);

    // Native playback changes are accepted when no command is pending.
    status.value = PlayerStatus.playing;
    expect(coordinator.state.value.playWhenReady, isTrue);
    status.value = PlayerStatus.ended;
    expect(coordinator.state.value.playWhenReady, isFalse);
  });

  test('failed command restores the real engine state', () async {
    final status = ValueNotifier(PlayerStatus.paused);
    final coordinator = PlaybackCoordinator(
      status: status,
      apply: (_) async => throw StateError('native failure'),
      sync: () {},
    );
    addTearDown(status.dispose);
    addTearDown(coordinator.dispose);

    await coordinator.setPlaying(true);
    expect(coordinator.state.value.playWhenReady, isFalse);
  });

  testWidgets('disposal releases a pending acknowledgement', (tester) async {
    final status = ValueNotifier(PlayerStatus.paused);
    final coordinator = PlaybackCoordinator(
      status: status,
      apply: (_) async {},
      sync: () {},
    );
    addTearDown(status.dispose);

    final play = coordinator.toggle();
    await tester.pump();
    coordinator.dispose();
    await play;
  });
}
