import 'package:isar_community/isar.dart';

part 'app_notification_item.g.dart';

enum AppNotificationCategory {
  airing('Airing'),
  manga('Manga'),
  download('Download'),
  system('System'),
  reminder('Reminder');

  final String label;
  const AppNotificationCategory(this.label);
}

enum AppNotificationStatus {
  scheduled('Scheduled'),
  delivered('New'),
  missed('Missed'),
  read('Read'),
  skipped('Skipped'),
  dismissed('Dismissed');

  final String label;
  const AppNotificationStatus(this.label);
}

@collection
class AppNotificationItem {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String uid;

  @Enumerated(EnumType.name)
  AppNotificationCategory category = AppNotificationCategory.reminder;

  @Enumerated(EnumType.name)
  @Index()
  AppNotificationStatus status = AppNotificationStatus.scheduled;

  late String title;
  late String body;

  String? imageUrl;
  String? referenceId;
  String? route;
  int? osNotificationId;

  DateTime? scheduledAt;
  DateTime? deliveredAt;
  DateTime? actedAt;

  @Index()
  DateTime createdAt = DateTime.now();

  @ignore
  bool get isUnread =>
      status == AppNotificationStatus.delivered ||
      status == AppNotificationStatus.missed;

  @ignore
  bool get isScheduledFuture =>
      status == AppNotificationStatus.scheduled &&
      scheduledAt != null &&
      scheduledAt!.isAfter(DateTime.now());

  @ignore
  bool get isHistory =>
      status == AppNotificationStatus.read ||
      status == AppNotificationStatus.skipped ||
      status == AppNotificationStatus.dismissed;
}
