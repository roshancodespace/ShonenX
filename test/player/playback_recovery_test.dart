import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/player/domain/playback_recovery.dart';
import 'package:shonenx/shared/models/video_server.dart';
import 'package:shonenx/shared/models/video_stream.dart';

void main() {
  const current = VideoStream(url: 'https://example.com/1', quality: '720p');
  const other = VideoStream(url: 'https://example.com/2', quality: '720p');
  const dub = VideoStream(url: 'https://example.com/3', quality: '720p dub');
  test(
    'tries current then matching stream and same type server, then stops',
    () {
      final recovery = PlaybackRecovery();
      final server = VideoServer(id: 'a', name: 'A', type: ServerType.sub);
      final alternate = VideoServer(id: 'b', name: 'B', type: ServerType.sub);
      RecoveryStep? next(VideoStream stream) => recovery.next(
        current: stream,
        server: server,
        streams: [current, dub, other],
        servers: [server, alternate],
      );
      expect(next(current)?.action, RecoveryAction.retry);
      expect(next(current)?.stream, other);
      expect(next(other)?.server, alternate);
      expect(next(other), isNull);
      recovery.reset();
      expect(next(current)?.action, RecoveryAction.retry);
    },
  );
  test('does not automatically switch from local files', () {
    expect(
      PlaybackRecovery().next(
        current: const VideoStream(url: '/tmp/episode.mp4'),
        server: null,
        streams: [other],
        servers: [],
      ),
      isNull,
    );
  });
}
