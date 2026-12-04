import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/router/app_router.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';

enum AppSnackbarType { info, success, warning, error }

class AppSnackbar {
  AppSnackbar._();

  static void show(
    BuildContext context, {
    required String message,
    AppSnackbarType type = AppSnackbarType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
    bool clearPrevious = true,
  }) {
    final targetContext = rootNavigatorKey.currentContext ?? context;
    final messenger = ScaffoldMessenger.maybeOf(targetContext);
    if (messenger == null) return;

    if (clearPrevious) {
      messenger.clearSnackBars();
    }

    messenger.showSnackBar(
      SnackBar(
        duration: duration,
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        content: _AppSnackbarContent(
          message: message,
          type: type,
          actionLabel: actionLabel,
          onAction: () {
            messenger.hideCurrentSnackBar();
            onAction?.call();
          },
        ),
      ),
    );
  }

  static void success(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) =>
      show(
        context,
        message: message,
        type: AppSnackbarType.success,
        actionLabel: actionLabel,
        onAction: onAction,
      );

  static void error(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) =>
      show(
        context,
        message: message,
        type: AppSnackbarType.error,
        actionLabel: actionLabel,
        onAction: onAction,
      );

  static void info(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) =>
      show(
        context,
        message: message,
        type: AppSnackbarType.info,
        actionLabel: actionLabel,
        onAction: onAction,
      );
}

class _AppSnackbarContent extends ConsumerWidget {
  final String message;
  final AppSnackbarType type;
  final String? actionLabel;
  final VoidCallback onAction;

  const _AppSnackbarContent({
    required this.message,
    required this.type,
    this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final isExpressive =
        ref.watch(uiPrefsProvider.select((s) => s.settingsStyle)) ==
        SettingsStyle.expressive;

    final (bg, fg, icon) = switch (type) {
      AppSnackbarType.success => (
        cs.primaryContainer,
        cs.onPrimaryContainer,
        Icons.check_circle_rounded,
      ),
      AppSnackbarType.error => (
        cs.errorContainer,
        cs.onErrorContainer,
        Icons.error_rounded,
      ),
      AppSnackbarType.warning => (
        cs.tertiaryContainer,
        cs.onTertiaryContainer,
        Icons.warning_rounded,
      ),
      AppSnackbarType.info => (
        cs.surfaceContainerHighest,
        cs.onSurface,
        Icons.info_rounded,
      ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isExpressive ? 16 : 14,
        vertical: isExpressive ? 13 : 11,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(isExpressive ? 20 : 12),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: isExpressive ? 0.25 : 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: isExpressive ? 18 : 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: fg,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: fg,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                actionLabel!,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
