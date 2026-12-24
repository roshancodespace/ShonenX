import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/source_failure_actions.dart';

class SourceFeedStatus extends StatelessWidget {
  final SourceRequestFailure? failure;
  final VoidCallback onRetry;
  final VoidCallback onSearch;

  const SourceFeedStatus({
    super.key,
    this.failure,
    required this.onRetry,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final problem = failure;
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              problem?.message ?? 'Nothing in this feed. Try searching.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            if (problem != null)
              SourceFailureActions(
                failure: problem,
                onRetry: onRetry,
                onSearch: onSearch,
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  AppButton(
                    label: context.t.source.searchSource,
                    icon: Icons.search_rounded,
                    variant: AppButtonVariant.tonal,
                    size: AppButtonSize.small,
                    onPressed: onSearch,
                  ),
                  AppButton(
                    label: context.t.common.retry,
                    icon: Icons.refresh_rounded,
                    variant: AppButtonVariant.text,
                    size: AppButtonSize.small,
                    onPressed: onRetry,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
