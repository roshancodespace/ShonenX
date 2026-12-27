import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/video_server.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/source_engine/providers/anime_source.dart';

import 'base_source_adapter.dart';

class AnimeSourceAdapter extends BaseSourceAdapter implements AnimeSource {
  AnimeSourceAdapter({
    required super.sourceInfo,
    required super.source,
    required super.session,
  });

  @override
  final log = AppLogger.scope(AnimeSourceAdapter);

  @override
  Future<List<UnifiedEpisode>> getEpisodes(
    String animeId, {
    bool forceRefresh = false,
  }) async {
    final methodLog = log.child('getEpisodes');
    try {
      final detail = await getRawDetail(animeId);
      methodLog.d('episodes=${detail.episodes.length}');
      return detail.episodes.map(_mapToUnifiedEpisode).toList();
    } catch (e, st) {
      methodLog.e('getEpisodes failed', e, st);
      rethrow;
    }
  }

  UnifiedEpisode _mapToUnifiedEpisode(fw.MediaEpisode e) {
    int? season = e.season;
    double? episodeNumber = e.number;
    String? cleanTitle;

    final name = e.name.trim();
    if (name.isNotEmpty) {
      final sPattern = RegExp(
        r'^\s*S(\d+)[:\s\-._]*E(?:P)?[:\s\-._]*(\d+(?:\.\d+)?)(?:\s*[:-]\s*|\s+|$)(.*)',
        caseSensitive: false,
      ).firstMatch(name);

      if (sPattern != null) {
        season = int.tryParse(sPattern.group(1)!);
        episodeNumber = double.tryParse(sPattern.group(2)!);
        cleanTitle = _cleanRemainingTitle(sPattern.group(3)?.trim() ?? '');
      } else {
        final seasonPattern = RegExp(
          r'^\s*Season\s*(\d+)[:\s\-._]*(?:Episode|Ep\.?|E)?[:\s\-._]*(\d+(?:\.\d+)?)(?:\s*[:-]\s*|\s+|$)(.*)',
          caseSensitive: false,
        ).firstMatch(name);

        if (seasonPattern != null) {
          season = int.tryParse(seasonPattern.group(1)!);
          episodeNumber = double.tryParse(seasonPattern.group(2)!);
          cleanTitle = _cleanRemainingTitle(
            seasonPattern.group(3)?.trim() ?? '',
          );
        } else {
          final xPattern = RegExp(
            r'^\s*(\d{1,2})x(\d{1,4}(?:\.\d+)?)(?:\s*[:-]\s*|\s+|$)(.*)',
            caseSensitive: false,
          ).firstMatch(name);

          if (xPattern != null) {
            season = int.tryParse(xPattern.group(1)!);
            episodeNumber = double.tryParse(xPattern.group(2)!);
            cleanTitle = _cleanRemainingTitle(xPattern.group(3)?.trim() ?? '');
          } else {
            cleanTitle = name;
          }
        }
      }
    }

    if (sourceInfo.engineId == 'stremio' || sourceInfo.engineId == 'nuvio') {
      season = e.season ?? season;
      episodeNumber = e.number ?? episodeNumber;
    }
    season ??= _parseSeasonFromScanlator(e.scanlator);
    episodeNumber ??= 0.0;

    return UnifiedEpisode(
      id: '${e.url}##${e.number ?? 0}',
      season: season,
      title: (cleanTitle == null || cleanTitle.trim().isEmpty)
          ? null
          : cleanTitle.trim(),
      number: episodeNumber,
      scanlator: e.scanlator,
      uploadDate: e.dateUpload?.toString(),
    );
  }

  String? _cleanRemainingTitle(String text) {
    final cleaned = text.trim().replaceFirst(RegExp(r'^[:\-–—\s]+'), '').trim();
    return cleaned.isEmpty ? null : cleaned;
  }

  int? _parseSeasonFromScanlator(String? scanlator) {
    if (scanlator == null || scanlator.isEmpty) return null;
    final match = RegExp(
      r'season\s*(\d+)',
      caseSensitive: false,
    ).firstMatch(scanlator);
    return match != null ? int.tryParse(match.group(1)!) : null;
  }

  @override
  Future<List<VideoServer>> getServers(String episodeId) async {
    return [VideoServer(id: 'auto', name: 'Default')];
  }

  @override
  Future<List<VideoStream>> getSources(
    String episodeId,
    VideoServer server,
  ) async {
    final methodLog = log.child('getSources');
    try {
      methodLog.i('episodeId=$episodeId server=${server.name}');
      final parts = episodeId.split('##');
      final url = parts[0];
      final epNum = parts.length > 1 ? double.tryParse(parts[1]) : 1.0;

      final videos = await session.getVideoList(
        fw.MediaEpisode(
          url: url,
          name: 'Episode ${epNum ?? ''}',
          number: epNum,
        ),
      );
      methodLog.d('streams=${videos.length}');

      return videos.map((e) {
        final finalHeaders = {
          ...e.headers,
          if (!e.headers.keys.any((key) => key.toLowerCase() == 'user-agent'))
            'User-Agent': 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/153.0.0.0 Safari/537.36',
        };
        return VideoStream(
          url: e.url,
          quality: e.title ?? e.quality,
          headers: finalHeaders,
          size: e.size,
          requiresProxy: e.requiresProxy,
          kind: e.kind,
          bingeGroup: e.bingeGroup,
          seeders: e.seeders,
          peers: e.peers,
          videoHash: e.videoHash,
          videoSize: e.videoSize,
          filename: e.filename,
          fileIdx: e.fileIdx,
          clearKeys: e.clearKeys,
          externalUrl: e.externalUrl,
          externalAudio: e.audios
              .where((a) => a.url.isNotEmpty)
              .map(
                (a) => ExternalAudioTrack(
                  url: a.url,
                  label: a.label,
                  language: a.lang,
                  headers: a.headers.isEmpty ? null : a.headers,
                ),
              )
              .toList(),
          subtitles: e.subtitles
              .map(
                (s) => SubtitleTrack(
                  url: s.url,
                  language: s.lang ?? s.label,
                  label: s.label,
                  headers: s.headers.isEmpty ? null : s.headers,
                ),
              )
              .toList(),
        );
      }).toList();
    } catch (e, st) {
      methodLog.e('getSources failed', e, st);
      rethrow;
    }
  }
}
