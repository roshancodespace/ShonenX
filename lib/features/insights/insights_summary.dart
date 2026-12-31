import 'package:intl/intl.dart';

import 'activity_session.dart';
import 'activity_identity.dart';

enum InsightsRange {
  week('Week'),
  month('Month'),
  year('Year'),
  all('All time');

  const InsightsRange(this.label);
  final String label;
}

enum InsightsMedia {
  all('All media'),
  anime('Anime'),
  movie('Movies'),
  tv('TV'),
  manga('Manga'),
  novel('Novels'),
  video('Other video');

  const InsightsMedia(this.label);
  final String label;

  bool matches(ActivitySession session) =>
      this == all ||
      name == session.mediaType ||
      (this == video && !values.any((type) => type.name == session.mediaType));
}

DateTime activityDay(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day);

DateTime sessionDay(ActivitySession session) =>
    activityDay(DateTime.parse(session.localDay));

String activityDuration(int ms) {
  final duration = Duration(milliseconds: ms);
  if (duration.inMinutes == 0) return '${duration.inSeconds}s';
  if (duration.inHours == 0) return '${duration.inMinutes}m';
  return '${duration.inHours}h ${duration.inMinutes % 60}m';
}

class InsightsPeriod {
  const InsightsPeriod(this.range, this.start, this.end);

  factory InsightsPeriod.at(
    InsightsRange range,
    DateTime date, {
    int offset = 0,
  }) {
    final day = activityDay(date);
    return switch (range) {
      InsightsRange.week => InsightsPeriod(
        range,
        day.add(Duration(days: 1 - day.weekday + offset * 7)),
        day.add(Duration(days: 8 - day.weekday + offset * 7)),
      ),
      InsightsRange.month => InsightsPeriod(
        range,
        DateTime.utc(day.year, day.month + offset),
        DateTime.utc(day.year, day.month + offset + 1),
      ),
      InsightsRange.year => InsightsPeriod(
        range,
        DateTime.utc(day.year + offset),
        DateTime.utc(day.year + offset + 1),
      ),
      InsightsRange.all => const InsightsPeriod(InsightsRange.all, null, null),
    };
  }

  final InsightsRange range;
  final DateTime? start;
  final DateTime? end;

  bool contains(DateTime day) =>
      (start == null || !day.isBefore(start!)) &&
      (end == null || day.isBefore(end!));

  InsightsPeriod? get previous => start == null
      ? null
      : InsightsPeriod.at(range, start!.subtract(const Duration(days: 1)));

  String get label => switch (range) {
    InsightsRange.week =>
      '${DateFormat.MMMd().format(start!)} – '
          '${DateFormat.yMMMd().format(end!.subtract(const Duration(days: 1)))}',
    InsightsRange.month => DateFormat.yMMMM().format(start!),
    InsightsRange.year => '${start!.year}',
    InsightsRange.all => 'All time',
  };
}

class InsightTitle {
  const InsightTitle(this.session, this.durationMs);
  final ActivitySession session;
  final int durationMs;
}

typedef InsightAmount = ({String label, int durationMs});
typedef ActivityBucket = ({DateTime day, int durationMs});

class InsightsSummary {
  InsightsSummary({
    required this.period,
    required this.media,
    required List<ActivitySession> sessions,
    DateTime? asOf,
  }) {
    final source =
        sessions
            .where(
              (s) =>
                  media.matches(s) &&
                  (s.activeDurationMs > 0 || s.completed || s.pagesRead > 0),
            )
            .toList()
          ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    final identities = activityTitleKeys(source);
    final titles = <(String, String), InsightTitle>{};
    final genres = <String, int>{};
    final completed = <(String, String, int?, Object?, String)>{};
    final seenItems = <(String, String, int?, Object?), String>{};
    final repeated = <(String, String)>{};
    final starts = <String>{};
    final previousPeriod = period.previous;
    final partial =
        asOf != null &&
        period.start != null &&
        period.end != null &&
        activityDay(asOf)
            .isBefore(period.end!.subtract(const Duration(days: 1)));
    final comparisonEnd = partial && previousPeriod != null
        ? previousPeriod.start!.add(
            Duration(
              days: activityDay(asOf).difference(period.start!).inDays + 1,
            ),
          )
        : null;
    for (final row in source) {
      final day = sessionDay(row);
      final inRange = period.contains(day);
      final firstSegment = starts.add(row.sessionId);
      final item = (
        row.mediaType,
        row.mediaKey,
        row.season,
        row.itemNumber ?? row.itemId,
      );
      final title = identities[(row.mediaType, row.mediaKey)]!;
      if (row.completed) {
        final previous = seenItems[item];
        if (inRange && previous != null && previous != row.sessionId) {
          repeated.add(title);
        }
        seenItems[item] = row.sessionId;
      }
      if (!inRange) {
        if ((previousPeriod?.contains(day) ?? false) &&
            (comparisonEnd == null || day.isBefore(comparisonEnd))) {
          previousMs += row.activeDurationMs;
        }
        continue;
      }
      durationMs += row.activeDurationMs;
      final reading = row.mediaType == 'manga' || row.mediaType == 'novel';
      if (reading) {
        readingMs += row.activeDurationMs;
      } else {
        watchingMs += row.activeDurationMs;
      }
      final type =
          InsightsMedia.values
              .where((type) => type != InsightsMedia.all && type.matches(row))
              .firstOrNull ??
          InsightsMedia.video;
      breakdown[type] = (breakdown[type] ?? 0) + row.activeDurationMs;
      if (row.activeDurationMs > 0) {
        daily[day] = (daily[day] ?? 0) + row.activeDurationMs;
        if (firstSegment) {
          final hour = row.startedAt.toLocal().hour;
          startsByTime[hour ~/ 6]++;
        }
      }
      titles[title] = InsightTitle(
        row,
        (titles[title]?.durationMs ?? 0) + row.activeDurationMs,
      );
      for (final genre in row.genres.toSet()) {
        if (genre.trim().isNotEmpty) {
          genres[genre] = (genres[genre] ?? 0) + row.activeDurationMs;
        }
      }
      if (row.completed &&
          completed.add((item.$1, item.$2, item.$3, item.$4, row.sessionId))) {
        if (reading) {
          chapters++;
        } else if (row.mediaType == 'movie') {
          movies++;
        } else {
          episodes++;
        }
      }
    }
    favoriteTitles = titles.values.toList()
      ..sort((a, b) => b.durationMs.compareTo(a.durationMs));
    favoriteGenres =
        genres.entries
            .where((e) => e.value > 0)
            .map((e) => (label: e.key, durationMs: e.value))
            .toList()
          ..sort((a, b) => b.durationMs.compareTo(a.durationMs));
    revisitedTitles = repeated.length;
    final days = daily.keys.toList()..sort();
    var streak = 0;
    DateTime? previousDay;
    for (final day in days) {
      streak = previousDay != null && day.difference(previousDay).inDays == 1
          ? streak + 1
          : 1;
      if (streak > longestStreak) longestStreak = streak;
      if (mostActiveDay == null || daily[day]! > daily[mostActiveDay]!) {
        mostActiveDay = day;
      }
      previousDay = day;
    }
  }

  final InsightsPeriod period;
  final InsightsMedia media;
  int durationMs = 0;
  int previousMs = 0;
  int watchingMs = 0;
  int readingMs = 0;
  int episodes = 0;
  int movies = 0;
  int chapters = 0;
  int revisitedTitles = 0;
  int longestStreak = 0;
  DateTime? mostActiveDay;
  final daily = <DateTime, int>{};
  final breakdown = <InsightsMedia, int>{};
  final startsByTime = [0, 0, 0, 0];
  late final List<InsightTitle> favoriteTitles;
  late final List<InsightAmount> favoriteGenres;

  bool get isEmpty => favoriteTitles.isEmpty;
  int get uniqueTitles => favoriteTitles.length;
  static const timeLabels = ['Late night', 'Morning', 'Afternoon', 'Evening'];
  String? get preferredTime {
    final max = startsByTime.reduce((a, b) => a > b ? a : b);
    return max == 0 ? null : timeLabels[startsByTime.indexOf(max)];
  }

  List<ActivityBucket> chart(DateTime now) {
    if (daily.isEmpty) return [];
    final days = daily.keys.toList()..sort();
    final start = period.start ?? days.first;
    final last = period.end?.subtract(const Duration(days: 1)) ?? days.last;
    final end = last.isAfter(activityDay(now)) ? activityDay(now) : last;
    if (end.isBefore(start)) return [];
    final monthly = end.difference(start).inDays >= 32;
    if (monthly) {
      final months = (end.year - start.year) * 12 + end.month - start.month + 1;
      final step = (months / 24).ceil();
      final count = (months / step).ceil();
      final totals = List.filled(count, 0);
      for (final entry in daily.entries) {
        final month =
            (entry.key.year - start.year) * 12 + entry.key.month - start.month;
        if (month >= 0 && month < months) totals[month ~/ step] += entry.value;
      }
      return List.generate(
        count,
        (i) => (
          day: DateTime.utc(start.year, start.month + i * step),
          durationMs: totals[i],
        ),
      );
    }
    return List.generate(end.difference(start).inDays + 1, (i) {
      final day = start.add(Duration(days: i));
      return (day: day, durationMs: daily[day] ?? 0);
    });
  }
}

enum WrapScene {
  opening(9),
  time(11),
  mix(10),
  favourites(13),
  rhythm(11),
  genres(10),
  constellation(11),
  closing(8),
  finale(7);

  const WrapScene(this.seconds);
  final int seconds;
}

List<WrapScene> wrapScenes(InsightsSummary summary) => [
  if (!summary.isEmpty) WrapScene.opening,
  if (summary.durationMs > 0) WrapScene.time,
  if (summary.period.range != InsightsRange.week) ...[
    if (summary.breakdown.values.where((v) => v > 0).length > 1) WrapScene.mix,
    if (summary.favoriteTitles.isNotEmpty) WrapScene.favourites,
  ],
  if (summary.daily.isNotEmpty) WrapScene.rhythm,
  if (summary.period.range != InsightsRange.week) ...[
    if (summary.favoriteGenres.isNotEmpty) WrapScene.genres,
    if (summary.uniqueTitles > 1 ||
        summary.episodes + summary.movies + summary.chapters > 0)
      WrapScene.constellation,
  ],
  if (!summary.isEmpty) WrapScene.closing,
  WrapScene.finale,
];
