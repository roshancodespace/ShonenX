import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/models/unified_media.dart';

import 'activity_session.dart';
import 'activity_identity.dart';
import 'insights_repository.dart';

class ShonenxLocalMetrics {
  final int streamedSessions;
  final double hoursWatched;
  final int uniqueSeriesTracked;
  final int chaptersRead;
  final int completedVideoItems;

  const ShonenxLocalMetrics({
    required this.streamedSessions,
    required this.hoursWatched,
    required this.uniqueSeriesTracked,
    required this.chaptersRead,
    required this.completedVideoItems,
  });

  factory ShonenxLocalMetrics.fromSessions(List<ActivitySession> sessions) {
    final identities = activityTitleKeys(sessions);
    final video = sessions.where(
      (s) => [
        MediaType.ANIME.id,
        MediaType.TV.id,
        MediaType.MOVIE.id,
        'video',
      ].contains(s.mediaType),
    );
    final reading = sessions.where(
      (s) =>
          s.mediaType == MediaType.MANGA.id ||
          s.mediaType == MediaType.NOVEL.id,
    );
    Object itemKey(ActivitySession s) =>
        (s.mediaType, s.mediaKey, s.season, s.itemNumber ?? s.itemId);
    return ShonenxLocalMetrics(
      streamedSessions: video.map((s) => s.sessionId).toSet().length,
      hoursWatched:
          video.fold<int>(0, (sum, s) => sum + s.activeDurationMs) / 3600000,
      uniqueSeriesTracked: video
          .map((s) => identities[(s.mediaType, s.mediaKey)]!)
          .toSet()
          .length,
      chaptersRead: reading
          .where((s) => s.completed)
          .map(itemKey)
          .toSet()
          .length,
      completedVideoItems: video
          .where((s) => s.completed)
          .map(itemKey)
          .toSet()
          .length,
    );
  }
}

final shonenxLocalMetricsProvider =
    StreamProvider.autoDispose<ShonenxLocalMetrics>(
      (ref) => ref
          .watch(insightsRepositoryProvider)
          .watch()
          .map(ShonenxLocalMetrics.fromSessions),
    );
