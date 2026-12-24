import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/onboarding/onboarding_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:url_launcher/url_launcher.dart';

const String kPrivacyPolicyUrl =
    'https://github.com/roshancodespace/ShonenX/blob/main/docs/privacy-policy.md';

const String _fallbackPolicyMarkdown = '''
# Privacy Policy

**Last Updated:** November 26, 2026

ShonenX is an open-source, ad-free anime and manga client built with a local-first architecture.

---

## 1. Summary

- **No Ads or Behavioral Tracking:** ShonenX contains no advertisements, ad networks, or third-party behavioral tracking SDKs.
- **No Developer Telemetry Server:** ShonenX does not collect, store, or sell personal data, usage analytics, or crash telemetry to the developer.
- **Local-First Architecture:** Your watch/read history, library, preferences, and authentication tokens are stored locally on your device.
- **Direct Third-Party Connections:** External requests go directly from your device only to trackers or extensions you choose to use.
''';

Future<void> launchPrivacyPolicyUrl() async {
  final uri = Uri.parse(kPrivacyPolicyUrl);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

Future<void> showPrivacyPolicyDialog(
  BuildContext context,
  WidgetRef ref,
) async {
  final cs = Theme.of(context).colorScheme;
  await AppDialog.show<void>(
    context: context,
    title: 'Privacy Policy',
    icon: Icon(Icons.privacy_tip_rounded, color: cs.primary, size: 26),
    barrierDismissible: false,
    showCloseButton: false,
    maxWidth: 520,
    child: const PopScope(canPop: false, child: _PrivacyPolicyDialogContent()),
  );
}

class _PrivacyPolicyDialogContent extends ConsumerStatefulWidget {
  const _PrivacyPolicyDialogContent();

  @override
  ConsumerState<_PrivacyPolicyDialogContent> createState() =>
      _PrivacyPolicyDialogContentState();
}

class _PrivacyPolicyDialogContentState
    extends ConsumerState<_PrivacyPolicyDialogContent> {
  final ScrollController _scrollController = ScrollController();
  String? _markdown;
  bool _isLoading = true;
  bool _reachedEnd = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_checkScrollEnd);
    _loadPolicy();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_checkScrollEnd);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPolicy() async {
    final notifier = ref.read(privacyPolicyAcceptedProvider.notifier);
    final cached = notifier.cachedMarkdown;
    if (cached != null && mounted) {
      setState(() {
        _markdown = cached;
        _isLoading = false;
      });
      _scheduleScrollCheck();
    }

    final fetched = await notifier.fetchAndCheckUpdates();
    if (!mounted) return;
    setState(() {
      _markdown = fetched ?? _markdown ?? _fallbackPolicyMarkdown;
      _isLoading = false;
    });
    _scheduleScrollCheck();
  }

  void _scheduleScrollCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _checkScrollEnd();
    });
  }

  void _checkScrollEnd() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final atBottom =
        pos.maxScrollExtent <= 0 || pos.pixels >= pos.maxScrollExtent - 24;
    if (atBottom && !_reachedEnd) {
      setState(() => _reachedEnd = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final maxH = (MediaQuery.sizeOf(context).height * 0.52).clamp(240.0, 440.0);
    final md = _markdown ?? _fallbackPolicyMarkdown;
    final lastUpdated = PrivacyPolicyNotifier.extractLastUpdated(md);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCardGroup(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: maxH,
              child: _isLoading
                  ? const Center(
                      child: AppProgressIndicator(
                        type: AppProgressType.circular,
                      ),
                    )
                  : Scrollbar(
                      controller: _scrollController,
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        child: _PolicyMarkdownView(markdown: md),
                      ),
                    ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(
              _reachedEnd
                  ? Icons.check_circle_rounded
                  : Icons.arrow_downward_rounded,
              size: 16,
              color: _reachedEnd ? cs.primary : cs.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                _reachedEnd
                    ? 'You have read the full policy.'
                    : 'Scroll to the bottom to accept',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _reachedEnd ? cs.primary : cs.onSurfaceVariant,
                ),
              ),
            ),
            AppButton(
              label: context.t.tracking.authBrowser,
              icon: Icons.open_in_new_rounded,
              variant: AppButtonVariant.text,
              size: AppButtonSize.small,
              onPressed: launchPrivacyPolicyUrl,
            ),
          ],
        ),
        const SizedBox(height: 12),
        AppButton(
          label: context.t.common.acceptContinue,
          icon: Icons.check_rounded,
          variant: AppButtonVariant.primary,
          size: AppButtonSize.medium,
          isExpanded: true,
          onPressed: _reachedEnd
              ? () async {
                  await ref
                      .read(privacyPolicyAcceptedProvider.notifier)
                      .accept(lastUpdated: lastUpdated);
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                }
              : null,
        ),
      ],
    );
  }
}

class _PolicyMarkdownView extends StatelessWidget {
  final String markdown;

  const _PolicyMarkdownView({required this.markdown});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final lines = markdown.replaceAll('\r\n', '\n').split('\n');
    final widgets = <Widget>[];

    for (final raw in lines) {
      final line = raw.trimRight();
      final trimmed = line.trim();

      if (trimmed.isEmpty) {
        widgets.add(const SizedBox(height: 6));
      } else if (trimmed == '---' || trimmed == '***') {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Divider(
              height: 1,
              color: cs.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
        );
      } else if (trimmed.startsWith('### ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Text(
              trimmed.substring(4),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
          ),
        );
      } else if (trimmed.startsWith('## ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 4),
            child: Text(
              trimmed.substring(3),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: cs.primary,
              ),
            ),
          ),
        );
      } else if (trimmed.startsWith('# ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              trimmed.substring(2),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: cs.onSurface,
              ),
            ),
          ),
        );
      } else if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '•  ',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: cs.primary,
                  ),
                ),
                Expanded(
                  child: _InlineMarkdownText(
                    text: trimmed.substring(2),
                    baseStyle: TextStyle(
                      fontSize: 13,
                      color: cs.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: _InlineMarkdownText(
              text: trimmed,
              baseStyle: TextStyle(
                fontSize: 13,
                color: cs.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }
}

class _InlineMarkdownText extends StatelessWidget {
  final String text;
  final TextStyle baseStyle;

  const _InlineMarkdownText({required this.text, required this.baseStyle});

  static final _tokenRegex = RegExp(
    r'\[([^\]]+)\]\((https?://[^\s)]+)\)|\*\*(.+?)\*\*|`([^`]+)`|(https?://[^\s)>\]]+)',
  );

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final spans = <InlineSpan>[];
    var last = 0;

    for (final match in _tokenRegex.allMatches(text)) {
      if (match.start > last) {
        spans.add(TextSpan(text: text.substring(last, match.start)));
      }
      final linkLabel = match.group(1);
      final linkUrl = match.group(2);
      final boldText = match.group(3);
      final codeText = match.group(4);
      final bareUrl = match.group(5);

      if (linkLabel != null && linkUrl != null) {
        spans.add(
          TextSpan(
            text: linkLabel,
            style: TextStyle(
              color: cs.primary,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: cs.primary,
            ),
            recognizer: TapGestureRecognizer()..onTap = () => _openUrl(linkUrl),
          ),
        );
      } else if (boldText != null) {
        spans.add(
          TextSpan(
            text: boldText,
            style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface),
          ),
        );
      } else if (codeText != null) {
        final isUrl =
            codeText.startsWith('http://') || codeText.startsWith('https://');
        spans.add(
          TextSpan(
            text: codeText,
            style: TextStyle(
              fontFamily: isUrl ? null : 'monospace',
              fontSize: isUrl ? null : 12,
              color: cs.primary,
              decoration: isUrl ? TextDecoration.underline : null,
              decorationColor: isUrl ? cs.primary : null,
            ),
            recognizer: isUrl
                ? (TapGestureRecognizer()..onTap = () => _openUrl(codeText))
                : null,
          ),
        );
      } else if (bareUrl != null) {
        spans.add(
          TextSpan(
            text: bareUrl,
            style: TextStyle(
              color: cs.primary,
              decoration: TextDecoration.underline,
              decorationColor: cs.primary,
            ),
            recognizer: TapGestureRecognizer()..onTap = () => _openUrl(bareUrl),
          ),
        );
      }
      last = match.end;
    }

    if (last < text.length) {
      spans.add(TextSpan(text: text.substring(last)));
    }

    return Text.rich(TextSpan(style: baseStyle, children: spans));
  }
}
