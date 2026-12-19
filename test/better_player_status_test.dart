import 'package:better_player_plus/better_player_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/player/engine/better_player/better_player_engine.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';

void main() {
  test(
    'paused Better Player remains resumable with a stale buffering flag',
    () {
      final paused = VideoPlayerValue(
        duration: const Duration(minutes: 20),
        position: const Duration(minutes: 2),
        isBuffering: true,
      );

      expect(BetterPlayerEngine.statusFromValue(paused), PlayerStatus.paused);
      expect(
        BetterPlayerEngine.statusFromValue(paused.copyWith(isPlaying: true)),
        PlayerStatus.buffering,
      );
      expect(
        BetterPlayerEngine.statusFromValue(
          paused.copyWith(isPlaying: true, isBuffering: false),
        ),
        PlayerStatus.playing,
      );
    },
  );
}
