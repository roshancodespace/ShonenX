import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:shonenx/core/services/notification_service.dart';
import 'package:shonenx/features/notifications/domain/models/app_notification_item.dart';
import 'package:shonenx/shared/providers/database_provider.dart';

final notificationCenterProvider =
    NotifierProvider.autoDispose<
      NotificationCenterNotifier,
      List<AppNotificationItem>
    >(NotificationCenterNotifier.new);

final unreadNotificationsCountProvider = Provider.autoDispose<int>((ref) {
  final items = ref.watch(notificationCenterProvider);
  return items.where((item) => item.isUnread).length;
});

class NotificationCenterNotifier extends Notifier<List<AppNotificationItem>> {
  late Isar _isar;

  @override
  List<AppNotificationItem> build() {
    _isar = ref.watch(databaseProvider);
    _loadAndReconcile();
    return const [];
  }

  Future<void> _loadAndReconcile() async {
    final items = await _isar.appNotificationItems
        .where()
        .sortByCreatedAtDesc()
        .findAll();
    if (!ref.mounted) return;

    final now = DateTime.now();
    final due = items
        .where(
          (item) =>
              item.status == AppNotificationStatus.scheduled &&
              item.scheduledAt != null &&
              !item.scheduledAt!.isAfter(now),
        )
        .toList();

    if (due.isNotEmpty) {
      await _isar.writeTxn(() async {
        for (final item in due) {
          item.status = AppNotificationStatus.missed;
          item.deliveredAt = item.scheduledAt ?? now;
          await _isar.appNotificationItems.put(item);
        }
      });
      if (!ref.mounted) return;
    }

    final loaded = await _isar.appNotificationItems
        .where()
        .sortByCreatedAtDesc()
        .findAll();
    if (!ref.mounted) return;
    state = loaded;
  }

  Future<void> reconcileDue() => _loadAndReconcile();

  Future<bool> scheduleNotification({
    required String uid,
    required AppNotificationCategory category,
    required String title,
    required String body,
    required DateTime scheduleTime,
    String? imageUrl,
    String? referenceId,
    String? route,
    bool replaceScheduled = false,
  }) async {
    final existing = await _isar.appNotificationItems
        .filter()
        .uidEqualTo(uid)
        .findFirst();
    if (existing?.status == AppNotificationStatus.skipped ||
        existing?.status == AppNotificationStatus.dismissed) {
      return false;
    }

    if (route == null && referenceId != null) {
      final previous = await _isar.appNotificationItems
          .filter()
          .referenceIdEqualTo(referenceId)
          .categoryEqualTo(category)
          .sortByCreatedAtDesc()
          .findAll();
      route = previous.where((item) => item.route != null).firstOrNull?.route;
    }
    final osId = uid.hashCode;
    final scheduled = await NotificationService.instance.schedule(
      id: osId,
      title: title,
      body: body,
      scheduleTime: scheduleTime,
      payload: uid,
      replaceScheduled: replaceScheduled,
    );
    if (!scheduled) return false;

    final item = (existing ?? AppNotificationItem())
      ..uid = uid
      ..category = category
      ..status = AppNotificationStatus.scheduled
      ..title = title
      ..body = body
      ..imageUrl = imageUrl
      ..referenceId = referenceId
      ..route = route
      ..osNotificationId = osId
      ..scheduledAt = scheduleTime
      ..createdAt = existing?.createdAt ?? DateTime.now();

    await _isar.writeTxn(() async {
      await _isar.appNotificationItems.put(item);
    });
    await _reload();
    return scheduled;
  }

  Future<void> cancelPendingReminders(
    String uidPrefix, {
    Set<String> keep = const {},
  }) async {
    final items = await _isar.appNotificationItems
        .filter()
        .uidStartsWith(uidPrefix)
        .statusEqualTo(AppNotificationStatus.scheduled)
        .scheduledAtGreaterThan(DateTime.now())
        .findAll();
    final canceled = items.where((item) => !keep.contains(item.uid)).toList();
    if (canceled.isEmpty) return;
    for (final item in canceled) {
      await NotificationService.instance.cancel(
        item.osNotificationId ?? item.uid.hashCode,
      );
    }
    await _isar.writeTxn(() async {
      await _isar.appNotificationItems.deleteAll(
        canceled.map((item) => item.id).toList(),
      );
    });
    await _reload();
  }

  Future<void> pushImmediate({
    required String uid,
    required AppNotificationCategory category,
    required String title,
    required String body,
    String? imageUrl,
    String? referenceId,
    String? route,
    bool showOsNotification = true,
  }) async {
    final osId = uid.hashCode;
    if (showOsNotification) {
      await NotificationService.instance.show(
        id: osId,
        title: title,
        body: body,
        payload: uid,
      );
    }

    final item = AppNotificationItem()
      ..uid = uid
      ..category = category
      ..status = AppNotificationStatus.delivered
      ..title = title
      ..body = body
      ..imageUrl = imageUrl
      ..referenceId = referenceId
      ..route = route
      ..osNotificationId = osId
      ..deliveredAt = DateTime.now()
      ..createdAt = DateTime.now();

    await _isar.writeTxn(() async {
      await _isar.appNotificationItems.put(item);
    });
    await _reload();
  }

  Future<AppNotificationItem?> openNotification(String uid) async {
    final keepAlive = ref.keepAlive();
    try {
      final item = await _isar.appNotificationItems
          .filter()
          .uidEqualTo(uid)
          .findFirst();
      if (item != null) await markRead(uid);
      return item;
    } finally {
      keepAlive.close();
    }
  }

  Future<void> markRead(String uid) =>
      _updateStatus(uid, AppNotificationStatus.read);

  Future<void> markSkipped(String uid) async {
    await _cancelOsForUid(uid);
    await _updateStatus(uid, AppNotificationStatus.skipped);
  }

  Future<void> dismiss(String uid) async {
    await _cancelOsForUid(uid);
    await _updateStatus(uid, AppNotificationStatus.dismissed);
  }

  Future<void> remove(String uid) async {
    await _cancelOsForUid(uid);
    await _isar.writeTxn(() async {
      await _isar.appNotificationItems.filter().uidEqualTo(uid).deleteAll();
    });
    await _reload();
  }

  Future<void> markAllRead() async {
    final unread = state.where((e) => e.isUnread).toList();
    if (unread.isEmpty) return;
    final now = DateTime.now();
    await _isar.writeTxn(() async {
      for (final item in unread) {
        item.status = AppNotificationStatus.read;
        item.actedAt = now;
        await _isar.appNotificationItems.put(item);
      }
    });
    await _reload();
  }

  Future<void> clearHistory() async {
    final historyIds = state
        .where((e) => e.isHistory)
        .map((e) => e.id)
        .toList();
    if (historyIds.isEmpty) return;
    await _isar.writeTxn(() async {
      await _isar.appNotificationItems.deleteAll(historyIds);
    });
    await _reload();
  }

  Future<void> _cancelOsForUid(String uid) async {
    final item = await _isar.appNotificationItems
        .filter()
        .uidEqualTo(uid)
        .findFirst();
    final osId = item?.osNotificationId ?? uid.hashCode;
    await NotificationService.instance.cancel(osId);
  }

  Future<void> _updateStatus(String uid, AppNotificationStatus status) async {
    final item = await _isar.appNotificationItems
        .filter()
        .uidEqualTo(uid)
        .findFirst();
    if (item == null) return;
    item.status = status;
    item.actedAt = DateTime.now();
    await _isar.writeTxn(() async {
      await _isar.appNotificationItems.put(item);
    });
    await _reload();
  }

  Future<void> _reload() async {
    final loaded = await _isar.appNotificationItems
        .where()
        .sortByCreatedAtDesc()
        .findAll();
    if (!ref.mounted) return;
    state = loaded;
  }
}
