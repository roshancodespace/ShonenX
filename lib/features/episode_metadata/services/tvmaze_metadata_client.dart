import 'dart:convert';

import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/episode_metadata/domain/interfaces/episode_metadata_provider.dart';
import 'package:shonenx/features/episode_metadata/domain/models/episode_metadata.dart';
import 'package:shonenx/features/episode_metadata/services/title_matcher.dart';
import 'package:shonenx/shared/models/unified_media.dart';

class TvMazeEpisodeMetadataClient implements EpisodeMetadataProvider {
  final HTTP _http;
  final _log = AppLogger.scope('EpisodeMetadata.TvMaze');
  static const _cacheDuration = Duration(days: 7);

  TvMazeEpisodeMetadataClient({HTTP? http}) : _http = http ?? HTTP();

  @override
  String get id => 'tvmaze';

  @override
  String get name => 'TVMaze';

  @override
  Future<String?> resolveId({required UnifiedMedia media}) async {
    final imdb = media.externalIds.get('imdb')?.trim();
    if (imdb != null && imdb.isNotEmpty) {
      final id = await _lookupShowId('imdb', imdb);
      if (id != null) return id;
    }

    final tvdb = media.externalIds.get('tvdb')?.trim();
    if (tvdb != null && tvdb.isNotEmpty) {
      final id = await _lookupShowId('thetvdb', tvdb);
      if (id != null) return id;
    }

    return _resolveIdByTitle(media);
  }

  Future<String?> _lookupShowId(String param, String value) async {
    try {
      final uri = Uri.https('api.tvmaze.com', '/lookup/shows', {param: value});
      final res = await _http.get(
        uri.toString(),
        cacheDuration: _cacheDuration,
      );
      if (res.statusCode != 200) return null;
      final decoded = jsonDecode(res.body);
      if (decoded is Map) {
        final id = decoded['id']?.toString();
        if (id != null && id.isNotEmpty) return id;
      }
    } catch (e) {
      _log.d('TVMaze lookup failed ($param=$value): $e');
    }
    return null;
  }

  Future<String?> _resolveIdByTitle(UnifiedMedia media) async {
    final targetTitles = TitleMatcher.extractTargetTitles(media);
    if (targetTitles.isEmpty) return null;

    try {
      final uri = Uri.https('api.tvmaze.com', '/search/shows', {
        'q': targetTitles.first,
      });
      final res = await _http.get(
        uri.toString(),
        cacheDuration: _cacheDuration,
      );
      if (res.statusCode != 200) return null;
      final decoded = jsonDecode(res.body);
      if (decoded is! List || decoded.isEmpty) return null;

      final shows = decoded
          .whereType<Map>()
          .map((e) => e['show'])
          .whereType<Map>()
          .toList();
      if (shows.isEmpty) return null;

      final preferred = _pickBestShow(
        shows,
        targetTitles: targetTitles,
        year: media.year,
      );
      return preferred?['id']?.toString();
    } catch (e) {
      _log.d('TVMaze title search failed ("${targetTitles.first}"): $e');
      return null;
    }
  }

  static Map<dynamic, dynamic>? _pickBestShow(
    List<Map<dynamic, dynamic>> shows, {
    required List<String> targetTitles,
    int? year,
  }) {
    if (year != null) {
      final sameYear = shows.where((s) {
        final premiered = s['premiered']?.toString();
        if (premiered == null || premiered.length < 4) return false;
        return int.tryParse(premiered.substring(0, 4)) == year;
      }).toList();
      if (sameYear.isNotEmpty) {
        final yearMatch = TitleMatcher.findBestMatch<Map<dynamic, dynamic>>(
          targetTitles: targetTitles,
          candidates: sameYear,
          extractCandidateTitles: (s) => [?s['name']?.toString()],
        );
        if (yearMatch != null) return yearMatch.item;
      }
    }

    return TitleMatcher.findBestMatch<Map<dynamic, dynamic>>(
      targetTitles: targetTitles,
      candidates: shows,
      extractCandidateTitles: (s) => [?s['name']?.toString()],
    )?.item;
  }

  @override
  Future<List<EpisodeMetadata>> fetchEpisodes({
    required UnifiedMedia media,
    void Function(String message)? onProgress,
  }) async {
    onProgress?.call('Resolving TVMaze show ID...');
    final showId = await resolveId(media: media);
    if (showId == null || showId.isEmpty) return const [];

    onProgress?.call('Fetching TVMaze episodes...');
    try {
      final uri = Uri.https('api.tvmaze.com', '/shows/$showId/episodes');
      final res = await _http.get(
        uri.toString(),
        cacheDuration: _cacheDuration,
      );
      if (res.statusCode != 200) return const [];
      return parseEpisodesJson(res.body);
    } catch (e, st) {
      _log.e('Failed to fetch TVMaze episodes for show $showId', [e, st]);
      return const [];
    }
  }

  static List<EpisodeMetadata> parseEpisodesJson(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! List) return const [];

    final regular = <EpisodeMetadata>[];
    final fallback = <EpisodeMetadata>[];

    for (final raw in decoded.whereType<Map>()) {
      final season = int.tryParse('${raw['season']}');
      final number = double.tryParse('${raw['number']}');
      if (season == null || season <= 0 || number == null || number <= 0) {
        continue;
      }

      final image = raw['image'];
      final thumbnailUrl = image is Map
          ? (image['original'] ?? image['medium'])?.toString()
          : null;
      final rating = raw['rating'];
      final score = rating is Map
          ? double.tryParse('${rating['average']}')
          : null;
      final summary = raw['summary']?.toString();
      final cleanDesc = summary == null || summary.isEmpty
          ? null
          : _stripHtml(summary);

      final ep = EpisodeMetadata(
        season: season,
        number: number,
        title: raw['name']?.toString(),
        description: (cleanDesc != null && cleanDesc.isNotEmpty)
            ? cleanDesc
            : null,
        thumbnailUrl: (thumbnailUrl != null && thumbnailUrl.isNotEmpty)
            ? thumbnailUrl
            : null,
        airDate: raw['airdate']?.toString(),
        score: score,
      );

      final type = raw['type']?.toString().toLowerCase();
      if (type == null || type == 'regular') {
        regular.add(ep);
      } else {
        fallback.add(ep);
      }
    }

    final result = regular.isNotEmpty ? regular : fallback;
    result.sort((a, b) {
      final seasonCmp = (a.season ?? 1).compareTo(b.season ?? 1);
      return seasonCmp != 0 ? seasonCmp : a.number.compareTo(b.number);
    });
    return result;
  }

  static String _stripHtml(String input) => input
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#039;', "'")
      .replaceAll('&nbsp;', ' ')
      .trim();
}
