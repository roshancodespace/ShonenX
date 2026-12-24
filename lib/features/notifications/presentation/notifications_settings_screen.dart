import 'package:shonenx/core/router/nav_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/features/notifications/domain/models/app_notification_item.dart';
import 'package:shonenx/features/notifications/domain/models/notification_subscription.dart';
import 'package:shonenx/features/notifications/providers/notification_center_provider.dart';
import 'package:shonenx/features/notifications/providers/notification_subscriptions_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';

class NotificationsSettingsScreen extends ConsumerStatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  ConsumerState<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends ConsumerState<NotificationsSettingsScreen> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(notificationCenterProvider.notifier).reconcileDue();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final items = ref.watch(notificationCenterProvider);
    final subscriptions = ref
        .watch(notificationSubscriptionsProvider)
        .values
        .toList();
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    final inboxItems = items.where((e) => e.isUnread || e.isHistory).toList();
    final upcomingItems = items.where((e) => e.isScheduledFuture).toList()
      ..sort((a, b) => a.scheduledAt!.compareTo(b.scheduledAt!));

    return AppScaffold(
      title: t.settings.notifications,
      actions: [
        if (_tab == 0 && unreadCount > 0) ...[
          AppButton(
            label: context.t.notifications.readAll,
            icon: Icons.done_all_rounded,
            variant: AppButtonVariant.tonal,
            size: AppButtonSize.small,
            onPressed: () =>
                ref.read(notificationCenterProvider.notifier).markAllRead(),
          ),
          const SizedBox(width: 6),
        ],
        if (_tab == 0 && items.any((e) => e.isHistory))
          AppIconButton(
            icon: Icon(
              Icons.delete_sweep_rounded,
              color: Theme.of(context).colorScheme.error,
            ),
            tooltip: context.t.notifications.clearHistory,
            onPressed: () =>
                ref.read(notificationCenterProvider.notifier).clearHistory(),
          ),
        const SizedBox(width: 12),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: AppButtonGroup<int>(
              expandSegments: true,
              selected: {_tab},
              segments: [
                ButtonSegment(
                  value: 0,
                  label: Text(
                    unreadCount > 0 ? 'Inbox ($unreadCount)' : 'Inbox',
                  ),
                ),
                ButtonSegment(
                  value: 1,
                  label: Text(
                    upcomingItems.isNotEmpty
                        ? 'Upcoming (${upcomingItems.length})'
                        : 'Upcoming',
                  ),
                ),
                ButtonSegment(
                  value: 2,
                  label: Text(context.t.notifications.subscriptions),
                ),
              ],
              onSelectionChanged: (sel) {
                if (sel.isNotEmpty) setState(() => _tab = sel.first);
              },
            ),
          ),
          Expanded(
            child: switch (_tab) {
              0 => _InboxTab(items: inboxItems),
              1 => _UpcomingTab(items: upcomingItems),
              _ => _SubscriptionsTab(subscriptions: subscriptions),
            },
          ),
        ],
      ),
    );
  }
}

class _InboxTab extends ConsumerWidget {
  final List<AppNotificationItem> items;

  const _InboxTab({required this.items});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (items.isEmpty) {
      return AppEmptyState(
        icon: Icons.notifications_none_rounded,
        title: context.t.notifications.allCaughtUp,
        subtitle:
            context.t.notifications.missedDeliveredSkippedNotificationsShow,
      );
    }

    final notifier = ref.read(notificationCenterProvider.notifier);

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        AppCardGroup(
          children: [
            for (final item in items)
              _NotificationTile(
                item: item,
                onMarkRead: () {
                  if (item.isUnread) notifier.markRead(item.uid);
                  openNotificationItem(context, item);
                },
                onSkip: item.isUnread
                    ? () => notifier.markSkipped(item.uid)
                    : null,
                onDismiss: () => notifier.remove(item.uid),
              ),
          ],
        ),
      ],
    );
  }
}

class _UpcomingTab extends ConsumerWidget {
  final List<AppNotificationItem> items;

  const _UpcomingTab({required this.items});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (items.isEmpty) {
      return AppEmptyState(
        icon: Icons.schedule_rounded,
        title: context.t.notifications.noUpcomingNotifications,
        subtitle: context.t.notifications.scheduledAiringRemindersTimersAppear,
      );
    }

    final notifier = ref.read(notificationCenterProvider.notifier);

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        AppCardGroup(
          children: [
            for (final item in items)
              _NotificationTile(
                item: item,
                onSkip: () => notifier.markSkipped(item.uid),
                onDismiss: () => notifier.remove(item.uid),
              ),
          ],
        ),
      ],
    );
  }
}

class _SubscriptionsTab extends ConsumerWidget {
  final List<NotificationSubscription> subscriptions;

  const _SubscriptionsTab({required this.subscriptions});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    if (subscriptions.isEmpty) {
      return AppEmptyState(
        icon: Icons.notifications_off_outlined,
        title: t.notifications.emptyTitle,
        subtitle: t.notifications.emptySubtitle,
      );
    }

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final provider = ref.read(notificationSubscriptionsProvider.notifier);

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        AppCardGroup(
          children: [
            for (final sub in subscriptions)
              AppCardSurface(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SmartImage(
                        imageUrl: sub.image,
                        width: 46,
                        height: 66,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          width: 46,
                          height: 66,
                          color: cs.surfaceContainerHighest,
                          child: const Icon(Icons.broken_image_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sub.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          AppChip(
                            label: switch (sub.mode) {
                              SubscriptionMode.entireSeason =>
                                t.notifications.followingSeason,
                              SubscriptionMode.targetEpisode =>
                                'Specific release',
                              SubscriptionMode.nextOnly =>
                                t.notifications.followingNextEp,
                            },
                            showBorder: false,
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: sub.isEnabled,
                      onChanged: (enabled) async {
                        final saved = await provider.setEnabled(sub, enabled);
                        if (!saved && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                context
                                    .t
                                    .notifications
                                    .noUpcomingReleaseAvailableReminder,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                    AppIconButton(
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: cs.error,
                        size: 20,
                      ),
                      tooltip: context.t.notifications.unsubscribe,
                      onPressed: () => provider.deleteSubscription(sub.id),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotificationItem item;
  final VoidCallback? onMarkRead;
  final VoidCallback? onSkip;
  final VoidCallback onDismiss;

  const _NotificationTile({
    required this.item,
    this.onMarkRead,
    this.onSkip,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final timestamp = item.scheduledAt ?? item.deliveredAt ?? item.createdAt;
    final timeLabel = DateFormat('MMM d, HH:mm').format(timestamp);

    return AppCardSurface(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onMarkRead,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.imageUrl != null && item.imageUrl!.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SmartImage(
                    imageUrl: item.imageUrl!,
                    width: 40,
                    height: 56,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AppChip(
                          label: item.status.label,
                          selected: item.isUnread,
                          showCheckmark: false,
                          showBorder: false,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${item.category.label} · $timeLabel',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: item.isUnread
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.body,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              AppIconButton(
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: cs.onSurfaceVariant,
                ),
                tooltip: context.t.common.remove,
                onPressed: onDismiss,
              ),
            ],
          ),
          if (onMarkRead != null || onSkip != null) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onSkip != null)
                  AppButton(
                    label: context.t.common.skip,
                    variant: AppButtonVariant.text,
                    size: AppButtonSize.small,
                    onPressed: onSkip,
                  ),
                if (onMarkRead != null) ...[
                  const SizedBox(width: 8),
                  AppButton(
                    label: context.t.notifications.markRead,
                    variant: AppButtonVariant.tonal,
                    size: AppButtonSize.small,
                    onPressed: onMarkRead,
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
