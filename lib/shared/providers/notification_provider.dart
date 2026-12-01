import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/notifications/domain/models/app_notification_item.dart';
import 'package:shonenx/features/notifications/providers/notification_center_provider.dart';

typedef NotificationConfig = ({
  String type,
  String refId,
  String variant,
  String title,
  String body,
  DateTime scheduleTime,
});

class NotificationToggleState {
  final bool isScheduled;
  final bool isLoading;

  const NotificationToggleState({
    this.isScheduled = false,
    this.isLoading = false,
  });

  NotificationToggleState copyWith({bool? isScheduled, bool? isLoading}) {
    return NotificationToggleState(
      isScheduled: isScheduled ?? this.isScheduled,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class NotificationToggleNotifier extends Notifier<NotificationToggleState> {
  final NotificationConfig arg;
  NotificationToggleNotifier(this.arg);

  String get _uid => '${arg.type}:${arg.refId}:${arg.variant}';

  @override
  NotificationToggleState build() {
    final items = ref.watch(notificationCenterProvider);
    final isScheduled = items.any(
      (item) => item.uid == _uid && item.isScheduledFuture,
    );
    return NotificationToggleState(isScheduled: isScheduled);
  }

  Future<void> toggle() async {
    if (state.isLoading) return;
    final wasScheduled = state.isScheduled;
    state = state.copyWith(isLoading: true);

    final center = ref.read(notificationCenterProvider.notifier);
    if (wasScheduled) {
      await center.markSkipped(_uid);
      state = const NotificationToggleState(isScheduled: false);
    } else {
      final success = await center.scheduleNotification(
        uid: _uid,
        category: AppNotificationCategory.reminder,
        title: arg.title,
        body: arg.body,
        scheduleTime: arg.scheduleTime,
        referenceId: arg.refId,
      );
      state = NotificationToggleState(isScheduled: success);
    }
  }
}

final notificationToggleProvider = NotifierProvider.autoDispose
    .family<
      NotificationToggleNotifier,
      NotificationToggleState,
      NotificationConfig
    >(NotificationToggleNotifier.new);
