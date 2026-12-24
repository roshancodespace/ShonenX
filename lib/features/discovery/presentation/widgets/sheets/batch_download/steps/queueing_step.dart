import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';

import '../batch_download_sheet.dart';

import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

class QueueingStep extends StatelessWidget {
  final BatchDownloadSheetState state;

  const QueueingStep({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      key: const ValueKey('queueing'),
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: AppProgressIndicator(
                  type: AppProgressType.circular,
                  value: state.sortedSelected.isNotEmpty
                      ? state.currentIndex / state.sortedSelected.length
                      : null,
                  strokeWidth: 5,
                  trackColor: cs.surfaceContainerHighest,
                ),
              ),
              if (state.sortedSelected.isNotEmpty)
                Text(
                  '${((state.currentIndex / state.sortedSelected.length) * 100).toInt()}%',
                  style: textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: cs.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            state.currentQueueStatus,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            context.t.discovery.resolvingLinksAndQueuingTasks,
            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          AppButton(
            label: context.t.discovery.cancelQueueing,
            icon: Icons.close_rounded,
            variant: AppButtonVariant.destructive,
            size: AppButtonSize.small,
            borderRadius: 14,
            onPressed: () => state.showCancelDialog(context),
          ),
        ],
      ),
    );
  }
}
