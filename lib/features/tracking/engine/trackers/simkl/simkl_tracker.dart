import 'package:shonenx/source_engine/models/paginated_result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/tracker_search_result.dart';
import 'package:shonenx/core/network/auth/authenticator.dart';

import 'simkl_authenticator.dart';
import 'simkl_metadata.dart';
import 'simkl_profile_adapter.dart';

class SimklTracker extends BaseTracker
    with SimklMetadata
    implements RemoteTracker, EpisodeTrackingService {
  final Ref ref;
  final HTTP _http;

  @override
  late final profileAdapter = SimklProfileAdapter(_http, () async {
    final token = await _getToken();
    if (token == null) throw const FormatException('Reconnect Simkl in Tracking settings.');
    return {
      'Authorization': 'Bearer $token',
      'simkl-api-key': clientId,
      'Content-Type': 'application/json',
    };
  }, (bucket) async {
    final token = await _getToken();
    if (token == null) throw const FormatException('Reconnect Simkl in Tracking settings.');
    return _getAllItemsCached(bucket, token);
  });

  @override
  HTTP get http => _http;

  SimklTracker(this.ref) : _http = ref.read(httpClientProvider);

  @override
  TrackerType get type => TrackerType.simkl;

  @override
  TrackerCredentials? get customCredentials =>
      ref.read(trackingPrefsProvider).customCredentials[TrackerType.simkl];

  @override
  Authenticator get authenticator => SimklAuthenticator(
    customCredentials: customCredentials,
    authMode: ref.read(trackingPrefsProvider).authMode,
  );

  Future<String?> _getToken() async {
    final tokens = await ref.read(authTokensProvider.future);
    return tokens[TrackerType.simkl];
  }

  @override
  Future<bool> get isAuthenticated async => (await _getToken()) != null;

  @override
  List<MediaType> get supportedMediaTypes => type.mediaTypes;

  @override
  bool supportsMediaType(MediaType mediaType) =>
      supportedMediaTypes.contains(mediaType);

  @override
  Future<List<TrackerSearchResult>> searchMedia(
    String query, {
    required MediaType type,
    bool withCache = true,
  }) async {
    final result = await search(
      query,
      type: type,
      cacheDuration: withCache ? null : Duration.zero,
    );
    return result.items
        .map(
          (m) => TrackerSearchResult(id: m.id, title: m.title, cover: m.cover),
        )
        .toList();
  }

  String? _cachedToken;
  final Map<String, DateTime> _lastFetchTime = {};
  final Map<String, List> _cachedSimklItems = {};

  void _invalidateCache() {
    _lastFetchTime.clear();
    _cachedSimklItems.clear();
  }

  Future<List> _getAllItemsCached(String simklType, String token) async {
    if (_cachedToken != token) {
      _invalidateCache();
      _cachedToken = token;
    }
    final lastTime = _lastFetchTime[simklType];
    if (lastTime != null &&
        DateTime.now().difference(lastTime) < const Duration(minutes: 5)) {
      return _cachedSimklItems[simklType] ?? [];
    }

    final res = await _http.get(
      'https://api.simkl.com/sync/all-items/$simklType',
      headers: {
        'Authorization': 'Bearer $token',
        'simkl-api-key': clientId,
        'Content-Type': 'application/json',
      },
    );

    if (res.statusCode >= 400) throw StateError('SIMKL request failed (${res.statusCode}).');
    final data = res.json;
    final list = data is Map ? data[simklType] ?? data['items'] : data;
    if (list is! List) throw const FormatException('Invalid SIMKL library response.');

    if (_cachedToken == token) {
      _cachedSimklItems[simklType] = list;
      _lastFetchTime[simklType] = DateTime.now();
    }
    return list;
  }

  @override
  Future<void> markEpisode({
    required String trackingId,
    required int season,
    required int episode,
  }) async {
    final token = await _getToken();
    if (token == null) throw StateError('Simkl is not authenticated');
    final response = await _http.post(
      'https://api.simkl.com/sync/history',
      headers: {
        'Authorization': 'Bearer $token',
        'simkl-api-key': clientId,
        'Content-Type': 'application/json',
      },
      queryParameters: const {'skip_auto_watching': 'yes'},
      body: {
        'shows': [
          {
            'ids': {'simkl': int.parse(trackingId)},
            'seasons': [
              {
                'number': season,
                'episodes': [
                  {'number': episode},
                ],
              },
            ],
          },
        ],
      },
    );
    final data = response.json as Map;
    if (data['error'] != null ||
        (data['not_found'] as Map? ?? {}).values.any(
          (value) => value is List && value.isNotEmpty,
        )) {
      throw StateError('Simkl did not accept the episode');
    }
    _invalidateCache();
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
    if (token == null) throw Exception('Simkl is not authenticated');

    return executeApi('UPDATE_ENTRY', () async {
      final simklType = media.type == MediaType.ANIME
          ? 'anime'
          : (media.type == MediaType.MOVIE ? 'movies' : 'shows');
      final id = int.tryParse(trackingId);
      if (id == null) throw Exception('Invalid tracking ID: $trackingId');

      final headers = {
        'Authorization': 'Bearer $token',
        'simkl-api-key': clientId,
        'Content-Type': 'application/json',
      };

      if (status != null) {
        final response = await _http.post(
          'https://api.simkl.com/sync/add-to-list',
          body: {
            simklType: [
              {
                'to': _toSimklStatus(status),
                'ids': {'simkl': id},
              },
            ],
          },
          headers: headers,
        );
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw StateError('Tracker update failed: ${response.statusCode}');
        }
      }

      if (score != null) {
        final response = await _http.post(
          'https://api.simkl.com/sync/ratings',
          body: {
            simklType: [
              {
                'rating': score.toInt(),
                'ids': {'simkl': id},
              },
            ],
          },
          headers: headers,
        );
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw StateError('Tracker update failed: ${response.statusCode}');
        }
      }

      if (progress != null && progress > 0) {
        final episodesList = List.generate(
          progress.toInt(),
          (i) => {'number': i + 1},
        );
        final response = await _http.post(
          'https://api.simkl.com/sync/history',
          body: {
            simklType: [
              {
                'ids': {'simkl': id},
                if (media.type != MediaType.MOVIE) 'episodes': episodesList,
              },
            ],
          },
          headers: headers,
        );
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw StateError('Tracker update failed: ${response.statusCode}');
        }
      }

      _invalidateCache();
    });
  }

  @override
  Future<TrackerProfile> fetchProfile() async {
    final token = await _getToken();
    if (token == null) throw Exception('Simkl is not authenticated');

    return executeApi('PROFILE', () async {
      final res = await _http.post(
        'https://api.simkl.com/users/settings',
        headers: {
          'Authorization': 'Bearer $token',
          'simkl-api-key': clientId,
          'Content-Type': 'application/json',
        },
      );

      final data = res.json;
      final user = data['user'] as Map? ?? {};

      return TrackerProfile(
        id: (user['id'] ?? data['account']?['id'])?.toString() ?? '',
        username: user['name'] ?? 'User',
        avatarUrl: user['avatar'],
        bio: (user['bio'] ?? user['about']) as String?,
        profileUrl: (user['id'] ?? data['account']?['id']) == null ? null : 'https://simkl.com/${user['id'] ?? data['account']?['id']}/',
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

    return executeApi('FETCH_ENTRY', () async {
      final simklType = mediaType == MediaType.ANIME
          ? 'anime'
          : (mediaType == MediaType.MOVIE ? 'movies' : 'shows');
      final id = int.tryParse(mediaId);
      if (id == null) return null;

      final list = await _getAllItemsCached(simklType, token);

      for (final item in list) {
        if (item is! Map) continue;

        final inner =
            item['show'] as Map? ??
            item['movie'] as Map? ??
            item['anime'] as Map? ??
            item[simklType] as Map? ??
            item;

        final itemId = (inner['ids']?['simkl'] ?? inner['id'])?.toString();
        if (itemId == mediaId || itemId == id.toString()) {
          final statusStr = item['status']?.toString();
          final userRating =
              (item['user_rating'] as num?)?.toDouble() ??
              (item['rating'] as num?)?.toDouble();
          final progress =
              (item['watched_episodes_count'] as num?)?.toDouble() ??
              ((item['episodes'] as List?)?.length.toDouble() ?? 0.0);

          return TrackedListItem(
            id: itemId,
            status: _parseSimklStatus(statusStr),
            progress: progress,
            score: (userRating != null && userRating > 0) ? userRating : null,
          );
        }
      }

      return null;
    });
  }

  @override
  Future<PaginatedResult<LibraryEntry>> fetchUserLibrary({
    TrackedStatus status = TrackedStatus.watching,
    MediaType mediaType = MediaType.ANIME,
    int page = 1,
  }) async {
    if (page > 1) return const PaginatedResult(items: [], hasNextPage: false);
    final token = await _getToken();
    if (token == null) throw StateError('Reconnect SIMKL in Tracking settings.');

    return executeApi('FETCH_LIBRARY', () async {
      final simklType = switch (mediaType) {
        MediaType.ANIME => 'anime',
        MediaType.MOVIE => 'movies',
        _ => 'shows',
      };
      final simklStatus = _toSimklStatus(status);

      final res = await _http.get(
        'https://api.simkl.com/sync/all-items/$simklType/$simklStatus',
        headers: {
          'Authorization': 'Bearer $token',
          'simkl-api-key': clientId,
          'Content-Type': 'application/json',
        },
      );

      if (res.statusCode >= 400) throw StateError('SIMKL library request failed (${res.statusCode}).');
      final jsonResponse = res.json;
      final raw = jsonResponse is Map ? jsonResponse[simklType] : jsonResponse;
      if (raw is! List) throw const FormatException('Invalid SIMKL library response.');
      final list = raw;

      final seenIds = <String>{};
      final entries = <LibraryEntry>[];

      for (final item in list.whereType<Map>()) {
        final inner =
            item['show'] as Map? ??
            item['movie'] as Map? ??
            item['anime'] as Map? ??
            item[simklType] as Map?;
        if (inner == null) continue;

        final id = inner['ids']?['simkl']?.toString();
        if (id == null || id.isEmpty) continue;
        if (!seenIds.add(id)) continue;

        final poster = inner['poster']?.toString();
        final coverUrl = poster != null
            ? 'https://simkl.in/posters/${poster}_m.webp'
            : '';

        final lastWatchedStr =
            item['last_watched_at']?.toString() ??
            item['updated_at']?.toString();
        final updatedAt = lastWatchedStr != null
            ? DateTime.tryParse(lastWatchedStr) ?? DateTime.now()
            : DateTime.now();

        final rating = (item['user_rating'] as num?)?.toDouble();
        final watchedEp =
            (item['watched_episodes_count'] as num?)?.toInt() ?? 0;

        entries.add(
          LibraryEntry()
            ..providerId = id
            ..type = mediaType.id
            ..title = inner['title'] ?? 'Unknown'
            ..cover = coverUrl
            ..banner = coverUrl
            ..status = status.id
            ..score = rating != null && rating > 0 ? rating : null
            ..episodesWatched = watchedEp
            ..episodes = inner['total_episodes']
            ..updatedAt = updatedAt
            ..sourceType = 'tracker'
            ..sourceId = 'simkl',
        );
      }

      entries.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return PaginatedResult(items: entries, hasNextPage: false);
    });
  }

  @override
  Future<void> removeEntry({
    required String trackingId,
    required MediaType mediaType,
  }) async {
    final token = await _getToken();
    if (token == null) throw Exception('Simkl is not authenticated');

    return executeApi('DELETE', () async {
      final simklType = mediaType == MediaType.ANIME
          ? 'anime'
          : (mediaType == MediaType.MOVIE ? 'movies' : 'shows');
      final id = int.tryParse(trackingId);
      if (id == null) return;

      final headers = {
        'Authorization': 'Bearer $token',
        'simkl-api-key': clientId,
        'Content-Type': 'application/json',
      };

      await _http.post(
        'https://api.simkl.com/sync/history/remove',
        body: {
          simklType: [
            {
              'ids': {'simkl': id},
            },
          ],
        },
        headers: headers,
      );

      _invalidateCache();
    });
  }

  TrackedStatus _parseSimklStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'watching':
        return TrackedStatus.watching;
      case 'plantowatch':
      case 'plan_to_watch':
      case 'plan to watch':
        return TrackedStatus.planning;
      case 'completed':
        return TrackedStatus.completed;
      case 'hold':
      case 'on_hold':
      case 'on hold':
        return TrackedStatus.paused;
      case 'dropped':
        return TrackedStatus.dropped;
      default:
        return TrackedStatus.unknown;
    }
  }

  String _toSimklStatus(TrackedStatus status) {
    switch (status) {
      case TrackedStatus.watching:
        return 'watching';
      case TrackedStatus.planning:
        return 'plantowatch';
      case TrackedStatus.completed:
        return 'completed';
      case TrackedStatus.paused:
        return 'hold';
      case TrackedStatus.dropped:
        return 'dropped';
      case TrackedStatus.unknown:
        return 'watching';
    }
  }
}
