import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/features/tracking/domain/models/profile_content.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/features/tracking/engine/profile/profile_adapter.dart';
import 'package:shonenx/shared/models/unified_media.dart';

part 'anilist_profile_activity.dart';
part 'anilist_profile_media.dart';
part 'anilist_profile_community.dart';

const _userFields = 'id name avatar { large } siteUrl isFollowing isFollower';
const _mediaFields =
    'id idMal type format isAdult title { userPreferred } coverImage { large } siteUrl';
const _pageSize = 20;

typedef _Json = Map<String, dynamic>;

class AnilistProfileAdapter extends ProfileAdapter
    with _AnilistActivity, _AnilistMedia, _AnilistCommunity
    implements _AnilistProfileApi {
  AnilistProfileAdapter(this._http, this._token);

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
    ProfileSection.reviews,
    ProfileSection.discussions,
    ProfileSection.messages,
    if (subject.isViewer) ProfileSection.notifications,
  };

  @override
  List<String> filters(ProfileSection section, ProfileSubject subject) =>
      switch (section) {
        ProfileSection.activity => [
          'All activity',
          'Posts',
          'Anime updates',
          'Manga updates',
          if (subject.isViewer) 'Following',
        ],
        ProfileSection.people => [
          'Following',
          'Followers',
          if (subject.isViewer) 'Mutuals',
          'Search',
        ],
        ProfileSection.lists => ['Anime', 'Manga'],
        ProfileSection.favorites => [
          'Anime',
          'Manga',
          'Characters',
          'Staff',
          'Studios',
        ],
        ProfileSection.stats => ['Anime', 'Manga'],
        ProfileSection.discussions => [
          'Threads',
          'Comments',
          if (subject.isViewer) 'Subscribed',
        ],
        _ => const [],
      };

  @override
  ({String label, String? filter})? search(
    ProfileSection section,
    ProfileSubject subject,
  ) => switch (section) {
    ProfileSection.lists => (label: 'Find a title in this list', filter: null),
    ProfileSection.favorites when subject.isViewer => (
      label: 'Find favorites to add',
      filter: null,
    ),
    _ => super.search(section, subject),
  };

  @override
  Future<_Json> _request(String query, [_Json variables = const {}]) async {
    final token = await _token();
    final response = await _http.post(
      'https://graphql.anilist.co',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: {'query': query, 'variables': variables},
      suppressLogs: true,
    );
    if (response.statusCode == 429) {
      throw const FormatException(
        'AniList is rate limiting requests. Try again shortly.',
      );
    }
    if (response.statusCode == 401) {
      throw const FormatException('Reconnect AniList in Tracking settings.');
    }
    final body = response.json as _Json;
    final errors = body['errors'] as List?;
    if (errors != null && errors.isNotEmpty) {
      throw FormatException(
        errors.first['message']?.toString() ?? 'AniList request failed.',
      );
    }
    return body['data'] as _Json;
  }

  @override
  Future<TrackerProfile> loadPerson(String id) async {
    final numericId = int.tryParse(id);
    final data = await _request(
      'query(\$id:Int,\$name:String){User(id:\$id,name:\$name){'
      '$_userFields about bannerImage}}',
      {if (numericId != null) 'id': numericId else 'name': id},
    );
    final user = data['User'] as _Json;
    return TrackerProfile(
      id: '${user['id']}',
      username: user['name'] as String,
      avatarUrl: user['avatar']?['large'] as String?,
      bannerUrl: user['bannerImage'] as String?,
      bio: user['about'] as String?,
      profileUrl: user['siteUrl'] as String?,
    );
  }

  @override
  Future<List<ProfileAction>> headerActions(ProfileSubject subject) async {
    if (subject.isViewer) return [await _settingsAction(subject)];
    final data = await _request(
      r'query($id:Int!){User(id:$id){id isFollowing isFollower isBlocked}}',
      {'id': int.parse(subject.profile.id)},
    );
    final user = data['User'] as _Json;
    return [if (user['isBlocked'] != true) _followAction(user)];
  }

  ProfileAction _followAction(_Json user) {
    final following = user['isFollowing'] == true;
    final mutual = following && user['isFollower'] == true;
    final label = following
        ? (mutual ? 'Unfollow mutual' : 'Unfollow')
        : (user['isFollower'] == true ? 'Follow back' : 'Follow');
    return profileAction(
      following ? ProfileActionKind.unfollow : ProfileActionKind.follow,
      label,
      (_) => _request(
        r'mutation($id:Int!){ToggleFollow(userId:$id){id isFollowing}}',
        {'id': user['id']},
      ),
    );
  }

  @override
  Future<ProfilePage> load(
    ProfileSubject subject,
    ProfileSection section, {
    required int page,
    String? filter,
    String query = '',
  }) => switch (section) {
    ProfileSection.activity ||
    ProfileSection.messages => loadActivities(subject, section, page, filter),
    ProfileSection.lists => loadLists(subject, page, filter, query),
    ProfileSection.favorites => loadFavorites(subject, page, filter, query),
    ProfileSection.stats => loadStats(subject, filter),
    ProfileSection.people => loadPeople(subject, page, filter, query),
    ProfileSection.notifications => loadNotifications(subject, page),
    ProfileSection.reviews => loadReviews(subject, page),
    ProfileSection.discussions => loadDiscussions(subject, page, filter),
    _ => Future.value(const ProfilePage()),
  };

  Future<ProfilePage> loadPeople(
    ProfileSubject subject,
    int page,
    String? filter,
    String query,
  ) async {
    final mode = filter ?? 'Following';
    final search = mode == 'Search';
    if (search && query.isEmpty) return const ProfilePage();
    final field = search
        ? 'users'
        : (mode == 'Followers' ? 'followers' : 'following');
    final data = await _request(
      'query(\$page:Int!,${search ? r'$search:String!' : r'$id:Int!'}){'
      'Page(page:\$page,perPage:$_pageSize){pageInfo{hasNextPage}'
      '$field(${search ? r'search:$search' : r'userId:$id'}){$_userFields}}}',
      {
        'page': page,
        if (search) 'search': query else 'id': int.parse(subject.profile.id),
      },
    );
    final result = data['Page'] as _Json;
    return ProfilePage(
      items: [
        for (final user in _maps(result[field]))
          if (mode != 'Mutuals' || user['isFollower'] == true)
            ProfileItem(
              title: user['name'] as String,
              subtitle: user['isFollower'] == true
                  ? (user['isFollowing'] == true ? 'Mutual' : 'Follows you')
                  : null,
              userId: '${user['id']}',
              image: user['avatar']?['large'] as String?,
              url: user['siteUrl'] as String?,
              actions: [
                if (user['id'].toString() != subject.viewerId)
                  _followAction(user),
              ],
            ),
      ],
      hasNextPage: result['pageInfo']['hasNextPage'] == true,
    );
  }
}

abstract interface class _AnilistProfileApi {
  Future<_Json> _request(String query, [_Json variables = const {}]);
}

List<_Json> _maps(dynamic value) =>
    value is List ? value.whereType<_Json>().toList() : const [];

UnifiedMedia? _media(dynamic value) {
  if (value is! _Json || value['id'] == null) return null;
  final id = value['id'].toString();
  return UnifiedMedia(
    id: id,
    origin: MediaRef.tracker('anilist', id),
    providerId: id,
    externalIds: MediaExternalIds(anilist: id, mal: value['idMal']?.toString()),
    type: value['format'] == 'NOVEL'
        ? MediaType.NOVEL
        : value['type'] == 'MANGA'
        ? MediaType.MANGA
        : MediaType.ANIME,
    title: MediaTitle(english: value['title']?['userPreferred'] as String?),
    cover: value['coverImage']?['large'] as String?,
    format: value['format'] as String?,
    isAdult: value['isAdult'] as bool?,
  );
}

String _date(dynamic seconds) {
  if (seconds is! int || seconds == 0) return '';
  final date = DateTime.fromMillisecondsSinceEpoch(seconds * 1000).toLocal();
  return '${date.day}/${date.month}/${date.year}';
}

String _label(dynamic raw) {
  final words = (raw?.toString() ?? '').toLowerCase().split('_');
  return words
      .map(
        (word) => word.isEmpty
            ? word
            : '${word[0].toUpperCase()}${word.substring(1)}',
      )
      .join(' ');
}
