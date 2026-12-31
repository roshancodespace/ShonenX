import 'package:shonenx/source_engine/models/paginated_result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/features/library/domain/models/library_entry.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_list_item.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/base_tracker.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/features/tracking/providers/tracker_auth_provider.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/source_engine/models/tracker_search_result.dart';

import 'mangabaka_authenticator.dart';
import 'mangabaka_metadata.dart';
import 'mangabaka_profile_adapter.dart';

class MangaBakaTracker extends BaseTracker
    with MangaBakaMetadata
    implements RemoteTracker {
  MangaBakaTracker(this.ref) : http = ref.read(httpClientProvider);

  final Ref ref;
  @override
  final HTTP http;
  @override
  TrackerType get type => TrackerType.mangabaka;
  @override
  List<MediaType> get supportedMediaTypes => type.mediaTypes;
  @override
  bool supportsMediaType(MediaType mediaType) => mediaType == MediaType.MANGA;

  @override
  MangaBakaAuthenticator get authenticator {
    final prefs = ref.read(trackingPrefsProvider);
    return MangaBakaAuthenticator(
      customCredentials: prefs.customCredentials[type],
      authMode: prefs.authMode,
    );
  }

  @override
  late final profileAdapter = MangaBakaProfileAdapter(this);

  Future<String?> _token() async {
    final tokens = await ref.read(authTokensProvider.future);
    if (!ref.mounted || tokens[type] == null) return null;
    return ref.read(authTokensProvider.notifier).refreshIfNeeded(type);
  }

  Future<Map<String, String>> _headers() async {
    final token = await _token();
    if (token == null)
      throw StateError('Reconnect MangaBaka in Tracking settings.');
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  @override
  Future<bool> get isAuthenticated async => (await _token()) != null;

  @override
  Future<List<TrackerSearchResult>> searchMedia(
    String query, {
    required MediaType type,
  }) async {
    final result = await search(
      query,
      type: type,
      adultMode: AdultContentMode.mixed,
    );
    return result.items
        .map(
          (media) => TrackerSearchResult(
            id: media.id,
            title: media.title,
            cover: media.cover,
          ),
        )
        .toList();
  }

  /// Resolve an existing catalog ID without fuzzy title matching.
  Future<String?> resolveExternalId(UnifiedMedia media) async {
    if (!supportsMediaType(media.type)) return null;
    for (final (source, id) in [
      ('anilist', media.externalIds.anilist),
      ('my-anime-list', media.idMal),
      ('kitsu', media.externalIds.kitsu),
    ]) {
      if (id == null || int.tryParse(id) == null) continue;
      try {
        final response = await http.get(
          '$mangaBakaApi/v1/source/$source/$id',
          cacheDuration: const Duration(days: 1),
        );
        if (response.statusCode == 404) continue;
        final data = (response.json as Map)['data'] as Map;
        final matches = (data['series'] as List? ?? [])
            .whereType<Map>()
            .where(
              (series) =>
                  series['state'] == 'active' && series['type'] != 'novel',
            )
            .toList();
        if (matches.length == 1) return matches.single['id']?.toString();
      } catch (_) {
        // A failed lookup must not block other tracker links.
      }
    }
    return null;
  }

  static String stateFor(TrackedStatus status) => switch (status) {
    TrackedStatus.watching => 'reading',
    TrackedStatus.planning => 'plan_to_read',
    TrackedStatus.completed => 'completed',
    TrackedStatus.paused => 'paused',
    TrackedStatus.dropped => 'dropped',
    TrackedStatus.unknown => 'considering',
  };

  static TrackedStatus statusFor(Object? state) => switch (state) {
    'reading' || 'rereading' => TrackedStatus.watching,
    'plan_to_read' || 'considering' => TrackedStatus.planning,
    'completed' => TrackedStatus.completed,
    'paused' => TrackedStatus.paused,
    'dropped' => TrackedStatus.dropped,
    _ => TrackedStatus.unknown,
  };

  static TrackedListItem listItem(Map data) => TrackedListItem(
    id: data['series_id']?.toString(),
    status: statusFor(data['state']),
    progress: (data['progress_chapter'] as num?)?.toDouble() ?? 0,
    score: (data['rating'] as num?)?.toDouble() == null
        ? null
        : (data['rating'] as num) / 10,
  );

  String _entryUrl(String id) => '$mangaBakaApi/v1/my/library/${int.parse(id)}';

  @override
  Future<TrackedListItem?> fetchUserListItem({
    required String mediaId,
    required MediaType mediaType,
  }) async {
    if (!supportsMediaType(mediaType) || !await isAuthenticated) return null;
    final response = await http.get(
      _entryUrl(mediaId),
      headers: await _headers(),
      forceRefresh: true,
    );
    if (response.statusCode == 404) return null;
    return listItem((response.json as Map)['data'] as Map);
  }

  @override
  Future<void> updateListItem({
    required String trackingId,
    required UnifiedMedia media,
    TrackedStatus? status,
    double? progress,
    double? score,
  }) async {
    if (!supportsMediaType(media.type))
      throw UnsupportedError('MangaBaka supports manga only.');
    final body = <String, dynamic>{
      if (status != null && status != TrackedStatus.unknown)
        'state': stateFor(status),
      if (progress != null) 'progress_chapter': progress,
      if (score != null) 'rating': (score * 10).round().clamp(0, 100),
    };
    if (body.isEmpty) return;
    final url = _entryUrl(trackingId);
    final headers = await _headers();
    var response = await http.patch(url, headers: headers, body: body);
    if (response.statusCode == 404) {
      response = await http.post(
        url,
        headers: headers,
        body: {'state': 'reading', ...body},
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        'MangaBaka library update failed (${response.statusCode}).',
      );
    }
  }

  @override
  Future<void> removeEntry({
    required String trackingId,
    required MediaType mediaType,
  }) async {
    if (!supportsMediaType(mediaType)) return;
    final response = await http.delete(
      _entryUrl(trackingId),
      headers: await _headers(),
    );
    if (response.statusCode != 404 &&
        (response.statusCode < 200 || response.statusCode >= 300)) {
      throw StateError(
        'MangaBaka entry removal failed (${response.statusCode}).',
      );
    }
  }

  static Uri libraryUri({
    required int page,
    TrackedStatus? status,
    bool recent = false,
  }) => Uri.parse('$mangaBakaApi/v2/my/library').replace(
    queryParameters: <String, dynamic>{
      'page': '$page',
      'limit': '50',
      'type_not': 'novel',
      'schema': 'full',
      if (status != null)
        'state': switch (status) {
          TrackedStatus.watching => ['reading', 'rereading'],
          TrackedStatus.planning => ['plan_to_read', 'considering'],
          _ => stateFor(status),
        },
      'sort_by': recent ? 'updated_at_desc' : 'title_asc',
    },
  );

  Future<Map> libraryPage({
    required int page,
    TrackedStatus? status,
    bool recent = false,
  }) async {
    final url = libraryUri(page: page, status: status, recent: recent);
    final response = await http.get(
      url.toString(),
      headers: await _headers(),
      forceRefresh: true,
    );
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw StateError('Reconnect MangaBaka in Tracking settings.');
    }
    final body = response.json;
    if (body is! Map || body['data'] is! List) {
      throw const FormatException('Invalid MangaBaka library response.');
    }
    return body;
  }

  @override
  Future<PaginatedResult<LibraryEntry>> fetchUserLibrary({
    TrackedStatus status = TrackedStatus.watching,
    MediaType mediaType = MediaType.MANGA,
    int page = 1,
  }) async {
    if (!supportsMediaType(mediaType)) return const PaginatedResult(items: [], hasNextPage: false);
    final body = await libraryPage(page: page, status: status);
    return PaginatedResult(items: decodeLibraryEntries(body), hasNextPage: body['pagination']?['next'] != null);
  }

  static List<LibraryEntry> decodeLibraryEntries(Map body) {
    final rows = body['data'];
    if (rows is! List) {
      throw const FormatException('Invalid MangaBaka library response.');
    }
    return [
      for (final item in rows)
        if (item is Map && item['series'] is Map && item['entry'] is Map)
          _libraryEntry(
            mangaBakaMedia(item['series'] as Map),
            item['entry'] as Map,
          )
        else
          throw const FormatException('Invalid MangaBaka library entry.'),
    ];
  }

  static LibraryEntry _libraryEntry(UnifiedMedia media, Map data) {
    final tracked = listItem(data);
    return LibraryEntry()
      ..providerId = media.id
      ..title = media.title.getPreferedTitle
      ..cover = media.cover ?? ''
      ..type = media.type.id
      ..format = media.format
      ..status = tracked.status.id
      ..score = tracked.score
      ..episodes = media.chapters
      ..episodesWatched = tracked.progress.toInt()
      ..sourceType = 'tracker'
      ..sourceId = 'mangabaka'
      ..externalIds = media.externalIds
      ..description = media.description
      ..genres = media.genres
      ..year = media.year
      ..isAdult = media.isAdult;
  }

  Iterable<Map> _profileBlocks(Object? raw) sync* {
    if (raw is! List) return;
    for (final block in raw.whereType<Map>()) {
      yield block;
      if (block['key'] == 'split' && block['data'] is Map) {
        yield* _profileBlocks(block['data']['columns']);
      }
    }
  }

  @override
  Future<TrackerProfile> fetchProfile() async {
    final response = await http.get(
      '$mangaBakaApi/v1/my/profile',
      headers: await _headers(),
      forceRefresh: true,
    );
    final data = (response.json as Map)['data'] as Map;
    final username = data['preferred_username'] as String?;
    final profile = TrackerProfile(
      id: data['id'].toString(),
      username: username ?? data['nickname'] as String? ?? 'MangaBaka',
      avatarUrl: data['picture'] as String?,
      profileUrl: username == null
          ? null
          : 'https://mangabaka.org/u/${Uri.encodeComponent(username)}',
      lastSyncedAt: DateTime.now(),
    );
    if (username == null) return profile;
    // Public profile blocks can be hidden or customized by the user.
    try {
      final publicResponse = await http.get(
        '$mangaBakaApi/v2/users/${Uri.encodeComponent(username)}/profile',
      );
      final publicData = (publicResponse.json as Map)['data'] as Map;
      final details = publicData['profile'] as Map? ?? {};
      final stats =
          _profileBlocks(publicData['blocks'])
                  .where(
                    (block) =>
                        block['key'] == 'stats_overview' &&
                        block['state'] == 'ready',
                  )
                  .firstOrNull?['data']
              as Map?;
      return profile.copyWith(
        bio: details['bio'] as String?,
        bannerUrl: details['banner']?['cropped_url'] as String?,
        mangaCount: (stats?['total_series'] as num?)?.toInt(),
        chaptersRead: (stats?['total_chapters_read'] as num?)?.toInt(),
        mangaMeanScore: (stats?['mean_score'] as num?)?.toDouble() == null
            ? null
            : (stats!['mean_score'] as num) / 10,
      );
    } catch (_) {
      return profile;
    }
  }
}
