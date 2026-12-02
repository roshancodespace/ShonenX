import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

sealed class PlayerMode {
  const PlayerMode();
}

class PlayerModeOnline extends PlayerMode {
  final UnifiedMedia media;
  final UnifiedEpisode episode;
  final SourceInfo sourceInfo;
  final Duration? startPosition;
  final String? localFilePath;

  const PlayerModeOnline({
    required this.media,
    required this.episode,
    required this.sourceInfo,
    this.startPosition,
    this.localFilePath,
  });
}

class PlayerModeOffline extends PlayerMode {
  final String filePath;
  final String? title;
  final UnifiedMedia? media;
  final UnifiedEpisode? episode;
  final List<UnifiedEpisode>? episodes;
  final Map<String, String>? episodeFilePaths;
  final Duration? startPosition;

  const PlayerModeOffline({
    required this.filePath,
    this.title,
    this.media,
    this.episode,
    this.episodes,
    this.episodeFilePaths,
    this.startPosition,
  });
}
