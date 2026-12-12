import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/player/providers/episode_playback_sources.dart';
import 'package:shonenx/shared/models/video_server.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/source_engine/providers/anime_source.dart';

const _primary = VideoServer(id: 'primary', name: 'Primary');
const _unavailable = VideoServer(id: 'unavailable', name: 'Unavailable');
const _backup = VideoServer(id: 'backup', name: 'Backup');

class _Source extends Fake implements AnimeSource {
  final calls = <(String, VideoServer)>[];

  @override
  Future<List<VideoStream>> getSources(
    String episodeId,
    VideoServer server,
  ) async {
    calls.add((episodeId, server));
    if (server == _unavailable) throw StateError('Offline');
    return const [
      VideoStream(
        url: 'https://example.com/backup.mp4',
        headers: {'Referer': 'https://example.com'},
        subtitles: [
          SubtitleTrack(url: 'https://example.com/es.vtt', language: 'Spanish'),
        ],
      ),
    ];
  }
}

void main() {
  test(
    'subtitle discovery reuses loaded streams and tolerates server failures',
    () async {
      final source = _Source();
      final episode = EpisodePlaybackSources(source, 'episode-2');
      final tracks = await episode.getSubtitles(
        [_primary, _unavailable, _backup],
        alreadyLoaded: {
          _primary: const [
            VideoStream(
              url: 'https://example.com/primary.mp4',
              subtitles: [
                SubtitleTrack(
                  url: 'https://example.com/en.vtt',
                  language: 'English',
                ),
              ],
            ),
          ],
        },
      );

      expect(source.calls, [
        ('episode-2', _unavailable),
        ('episode-2', _backup),
      ]);
      expect(tracks.map((track) => track.language), [
        'Off',
        'English',
        'Spanish',
      ]);
      expect(tracks.last.headers, {'Referer': 'https://example.com'});
    },
  );
}
