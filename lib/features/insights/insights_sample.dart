import 'activity_session.dart';

final insightsSampleDate = DateTime(2026, 12, 28);

List<ActivitySession> sampleInsightsSessions() {
  const titles = [
    (title: 'Paper Moons', type: 'anime', genres: ['Adventure', 'Fantasy']),
    (
      title: 'After the Rain',
      type: 'manga',
      genres: ['Slice of life', 'Drama'],
    ),
    (title: 'The Glass Compass', type: 'anime', genres: ['Mystery', 'Fantasy']),
    (title: 'Letters from Saturn', type: 'novel', genres: ['Sci-fi', 'Drama']),
    (title: 'Blue Hour', type: 'movie', genres: ['Drama']),
  ];
  final rows = <ActivitySession>[];
  for (var i = 0; i < 150; i++) {
    if (i % 9 == 6 || i % 9 == 7) continue;
    final day = insightsSampleDate.subtract(Duration(days: i));
    for (var j = 0; j < (i % 3) + 1; j++) {
      final index = (i + j * 2) % titles.length;
      final title = titles[index];
      final minutes = 18 + (i * 13 + j * 7) % 75;
      final start = DateTime(day.year, day.month, day.day, 18 + j, i % 12);
      rows.add(
        ActivitySession()
          ..key = 'sample-$i-$j'
          ..sessionId = 'sample-$i-$j'
          ..mediaKey = 'sample-$index'
          ..mediaType = title.type
          ..title = title.title
          ..genres = title.genres
          ..season = title.type == 'anime' ? 1 : null
          ..itemNumber = title.type == 'movie'
              ? null
              : ((i + j) % 12 + 1).toDouble()
          ..localDay =
              '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}'
          ..startedAt = start
          ..endedAt = start.add(Duration(minutes: minutes))
          ..activeDurationMs = minutes * 60000
          ..contentConsumedMs = title.type == 'anime' || title.type == 'movie'
              ? minutes * 60000
              : 0
          ..pagesRead = title.type == 'manga' ? 24 : 0
          ..completed = i % 4 != 0,
      );
    }
  }
  return rows;
}
