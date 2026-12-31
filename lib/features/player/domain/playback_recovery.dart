import 'package:shonenx/shared/models/video_server.dart';
import 'package:shonenx/shared/models/video_stream.dart';

enum RecoveryAction { retry, stream, server, refresh }

typedef RecoveryStep = ({
  RecoveryAction action,
  VideoStream? stream,
  VideoServer? server,
});

class PlaybackRecovery {
  static const maxAttempts = 3;
  final _streams = <String>{};
  final _servers = <(String, ServerType)>{};
  int _attempts = 0;

  void reset() {
    _attempts = 0;
    _streams.clear();
    _servers.clear();
  }

  static bool isHttp(VideoStream stream) {
    final scheme = Uri.tryParse(stream.url)?.scheme;
    return stream.isPlayableDirectly &&
        (scheme == 'http' || scheme == 'https') &&
        !stream.kind.name.toLowerCase().contains('torrent');
  }

  RecoveryStep? next({
    required VideoStream? current,
    required VideoServer? server,
    required List<VideoStream> streams,
    required List<VideoServer> servers,
    bool refresh = false,
    bool retry = true,
  }) {
    if (_attempts >= maxAttempts || (current != null && !isHttp(current))) {
      return null;
    }
    if (current != null) _streams.add(current.url);
    if (server != null) _servers.add((server.id, server.type));

    if (_attempts == 0 && refresh && server != null) {
      _attempts++;
      return (action: RecoveryAction.refresh, stream: null, server: server);
    }
    if (_attempts == 0 && retry && current != null) {
      _attempts++;
      return (action: RecoveryAction.retry, stream: current, server: null);
    }
    if (current != null) {
      final currentDub = _dub(current);
      final candidates = streams.where(
        (stream) =>
            isHttp(stream) &&
            !_streams.contains(stream.url) &&
            _dub(stream) == currentDub &&
            (current.language == null ||
                stream.language == null ||
                current.language == stream.language),
      );
      final alternative =
          candidates
              .where((s) => s.resolution == current.resolution)
              .firstOrNull ??
          candidates.firstOrNull;
      if (alternative != null) {
        _attempts++;
        return (
          action: RecoveryAction.stream,
          stream: alternative,
          server: null,
        );
      }
    }
    final alternativeServer = servers
        .where(
          (candidate) =>
              !_servers.contains((candidate.id, candidate.type)) &&
              (server == null || server.type == candidate.type),
        )
        .firstOrNull;
    if (alternativeServer != null) {
      _attempts++;
      return (
        action: RecoveryAction.server,
        stream: null,
        server: alternativeServer,
      );
    }
    return null;
  }

  static bool _dub(VideoStream stream) {
    final label = stream.displayTitle.toLowerCase();
    return label.contains('dub') || label.contains('english');
  }
}
