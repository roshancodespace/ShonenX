import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/features/tracking/domain/models/profile_content.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/features/tracking/engine/profile/profile_adapter.dart';
import 'package:shonenx/shared/models/unified_media.dart';

typedef _Json = Map<String, dynamic>;
const _pageSize = 20;

class KitsuProfileAdapter extends ProfileAdapter {
  KitsuProfileAdapter(this._http, this._token);

  final HTTP _http;
  final Future<String?> Function() _token;

  @override
  bool get supportsPeople => true;

  @override
  Set<ProfileSection> sections(ProfileSubject subject) => {
    ProfileSection.activity,
    ProfileSection.lists,
    ProfileSection.favorites,
    ProfileSection.stats,
    ProfileSection.people,
  };

  @override
  List<String> filters(ProfileSection section, ProfileSubject subject) =>
      switch (section) {
        ProfileSection.activity => [
          'Profile feed',
          if (subject.isViewer) 'Following',
        ],
        ProfileSection.people => ['Following', 'Followers', 'Search'],
        ProfileSection.lists => ['Anime', 'Manga'],
        _ => const [],
      };

  Future<Map<String, String>> _headers() async {
    final token = await _token();
    return {
      'Accept': 'application/vnd.api+json',
      'Content-Type': 'application/vnd.api+json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<_Json> _get(
    String path, [
    Map<String, String> query = const {},
  ]) async {
    final response = await _http.get(
      'https://kitsu.io/api/edge/$path',
      headers: await _headers(),
      queryParameters: query,
      suppressLogs: true,
      forceRefresh: true,
    );
    final result = response.json as _Json;
    if (result['errors'] != null) {
      throw const FormatException('Kitsu could not load this section.');
    }
    return result;
  }

  Future<void> _write(
    String method,
    String type, {
    _Json? fields,
    String? id,
  }) async {
    final headers = await _headers();
    final url = 'https://kitsu.io/api/edge/$type${id == null ? '' : '/$id'}';
    final body = {
      'data': {'type': type, if (id != null) 'id': id, ...?fields},
    };
    final response = await switch (method) {
      'DELETE' => _http.delete(url, headers: headers, suppressLogs: true),
      'PATCH' => _http.patch(
        url,
        headers: headers,
        body: body,
        suppressLogs: true,
      ),
      _ => _http.post(url, headers: headers, body: body, suppressLogs: true),
    };
    if (response.statusCode < 200 || response.statusCode >= 300) response.json;
  }

  @override
  Future<TrackerProfile> loadPerson(String id) async => profileFromData(
    (await _get('users/${Uri.encodeComponent(id)}'))['data'] as _Json,
  );

  static TrackerProfile profileFromData(Map<String, dynamic> row, {bool viewer = false}) {
    final attributes = _attributes(row);
    final id = row['id']?.toString();
    final username = attributes['name'];
    if (id == null || id.isEmpty || username is! String || username.trim().isEmpty) {
      throw const FormatException('Kitsu returned no valid user profile.');
    }
    final slug = attributes['slug']?.toString();
    final spent = (attributes['lifeSpentOnAnime'] as num?)?.toInt();
    return TrackerProfile(
      id: id,
      username: username,
      avatarUrl: _image(attributes['avatar']),
      bannerUrl: _image(attributes['coverImage']),
      bio: attributes['about'] as String?,
      minutesWatched: spent,
      profileUrl: slug == null
          ? null
          : 'https://kitsu.app/users/${Uri.encodeComponent(slug)}',
      lastSyncedAt: viewer ? DateTime.now() : null,
    );
  }

  @override
  Future<List<ProfileAction>> headerActions(ProfileSubject subject) async {
    if (subject.isViewer || subject.viewerId == null) return const [];
    final follows = await _get('follows', {
      'filter[follower]': subject.viewerId!,
      'filter[followed]': subject.profile.id,
    });
    final id = _values(follows['data']).firstOrNull?['id'] as String?;
    return [
      profileAction(
        id == null ? ProfileActionKind.follow : ProfileActionKind.unfollow,
        id == null ? 'Follow' : 'Unfollow',
        (_) => id != null
            ? _write('DELETE', 'follows', id: id)
            : _write(
                'POST',
                'follows',
                fields: {
                  'relationships': {
                    'follower': _relation('users', subject.viewerId!),
                    'followed': _relation('users', subject.profile.id),
                  },
                },
              ),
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
  }) => switch (section) {
    ProfileSection.people => _people(subject, page, filter, query),
    ProfileSection.lists => _library(subject, page, filter),
    ProfileSection.favorites => _favorites(subject, page),
    ProfileSection.stats => _stats(subject),
    ProfileSection.activity => _feed(subject, page, filter),
    _ => Future.value(const ProfilePage()),
  };

  Future<ProfilePage> _people(
    ProfileSubject subject,
    int page,
    String? filter,
    String query,
  ) async {
    if (filter == 'Search') {
      if (query.isEmpty) return const ProfilePage();
      final result = await _get('users', {
        'filter[name]': query,
        ..._paging(page),
      });
      return ProfilePage(
        items: _values(result['data']).map(_person).whereType<ProfileItem>().toList(),
        hasNextPage: _next(result),
      );
    }
    final followers = filter == 'Followers';
    final from = followers ? 'followed' : 'follower';
    final to = followers ? 'follower' : 'followed';
    final result = await _get('follows', {
      'filter[$from]': subject.profile.id,
      'include': to,
      ..._paging(page),
    });
    return ProfilePage(
      items: [
        for (final row in _values(result['data']))
          if (_included(result, _linked(row, to)) case final user?)
            if (_person(user) case final person?) person,
      ],
      hasNextPage: _next(result),
    );
  }

  ProfileItem? _person(_Json row) {
    final name = _attributes(row)['name'];
    if (row['id'] == null || name is! String || name.trim().isEmpty) {
      return null;
    }
    final profile = profileFromData(row);
    return ProfileItem(
      title: profile.username,
      image: profile.avatarUrl,
      userId: profile.id,
    );
  }

  Future<ProfilePage> _library(
    ProfileSubject subject,
    int page,
    String? filter,
  ) async {
    final manga = filter == 'Manga';
    final mediaKey = manga ? 'manga' : 'anime';
    final result = await _get('library-entries', {
      'filter[userId]': subject.profile.id,
      'filter[kind]': mediaKey,
      'include': mediaKey,
      'sort': '-updatedAt',
      ..._paging(page),
    });
    return ProfilePage(
      items: [
        for (final row in _values(result['data']))
          if (_included(result, _linked(row, mediaKey)) case final item?)
            _title(item, entry: _attributes(row)),
      ],
      hasNextPage: _next(result),
    );
  }

  Future<ProfilePage> _favorites(ProfileSubject subject, int page) async {
    final result = await _get('favorites', {
      'filter[userId]': subject.profile.id,
      'include': 'item',
      'sort': 'favRank',
      ..._paging(page),
    });
    return ProfilePage(
      items: [
        for (final row in _values(result['data']))
          if (_included(result, _linked(row, 'item')) case final item?)
            _title(item),
      ],
      hasNextPage: _next(result),
    );
  }

  ProfileItem _title(_Json row, {_Json? entry}) {
    final data = _attributes(row);
    final id = row['id'].toString();
    final kind = row['type'] as String? ?? '';
    final title = (data['canonicalTitle'] ?? data['name'] ?? 'Untitled')
        .toString();
    final image = _image(data['posterImage'] ?? data['image']);
    final manga = kind == 'manga';
    return ProfileItem(
      title: title,
      image: image,
      subtitle: [
        if (entry?['status'] != null) entry!['status'].toString(),
        if ((entry?['progress'] as num? ?? 0) > 0)
          '${entry!['progress']} ${manga ? 'chapters' : 'episodes'}',
        if ((entry?['ratingTwenty'] as num? ?? 0) > 0)
          '★ ${entry!['ratingTwenty']} / 20',
      ].join(' · '),
      media: kind == 'anime' || manga
          ? UnifiedMedia(
              id: id,
 origin: MediaRef.tracker('kitsu', id),
              providerId: id,
              title: MediaTitle(english: title),
              cover: image,
              type: manga ? MediaType.MANGA : MediaType.ANIME,
              externalIds: MediaExternalIds(kitsu: id),
            )
          : null,
      url:
          data['slug'] == null ||
              !['anime', 'manga', 'characters', 'people'].contains(kind)
          ? null
          : 'https://kitsu.app/$kind/${Uri.encodeComponent(data['slug'].toString())}',
    );
  }

  Future<ProfilePage> _stats(ProfileSubject subject) async {
    final result = await _get('users/${subject.profile.id}');
    final attributes = _attributes(result['data'] as _Json);
    return ProfilePage(
      items: [
        if (attributes['lifeSpentOnAnime'] case final num minutes)
          ProfileItem(
            title: 'Anime watch time',
            subtitle: '${(minutes / 60).toStringAsFixed(1)} hours',
          ),
        for (final (key, label) in const [
          ('followersCount', 'Followers'),
          ('followingCount', 'Following'),
          ('favoritesCount', 'Favorites'),
          ('ratingsCount', 'Ratings'),
          ('reviewsCount', 'Reviews'),
          ('postsCount', 'Posts'),
          ('commentsCount', 'Comments'),
        ])
          if (attributes[key] case final num count)
            ProfileItem(title: label, subtitle: '$count'),
      ],
    );
  }

  Future<ProfilePage> _feed(
    ProfileSubject subject,
    int page,
    String? filter,
  ) async {
    final group = filter == 'Following' ? 'timeline' : 'user';
    final result = await _get('feeds/$group/${subject.profile.id}', {
      'include': 'actor,subject,subject.user',
      ..._paging(page),
    });
    return ProfilePage(
      actions: [if (subject.isViewer) _composePost(subject)],
      items: [
        for (final event in _values(result['data']))
          if (_included(result, _linked(event, 'subject')) case final post?)
            if (post['type'] == 'posts')
              _post(
                subject,
                result,
                post,
                actor: _included(result, _linked(event, 'actor')),
              )
            else
              ProfileItem(
                title:
                    _attributes(
                      _included(result, _linked(event, 'actor')),
                    )['name']?.toString() ??
                    subject.profile.username,
                subtitle: _date(_attributes(event)['createdAt']),
                body: _activityLabel(_attributes(event)['verb']),
              ),
      ],
      hasNextPage: _next(result),
    );
  }

  ProfileItem _post(
    ProfileSubject subject,
    _Json data,
    _Json post, {
    _Json? actor,
    bool detail = false,
  }) {
    final attrs = _attributes(post);
    final user = _included(data, _linked(post, 'user')) ?? actor;
    final userId = (_linked(post, 'user')?['id'] ?? user?['id'])?.toString();
    final id = post['id'].toString();
    final owned = userId != null && userId == subject.viewerId;
    return ProfileItem(
      title: _attributes(user)['name']?.toString() ?? 'Kitsu post',
      subtitle:
          '${attrs['postLikesCount'] ?? 0} likes · ${attrs['commentsCount'] ?? 0} comments',
      body: attrs['content'] as String?,
      userId: userId,
      image: _image(_attributes(user)['avatar']),
      showSpoiler: attrs['spoiler'] == true || attrs['nsfw'] == true,
      url: 'https://kitsu.app/posts/$id',
      detail: detail ? null : (page) => _postDetail(subject, id, page),
      actions: [
        if (owned) _composePost(subject, post),
        if (owned)
          profileAction(
            ProfileActionKind.delete,
            'Delete post',
            (_) => _write('DELETE', 'posts', id: id),
          ),
      ],
    );
  }

  Future<ProfilePage> _postDetail(
    ProfileSubject subject,
    String id,
    int page,
  ) async {
    final post = page == 1
        ? await _get('posts/$id', {'include': 'user'})
        : null;
    final result = await _get('comments', {
      'filter[postId]': id,
      'include': 'user',
      'sort': 'createdAt',
      ..._paging(page),
    });
    String? likedId;
    if (page == 1 && subject.viewerId != null) {
      final likes = await _get('post-likes', {
        'filter[postId]': id,
        'filter[userId]': subject.viewerId!,
      });
      likedId = _values(likes['data']).firstOrNull?['id']?.toString();
    }
    final like = likedId;
    return ProfilePage(
      actions: [
        if (page == 1 && subject.viewerId != null)
          profileAction(
            like == null ? ProfileActionKind.like : ProfileActionKind.unlike,
            like == null ? 'Like' : 'Unlike',
            (_) => like != null
                ? _write('DELETE', 'post-likes', id: like)
                : _write(
                    'POST',
                    'post-likes',
                    fields: {
                      'relationships': {
                        'user': _relation('users', subject.viewerId!),
                        'post': _relation('posts', id),
                      },
                    },
                  ),
          ),
        if (page == 1 &&
            _attributes(post?['data'] as _Json?)['lockedAt'] == null)
          _commentAction(subject, id),
      ],
      items: [
        if (post != null)
          _post(subject, post, post['data'] as _Json, detail: true),
        for (final comment in _values(result['data']))
          _comment(subject, id, result, comment),
      ],
      hasNextPage: _next(result),
    );
  }

  ProfileItem _comment(
    ProfileSubject subject,
    String post,
    _Json data,
    _Json row,
  ) {
    final user = _included(data, _linked(row, 'user'));
    final userId = _linked(row, 'user')?['id']?.toString();
    final id = row['id'].toString();
    final owned = userId != null && userId == subject.viewerId;
    return ProfileItem(
      title: _attributes(user)['name']?.toString() ?? 'Comment',
      body: _attributes(row)['content'] as String?,
      image: _image(_attributes(user)['avatar']),
      userId: userId,
      actions: [
        _commentAction(subject, post, parent: id),
        if (owned) _commentAction(subject, post, edit: row),
        if (owned)
          profileAction(
            ProfileActionKind.delete,
            'Delete comment',
            (_) => _write('DELETE', 'comments', id: id),
          ),
      ],
    );
  }

  ProfileAction _commentAction(
    ProfileSubject subject,
    String post, {
    String? parent,
    _Json? edit,
  }) => profileAction(
    edit == null ? ProfileActionKind.reply : ProfileActionKind.edit,
    edit == null ? 'Reply' : 'Edit comment',
    (values) => _write(
      edit == null ? 'POST' : 'PATCH',
      'comments',
      id: edit?['id']?.toString(),
      fields: {
        'attributes': {'content': values['content']},
        if (edit == null)
          'relationships': {
            if (subject.viewerId != null)
              'user': _relation('users', subject.viewerId!),
            'post': _relation('posts', post),
            if (parent != null) 'parent': _relation('comments', parent),
          },
      },
    ),
    [
      ProfileField(
        'content',
        'Comment',
        value: _attributes(edit)['content'] as String? ?? '',
        multiline: true,
        required: true,
      ),
    ],
  );

  ProfileAction _composePost(ProfileSubject subject, [_Json? row]) =>
      profileAction(
        row == null ? ProfileActionKind.post : ProfileActionKind.edit,
        row == null ? 'Write post' : 'Edit post',
        (values) => _write(
          row == null ? 'POST' : 'PATCH',
          'posts',
          id: row?['id']?.toString(),
          fields: {
            'attributes': {
              'content': values['content'],
              'spoiler': values['spoiler'] == 'Yes',
            },
            if (row == null)
              'relationships': {
                'user': _relation('users', subject.profile.id),
                'targetUser': _relation('users', subject.profile.id),
              },
          },
        ),
        [
          ProfileField(
            'content',
            'Post',
            value: _attributes(row)['content'] as String? ?? '',
            multiline: true,
            required: true,
          ),
          ProfileField(
            'spoiler',
            'Contains spoilers',
            value: _attributes(row)['spoiler'] == true ? 'Yes' : 'No',
            options: const ['No', 'Yes'],
          ),
        ],
      );
}

_Json _attributes(_Json? resource) =>
    resource?['attributes'] as _Json? ?? const {};
_Json? _linked(_Json source, String key) =>
    source['relationships']?[key]?['data'] as _Json?;
_Json _relation(String type, String id) => {
  'data': {'type': type, 'id': id},
};
List<_Json> _values(dynamic value) =>
    (value as List? ?? []).whereType<_Json>().toList();
_Json? _included(_Json data, _Json? link) => link == null
    ? null
    : _values(data['included'])
          .where(
            (row) => row['id'] == link['id'] && row['type'] == link['type'],
          )
          .firstOrNull;
bool _next(_Json data) => data['links']?['next'] != null;
Map<String, String> _paging(int page) => {
  'page[limit]': '$_pageSize',
  'page[offset]': '${(page - 1) * _pageSize}',
};
String? _image(dynamic value) => value is Map
    ? (value['large'] ?? value['original'] ?? value['medium'] ?? value['small'])
          ?.toString()
    : null;
String? _date(dynamic value) => value is String ? value.split('T').first : null;
String _activityLabel(dynamic verb) => switch (verb) {
  'progressed' => 'Updated their progress',
  'rated' => 'Rated a title',
  'completed' => 'Completed a title',
  _ => 'Updated their library',
};
