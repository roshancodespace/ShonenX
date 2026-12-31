import 'package:shonenx/source_engine/models/paginated_result.dart';
import 'package:shonenx/features/tracking/engine/reading_library_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/network/auth/authenticator.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/features/tracking/providers/tracker_auth_provider.dart';
import 'package:shonenx/features/library/domain/models/library_entry.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_list_item.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_credentials.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/base_tracker.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/features/tracking/engine/trackers/mal/mal_authenticator.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/tracker_search_result.dart';

import 'mal_metadata.dart';

import 'mal_profile_adapter.dart';

class MalTracker extends BaseTracker with MalMetadata implements RemoteTracker {
  final Ref ref;
  final HTTP _http;

  @override
  late final profileAdapter = MalProfileAdapter(this, _http, _getToken);

  @override
  HTTP get http => _http;

  MalTracker(this.ref) : _http = ref.read(httpClientProvider);

  Future<String?> _getToken() async {
    final tokens = await ref.read(authTokensProvider.future);
    return tokens[TrackerType.myanimelist];
  }

  @override
  Future<bool> get isAuthenticated async => (await _getToken()) != null;

  @override
  List<MediaType> get supportedMediaTypes => type.mediaTypes;

  @override
  bool supportsMediaType(MediaType mediaType) =>
      supportedMediaTypes.contains(mediaType);

  @override
  TrackerType get type => TrackerType.myanimelist;

  @override
  TrackerCredentials? get customCredentials => ref
      .read(trackingPrefsProvider)
      .customCredentials[TrackerType.myanimelist];

  @override
  Authenticator get authenticator => MalAuthenticator(
    customCredentials: customCredentials,
    authMode: ref.read(trackingPrefsProvider).authMode,
  );

  @override
  Future<List<TrackerSearchResult>> searchMedia(
    String query, {
    required MediaType type,
  }) {
    return executeApi('SEARCH', fallback: (_, __) => [], () async {
      final token = await _getToken();
      final headers = <String, String>{};
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      } else {
        throw Exception('MyAnimeList is not authenticated');
      }

      final endpoint = type == MediaType.ANIME ? 'anime' : 'manga';

      final response = await _http.get(
        'https://api.myanimelist.net/v2/$endpoint',
        queryParameters: {'q': query, 'limit': '50', 'fields': 'media_type'},
        headers: headers,
      );

      final body = response.json;
      if (body['error'] != null) {
        throw Exception(body['message'] ?? 'Search failed');
      }

      final data = body['data'] as List? ?? [];

      return data
          .where((item) {
            if (type == MediaType.ANIME) return true;
            final format = item['node']?['media_type'];
            final isNovel = format == 'novel' || format == 'light_novel';
            return isNovel == (type == MediaType.NOVEL);
          })
          .map((item) {
            final node = item['node'];
            return TrackerSearchResult(
              id: node['id']?.toString() ?? '',
              title: MediaTitle(romaji: node['title'], english: node['title']),
              cover:
                  node['main_picture']?['large'] ??
                  node['main_picture']?['medium'],
            );
          })
          .toList();
    });
  }

  @override
  Future<void> updateListItem({
    required UnifiedMedia media,
    required String trackingId,
    TrackedStatus? status,
    double? progress,
    double? score,
  }) async {
    final token = await _getToken();
    if (token == null) throw Exception('MyAnimeList is not authenticated');

    return executeApi('UPDATE_ENTRY', () async {
      final body = <String, dynamic>{};
      if (status != null) body['status'] = _toMalStatus(status, media.type);
      if (progress != null) {
        final progressKey = media.type == MediaType.ANIME
            ? 'num_watched_episodes'
            : 'num_chapters_read';
        body[progressKey] = progress.toInt();
      }
      if (score != null && score > 0) {
        body['score'] = score.toInt();
      }

      if (body.isEmpty) return;

      final bodyString = body.entries
          .map(
            (e) =>
                '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value.toString())}',
          )
          .join('&');

      final endpoint = media.type == MediaType.ANIME ? 'anime' : 'manga';

      final response = await _http.patch(
        'https://api.myanimelist.net/v2/$endpoint/$trackingId/my_list_status',
        body: bodyString,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
      );

      if (response.statusCode >= 400) {
        final resBody = response.json;
        throw Exception(
          'MAL Error ${response.statusCode}: ${resBody?['message'] ?? resBody?['error'] ?? 'Failed to update entry'}',
        );
      }
    });
  }

  @override
  Future<TrackerProfile> fetchProfile() async {
    final token = await _getToken();
    if (token == null) throw Exception('MyAnimeList is not authenticated');

    return executeApi('PROFILE', () async {
      final res = await _http.get(
        'https://api.myanimelist.net/v2/users/@me',
        queryParameters: {'fields': 'picture,anime_statistics'},
        headers: {'Authorization': 'Bearer $token'},
      );

      final body = res.json;
      if (body['error'] != null) {
        throw Exception(body['message'] ?? 'Failed to fetch profile');
      }

      final stats = body['anime_statistics'] as Map?;
      final totalWatching =
          (stats?['num_items_watching'] as num?)?.toInt() ?? 0;
      final totalCompleted =
          (stats?['num_items_completed'] as num?)?.toInt() ?? 0;
      final totalOnHold = (stats?['num_items_on_hold'] as num?)?.toInt() ?? 0;
      final totalDropped = (stats?['num_items_dropped'] as num?)?.toInt() ?? 0;
      final totalPlan =
          (stats?['num_items_plan_to_watch'] as num?)?.toInt() ?? 0;
      final totalAnime =
          totalWatching +
          totalCompleted +
          totalOnHold +
          totalDropped +
          totalPlan;

      final username = body['name']?.toString() ?? '';

      return TrackerProfile(
        id: body['id']?.toString() ?? '',
        username: username,
        avatarUrl: body['picture'],
        profileUrl: username.isNotEmpty
            ? 'https://myanimelist.net/profile/$username'
            : null,
        animeCount: stats != null ? totalAnime : null,
        episodesWatched: (stats?['num_episodes'] as num?)?.toInt(),
        minutesWatched:
            ((stats?['num_days_watched'] as num?)?.toDouble() ?? 0) > 0
            ? ((stats!['num_days_watched'] as num) * 1440).round()
            : null,
        meanScore: (stats?['mean_score'] as num?)?.toDouble(),
        statusCounts: stats != null
            ? {
                if (totalWatching > 0) 'CURRENT': totalWatching,
                if (totalCompleted > 0) 'COMPLETED': totalCompleted,
                if (totalOnHold > 0) 'PAUSED': totalOnHold,
                if (totalDropped > 0) 'DROPPED': totalDropped,
                if (totalPlan > 0) 'PLANNING': totalPlan,
              }
            : null,
        lastSyncedAt: DateTime.now(),
      );
    });
  }

  @override
  Future<TrackedListItem?> fetchUserListItem({
    required String mediaId,
    required MediaType mediaType,
  }) async {
    final token = await _getToken();
    if (token == null) return null;

    return executeApi(
      'FETCH_ENTRY',
      () async {
        final endpoint = mediaType == MediaType.ANIME ? 'anime' : 'manga';

        final res = await _http.get(
          'https://api.myanimelist.net/v2/$endpoint/$mediaId',
          queryParameters: {'fields': 'my_list_status'},
          headers: {
            'Authorization': 'Bearer $token',
            'X-MAL-CLIENT-ID': clientId,
          },
        );

        if (res.statusCode == 404) return null;
        final body = res.json;
        if (res.statusCode >= 400 || body is! Map || body['error'] != null) {
          throw StateError('MyAnimeList entry request failed (${res.statusCode}).');
        }

        final listStatus = body['my_list_status'] as Map?;
        if (listStatus == null) return null;

        final rawScore = (listStatus['score'] as num?)?.toInt() ?? 0;

        final progressKey = mediaType == MediaType.ANIME
            ? 'num_episodes_watched'
            : 'num_chapters_read';
        final progress = (listStatus[progressKey] as num?)?.toDouble() ?? 0.0;

        return TrackedListItem(
          id: body['id']?.toString(),
          status: _parseMalStatus(listStatus['status']?.toString()),
          progress: progress,
          score: rawScore > 0 ? rawScore.toDouble() : null,
        );
      },
    );
  }

  @override
  Future<PaginatedResult<LibraryEntry>> fetchUserLibrary({
    TrackedStatus status = TrackedStatus.watching,
    MediaType mediaType = MediaType.ANIME,
    int page = 1,
  }) async {
    if (mediaType == MediaType.ANIME) {
      return _fetchLibraryPage(
        status: status,
        mediaType: mediaType,
        page: page,
      );
    }
    return readingLibraryPage<LibraryEntry>(
      page: page,
      fetch: (remotePage) => _fetchLibraryPage(
        status: status,
        mediaType: mediaType,
        page: remotePage,
      ),
      matches: (entry) => entry.type == mediaType.id,
    );
  }

  Future<PaginatedResult<LibraryEntry>> _fetchLibraryPage({
    required TrackedStatus status,
    required MediaType mediaType,
    required int page,
  }) async {
    final token = await _getToken();
    if (token == null) throw StateError('Reconnect ${type.displayName} in Tracking settings.');

    return executeApi(status.name.toUpperCase(), () async {
      final limit = 50;
      final offset = (page - 1) * limit;

      final endpoint = mediaType == MediaType.ANIME ? 'animelist' : 'mangalist';
      final progressKey = mediaType == MediaType.ANIME
          ? 'num_episodes_watched'
          : 'num_chapters_read';
      final totalCountKey = mediaType == MediaType.ANIME
          ? 'num_episodes'
          : 'num_chapters';

      final res = await _http.get(
        'https://api.myanimelist.net/v2/users/@me/$endpoint',
        queryParameters: {
          'status': _toMalStatus(status, mediaType),
          'limit': limit.toString(),
          'offset': offset.toString(),
          'sort': 'list_updated_at',
          'fields':
              'list_status,$totalCountKey,mean,main_picture,synopsis,genres,start_season,nsfw,media_type',
        },
        headers: {'Authorization': 'Bearer $token'},
      );

      final body = res.json;
      if (res.statusCode >= 400 || body is! Map || body['error'] != null || body['data'] is! List) {
        throw StateError('MyAnimeList library request failed (${res.statusCode}).');
      }

      final data = body['data'] as List? ?? [];
      final seenIds = <String>{};
      final result = <LibraryEntry>[];

      for (final item in data) {
        if (item is! Map) continue;
        final node = item['node'] as Map?;
        if (node == null) continue;
        final format = node['media_type'];
        final isNovel = format == 'novel' || format == 'light_novel';
        final actualType = mediaType == MediaType.ANIME
            ? MediaType.ANIME
            : isNovel
            ? MediaType.NOVEL
            : MediaType.MANGA;

        final providerId = node['id']?.toString();
        if (providerId == null || providerId.isEmpty) continue;
        if (!seenIds.add(providerId)) continue;

        final listStatus = item['list_status'];

        final rawScore = (listStatus?['score'] as num?)?.toDouble() ?? 0.0;
        final meanScore = (node['mean'] as num?)?.toDouble();
        final effectiveScore = rawScore > 0 ? rawScore : meanScore;

        final rawGenres = node['genres'] as List?;
        final genres = rawGenres
            ?.map((g) => g['name']?.toString() ?? '')
            .where((g) => g.isNotEmpty)
            .toList();

        final startSeason = node['start_season'] as Map?;
        final year = startSeason?['year'] as int?;

        final coverUrl =
            node['main_picture']?['large'] ??
            node['main_picture']?['medium'] ??
            '';

        result.add(
          LibraryEntry()
            ..providerId = providerId
            ..type = actualType.id
            ..format = node['media_type']?.toString().toUpperCase() ?? ''
            ..title = node['title'] ?? 'Unknown'
            ..cover = coverUrl
            ..banner = coverUrl
            ..description = node['synopsis']?.toString()
            ..genres = genres
            ..year = year
            ..isAdult = node['nsfw'] != null && node['nsfw'] != 'white'
            ..status = _parseMalStatus(listStatus?['status']).id
            ..score = effectiveScore
            ..episodesWatched = (listStatus?[progressKey] as num?)?.toInt() ?? 0
            ..episodes = node[totalCountKey]
            ..externalIds = MediaExternalIds(mal: providerId)
            ..sourceType = 'tracker'
            ..sourceId = 'mal',
        );
      }

      return PaginatedResult(items: result, hasNextPage: body['paging']?['next'] != null);
    });
  }

  @override
  Future<void> removeEntry({
    required String trackingId,
    required MediaType mediaType,
  }) async {
    final token = await _getToken();
    if (token == null) throw Exception('MyAnimeList is not authenticated');

    return executeApi('DELETE', () async {
      final endpoint = mediaType == MediaType.ANIME ? 'anime' : 'manga';

      final response = await _http.delete(
        'https://api.myanimelist.net/v2/$endpoint/$trackingId/my_list_status',
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode >= 400) {
        String detail = 'Failed to remove entry';
        try {
          final resBody = response.json as Map?;
          detail = resBody?['message'] ?? resBody?['error'] ?? detail;
        } catch (_) {}
        throw Exception('MAL Error ${response.statusCode}: $detail');
      }
    });
  }

  TrackedStatus _parseMalStatus(String? status) {
    switch (status) {
      case 'watching':
      case 'reading':
        return TrackedStatus.watching;
      case 'plan_to_watch':
      case 'plan_to_read':
        return TrackedStatus.planning;
      case 'completed':
        return TrackedStatus.completed;
      case 'on_hold':
        return TrackedStatus.paused;
      case 'dropped':
        return TrackedStatus.dropped;
      default:
        return TrackedStatus.unknown;
    }
  }

  String _toMalStatus(TrackedStatus status, MediaType mediaType) {
    final isAnime = mediaType == MediaType.ANIME;
    switch (status) {
      case TrackedStatus.watching:
        return isAnime ? 'watching' : 'reading';
      case TrackedStatus.planning:
        return isAnime ? 'plan_to_watch' : 'plan_to_read';
      case TrackedStatus.completed:
        return 'completed';
      case TrackedStatus.paused:
        return 'on_hold';
      case TrackedStatus.dropped:
        return 'dropped';
      case TrackedStatus.unknown:
        return isAnime ? 'watching' : 'reading';
    }
  }
}
