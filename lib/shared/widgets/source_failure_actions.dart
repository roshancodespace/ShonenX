import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:url_launcher/url_launcher.dart';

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
        label: 'Retry',
        icon: Icons.refresh_rounded,
        variant: AppButtonVariant.outlined,
        size: AppButtonSize.small,
        onPressed: onRetry,
      ),
      if (failure.canOpenWebsite) OpenSourceWebsiteButton(failure: failure),
      if (onSearch != null)
        AppButton(
          label: 'Search source',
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

  const OpenSourceWebsiteButton({super.key, required this.failure});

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
        final mode = await supportsLaunchMode(LaunchMode.inAppWebView)
            ? LaunchMode.inAppWebView
            : LaunchMode.externalApplication;
        if (await launchUrl(failure.website!, mode: mode)) {
          return;
        }
      } catch (_) {
        // Report launch failures without altering the source request.
      }
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open website')),
      );
    },
  );
}
