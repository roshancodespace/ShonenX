import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/features/discovery/domain/models/search_filter_options.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_category.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_filter_options.dart';
import 'package:shonenx/features/tracking/engine/base_tracker.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/source_engine/models/paginated_result.dart';

const mangaBakaApi = 'https://api.mangabaka.org';

UnifiedMedia mangaBakaMedia(Map data) {
  final id = data['id'].toString();
  final titles = (data['titles'] as List? ?? []).whereType<Map>().toList();
  String? titleFor(String? language) {
    final matching = titles.where((t) => t['language'] == language);
    return (matching.where((t) => t['is_primary'] == true).firstOrNull ??
            matching.firstOrNull)?['title']
        as String?;
  }

  final native = data['original_language'] as String?;
  final source = data['source'] as Map? ?? {};
  final tags = (data['tags'] as List? ?? []).whereType<Map>();
  final cover = data['cover']?['url_template'] as String?;
  return UnifiedMedia(
    id: id,
 origin: MediaRef.tracker('mangabaka', id),
    providerId: id,
    type: MediaType.MANGA,
    title: MediaTitle(
      english: titleFor('en') ?? (titles.firstOrNull?['title'] as String?),
      romaji: titleFor('$native-Latn'),
      native: titleFor(native),
    ),
    url: data['canonical_url'] as String?,
    externalIds: MediaExternalIds(
      anilist: source['anilist']?['id']?.toString(),
      mal: source['my_anime_list']?['id']?.toString(),
      kitsu: source['kitsu']?['id']?.toString(),
      extra: {'mangabaka': id},
    ),
    cover: cover?.replaceAll('{width}', '480').replaceAll('{format}', 'jpg'),
    description: data['description'] as String?,
    format: data['type']?.toString().toUpperCase(),
    score: (data['rating'] as num?)?.toDouble() == null
        ? null
        : (data['rating'] as num) / 10,
    status: switch (data['status']) {
      'releasing' => 'Ongoing',
      'completed' => 'Completed',
      'upcoming' => 'Upcoming',
      'hiatus' => 'Hiatus',
      'cancelled' => 'Cancelled',
      _ => null,
    },
    chapters: (data['total_chapters'] as num?)?.toInt(),
    volumes: (data['final_volume'] as num?)?.toInt(),
    year: int.tryParse(
      data['published']?['start_date']?.toString().split('-').first ?? '',
    ),
    isAdult:
        data['content_rating'] == 'erotica' ||
        data['content_rating'] == 'pornographic',
    genres: [
      for (final tag in tags)
        if (tag['is_genre'] == true) tag['name'].toString(),
    ],
    tags: [
      for (final tag in tags)
        if (tag['is_genre'] != true && tag['is_spoiler'] != true)
          MediaTag(
            id: tag['id'].toString(),
            name: tag['name'].toString(),
            category: 'Tag',
          ),
    ],
    synonyms: titles
        .map((t) => t['title'])
        .whereType<String>()
        .toSet()
        .toList(),
  );
}

mixin MangaBakaMetadata on BaseTracker {
  HTTP get http;

  List<TrackerCategory> get supportedCategories => const [
    TrackerCategory.trending,
    TrackerCategory.popular,
    TrackerCategory.topRated,
    TrackerCategory.upcoming,
    TrackerCategory.recentlyUpdated,
  ];

  Future<PaginatedResult<UnifiedMedia>> _catalog(
    Map<String, String> params,
    MediaType type,
    int page,
    AdultContentMode adultMode,
    Duration? cacheDuration,
  ) async {
    if (type != MediaType.MANGA)
      return PaginatedResult(items: [], hasNextPage: false);
    final url = Uri.parse('$mangaBakaApi/v2/series/search').replace(
      queryParameters: <String, dynamic>{
        'limit': '50',
        'page': '$page',
        'type_not': 'novel',
        if (adultMode == AdultContentMode.safe) 'content_rating': 'safe',
        if (adultMode == AdultContentMode.adultOnly)
          'content_rating': ['erotica', 'pornographic'],
        ...params,
      },
    );
    final res = await http.get(
      url.toString(),
      cacheDuration: cacheDuration ?? const Duration(minutes: 30),
    );
    final body = res.json as Map;
    return PaginatedResult(
      items: (body['data'] as List)
          .whereType<Map>()
          .where((m) => m['state'] == 'active')
          .map(mangaBakaMedia)
          .where((m) => adultMode.allows(m.isAdult))
          .toList(),
      hasNextPage: body['pagination']?['next'] != null,
    );
  }

  Future<PaginatedResult<UnifiedMedia>> getCategoryItems(
    TrackerCategory category, {
    int page = 1,
    MediaType type = MediaType.ANIME,
    Duration? cacheDuration,
    AdultContentMode adultMode = AdultContentMode.safe,
  }) => _catalog(
    {
      'sort_by': switch (category) {
        TrackerCategory.trending => 'trending_7d',
        TrackerCategory.topRated => 'score_desc',
        TrackerCategory.recentlyUpdated => 'latest',
        _ => 'popularity_desc',
      },
      if (category == TrackerCategory.upcoming) 'status': 'upcoming',
    },
    type,
    page,
    adultMode,
    cacheDuration,
  );

  Future<PaginatedResult<UnifiedMedia>> getTrending({
    int page = 1,
    MediaType type = MediaType.ANIME,
    Duration? cacheDuration,
    AdultContentMode adultMode = AdultContentMode.safe,
  }) => getCategoryItems(
    TrackerCategory.trending,
    page: page,
    type: type,
    cacheDuration: cacheDuration,
    adultMode: adultMode,
  );

  Future<PaginatedResult<UnifiedMedia>> search(
    String query, {
    int page = 1,
    required MediaType type,
    List<String>? genres,
    List<String>? tags,
    SearchSort sort = SearchSort.popularity,
    SearchStatusFilter status = SearchStatusFilter.all,
    SearchFormatFilter format = SearchFormatFilter.all,
    Duration? cacheDuration,
    AdultContentMode adultMode = AdultContentMode.safe,
  }) => _catalog(
    {
      if (query.trim().isNotEmpty) 'q': query.trim(),
      'sort_by': switch (sort) {
        SearchSort.score => 'score_desc',
        SearchSort.newest => 'published_start_date_desc',
        SearchSort.oldest => 'published_start_date_asc',
        _ => query.trim().isEmpty ? 'popularity_desc' : 'relevance_desc',
      },
      if (status != SearchStatusFilter.all)
        'status': switch (status) {
          SearchStatusFilter.releasing => 'releasing',
          SearchStatusFilter.finished => 'completed',
          SearchStatusFilter.notYetReleased => 'upcoming',
          _ => 'unknown',
        },
    },
    type,
    page,
    adultMode,
    cacheDuration,
  );

  Future<UnifiedMedia> getDetails(String providerId, MediaType type) async {
    if (type != MediaType.MANGA)
      throw UnsupportedError('MangaBaka supports manga only.');
    var id = int.parse(providerId);
    final seen = <int>{};
    while (seen.add(id)) {
      final response = await http.get(
        '$mangaBakaApi/v2/series/$id',
        queryParameters: {'schema': 'full'},
        cacheDuration: const Duration(days: 1),
      );
      final data = (response.json as Map)['data'] as Map;
      if (data['state'] == 'active') return mangaBakaMedia(data);
      if (data['state'] != 'merged' || data['merged_with'] is! int) break;
      id = data['merged_with'] as int;
    }
    throw const TrackerItemNotFoundException();
  }

  Future<TrackerFilterOptions> fetchFilterOptions([MediaType? type]) async =>
      const TrackerFilterOptions(
        sorts: [
          SearchSort.popularity,
          SearchSort.score,
          SearchSort.newest,
          SearchSort.oldest,
        ],
        formats: [],
      );
  Future<List<String>> fetchGenres() async => [];
  Future<List<String>> fetchTags() async => [];

  Future<PaginatedResult<MediaCharacter>> getCharacters(
    String providerId, {
    int page = 1,
    int perPage = 25,
    MediaType type = MediaType.ANIME,
  }) async => PaginatedResult(items: [], hasNextPage: false);
  Future<MediaCharacter?> getCharacterDetails(String characterId) async => null;
}
