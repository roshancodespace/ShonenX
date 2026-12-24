import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_all/webview_all.dart';

/// A regular website browser. No source session or request headers are modified.
class WebsiteWebView extends StatefulWidget {
  const WebsiteWebView({super.key, required this.url, this.showRetry = false});

  final Uri url;
  final bool showRetry;

  static Future<bool?> open(
    BuildContext context,
    Uri url, {
    bool showRetry = false,
  }) => Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => WebsiteWebView(url: url, showRetry: showRetry),
      fullscreenDialog: true,
    ),
  );

  @override
  State<WebsiteWebView> createState() => _WebsiteWebViewState();
}

class _WebsiteWebViewState extends State<WebsiteWebView> {
  WebViewController? _controller;
  bool _canBack = false;
  bool _canForward = false;
  bool _loading = true;
  bool _failed = false;
  double _progress = 0;
  Uri? _currentUrl;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final controller = WebViewController();
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            return uri?.scheme == 'https' || uri?.scheme == 'http'
                ? NavigationDecision.navigate
                : NavigationDecision.prevent;
          },
          onPageStarted: (url) {
            if (!mounted) return;
            setState(() {
              _currentUrl = Uri.tryParse(url);
              _loading = true;
              _progress = 0;
            });
          },
          onProgress: (progress) {
            if (mounted) setState(() => _progress = progress / 100);
          },
          onPageFinished: (url) {
            if (!mounted) return;
            setState(() {
              _currentUrl = Uri.tryParse(url);
              _loading = false;
            });
            _updateHistory(controller);
          },
        ),
      );
      if (!mounted) return;
      setState(() => _controller = controller);
      await controller.loadRequest(widget.url);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _updateHistory(WebViewController controller) async {
    try {
      final back = await controller.canGoBack();
      final forward = await controller.canGoForward();
      if (!mounted) return;
      setState(() {
        _canBack = back;
        _canForward = forward;
      });
    } catch (_) {}
  }

  Future<void> _navigate(Future<void> Function() action) async {
    try {
      await action();
      final controller = _controller;
      if (controller != null) await _updateHistory(controller);
    } catch (_) {
      if (mounted) AppSnackbar.info(context, 'Navigation failed');
    }
  }

  Future<void> _openExternal() async {
    try {
      if (await launchUrl(
        _currentUrl ?? widget.url,
        mode: LaunchMode.externalApplication,
      ))
        return;
    } catch (_) {}
    if (mounted) AppSnackbar.info(context, 'Unable to open website');
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final colors = Theme.of(context).colorScheme;
    return AppScaffold(
      title: (_currentUrl ?? widget.url).host,
      showBackButton: false,
      actions: [
        AppIconButton(
          tooltip: context.t.common.back,
          icon: const Icon(Icons.chevron_left_rounded),
          onPressed: controller != null && _canBack
              ? () => _navigate(controller.goBack)
              : null,
        ),
        AppIconButton(
          tooltip: context.t.common.forward,
          icon: const Icon(Icons.chevron_right_rounded),
          onPressed: controller != null && _canForward
              ? () => _navigate(controller.goForward)
              : null,
        ),
        PopupMenuButton<String>(
          tooltip: 'Website options',
          onSelected: (value) {
            if (value == 'reload' && controller != null) {
              _navigate(controller.reload);
            } else if (value == 'external') {
              _openExternal();
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'reload',
              enabled: controller != null,
              child: Text(context.t.common.reload),
            ),
            PopupMenuItem(
              value: 'external',
              child: Text(context.t.common.openInBrowser),
            ),
          ],
        ),
        if (widget.showRetry)
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.t.source.retrySource),
          ),
        AppIconButton(
          tooltip: context.t.common.close,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        const SizedBox(width: 8),
      ],
      barBottom: PreferredSize(
        preferredSize: const Size.fromHeight(2),
        child: _loading && !_failed
            ? AppProgressIndicator(
                type: AppProgressType.linear,
                value: _progress > 0 ? _progress : null,
                trackColor: Colors.transparent,
                color: colors.primary,
                height: 2,
              )
            : const SizedBox(height: 2),
      ),
      body: _failed
          ? AppEmptyState(
              icon: Icons.public_off_rounded,
              title: context.t.source.unableOpenWebsite,
              subtitle: context.t.source.tryOpeningItInYourBrowser,
              action: AppButton(
                label: context.t.common.openInBrowser,
                onPressed: _openExternal,
              ),
            )
          : controller == null
          ? const Center(
              child: AppProgressIndicator(type: AppProgressType.circular),
            )
          : WebViewWidget(controller: controller),
    );
  }
}
