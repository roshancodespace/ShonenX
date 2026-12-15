import 'package:shonenx/features/notifications/domain/models/airing_schedule.dart';
import 'package:shonenx/features/notifications/domain/models/notification_subscription.dart';
import 'package:shonenx/shared/models/unified_media.dart';

SubscriptionType airingSubscriptionType(MediaType mediaType) =>
    mediaType == MediaType.MANGA || mediaType == MediaType.NOVEL
    ? SubscriptionType.mangaChapter
    : SubscriptionType.animeAiring;

extension AiringSubscription on NotificationSubscription {
  String get reminderPrefix => '${type.name}:$referenceId:';

  int? get upcomingEpisode {
    final identifier = upcomingIdentifier;
    if (identifier == null) return null;
    final episode = int.tryParse(identifier.split('_').last);
    return episode != null && episode > 0 ? episode : null;
  }

  AiringSchedule? get upcomingRelease {
    final episode = upcomingEpisode;
    final time = upcomingTime;
    return episode == null || time == null
        ? null
        : AiringSchedule(episode: episode, airingAt: time);
  }
}

List<AiringSchedule> upcomingAiringReleases(
  Iterable<AiringSchedule> schedules,
  DateTime now,
) {
  final byEpisode = <int, AiringSchedule>{
    for (final release in schedules)
      if (release.episode > 0 && release.airingAt.isAfter(now))
        release.episode: release,
  };
  return byEpisode.values.toList()
    ..sort((a, b) => a.airingAt.compareTo(b.airingAt));
}

List<AiringSchedule> selectAiringReleases({
  required SubscriptionMode mode,
  required Iterable<AiringSchedule> schedules,
  required DateTime now,
  int? targetEpisode,
}) {
  final upcoming = upcomingAiringReleases(schedules, now);
  return switch (mode) {
    SubscriptionMode.nextOnly => upcoming.take(1).toList(),
    SubscriptionMode.targetEpisode =>
      upcoming.where((release) => release.episode == targetEpisode).toList(),
    SubscriptionMode.entireSeason => upcoming,
  };
}

DateTime airingReminderTime(
  AiringSchedule release,
  int minutesBefore,
  DateTime now,
) {
  final reminder = release.airingAt.subtract(Duration(minutes: minutesBefore));
  return reminder.isAfter(now) ? reminder : release.airingAt;
}
