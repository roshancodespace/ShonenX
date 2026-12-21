import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/features/tracking/domain/models/profile_content.dart';
import 'package:shonenx/features/tracking/engine/profile/profile_adapter.dart';
import 'package:shonenx/shared/models/unified_media.dart';

const _pageSize = 24;

class SimklProfileAdapter extends ProfileAdapter {
  SimklProfileAdapter(this._http, this._headers, this._loadItems);

  final HTTP _http;
  final Future<Map<String, String>> Function() _headers;
  final Future<List<dynamic>> Function(String bucket) _loadItems;

  @override
  Set<ProfileSection> sections(ProfileSubject subject) => {
    if (subject.isViewer) ...{
      ProfileSection.history,
      ProfileSection.lists,
      ProfileSection.ratings,
      if (int.tryParse(subject.profile.id) != null) ProfileSection.stats,
    },
  };

  @override
  List<String> filters(ProfileSection section, ProfileSubject subject) =>
      section == ProfileSection.stats
      ? const []
      : const ['Anime', 'TV', 'Movies'];

  @override
  Future<ProfilePage> load(
    ProfileSubject subject,
    ProfileSection section, {
    required int page,
    String? filter,
    String query = '',
  }) async {
    if (section == ProfileSection.stats) return _stats(subject);
    final (bucket, type) = switch (filter) {
      'TV' => ('shows', MediaType.TV),
      'Movies' => ('movies', MediaType.MOVIE),
      _ => ('anime', MediaType.ANIME),
    };
    final history = section == ProfileSection.history;
    final rated = section == ProfileSection.ratings;
    final dateKey = history
        ? 'last_watched_at'
        : (rated ? 'user_rated_at' : 'added_to_watchlist_at');
    final rows =
        (await _loadItems(bucket)).whereType<Map>().where((row) {
          if (history) return row['last_watched_at'] is String;
          if (rated) return (row['user_rating'] as num? ?? 0) > 0;
          return true;
        }).toList()..sort(
          (a, b) => (b[dateKey]?.toString() ?? '').compareTo(
            a[dateKey]?.toString() ?? '',
          ),
        );
    final offset = (page - 1) * _pageSize;
    return ProfilePage(
      items: [
        for (final row in rows.skip(offset).take(_pageSize))
          if (_item(row, type, dateKey) case final entry?) entry,
      ],
      hasNextPage: offset + _pageSize < rows.length,
    );
  }

  ProfileItem? _item(Map row, MediaType type, String dateKey) {
    final media = (row['show'] ?? row['movie'] ?? row['anime']) as Map?;
    if (media == null) return null;
    final ids = media['ids'] as Map? ?? const {};
    final id = ids['simkl']?.toString();
    if (id == null) return null;
    final poster = media['poster'] as String?;
    final cover = poster == null
        ? null
        : 'https://simkl.in/posters/${poster}_m.webp';
    final title = media['title'] as String? ?? 'Untitled';
    return ProfileItem(
      title: title,
      image: cover,
      subtitle: [
        if (row['status'] != null)
          switch (row['status']) {
            'plantowatch' => 'Plan to watch',
            'hold' => 'On hold',
            _ => row['status'].toString(),
          },
        if (row['last_watched'] != null && type != MediaType.MOVIE)
          row['last_watched'].toString(),
        if ((row['user_rating'] as num? ?? 0) > 0) '★ ${row['user_rating']}',
        if (row[dateKey] is String) (row[dateKey] as String).split('T').first,
      ].join(' · '),
      media: UnifiedMedia(
        id: id,
 origin: MediaRef.tracker('simkl', id),
        providerId: id,
        type: type,
        title: MediaTitle(english: title),
        cover: cover,
        year: media['year'] as int?,
        externalIds: MediaExternalIds(
          simkl: id,
          mal: ids['mal']?.toString(),
          tmdb: ids['tmdb']?.toString(),
        ),
      ),
    );
  }

  Future<ProfilePage> _stats(ProfileSubject subject) async {
    final id = int.parse(subject.profile.id);
    final headers = await _headers();
    final response = await _http.get(
      'https://api.simkl.com/users/$id/stats',
      headers: headers,
      queryParameters: {
        if (headers['simkl-api-key'] case final client?) 'client_id': client,
      },
      suppressLogs: true,
      forceRefresh: true,
    );
    final data = response.json as Map;
    return ProfilePage(
      items: [
        if (data['total_mins'] is num)
        ProfileItem(
          title: 'Total watch time',
          subtitle: _time(data['total_mins']),
        ),
        for (final (key, title) in const [
          ('anime', 'Anime'),
          ('tv', 'TV'),
          ('movies', 'Movies'),
          ('watched_last_week', 'Last week'),
        ])
          if (data[key] case final Map stats)
            ProfileItem(
              title: title,
              subtitle: _time(stats['total_mins']),
              detail: key == 'watched_last_week'
                  ? null
                  : (_) async => ProfilePage(
                      items: [
                        for (final (key, label) in const [
                          ('watching', 'Watching'),
                          ('completed', 'Completed'),
                          ('hold', 'On hold'),
                          ('plantowatch', 'Plan to watch'),
                          ('dropped', 'Dropped'),
                        ])
                          if (stats[key] case final Map status)
                            ProfileItem(
                              title: label,
                              subtitle: [
                                if (status['count'] != null)
                                  '${status['count']} titles',
                                if (status['watched_episodes_count'] != null)
                                  '${status['watched_episodes_count']} episodes watched',
                              ].join(' · '),
                            ),
                      ],
                    ),
            ),
      ],
    );
  }
}

String _time(dynamic minutes) =>
    minutes is num ? '${(minutes / 60).toStringAsFixed(1)} hours' : '';
