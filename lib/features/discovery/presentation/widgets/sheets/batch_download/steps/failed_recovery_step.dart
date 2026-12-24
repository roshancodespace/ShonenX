import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';

import '../batch_download_sheet.dart';

class FailedRecoveryStep extends StatelessWidget {
  final BatchDownloadSheetState state;

  const FailedRecoveryStep({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      key: const ValueKey('failedRecovery'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: cs.errorContainer.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(Icons.error_outline_rounded, color: cs.error, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.t.discovery.someEpisodesFailedToQueue,
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.error,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Successfully queued ${state.successCount}. Failed: ${state.failedEpisodes.length}.',
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Flexible(
          child: SingleChildScrollView(
            child: AppCardGroup(
              padding: EdgeInsets.zero,
              children: [
                for (final ep in state.failedEpisodes)
                  Builder(
                    builder: (context) {
                      final reason =
                          state.failureReasons[ep] ?? 'Unknown error';
                      final epNumStr = ep.number.toString().contains('.0')
                          ? ep.number.toInt().toString()
                          : ep.number.toString();

                      final isClassic =
                          AppCardScope.maybeOf(context)?.style ==
                          SettingsStyle.classic;

                      return Material(
                        color: isClassic
                            ? Colors.transparent
                            : cs.surfaceContainerHigh,
                        borderRadius: AppCardScope.radiusOf(context),
                        clipBehavior: Clip.antiAlias,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.cancel_rounded,
                                color: cs.error.withValues(alpha: 0.7),
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Episode $epNumStr',
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      reason,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: cs.error,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: context.t.common.dismiss,
                variant: AppButtonVariant.outlined,
                isExpanded: true,
                borderRadius: 14,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppButton(
                label: context.t.discovery.retryFailed,
                icon: Icons.refresh_rounded,
                isExpanded: true,
                borderRadius: 14,
                onPressed: () {
                  final failedSet = state.failedEpisodes.toSet();
                  state.updateState(() {
                    state.selectedEpisodes = failedSet;
                    state.failedEpisodes.clear();
                    state.failureReasons.clear();
                  });
                  state.goToChoosePreference();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
