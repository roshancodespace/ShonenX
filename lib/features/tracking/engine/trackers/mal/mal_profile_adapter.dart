import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/features/tracking/domain/models/profile_content.dart';
import 'package:shonenx/features/tracking/engine/profile/library_profile_adapter.dart';
import 'package:shonenx/shared/models/unified_media.dart';

class MalProfileAdapter extends LibraryProfileAdapter {
  MalProfileAdapter(super.tracker, this._http, this._token);

  final HTTP _http;
  final Future<String?> Function() _token;

  @override
  Set<ProfileSection> sections(ProfileSubject subject) => {
    ...super.sections(subject),
    if (subject.isViewer) ProfileSection.activity,
  };

  @override
  List<String> filters(ProfileSection section, ProfileSubject subject) =>
      section == ProfileSection.activity || section == ProfileSection.lists
      ? const ['Anime', 'Manga']
      : const [];

  @override
  Future<ProfilePage> load(
    ProfileSubject subject,
    ProfileSection section, {
    required int page,
    String? filter,
    String query = '',
  }) async {
    final token = await _token();
    if (token == null) {
      throw const FormatException(
        'Reconnect MyAnimeList in Tracking settings.',
      );
    }
    final manga = filter == 'Manga';
    final path = manga ? 'mangalist' : 'animelist';
    final progress = manga ? 'num_chapters_read' : 'num_episodes_watched';
    final res = await _http.get(
      'https://api.myanimelist.net/v2/users/@me/$path',
      headers: {'Authorization': 'Bearer $token'},
      queryParameters: {
        'fields': 'list_status,media_type',
        'sort': section == ProfileSection.activity
            ? 'list_updated_at'
            : 'list_title',
        'limit': '24',
        'offset': '${(page - 1) * 24}',
      },
    );
    final data = res.json as Map;
    return ProfilePage(
      items: [
        for (final entry in (data['data'] as List? ?? []).whereType<Map>())
          if (entry['node'] is Map)
            _mediaItem(
              entry,
              progress,
              manga,
              section == ProfileSection.activity,
            ),
      ],
      hasNextPage: data['paging']?['next'] != null,
    );
  }

  ProfileItem _mediaItem(Map entry, String progress, bool manga, bool recent) {
    final node = entry['node'] as Map;
    final status = entry['list_status'] as Map? ?? const {};
    final id = node['id'].toString();
    final title = node['title'] as String? ?? 'Untitled';
    final cover =
        (node['main_picture']?['large'] ?? node['main_picture']?['medium'])
            as String?;
    final updated = DateTime.tryParse(status['updated_at']?.toString() ?? '')
        ?.toLocal();
    final details = [
      if (status['status'] is String)
        (status['status'] as String).replaceAll('_', ' '),
      if ((status[progress] as num? ?? 0) > 0)
        '${status[progress]} ${manga ? 'chapters' : 'episodes'}',
      if ((status['score'] as num? ?? 0) > 0) '★ ${status['score']}',
      if (recent && updated != null)
        '${updated.day}/${updated.month}/${updated.year}',
    ];
    return ProfileItem(
      title: title,
      image: cover,
      subtitle: details.join(' · '),
      media: UnifiedMedia(
        id: id,
        origin: MediaRef.tracker('myanimelist', id),
        providerId: id,
        type:
            manga && const {'novel', 'light_novel'}.contains(node['media_type'])
            ? MediaType.NOVEL
            : manga
            ? MediaType.MANGA
            : MediaType.ANIME,
        title: MediaTitle(english: title),
        cover: cover,
        externalIds: MediaExternalIds(mal: id),
      ),
    );
  }
}
