import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/features/tracking/domain/models/profile_content.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/features/tracking/engine/profile/profile_adapter.dart';
import 'package:shonenx/shared/models/unified_media.dart';

import 'trakt_metadata.dart';

typedef _Json = Map<String, dynamic>;
const _limit = 24;

class TraktProfileAdapter extends ProfileAdapter {
  TraktProfileAdapter(this._http, this._headers);
  final HTTP _http;
  final Future<Map<String, String>> Function() _headers;

  @override
  bool get supportsPeople => true;

  @override
  ({String label, String? filter})? search(
    ProfileSection section,
    ProfileSubject subject,
  ) => section == ProfileSection.people
      ? (label: 'Find exact Trakt username', filter: 'Search')
      : null;

  @override
  Set<ProfileSection> sections(ProfileSubject subject) => {
    ProfileSection.history,
    ProfileSection.lists,
    ProfileSection.favorites,
    ProfileSection.ratings,
    ProfileSection.stats,
    ProfileSection.people,
    ProfileSection.discussions,
  };

  @override
  List<String> filters(ProfileSection section, ProfileSubject subject) =>
      switch (section) {
        ProfileSection.people => [
          'Following',
          'Followers',
          'Friends',
          'Search',
          if (subject.isViewer) ...[
            'Follow requests',
            'Pending requests',
            'Blocked',
          ],
        ],
        ProfileSection.history => ['All', 'Movies', 'Episodes'],
        ProfileSection.lists => [
          'Watchlist',
          'Watched shows',
          'Watched movies',
          'Personal lists',
        ],
        ProfileSection.ratings ||
        ProfileSection.favorites => ['All', 'Movies', 'Shows'],
        _ => const [],
      };

  Future<HttpResponse> _get(
    String path, {
    int? page,
    bool extended = true,
  }) async => _http.get(
    'https://api.trakt.tv$path',
    headers: await _headers(),
    queryParameters: {
      if (extended) 'extended': 'full',
      if (page != null) 'page': '$page',
      if (page != null) 'limit': '$_limit',
    },
    suppressLogs: true,
    forceRefresh: true,
  );

  Future<void> _write(String method, String path, [_Json? data]) async {
    final url = 'https://api.trakt.tv$path';
    final headers = await _headers();
    final response = await switch (method) {
      'DELETE' => _http.delete(url, headers: headers, suppressLogs: true),
      'PUT' => _http.put(url, headers: headers, body: data, suppressLogs: true),
      _ => _http.post(url, headers: headers, body: data, suppressLogs: true),
    };
    if (response.statusCode == 409) {
      throw const FormatException('Trakt already has this follow or request.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) response.json;
  }

  @override
  Future<TrackerProfile> loadPerson(String id) async {
    final response = await _get('/users/${Uri.encodeComponent(id)}');
    final profile = _profile(response.json);
    if (profile == null) {
      throw const FormatException('Trakt returned no valid user profile.');
    }
    return profile;
  }

  TrackerProfile? _profile(dynamic value) {
    if (value is! _Json) return null;
    final row = value;
    final username = row['username'];
    final ids = row['ids'];
    if (username is! String || username.trim().isEmpty || ids is! Map) {
      return null;
    }
    final id = (ids['slug'] ?? ids['uuid'])?.toString();
    if (id == null || id.trim().isEmpty) return null;
    return TrackerProfile(
      id: id,
      username: username,
      bio: row['about'] as String?,
      avatarUrl: TraktMetadata.normalizeTraktImageUrl(
        row['images']?['avatar']?['full'] as String?,
      ),
      profileUrl: 'https://trakt.tv/users/${Uri.encodeComponent(id)}',
    );
  }

  String _userPath(ProfileSubject subject) =>
      '/users/${subject.isViewer ? 'me' : Uri.encodeComponent(subject.profile.id)}';

  @override
  Future<List<ProfileAction>> headerActions(ProfileSubject subject) async {
    if (subject.isViewer) return const [];
    final id = subject.profile.id;
    final path = _userPath(subject);
    final following = await _get('/users/me/following', extended: false);
    final follows = _rows(
      following.json,
    ).any((row) => _profile(row['user'] ?? row)?.id == id);
    final blocked = await _get('/users/blocked', extended: false);
    final isBlocked = _rows(
      blocked.json,
    ).any((row) => _profile(row['user'] ?? row)?.id == id);
    return [
      if (!isBlocked)
        profileAction(
          follows ? ProfileActionKind.unfollow : ProfileActionKind.follow,
          follows ? 'Unfollow' : 'Follow',
          (_) => _write(follows ? 'DELETE' : 'POST', '$path/follow'),
        ),
      profileAction(
        isBlocked ? ProfileActionKind.unblock : ProfileActionKind.block,
        isBlocked ? 'Unblock' : 'Block',
        (_) => _write(isBlocked ? 'DELETE' : 'POST', '$path/block'),
      ),
    ];
  }

  @override
  Future<ProfilePage> load(
    ProfileSubject subject,
    ProfileSection section, {
    required int page,
    String? filter,
    String query = '',
  }) async {
    final base = _userPath(subject);
    if (section == ProfileSection.stats) return _stats(base);
    if (section == ProfileSection.people) {
      return _people(subject, page, filter, query);
    }
    final content = filter?.toLowerCase();
    final suffix =
        (content == 'movies' || content == 'shows' || content == 'episodes')
        ? '/$content'
        : '';
    final path = switch (section) {
      ProfileSection.history => '$base/history$suffix',
      ProfileSection.lists => switch (filter) {
        'Watched shows' => '$base/watched/shows',
        'Watched movies' => '$base/watched/movies',
        'Personal lists' => '$base/lists',
        _ => '$base/watchlist/movie,show/rank',
      },
      ProfileSection.favorites =>
        '$base/favorites/${suffix.isEmpty ? 'media' : content}/rank',
      ProfileSection.ratings => '$base/ratings$suffix',
      ProfileSection.discussions => '$base/comments/all/all',
      _ => null,
    };
    if (path == null) return const ProfilePage();
    final response = await _get(path, page: page);
    final rows = _rows(response.json);
    return ProfilePage(
      items: [
        for (final row in rows)
          if (section == ProfileSection.discussions)
            _comment(
              subject,
              (row['comment'] is Map ? row['comment'] : row) as _Json,
              media: _media(row),
            )
          else if (filter == 'Personal lists')
            _personalList(subject, row)
          else if (_media(row) case final media?)
            _mediaItem(row, media),
      ],
      actions: [
        if (filter == 'Personal lists' && subject.isViewer) _editList(subject),
      ],
      hasNextPage: _hasNext(response, page),
    );
  }

  Future<ProfilePage> _people(
    ProfileSubject subject,
    int page,
    String? filter,
    String query,
  ) async {
    if (filter == 'Search') {
      final username = query.trim();
      if (username.isEmpty || page != 1) return const ProfilePage();
      final response = await _get('/users/${Uri.encodeComponent(username)}');
      if (response.statusCode == 404) return const ProfilePage();
      final person = _profile(response.json);
      final match = username.toLowerCase();
      if (person == null ||
          (person.id.toLowerCase() != match &&
              person.username.toLowerCase() != match)) {
        return const ProfilePage();
      }
      return ProfilePage(items: [_personItem(person)]);
    }
    final base = _userPath(subject);
    final path = switch (filter) {
      'Followers' => '$base/followers',
      'Friends' => '$base/friends',
      'Follow requests' => '/users/requests',
      'Pending requests' => '/users/requests/following',
      'Blocked' => '/users/blocked',
      _ => '$base/following',
    };
    final response = await _get(path, page: page);
    return ProfilePage(
      items: [
        for (final row in _rows(response.json))
          if (_profile(row['user'] ?? row) case final person?)
            _personItem(person, [
            if (filter == 'Follow requests' && row['id'] != null) ...[
              profileAction(
                ProfileActionKind.approve,
                'Approve',
                (_) => _write('POST', '/users/requests/${row['id']}'),
              ),
              profileAction(
                ProfileActionKind.decline,
                'Decline',
                (_) => _write('DELETE', '/users/requests/${row['id']}'),
              ),
            ],
            if (filter == 'Blocked')
              profileAction(
                ProfileActionKind.unblock,
                'Unblock',
                (_) => _write(
                  'DELETE',
                  '/users/${Uri.encodeComponent(person.id)}/block',
                ),
              ),
          ]),
      ],
      hasNextPage: _hasNext(response, page),
    );
  }

  ProfileItem _personItem(
    TrackerProfile profile, [
    List<ProfileAction> actions = const [],
  ]) => ProfileItem(
    title: profile.username,
    userId: profile.id,
    image: profile.avatarUrl,
    actions: actions,
    url: profile.profileUrl,
  );

  Future<ProfilePage> _stats(String base) async {
    final response = await _get('$base/stats', extended: false);
    final data = response.json as _Json;
    return ProfilePage(
      items: [
        for (final group in data.entries)
          if (group.key.isNotEmpty && group.value is Map &&
              (group.value as Map).values.any((value) => value is num))
            ProfileItem(
              title: group.key[0].toUpperCase() + group.key.substring(1),
              subtitle: (group.value as Map).entries
                  .where((entry) => entry.value is num)
                  .map(
                    (entry) =>
                        '${entry.value} ${entry.key.toString().replaceAll('_', ' ')}',
                  )
                  .join(' · '),
            ),
      ],
    );
  }

  ProfileItem _personalList(ProfileSubject subject, _Json row) {
    final id = (row['ids']?['slug'] ?? row['ids']?['trakt']).toString();
    final base = '${_userPath(subject)}/lists/${Uri.encodeComponent(id)}';
    return ProfileItem(
      title: row['name'] as String? ?? 'List',
      subtitle: '${row['item_count'] ?? 0} titles · ${row['privacy'] ?? ''}',
      body: row['description'] as String?,
      detail: (page) async {
        final res = await _get('$base/items/movie,show', page: page);
        return ProfilePage(
          items: [
            for (final entry in _rows(res.json))
              if (_media(entry) case final media?) _mediaItem(entry, media),
          ],
          hasNextPage: _hasNext(res, page),
        );
      },
      actions: [
        if (subject.isViewer) _editList(subject, row),
        if (subject.isViewer)
          profileAction(
            ProfileActionKind.delete,
            'Delete list',
            (_) => _write('DELETE', base),
          ),
      ],
    );
  }

  ProfileAction _editList(ProfileSubject subject, [_Json? row]) =>
      profileAction(
        row == null ? ProfileActionKind.add : ProfileActionKind.edit,
        row == null ? 'Create list' : 'Edit list',
        (values) {
          final path = '${_userPath(subject)}/lists';
          final id = (row?['ids']?['slug'] ?? row?['ids']?['trakt']).toString();
          return _write(
            row == null ? 'POST' : 'PUT',
            row == null ? path : '$path/${Uri.encodeComponent(id)}',
            {
              'name': values['name'],
              'description': values['description'],
              'privacy': values['privacy'],
            },
          );
        },
        [
          ProfileField(
            'name',
            'Name',
            value: row?['name'] as String? ?? '',
            required: true,
          ),
          ProfileField(
            'description',
            'Description',
            value: row?['description'] as String? ?? '',
            multiline: true,
          ),
          ProfileField(
            'privacy',
            'Visibility',
            value: row?['privacy'] as String? ?? 'private',
            options: const ['private', 'friends', 'link', 'public'],
          ),
        ],
      );

  ProfileItem _comment(
    ProfileSubject subject,
    _Json row, {
    UnifiedMedia? media,
    bool detail = false,
  }) {
    final id = row['id'];
    final user = (row['user'] as _Json?) ?? const {};
    final username = user['username'] as String? ?? subject.profile.username;
    final owned =
        (user['ids']?['slug'] ?? username)?.toString() == subject.viewerId;
    final base = '/comments/$id';
    return ProfileItem(
      title: media?.title.getPreferedTitle ?? username,
      subtitle: '${row['likes'] ?? 0} likes · ${row['replies'] ?? 0} replies',
      body: row['comment'] as String?,
      media: media,
      showSpoiler: row['spoiler'] == true,
      userId: user['username']?.toString(),
      detail: !detail && id != null
          ? (page) async {
              final root = page == 1 ? await _get(base) : null;
              final res = await _get('$base/replies', page: page);
              return ProfilePage(
                items: [
                  if (root != null)
                    _comment(
                      subject,
                      root.json as _Json,
                      media: media,
                      detail: true,
                    ),
                  for (final reply in _rows(res.json))
                    _comment(subject, reply, detail: true),
                ],
                hasNextPage: _hasNext(res, page),
              );
            }
          : null,
      actions: [
        if (id != null && detail)
          _commentAction(
            'Reply',
            ProfileActionKind.reply,
            'POST',
            '$base/replies',
          ),
        if (id != null && owned)
          _commentAction(
            'Edit comment',
            ProfileActionKind.edit,
            'PUT',
            base,
            row,
          ),
        if (id != null && owned)
          profileAction(
            ProfileActionKind.delete,
            'Delete comment',
            (_) => _write('DELETE', base),
          ),
      ],
    );
  }

  ProfileAction _commentAction(
    String label,
    ProfileActionKind kind,
    String method,
    String path, [
    _Json? row,
  ]) => profileAction(
    kind,
    label,
    (values) => _write(method, path, {
      'comment': values['comment'],
      'spoiler': values['spoiler'] == 'Yes',
    }),
    [
      ProfileField(
        'comment',
        'Comment',
        value: row?['comment'] as String? ?? '',
        multiline: true,
        required: true,
      ),
      ProfileField(
        'spoiler',
        'Contains spoilers',
        value: row?['spoiler'] == true ? 'Yes' : 'No',
        options: const ['No', 'Yes'],
      ),
    ],
  );

  ProfileItem _mediaItem(_Json row, UnifiedMedia media) {
    final date =
        (row['watched_at'] ??
                row['rated_at'] ??
                row['listed_at'] ??
                row['last_watched_at'])
            ?.toString();
    final episode = row['episode'];
    return ProfileItem(
      title: media.title.getPreferedTitle,
      media: media,
      image: media.cover,
      subtitle: [
        if (episode is Map) 'S${episode['season']} E${episode['number']}',
        if (row['rating'] != null) '★ ${row['rating']}',
        if (date != null) date.split('T').first,
      ].join(' · '),
    );
  }

  UnifiedMedia? _media(_Json row) {
    final value = row['movie'] ?? row['show'];
    if (value is! _Json) return null;
    final ids = value['ids'] as Map? ?? const {};
    final id = ids['trakt']?.toString();
    if (id == null) return null;
    final poster = (value['images']?['poster'] as List?)?.firstOrNull
        ?.toString();
    return UnifiedMedia(
      id: id,
 origin: MediaRef.tracker('trakt', id),
      providerId: id,
      type: row['movie'] != null ? MediaType.MOVIE : MediaType.TV,
      title: MediaTitle(english: value['title'] as String?),
      cover: TraktMetadata.normalizeTraktImageUrl(poster),
      year: value['year'] as int?,
      externalIds: MediaExternalIds(
        tmdb: ids['tmdb']?.toString(),
        extra: {'trakt': id},
      ),
    );
  }
}

List<_Json> _rows(dynamic value) =>
    (value as List? ?? []).whereType<_Json>().toList();
bool _hasNext(HttpResponse response, int page) =>
    page <
    (int.tryParse(response.headers?['x-pagination-page-count'] ?? '') ?? page);
