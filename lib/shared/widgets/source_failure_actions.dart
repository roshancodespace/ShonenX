import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/core/widgets/website_webview.dart';

class SourceFailureActions extends StatelessWidget {
  final SourceRequestFailure failure;
  final VoidCallback onRetry;
  final VoidCallback? onSearch;

  const SourceFailureActions({
    super.key,
    required this.failure,
    required this.onRetry,
    this.onSearch,
  });

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    alignment: WrapAlignment.center,
    children: [
      AppButton(
        label: context.t.common.retry,
        icon: Icons.refresh_rounded,
        variant: AppButtonVariant.outlined,
        size: AppButtonSize.small,
        onPressed: onRetry,
      ),
      if (failure.canOpenWebsite)
        OpenSourceWebsiteButton(failure: failure, onRetry: onRetry),
      if (onSearch != null)
        AppButton(
          label: context.t.source.searchSource,
          icon: Icons.search_rounded,
          variant: AppButtonVariant.text,
          size: AppButtonSize.small,
          onPressed: onSearch,
        ),
    ],
  );
}

class OpenSourceWebsiteButton extends StatelessWidget {
  final SourceRequestFailure failure;

  final VoidCallback? onRetry;

  const OpenSourceWebsiteButton({
    super.key,
    required this.failure,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) => AppButton(
    label: failure.kind == SourceRequestFailureKind.verificationRequired
        ? 'Verify website'
        : 'Open website',
    icon: Icons.open_in_new_rounded,
    variant: AppButtonVariant.tonal,
    size: AppButtonSize.small,
    onPressed: () async {
      try {
        final retry = await WebsiteWebView.open(
          context,
          failure.website!,
          showRetry: onRetry != null,
        );
        if (retry == true && context.mounted) onRetry?.call();
        return;
      } catch (_) {}
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t.source.unableOpenWebsite)),
      );
    },
  );
}
