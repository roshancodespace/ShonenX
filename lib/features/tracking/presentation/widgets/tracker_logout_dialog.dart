import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/features/tracking/providers/tracker_auth_provider.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';

Future<void> confirmTrackerLogout(
  BuildContext context,
  WidgetRef ref,
  RemoteTracker tracker, {
  VoidCallback? onLoggedOut,
}) => ConfirmationBottomSheet.show(
  context,
  title: 'Log out of ${tracker.type.displayName}?',
  message:
      'Your saved token and profile cache for ${tracker.type.displayName} will be removed from this device.',
  confirmText: context.t.common.logOut,
  cancelText: context.t.common.cancel,
  isDestructive: true,
  onConfirm: () async {
    await ref.read(authTokensProvider.notifier).logout(tracker);
    onLoggedOut?.call();
    if (context.mounted) {
      AppSnackbar.info(context, 'Logged out of ${tracker.type.displayName}');
    }
  },
);
