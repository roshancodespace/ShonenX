import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/notification_provider.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

class NotificationToggle extends ConsumerWidget {
  final String type;
  final String refId;
  final String variant;
  final String title;
  final String body;
  final DateTime scheduleTime;

  const NotificationToggle({
    super.key,
    required this.type,
    required this.refId,
    required this.variant,
    required this.title,
    required this.body,
    required this.scheduleTime,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = (
      type: type,
      refId: refId,
      variant: variant,
      title: title,
      body: body,
      scheduleTime: scheduleTime,
    );

    final state = ref.watch(notificationToggleProvider(config));

    return AppIconButton(
      onPressed: state.isLoading
          ? null
          : () {
              HapticFeedback.lightImpact();
              ref.read(notificationToggleProvider(config).notifier).toggle();
            },
      icon: state.isLoading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: AppProgressIndicator(
                type: AppProgressType.circular,
                strokeWidth: 2,
              ),
            )
          : Icon(
              state.isScheduled
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_outlined,
              size: 20,
              color: state.isScheduled
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      tooltip: state.isScheduled ? 'Disable reminder' : 'Enable reminder',
    );
  }
}
