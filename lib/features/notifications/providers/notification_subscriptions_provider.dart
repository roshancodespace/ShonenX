import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

import 'package:shonenx/core/services/notification_service.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/notifications/domain/airing_reminders.dart';
import 'package:shonenx/features/notifications/domain/models/airing_schedule.dart';
import 'package:shonenx/features/notifications/domain/models/app_notification_item.dart';
import 'package:shonenx/features/notifications/domain/models/notification_subscription.dart';
import 'package:shonenx/features/notifications/providers/notification_center_provider.dart';
import 'package:shonenx/features/notifications/providers/upcoming_airing_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/database_provider.dart';

bool get canConfigureAiringReminders =>
    NotificationService.supportsScheduledReminders || kDebugMode;

final notificationSubscriptionsProvider =
    NotifierProvider<
      NotificationSubscriptionsNotifier,
      Map<String, NotificationSubscription>
    >(NotificationSubscriptionsNotifier.new);

class NotificationSubscriptionsNotifier
    extends Notifier<Map<String, NotificationSubscription>> {
  late Isar _isar;
  Future<void> _operations = Future.value();
  final _log = AppLogger.scope('NotificationSubscriptions');

  @override
  Map<String, NotificationSubscription> build() {
    _isar = ref.watch(databaseProvider);
    if (NotificationService.supportsScheduledReminders) {
      final lifecycle = AppLifecycleListener(
        onResume: () => unawaited(refreshSeasonReminders()),
      );
      ref.onDispose(lifecycle.dispose);
    }
    return {
      for (final sub in _isar.notificationSubscriptions.where().findAllSync())
        _mapKey(sub.type, sub.referenceId): sub,
    };
  }

  String _mapKey(SubscriptionType type, String referenceId) =>
      '${type.name}_$referenceId';

  NotificationSubscription? getSubscription(
    SubscriptionType type,
    String referenceId,
  ) => state[_mapKey(type, referenceId)];

  Future<T> _enqueue<T>(Future<T> Function() action) {
    final operation = _operations.then((_) => action());
    _operations = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  Future<bool> setEnabled(NotificationSubscription subscription, bool enabled) {
    final updated =
        NotificationSubscription.fromBackupMap(subscription.toBackupMap())
          ..id = subscription.id
          ..isEnabled = enabled;
    return saveSubscription(updated);
  }

  Future<bool> saveSubscription(
    NotificationSubscription subscription, {
    List<AiringSchedule>? schedules,
    String? route,
  }) => _enqueue(() => _save(subscription, schedules: schedules, route: route));

  Future<bool> _save(
    NotificationSubscription subscription, {
    List<AiringSchedule>? schedules,
    String? route,
  }) async {
    final existing = await _isar.notificationSubscriptions.getByTypeReferenceId(
      subscription.type,
      subscription.referenceId,
    );
    final now = DateTime.now();
    final storedRelease = subscription.upcomingRelease;
    final available = [
      if (storedRelease != null) storedRelease,
      if (schedules != null) ...schedules,
      if (subscription.isEnabled &&
          subscription.mode != SubscriptionMode.targetEpisode &&
          schedules == null &&
          (subscription.mode == SubscriptionMode.entireSeason ||
              storedRelease == null ||
              !storedRelease.airingAt.isAfter(now)))
        ...await _lookup(subscription),
    ];
    final releases = selectAiringReleases(
      mode: subscription.mode,
      schedules: available,
      now: now,
      targetEpisode: subscription.upcomingEpisode,
    );
    if (subscription.isEnabled &&
        subscription.mode != SubscriptionMode.entireSeason &&
        releases.isEmpty) {
      return false;
    }

    var next = releases.firstOrNull;
    if (NotificationService.supportsScheduledReminders) {
      final center = ref.read(notificationCenterProvider.notifier);
      final isChapter = subscription.type == SubscriptionType.mangaChapter;
      final unit = isChapter ? 'Chapter' : 'Episode';
      final scheduled = <String>{};
      if (subscription.isEnabled) {
        for (final release in releases) {
          final uid = '${subscription.reminderPrefix}ep_${release.episode}';
          if (await center.scheduleNotification(
            uid: uid,
            category: isChapter
                ? AppNotificationCategory.manga
                : AppNotificationCategory.airing,
            title: subscription.title,
            body:
                '$unit ${release.episode} airs ${_releaseTimeLabel(release, subscription.offsetMinutes, now)}.',
            scheduleTime: airingReminderTime(
              release,
              subscription.offsetMinutes,
              now,
            ),
            imageUrl: subscription.image,
            referenceId: subscription.referenceId,
            route: route,
            replaceScheduled: true,
          )) {
            scheduled.add(uid);
          }
        }
        if (releases.isNotEmpty && scheduled.isEmpty) return false;
        next = releases
            .where(
              (release) => scheduled.contains(
                '${subscription.reminderPrefix}ep_${release.episode}',
              ),
            )
            .firstOrNull;
      }
      await center.cancelPendingReminders(
        subscription.reminderPrefix,
        keep: scheduled,
      );
      await _cancelLegacyReminder(existing, keep: scheduled);
    }

    if (subscription.isEnabled) {
      subscription.upcomingTime = next?.airingAt;
      subscription.upcomingIdentifier = next == null
          ? null
          : 'ep_${next.episode}';
    }
    if (existing != null) {
      subscription.id = existing.id;
      subscription.createdAt = existing.createdAt;
    }
    await _isar.writeTxn(
      () => _isar.notificationSubscriptions.put(subscription),
    );
    state = {
      ...state,
      _mapKey(subscription.type, subscription.referenceId): subscription,
    };
    return true;
  }

  String _releaseTimeLabel(AiringSchedule release, int offset, DateTime now) =>
      airingReminderTime(release, offset, now) == release.airingAt
      ? 'now'
      : 'in $offset minutes';

  Future<List<AiringSchedule>> _lookup(NotificationSubscription sub) async {
    try {
      return await ref.read(
        upcomingAiringProvider((
          title: sub.title,
          preferenceKey: null,
          type: sub.type == SubscriptionType.mangaChapter
              ? MediaType.MANGA
              : MediaType.ANIME,
          anilist: null,
          mal: null,
        )).future,
      );
    } catch (error) {
      _log.w('Could not load the release schedule for ${sub.title}', error);
      return const [];
    }
  }

  Future<void> _cancelLegacyReminder(
    NotificationSubscription? sub, {
    Set<String> keep = const {},
  }) async {
    if (sub == null ||
        !sub.isEnabled ||
        sub.mode == SubscriptionMode.entireSeason) {
      return;
    }
    final uid = '${sub.reminderPrefix}${sub.upcomingIdentifier ?? 'unknown'}';
    if (!keep.contains(uid)) {
      await NotificationService.instance.cancel(uid.hashCode);
    }
  }

  Future<void> refreshSeasonReminders() => _enqueue(() async {
    if (!NotificationService.supportsScheduledReminders) return;
    final now = DateTime.now();
    final due = state.values
        .where(
          (sub) =>
              sub.isEnabled &&
              sub.mode == SubscriptionMode.entireSeason &&
              (sub.upcomingTime?.isAfter(now) != true),
        )
        .toList();
    for (final sub in due) {
      try {
        final releases = await _lookup(sub);
        if (releases.isEmpty) continue;
        await _save(
          NotificationSubscription.fromBackupMap(sub.toBackupMap())
            ..id = sub.id,
          schedules: releases,
        );
      } catch (error) {
        _log.w('Could not refresh reminders for ${sub.title}', error);
      }
    }
  });

  Future<void> deleteSubscription(Id id) => _enqueue(() async {
    final sub = await _isar.notificationSubscriptions.get(id);
    if (sub == null) return;
    if (NotificationService.supportsScheduledReminders) {
      await ref
          .read(notificationCenterProvider.notifier)
          .cancelPendingReminders(sub.reminderPrefix);
      await _cancelLegacyReminder(sub);
    }
    await _isar.writeTxn(() => _isar.notificationSubscriptions.delete(id));
    state = {...state}..remove(_mapKey(sub.type, sub.referenceId));
  });
}
