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
    expect(media.cover, 'https://example.org/480.webp');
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
