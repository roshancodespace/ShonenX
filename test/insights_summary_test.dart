import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/insights/activity_session.dart';
import 'package:shonenx/features/insights/insights_sample.dart';
import 'package:shonenx/features/insights/insights_summary.dart';

ActivitySession row({
  required String day,
  required String session,
  String type = 'anime',
  String title = 'a',
  int minutes = 10,
  bool complete = false,
}) => ActivitySession()
  ..key = '$session/$day'
  ..sessionId = session
  ..mediaKey = title
  ..mediaType = type
  ..title = title
  ..localDay = day
  ..itemNumber = 1
  ..startedAt = DateTime.parse('${day}T21:00:00')
  ..endedAt = DateTime.parse('${day}T21:00:00').add(Duration(minutes: minutes))
  ..activeDurationMs = minutes * 60000
  ..completed = complete;

void main() {
  test(
    'title identity uses verified IDs without collapsing episode progress',
    () {
      final sessions = [
        row(day: '2026-12-01', session: 'a', title: 'source-a', complete: true)
          ..externalIdsJson = '{"anilist":"42","mal":"11"}',
        row(day: '2026-12-02', session: 'b', title: 'source-b', complete: true)
          ..externalIdsJson = '{"mal":"11"}',
        row(day: '2026-12-03', session: 'c', title: 'source-c')
          ..externalIdsJson = '{"anilist":"99"}',
      ];
      InsightsSummary summarize() => InsightsSummary(
        period: InsightsPeriod.at(InsightsRange.month, DateTime(2026, 12, 28)),
        media: InsightsMedia.all,
        sessions: sessions,
      );
      expect(summarize().uniqueTitles, 2);
      expect(summarize().episodes, 2);
      sessions.last.externalIdsJson = '{"anilist":"99","mal":"11"}';
      expect(summarize().uniqueTitles, 3);
    },
  );

  test('range aggregation uses stored days and deduplicates completions by session', () {
    final summary = InsightsSummary(
      period: InsightsPeriod.at(InsightsRange.month, DateTime(2026, 12, 28)),
      media: InsightsMedia.all,
      sessions: [
        row(day: '2026-11-30', session: 'old', complete: true),
        row(day: '2026-12-01', session: 'new', complete: true),
        row(day: '2026-12-02', session: 'new', complete: true),
        row(
          day: '2026-12-03',
          session: 'manga',
          type: 'manga',
          title: 'b',
          complete: true,
        ),
        row(day: '2026-12-05', session: 'later', minutes: 2),
      ],
    );
    expect(summary.durationMs, 32 * 60000);
    expect(summary.previousMs, 10 * 60000);
    expect(summary.episodes, 1);
    expect(summary.chapters, 1);
    expect(summary.uniqueTitles, 2);
    expect(summary.revisitedTitles, 1);
    expect(summary.longestStreak, 3);
    expect(summary.daily.length, 4);
    expect(summary.chart(DateTime(2026, 12, 28)).length, 28);
  });

  test('current period compares only elapsed days of previous period', () {
    final summary = InsightsSummary(
      period: InsightsPeriod.at(InsightsRange.month, DateTime(2026, 12, 2)),
      media: InsightsMedia.all,
      asOf: DateTime(2026, 12, 2),
      sessions: [
        row(day: '2026-11-02', session: 'old'),
        row(day: '2026-11-03', session: 'too-late'),
        row(day: '2026-12-02', session: 'current'),
      ],
    );
    expect(summary.previousMs, 10 * 60000);
  });

  test('calendar periods, media filters and sample scenes', () {
    final week = InsightsPeriod.at(InsightsRange.week, DateTime(2027, 1, 1));
    expect(week.start, DateTime.utc(2026, 12, 28));
    expect(week.end, DateTime.utc(2027, 1, 4));
    final summary = InsightsSummary(
      period: InsightsPeriod.at(InsightsRange.month, insightsSampleDate),
      media: InsightsMedia.manga,
      sessions: sampleInsightsSessions(),
    );
    expect(summary.watchingMs, 0);
    expect(summary.readingMs, greaterThan(0));
    expect(summary.episodes, 0);
    expect(
      summary.favoriteTitles.every((t) => t.session.mediaType == 'manga'),
      isTrue,
    );
    final weekly = InsightsSummary(
      period: InsightsPeriod.at(
        InsightsRange.week,
        insightsSampleDate,
        offset: -1,
      ),
      media: InsightsMedia.all,
      sessions: sampleInsightsSessions(),
    );
    expect(wrapScenes(weekly), [
      WrapScene.opening,
      WrapScene.time,
      WrapScene.rhythm,
      WrapScene.closing,
      WrapScene.finale,
    ]);
    final year = InsightsSummary(
      period: InsightsPeriod.at(InsightsRange.year, insightsSampleDate),
      media: InsightsMedia.all,
      sessions: sampleInsightsSessions(),
    );
    expect(wrapScenes(year), WrapScene.values);
    expect(wrapScenes(year).fold(0, (sum, scene) => sum + scene.seconds), 90);
    final empty = InsightsSummary(
      period: week,
      media: InsightsMedia.all,
      sessions: [],
    );
    expect(wrapScenes(empty), [WrapScene.finale]);
  });
}
