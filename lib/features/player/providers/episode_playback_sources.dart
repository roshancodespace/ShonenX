import 'package:shonenx/core/utils/subtitle_extractor.dart';
import 'package:shonenx/shared/models/video_server.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/source_engine/providers/anime_source.dart';

/// Loads extension data for an episode independently of the playback engine.
class EpisodePlaybackSources {
  final AnimeSource source;
  final String episodeId;

  const EpisodePlaybackSources(this.source, this.episodeId);

  Future<List<VideoServer>> getServers() => source.getServers(episodeId).timeout(const Duration(seconds: 45));

  Future<List<VideoStream>> getStreams(VideoServer server) =>
      source.getSources(episodeId, server).timeout(const Duration(seconds: 45));

  List<SubtitleTrack> subtitlesFrom(
    Map<VideoServer, List<VideoStream>> streams,
  ) => SubtitleExtractor.extractFromServers(streams, includeNone: true);

  /// Individual servers can fail while other servers still provide subtitles.
  Future<List<SubtitleTrack>> getSubtitles(
    List<VideoServer> servers, {
    Map<VideoServer, List<VideoStream>> alreadyLoaded = const {},
  }) async {
    final remaining = await Future.wait(
      servers.where((server) => !alreadyLoaded.containsKey(server)).map((
        server,
      ) async {
        try {
          return MapEntry(server, await getStreams(server));
        } catch (_) {
          return MapEntry(server, const <VideoStream>[]);
        }
      }),
    );
    return subtitlesFrom({...alreadyLoaded, ...Map.fromEntries(remaining)});
  }
}
