import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/localization/l10n_extension.dart';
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
import 'package:shonenx/features/settings/presentation/widgets/settings_search.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

class NotificationsSettingsScreen extends ConsumerStatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  ConsumerState<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends ConsumerState<NotificationsSettingsScreen> {
  int _tab = 0;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.addListener(_refreshSearch);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(notificationCenterProvider.notifier).reconcileDue();
    });
  }

  void _refreshSearch() => setState(() {});

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = ref.watch(notificationCenterProvider);
    final subscriptions = ref
        .watch(notificationSubscriptionsProvider)
        .values
        .toList();
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    final inboxItems = items.where((e) => e.isUnread || e.isHistory).toList();
    final upcomingItems = items.where((e) => e.isScheduledFuture).toList()
      ..sort((a, b) => a.scheduledAt!.compareTo(b.scheduledAt!));

    final words = settingsSearchWords(_search.text);
    List<AppNotificationItem> matching(List<AppNotificationItem> source) =>
        source
            .where(
              (item) => settingsSearchMatches(words, [
                item.title,
                item.body,
                item.category.label,
              ]),
            )
            .toList();
    final visibleInbox = matching(inboxItems);
    final visibleUpcoming = matching(upcomingItems);
    final visibleSubscriptions = subscriptions
        .where((item) => settingsSearchMatches(words, [item.title]))
        .toList();
    final count = switch (_tab) {
      0 => inboxItems.length,
      1 => upcomingItems.length,
      _ => subscriptions.length,
    };
    final visibleCount = switch (_tab) {
      0 => visibleInbox.length,
      1 => visibleUpcoming.length,
      _ => visibleSubscriptions.length,
    };

    return AppScaffold(
      title: l10n.settingsNotifications,
      actions: [
        if (_tab == 0 && unreadCount > 0) ...[
          AppButton(
            label: 'Read all',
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
            tooltip: 'Clear history',
            onPressed: () => ConfirmationBottomSheet.show(
              context,
              title: 'Clear notification history?',
              message:
                  'Read and dismissed notifications will be removed from the inbox.',
              confirmText: l10n.commonClear,
              cancelText: l10n.commonCancel,
              isDestructive: true,
              onConfirm: () {
                if (mounted) {
                  ref.read(notificationCenterProvider.notifier).clearHistory();
                }
              },
            ),
          ),
        const SizedBox(width: 12),
      ],
      body: Column(
        children: [
          Padding(
            padding: AppPageInsets.sides.copyWith(
              top: AppPageInsets.top,
              bottom: 8,
            ),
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
                const ButtonSegment(value: 2, label: Text('Subscriptions')),
              ],
              onSelectionChanged: (sel) {
                if (sel.isNotEmpty) setState(() => _tab = sel.first);
              },
            ),
          ),
          if (count >= 6 || words.isNotEmpty)
            SettingsSearchField(
              controller: _search,
              onClear: _search.clear,
              hint: 'Search notifications',
            ),
          Expanded(
            child: words.isNotEmpty && visibleCount == 0
                ? const AppEmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching notifications',
                    subtitle: 'Try a different term or clear the search.',
                  )
                : switch (_tab) {
                    0 => _InboxTab(items: visibleInbox),
                    1 => _UpcomingTab(items: visibleUpcoming),
                    _ => _SubscriptionsTab(subscriptions: visibleSubscriptions),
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
      return const AppEmptyState(
        icon: Icons.notifications_none_rounded,
        title: 'All caught up',
        subtitle:
            'Missed, delivered, and skipped notifications will show up here.',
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
                onMarkRead: item.isUnread
                    ? () => notifier.markRead(item.uid)
                    : null,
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
      return const AppEmptyState(
        icon: Icons.schedule_rounded,
        title: 'No upcoming notifications',
        subtitle: 'Scheduled airing reminders and timers will appear here.',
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
    final l10n = context.l10n;
    if (subscriptions.isEmpty) {
      return AppEmptyState(
        icon: Icons.notifications_off_outlined,
        title: l10n.notificationsEmptyTitle,
        subtitle: l10n.notificationsEmptySubtitle,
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
                                l10n.notificationsFollowingSeason,
                              SubscriptionMode.targetEpisode =>
                                'Specific release',
                              SubscriptionMode.nextOnly =>
                                l10n.notificationsFollowingNextEp,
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
                            const SnackBar(
                              content: Text(
                                'No upcoming release is available for this reminder.',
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
                      tooltip: 'Unsubscribe',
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
                tooltip: 'Remove',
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
                    label: 'Skip',
                    variant: AppButtonVariant.text,
                    size: AppButtonSize.small,
                    onPressed: onSkip,
                  ),
                if (onMarkRead != null) ...[
                  const SizedBox(width: 8),
                  AppButton(
                    label: 'Mark Read',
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
