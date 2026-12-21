import 'package:shonenx/core/router/notification_destination.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/notifications/domain/models/app_notification_item.dart';
import 'package:shonenx/features/notifications/providers/notification_center_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';

Future<void> openNotificationPayload(
  BuildContext context,
  WidgetRef ref,
  String? payload,
) async {
  if (payload == null || payload.isEmpty) return;
  final download = downloadNotificationRoute(payload);
  if (download != null) {
    context.go(download);
    return;
  }
  final item = await ref
      .read(notificationCenterProvider.notifier)
      .openNotification(payload);
  if (!context.mounted || item == null) return;
  openNotificationItem(context, item);
}

void openNotificationItem(BuildContext context, AppNotificationItem item) {
  if (item.category == AppNotificationCategory.download) {
    context.go('/downloads');
    return;
  }
  final route = Uri.tryParse(item.route ?? '');
  if (route?.path == '/media') {
    final origin = MediaRef.decode(route?.queryParameters['origin']);
    final type = MediaType.values
        .where((type) => type.id == route?.queryParameters['type'])
        .firstOrNull;
    if (origin != null && type != null) {
      context.pushDetails(
        mediaType: type,
        media: UnifiedMedia(
          id: origin.id,
          type: type,
          origin: origin,
          title: MediaTitle(english: item.title),
          cover: item.imageUrl,
        ),
        initialTabIndex: 1,
      );
      return;
    }
  }
  if (item.category == AppNotificationCategory.airing ||
      item.category == AppNotificationCategory.manga) {
    // Old reminders contain a bare ID without a trustworthy provider.
    context.pushDiscover(
      query: item.title,
      type: item.category == AppNotificationCategory.manga
          ? MediaType.MANGA
          : MediaType.ANIME,
    );
    return;
  }
  context.pushSettingsNotifications();
}
