import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_status.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_profile.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/trackers/mangabaka/mangabaka_metadata.dart';
import 'package:shonenx/features/tracking/engine/trackers/mangabaka/mangabaka_tracker.dart';
import 'package:shonenx/features/tracking/presentation/widgets/profile/tracker_profile_capabilities.dart';
import 'package:shonenx/shared/models/unified_media.dart';

void main() {
  test('MangaBaka metadata preserves source IDs and chapter counts', () {
    final media = mangaBakaMedia({
      'id': 1995,
      'type': 'manga',
      'original_language': 'ja',
      'titles': [
        {'language': 'en', 'title': 'Frieren', 'is_primary': true},
        {
          'language': 'ja-Latn',
          'title': 'Sousou no Frieren',
          'is_primary': true,
        },
      ],
      'cover': {'url_template': 'https://example.org/{width}.{format}'},
      'source': {
        'anilist': {'id': 118586},
        'my_anime_list': {'id': 126287},
      },
      'rating': 87.0,
      'total_chapters': 147,
      'content_rating': 'safe',
    });
    expect(media.type, MediaType.MANGA);
    expect(media.externalIds.get('mangabaka'), '1995');
    expect(media.externalIds.anilist, '118586');
    expect(media.externalIds.mal, '126287');
    expect(media.title.romaji, 'Sousou no Frieren');
    expect(media.cover, 'https://example.org/480.jpg');
    expect(media.chapters, 147);
    expect(media.score, 8.7);
  });

  test('list rating and fractional chapter progress are normalized', () {
    final entry = MangaBakaTracker.listItem({
      'series_id': 1995,
      'state': 'rereading',
      'rating': 85,
      'progress_chapter': 12.5,
    });
    expect(entry.id, '1995');
    expect(entry.status, TrackedStatus.watching);
    expect(entry.progress, 12.5);
    expect(entry.score, 8.5);
    expect(MangaBakaTracker.statusFor('considering'), TrackedStatus.planning);
  });

  test('library query uses API state filters and pagination', () {
    final uri = MangaBakaTracker.libraryUri(
      page: 2,
      status: TrackedStatus.watching,
    );
    expect(uri.path, '/v2/my/library');
    expect(uri.queryParameters['page'], '2');
    expect(uri.queryParameters['limit'], '50');
    expect(uri.queryParametersAll['state'], ['reading', 'rereading']);
    expect(uri.queryParameters['type_not'], 'novel');
    expect(uri.queryParameters['schema'], 'full');
  });

  test('library decodes the v2 entry and series envelope', () {
    final entries = MangaBakaTracker.decodeLibraryEntries({
      'data': [
        {
          'entry': {
            'id': 42,
            'series_id': 1995,
            'state': 'reading',
            'progress_chapter': 12.5,
            'rating': 80,
          },
          'lists': [],
          'series': {
            'id': 1995,
            'type': 'manga',
            'titles': [
              {'language': 'en', 'title': 'Test manga'},
            ],
            'content_rating': 'safe',
            'total_chapters': 24,
            'published': {'start_date': '2021-01-01'},
          },
        },
      ],
    });
    final entry = entries.single;
    expect(entry.providerId, '1995');
    expect(entry.title, 'Test manga');
    expect(entry.type, MediaType.MANGA.id);
    expect(entry.status, TrackedStatus.watching.id);
    expect(entry.episodes, 24);
    expect(entry.episodesWatched, 12);
    expect(entry.score, 8);
    expect(entry.isAdult, false);
    expect(entry.year, 2021);
    expect(MangaBakaTracker.decodeLibraryEntries({'data': []}), isEmpty);
    expect(
      () => MangaBakaTracker.decodeLibraryEntries({'data': null}),
      throwsFormatException,
    );
  });

  test('MangaBaka profile has no anime stats tab', () {
    final caps = TrackerProfileCapabilities.forType(TrackerType.mangabaka);
    const profile = TrackerProfile(
      id: '1',
      username: 'reader',
      mangaCount: 12,
      chaptersRead: 42,
    );
    expect(caps.hasSecondaryMedia(profile), isFalse);
    expect(caps.buildPrimaryStats(profile).map((s) => s.label), [
      'Manga',
      'Chapters',
    ]);
  });
}
