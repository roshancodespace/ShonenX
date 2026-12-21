import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/player/engine/media_kit/media_kit_engine.dart';

void main() {
  const before = Duration(seconds: 8);
  const after = Duration(seconds: 9);
  const duration = Duration(minutes: 10);

  test('decoder diagnostics during playback or buffering are not fatal', () {
    expect(
      MediaKitEngine.isTerminalError(
        idle: false,
        positionBefore: before,
        positionAfter: before,
        completed: false,
        duration: duration,
      ),
      isFalse,
    );
    expect(
      MediaKitEngine.isTerminalError(
        idle: true,
        positionBefore: before,
        positionAfter: after,
        completed: false,
        duration: duration,
      ),
      isFalse,
    );
  });

  test('idle playback following an error is fatal unless it ended normally', () {
    expect(
      MediaKitEngine.isTerminalError(
        idle: true,
        positionBefore: before,
        positionAfter: before,
        completed: false,
        duration: duration,
      ),
      isTrue,
    );
    expect(
      MediaKitEngine.isTerminalError(
        idle: true,
        positionBefore: duration,
        positionAfter: duration,
        completed: true,
        duration: duration,
      ),
      isFalse,
    );
  });
}
