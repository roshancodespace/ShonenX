import 'package:shonenx/source_engine/models/paginated_result.dart';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/network/auth/authenticator.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/features/library/domain/models/library_entry.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_list_item.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_credentials.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/base_tracker.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/providers/tracker_auth_provider.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/tracker_search_result.dart';

import 'trakt_authenticator.dart';
import 'trakt_metadata.dart';
import 'trakt_profile_adapter.dart';

class TraktTracker extends BaseTracker
    with TraktMetadata
    implements RemoteTracker, EpisodeTrackingService {
  final Ref ref;
  final HTTP _http;

  @override
  late final profileAdapter = TraktProfileAdapter(_http, () async {
    final token = await _getToken();
    if (token == null) {
      throw const FormatException('Reconnect Trakt in Tracking settings.');
    }
    return _authHeaders(token);
  });

  @override
  HTTP get http => _http;

  TraktTracker(this.ref) : _http = ref.read(httpClientProvider);

  @override
  TrackerType get type => TrackerType.trakt;

  @override
  TrackerCredentials? get customCredentials =>
      ref.read(trackingPrefsProvider).customCredentials[TrackerType.trakt];

  @override
  Authenticator get authenticator => TraktAuthenticator(
    customCredentials: customCredentials,
    authMode: ref.read(trackingPrefsProvider).authMode,
  );

  Future<String?> _getToken({bool forceRefresh = false}) async {
    final tokens = await ref.read(authTokensProvider.future);
    if (!ref.mounted || tokens[TrackerType.trakt] == null) return null;
    final refreshed = await ref
        .read(authTokensProvider.notifier)
        .refreshIfNeeded(type, force: forceRefresh);
    return refreshed ?? (forceRefresh ? null : tokens[TrackerType.trakt]);
  }

  Map<String, String> _authHeaders(String token) => {
    ...traktHeaders,
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
  };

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

  static const _postMinInterval = Duration(milliseconds: 1100);
  DateTime? _lastWriteAt;
  String? _cachedToken;
  final Map<String, DateTime> _cacheTimes = {};
  final Map<String, List<dynamic>> _cachedLists = {};

  void _invalidateCache() {
    _cacheTimes.clear();
    _cachedLists.clear();
  }

  Future<void> _paceWrite() async {
    final last = _lastWriteAt;
    if (last != null) {
      final elapsed = DateTime.now().difference(last);
      if (elapsed < _postMinInterval) {
        await Future<void>.delayed(_postMinInterval - elapsed);
      }
    }
    _lastWriteAt = DateTime.now();
  }

  Duration _retryDelay(HttpResponse response) {
    final header = response.headers?['retry-after'];
    final seconds = int.tryParse(header ?? '');
    if (seconds != null && seconds > 0) {
      return Duration(seconds: seconds.clamp(1, 5));
    }
    return const Duration(milliseconds: 1200);
  }

  Future<HttpResponse> _authedGet(
    String url, {
    required String token,
    Map<String, String>? queryParameters,
    bool forceRefresh = false,
  }) async {
    var activeToken = token;
    var didRefresh = false;
    var didRateRetry = false;
    while (true) {
      final response = await _http.get(
        url,
        queryParameters: queryParameters,
        headers: _authHeaders(activeToken),
        forceRefresh: forceRefresh,
      );
      if (response.statusCode == 401 && !didRefresh) {
        didRefresh = true;
        final next = await _getToken(forceRefresh: true);
        if (next != null && next != activeToken) {
          activeToken = next;
          _invalidateCache();
          continue;
        }
      }
      if (response.statusCode == 429 && !didRateRetry) {
        didRateRetry = true;
        await Future<void>.delayed(_retryDelay(response));
        continue;
      }
      return response;
    }
  }

  Future<HttpResponse> _authedPost(
    String url, {
    required String token,
    Object? body,
  }) async {
    var activeToken = token;
    var didRefresh = false;
    var didRateRetry = false;
    while (true) {
      await _paceWrite();
      final response = await _http.post(
        url,
        body: body,
        headers: _authHeaders(activeToken),
      );
      if (response.statusCode == 401 && !didRefresh) {
        didRefresh = true;
        final next = await _getToken(forceRefresh: true);
        if (next != null && next != activeToken) {
          activeToken = next;
          _invalidateCache();
          continue;
        }
      }
      if (response.statusCode == 429 && !didRateRetry) {
        didRateRetry = true;
        await Future<void>.delayed(_retryDelay(response));
        continue;
      }
      return response;
    }
  }

  List<dynamic> _parseListResponse(HttpResponse res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw HttpException('HTTP ${res.statusCode}: ${res.body}');
    }
    if (res.statusCode == 204 || res.body.trim().isEmpty) {
      return const [];
    }
    final decoded = res.json;
    if (decoded is! List) throw const FormatException('Invalid Trakt list response.');
    return decoded;
  }

  Future<List<dynamic>> _getCachedSyncList(
    String cacheKey,
    String url,
    String token, {
    Map<String, String>? queryParameters,
  }) async {
    if (_cachedToken != token) {
      _invalidateCache();
      _cachedToken = token;
    }
    final lastTime = _cacheTimes[cacheKey];
    if (lastTime != null &&
        DateTime.now().difference(lastTime) < const Duration(minutes: 5)) {
      return _cachedLists[cacheKey] ?? const [];
    }

    final res = await _authedGet(
      url,
      token: token,
      queryParameters: queryParameters,
      forceRefresh: true,
    );
    final list = _parseListResponse(res);
    if (_cachedToken == token) {
      _cachedLists[cacheKey] = list;
      _cacheTimes[cacheKey] = DateTime.now();
    }
    return list;
  }

  String _syncBucket(MediaType type) =>
      type == MediaType.MOVIE ? 'movies' : 'shows';

  Map<String, dynamic> _idsPayload(String trackingId) {
    final id = int.tryParse(trackingId);
    return id != null ? {'trakt': id} : {'slug': trackingId};
  }

  bool _matchesId(Map<dynamic, dynamic>? inner, String mediaId) {
    final ids = inner?['ids'] as Map?;
    if (ids == null) return false;
    final trakt = ids['trakt']?.toString();
    final slug = ids['slug']?.toString();
    return trakt == mediaId || slug == mediaId;
  }

  int _countWatchedEpisodes(Map<dynamic, dynamic> watchedItem) {
    final seasons = watchedItem['seasons'] as List?;
    if (seasons == null) return 0;
    var count = 0;
    for (final season in seasons.whereType<Map>()) {
      final seasonNum = (season['number'] as num?)?.toInt() ?? 0;
      if (seasonNum == 0) continue; // Skip specials
      final eps = season['episodes'] as List?;
      if (eps != null) count += eps.length;
    }
    return count;
  }

  void _ensureOk(HttpResponse response, String action) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    final hint = switch (response.statusCode) {
      401 => 'Trakt session expired. Reconnect in Tracking settings.',
      403 => 'Trakt rejected this request (403 Forbidden).',
      420 => 'Trakt account limit reached (420).',
      429 => 'Trakt rate limit exceeded (429). Please retry in a moment.',
      _ => 'Trakt $action failed (${response.statusCode})',
    };
    final body = response.body.trim();
    if (body.isEmpty || body.startsWith('<')) {
      throw StateError(hint);
    }
    final snippet = body.length > 180 ? '${body.substring(0, 180)}…' : body;
    throw StateError('$hint: $snippet');
  }

  void _ensureHistoryAccepted(HttpResponse response, String kind) {
    if (response.statusCode == 204 || response.body.trim().isEmpty) return;
    final decoded = response.json;
    if (decoded is! Map) return;
    final added = (decoded['added']?[kind] as num?)?.toInt() ?? 0;
    final notFoundMap = decoded['not_found'];
    if (added != 0 || notFoundMap is! Map) return;
    for (final key in [
      kind,
      if (kind == 'episodes') ...const ['shows', 'seasons'],
    ]) {
      final notFound = notFoundMap[key];
      if (notFound is List && notFound.isNotEmpty) {
        throw StateError(
          'Trakt could not find ${notFound.length} $key to mark as watched.',
        );
      }
    }
  }

  Future<Set<(int, int)>> _watchedEpisodeCoords(
    String mediaId,
    String token,
  ) async {
    try {
      final watched = await _getCachedSyncList(
        'watched_shows',
        'https://api.trakt.tv/sync/watched/shows',
        token,
        queryParameters: const {'extended': 'full,progress'},
      );
      final coords = <(int, int)>{};
      for (final item in watched.whereType<Map>()) {
        if (!_matchesId(item['show'] as Map?, mediaId)) continue;
        for (final season in (item['seasons'] as List? ?? []).whereType<Map>()) {
          final seasonNum = (season['number'] as num?)?.toInt() ?? 0;
          if (seasonNum <= 0) continue;
          for (final ep in (season['episodes'] as List? ?? []).whereType<Map>()) {
            final epNum = (ep['number'] as num?)?.toInt() ?? 0;
            if (epNum > 0) coords.add((seasonNum, epNum));
          }
        }
        break;
      }
      return coords;
    } catch (_) {
      return const {};
    }
  }

  Map<String, dynamic> _buildShowHistoryPayload(
    Map<String, dynamic> idsPayload,
    List<(int, int)> episodes,
  ) {
    final bySeason = <int, List<Map<String, int>>>{};
    for (final (seasonNum, epNum) in episodes) {
      bySeason.putIfAbsent(seasonNum, () => []).add({'number': epNum});
    }
    return {
      'shows': [
        {
          'ids': idsPayload,
          'seasons': [
            for (final entry in bySeason.entries)
              {'number': entry.key, 'episodes': entry.value},
          ],
        },
      ],
    };
  }

  @override
  Future<TrackerProfile> fetchProfile() async {
    final token = await _getToken();
    if (token == null) throw Exception('Trakt is not authenticated');

    return executeApi('PROFILE', () async {
      final res = await _authedGet(
        'https://api.trakt.tv/users/settings',
        token: token,
        forceRefresh: true,
      );

      final data = res.json as Map? ?? {};
      final user = data['user'] as Map? ?? {};
      final ids = user['ids'] as Map? ?? {};
      final avatar = user['images']?['avatar']?['full']?.toString();
      final username = user['username']?.toString();
      final id = (ids['slug'] ?? ids['uuid'])?.toString();
      if (username == null ||
          username.trim().isEmpty ||
          id == null ||
          id.trim().isEmpty) {
        throw const FormatException('Trakt returned no valid user profile.');
      }

      return TrackerProfile(
        id: id,
        username: username,
        avatarUrl: TraktMetadata.normalizeTraktImageUrl(avatar),
        bio: user['about'] as String?,
        profileUrl: ids['slug'] == null
            ? null
            : 'https://trakt.tv/users/${Uri.encodeComponent(ids['slug'].toString())}',
        lastSyncedAt: DateTime.now(),
      );
    });
  }

  @override
  Future<void> markEpisode({
    required String trackingId,
    required int season,
    required int episode,
  }) async {
    final token = await _getToken();
    if (token == null) throw StateError('Trakt is not authenticated');
    final idsPayload = _idsPayload(trackingId);
    final watched = await _authedGet(
      'https://api.trakt.tv/sync/watched/shows',
      token: token,
      queryParameters: const {'extended': 'full,progress'},
      forceRefresh: true,
    );
    for (final show in _parseListResponse(watched).whereType<Map>()) {
      if (!_matchesId(show['show'] as Map?, trackingId)) continue;
      for (final entry in (show['seasons'] as List? ?? []).whereType<Map>()) {
        if (entry['number'] == season &&
            (entry['episodes'] as List? ?? []).whereType<Map>().any(
              (item) => item['number'] == episode,
            )) {
          return;
        }
      }
    }

    final result = await _authedPost(
      'https://api.trakt.tv/sync/history',
      token: token,
      body: {
        'shows': [
          {
            'ids': idsPayload,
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
    _ensureOk(result, 'history update');
    final data = result.json as Map;
    if ((data['added']?['episodes'] as num? ?? 0) == 0) {
      throw StateError('Trakt did not accept the episode');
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
    if (token == null) throw Exception('Trakt is not authenticated');

    return executeApi('UPDATE_ENTRY', () async {
      final cleanId = trackingId.trim();
      if (cleanId.isEmpty) {
        throw Exception('Invalid tracking ID: $trackingId');
      }

      final bucket = _syncBucket(media.type);
      final idsPayload = _idsPayload(cleanId);
      final hasScore = score != null && score > 0;
      final markMovieWatched =
          media.type == MediaType.MOVIE &&
          ((progress != null && progress > 0) ||
              status == TrackedStatus.completed);
      final hasShowProgress =
          media.type != MediaType.MOVIE && progress != null && progress > 0;

      if (media.type != MediaType.MOVIE &&
          status != null &&
          status != TrackedStatus.planning &&
          !hasShowProgress &&
          !hasScore) {
        throw StateError(
          'Trakt requires at least 1 watched episode, a rating, or Plan to Watch status to add a show.',
        );
      }

      if (status != null) {
        if (status == TrackedStatus.planning) {
          final response = await _authedPost(
            'https://api.trakt.tv/sync/watchlist',
            token: token,
            body: {
              bucket: [
                {'ids': idsPayload},
              ],
            },
          );
          _ensureOk(response, 'watchlist update');
        } else {
          final watchlist = await _getCachedSyncList(
            'watchlist_$bucket',
            'https://api.trakt.tv/sync/watchlist/$bucket',
            token,
          );
          final isOnWatchlist = watchlist.whereType<Map>().any((item) {
            final inner = item['show'] as Map? ?? item['movie'] as Map?;
            return _matchesId(inner, cleanId);
          });
          if (isOnWatchlist) {
            final response = await _authedPost(
              'https://api.trakt.tv/sync/watchlist/remove',
              token: token,
              body: {
                bucket: [
                  {'ids': idsPayload},
                ],
              },
            );
            _ensureOk(response, 'watchlist remove');
          }
        }
      }

      if (hasScore) {
        final response = await _authedPost(
          'https://api.trakt.tv/sync/ratings',
          token: token,
          body: {
            bucket: [
              {
                'rating': score.round().clamp(1, 10),
                'ids': idsPayload,
              },
            ],
          },
        );
        _ensureOk(response, 'rating update');
      }

      if (markMovieWatched) {
        final response = await _authedPost(
          'https://api.trakt.tv/sync/history',
          token: token,
          body: {
            'movies': [
              {'ids': idsPayload},
            ],
          },
        );
        _ensureOk(response, 'history update');
        _ensureHistoryAccepted(response, 'movies');
      } else if (hasShowProgress) {
        final epCount = progress.toInt();
        final res = await _authedGet(
          'https://api.trakt.tv/shows/${Uri.encodeComponent(cleanId)}/seasons',
          token: token,
          queryParameters: const {'extended': 'episodes'},
        );
        final seasons = _parseListResponse(res).whereType<Map>().toList()
          ..sort(
            (a, b) => ((a['number'] as num?)?.toInt() ?? 0).compareTo(
              (b['number'] as num?)?.toInt() ?? 0,
            ),
          );
        final targetEpisodes = <(int, int)>[];

        for (final season in seasons) {
          final seasonNum = (season['number'] as num?)?.toInt() ?? 0;
          if (seasonNum <= 0) continue; // Skip specials
          final eps = (season['episodes'] as List? ?? []).whereType<Map>().toList()
            ..sort(
              (a, b) => ((a['number'] as num?)?.toInt() ?? 0).compareTo(
                (b['number'] as num?)?.toInt() ?? 0,
              ),
            );
          for (final ep in eps) {
            if (targetEpisodes.length >= epCount) break;
            final epNum = (ep['number'] as num?)?.toInt() ?? 0;
            if (epNum > 0) {
              targetEpisodes.add((seasonNum, epNum));
            }
          }
          if (targetEpisodes.length >= epCount) break;
        }

        if (targetEpisodes.isEmpty) {
          throw StateError(
            'No trackable episodes found on Trakt for show $cleanId.',
          );
        }

        final alreadyWatched = await _watchedEpisodeCoords(cleanId, token);
        final missingEpisodes = targetEpisodes
            .where((coord) => !alreadyWatched.contains(coord))
            .toList();

        const chunkSize = 500;
        var postedAny = false;
        try {
          for (var i = 0; i < missingEpisodes.length; i += chunkSize) {
            final end = (i + chunkSize).clamp(0, missingEpisodes.length);
            final chunk = missingEpisodes.sublist(i, end);
            final response = await _authedPost(
              'https://api.trakt.tv/sync/history',
              token: token,
              body: _buildShowHistoryPayload(idsPayload, chunk),
            );
            _ensureOk(response, 'history update');
            _ensureHistoryAccepted(response, 'episodes');
            postedAny = true;
          }
        } finally {
          if (postedAny) _invalidateCache();
        }
      }

      _invalidateCache();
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
      final bucket = _syncBucket(mediaType);
      final watched = await _getCachedSyncList(
        'watched_$bucket',
        'https://api.trakt.tv/sync/watched/$bucket',
        token,
        queryParameters: bucket == 'shows'
            ? const {'extended': 'full,progress'}
            : const {'extended': 'full'},
      );
      final watchlist = await _getCachedSyncList(
        'watchlist_$bucket',
        'https://api.trakt.tv/sync/watchlist/$bucket',
        token,
      );
      List<dynamic> ratings = const [];
      try {
        ratings = await _getCachedSyncList(
          'ratings_$bucket',
          'https://api.trakt.tv/sync/ratings/$bucket',
          token,
        );
      } catch (_) {
        // Ratings are supplementary; do not mask watched or watchlist entries.
      }

      double? userScore;
      for (final item in ratings.whereType<Map>()) {
        final inner = item['show'] as Map? ?? item['movie'] as Map?;
        if (_matchesId(inner, mediaId)) {
          userScore = (item['rating'] as num?)?.toDouble();
          break;
        }
      }

      for (final item in watched.whereType<Map>()) {
        final inner = item['show'] as Map? ?? item['movie'] as Map?;
        if (_matchesId(inner, mediaId)) {
          final id = inner?['ids']?['trakt']?.toString() ?? mediaId;
          final count = mediaType == MediaType.MOVIE
              ? 1.0
              : _countWatchedEpisodes(item).toDouble();
          final total = (inner?['aired_episodes'] as num?)?.toInt();
          final isDone =
              mediaType == MediaType.MOVIE ||
              (total != null && total > 0 && count >= total);
          return TrackedListItem(
            id: id,
            status: isDone ? TrackedStatus.completed : TrackedStatus.watching,
            progress: count,
            score: userScore,
          );
        }
      }

      for (final item in watchlist.whereType<Map>()) {
        final inner = item['show'] as Map? ?? item['movie'] as Map?;
        if (_matchesId(inner, mediaId)) {
          final id = inner?['ids']?['trakt']?.toString() ?? mediaId;
          return TrackedListItem(
            id: id,
            status: TrackedStatus.planning,
            progress: 0,
            score: userScore,
          );
        }
      }

      if (userScore != null) {
        return TrackedListItem(
          id: mediaId,
          status: TrackedStatus.unknown,
          progress: 0,
          score: userScore,
        );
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
    if (token == null) throw StateError('Reconnect Trakt in Tracking settings.');

    return executeApi('FETCH_LIBRARY', () async {
      final bucket = _syncBucket(mediaType);

      if (status == TrackedStatus.planning) {
        final res = await _authedGet(
          'https://api.trakt.tv/sync/watchlist/$bucket',
          token: token,
          queryParameters: const {'extended': 'full'},
        );
        final list = _parseListResponse(res);
        return PaginatedResult(items: _mapLibraryEntries(
          list,
          status: status,
          mediaType: mediaType,
          isWatchlist: true,
        ), hasNextPage: false);
      }

      if (status == TrackedStatus.watching ||
          status == TrackedStatus.completed) {
        final res = await _authedGet(
          'https://api.trakt.tv/sync/watched/$bucket',
          token: token,
          queryParameters: bucket == 'shows'
              ? const {'extended': 'full,progress'}
              : const {'extended': 'full'},
        );
        final list = _parseListResponse(res);
        return PaginatedResult(items: _mapLibraryEntries(
          list,
          status: status,
          mediaType: mediaType,
          isWatchlist: false,
        ), hasNextPage: false);
      }

      return const PaginatedResult(items: [], hasNextPage: false);
    });
  }

  List<LibraryEntry> _mapLibraryEntries(
    List<dynamic> list, {
    required TrackedStatus status,
    required MediaType mediaType,
    required bool isWatchlist,
  }) {
    final entries = <LibraryEntry>[];
    final seenIds = <String>{};

    for (final item in list.whereType<Map>()) {
      final inner = item['show'] as Map? ?? item['movie'] as Map?;
      if (inner == null) continue;

      final id = inner['ids']?['trakt']?.toString();
      if (id == null || id.isEmpty || !seenIds.add(id)) continue;

      final totalEps = (inner['aired_episodes'] as num?)?.toInt();
      final watchedEp = isWatchlist
          ? 0
          : (mediaType == MediaType.MOVIE ? 1 : _countWatchedEpisodes(item));

      if (!isWatchlist) {
        final isCompleted =
            mediaType == MediaType.MOVIE ||
            (totalEps != null && totalEps > 0 && watchedEp >= totalEps);
        if (status == TrackedStatus.completed && !isCompleted) continue;
        if (status == TrackedStatus.watching && isCompleted) continue;
      }

      final images = inner['images'] as Map?;
      final poster = TraktMetadata.normalizeTraktImageUrl(
        (images?['poster'] as List?)?.firstOrNull?.toString(),
      );
      final banner = TraktMetadata.normalizeTraktImageUrl(
        (images?['fanart'] as List?)?.firstOrNull?.toString(),
      );

      final updatedStr =
          item['last_watched_at']?.toString() ??
          item['listed_at']?.toString() ??
          item['last_updated_at']?.toString();
      final updatedAt = updatedStr != null
          ? DateTime.tryParse(updatedStr) ?? DateTime.now()
          : DateTime.now();

      entries.add(
        LibraryEntry()
          ..providerId = id
          ..type = mediaType.id
          ..title = inner['title']?.toString() ?? 'Unknown'
          ..cover = poster ?? ''
          ..banner = banner ?? poster ?? ''
          ..status = status.id
          ..episodesWatched = watchedEp
          ..episodes = totalEps
          ..updatedAt = updatedAt
          ..sourceType = 'tracker'
          ..sourceId = TrackerType.trakt.id,
      );
    }

    entries.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return entries;
  }

  @override
  Future<void> removeEntry({
    required String trackingId,
    required MediaType mediaType,
  }) async {
    final token = await _getToken();
    if (token == null) throw Exception('Trakt is not authenticated');

    return executeApi('DELETE', () async {
      final cleanId = trackingId.trim();
      if (cleanId.isEmpty) return;

      final bucket = _syncBucket(mediaType);
      final payload = {
        bucket: [
          {'ids': _idsPayload(cleanId)},
        ],
      };

      await _authedPost(
        'https://api.trakt.tv/sync/history/remove',
        token: token,
        body: payload,
      );
      await _authedPost(
        'https://api.trakt.tv/sync/watchlist/remove',
        token: token,
        body: payload,
      );

      _invalidateCache();
    });
  }
}
