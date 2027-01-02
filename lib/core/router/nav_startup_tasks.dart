import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/remote_config/providers/remote_config_provider.dart';
import 'package:shonenx/core/remote_config/services/remote_config_service.dart';
import 'package:shonenx/core/remote_config/ui/remote_config_ui.dart';
import 'package:shonenx/core/router/app_router.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/utils/source_invalidation.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/extensions/presentation/widgets/runtime_setup_sheet.dart';
import 'package:shonenx/features/extensions/providers/runtime_update_provider.dart';
import 'package:shonenx/features/notifications/providers/notification_subscriptions_provider.dart';
import 'package:shonenx/core/services/notification_service.dart';
import 'package:shonenx/features/updates/services/update_service.dart';
import 'package:shonenx/features/updates/ui/update_ui.dart';

Future<void> runNavStartupTasks(
  WidgetRef ref, {
  required bool Function() isMounted,
}) async {
  if (!isMounted()) return;
  if (NotificationService.supportsScheduledReminders) {
    unawaited(
      ref
          .read(notificationSubscriptionsProvider.notifier)
          .refreshSeasonReminders(),
    );
  }

  final navContext = rootNavigatorKey.currentContext;
  if (navContext == null || !navContext.mounted) return;

  try {
    final config = await ref.read(remoteConfigStateProvider.future);
    if (config != null && !config.applicationEnabled) {
      if (navContext.mounted) {
        await RemoteConfigUI.showApplicationDisabledSheet(navContext);
      }
      return;
    }
  } on RemoteConfigException catch (e) {
    AppLogger.w('NavStartup', 'Remote config error during startup: $e');
    // If it's a version mismatch, show the update sheet
    if (e.message.contains('version') || e.message.contains('Version')) {
      if (navContext.mounted) {
        await RemoteConfigUI.showUpdateSheet(
          navContext,
          minimumVersion: e.message,
          onDownload: () {
            // Download action handled by the sheet
          },
        );
      }
    } else if (e.message.contains('disabled')) {
      if (navContext.mounted) {
        await RemoteConfigUI.showApplicationDisabledSheet(navContext);
      }
    }
    return;
  } catch (e, st) {
    AppLogger.e('NavStartup', 'Unexpected error during remote config fetch', e, st);
  }
  if (!isMounted()) return;

  // 1. Check GitHub Release Updates
  try {
    final updatePrefs = ref.read(updatePrefsProvider);
    if (updatePrefs.autoCheckOnStartup) {
      final updateService = ref.read(updateServiceProvider);
      final release = await updateService.checkForUpdate();
      if (release != null && isMounted() && navContext.mounted) {
        await UpdateUI.showReleaseUpdateSheet(
          navContext,
          release: release,
          onDismiss: () {
            if (!isMounted()) return;
            ref
                .read(updatePrefsProvider.notifier)
                .setLastDismissedReleaseId(release.id);
          },
          onDownload: () {
            if (!isMounted()) return;
            ref
                .read(updatePrefsProvider.notifier)
                .setLastSeenReleaseId(release.id);
          },
        );
      }
    }
  } catch (_) {}

  if (!isMounted() || !navContext.mounted) return;

  // 1.5 Check Runtime Update
  try {
    final updateVersion = await ref.read(runtimeUpdateProvider.future);
    if (updateVersion != null && isMounted() && navContext.mounted) {
      await showRuntimeSetupSheet(
        navContext,
        ref,
        updateVersion: updateVersion,
      );
    }
  } catch (e, st) {
    AppLogger.w('NavStartup', 'Runtime update check failed', e, st);
  }

  if (!isMounted() || !navContext.mounted) return;

  try {
    if (ref.read(updatePrefsProvider).autoCheckExtensions) {
      final extensionService = await ShonenXExtensionService.ensureInitialized();
      await extensionService.checkForUpdates();
      if (!isMounted() || !navContext.mounted) return;
      ref.invalidateAllSources();
      final updates = {
        for (final source in extensionService.installedSources)
          if (source.hasUpdate)
            source.packageName == null ? source.uniqueKey : source.packageKey,
      };
      if (updates.isNotEmpty) {
        await ConfirmationBottomSheet.show(
          navContext,
          title: 'Extension updates available',
          message: '${updates.length} installed extension(s) have updates.',
          confirmText: 'Review',
          cancelText: 'Later',
          onConfirm: () {
            if (navContext.mounted) navContext.pushSettingsExtensions();
          },
        );
      }
    }
  } catch (e, st) {
    AppLogger.w('NavStartup', 'Extension update check failed', e, st);
  }

  if (!isMounted() || !navContext.mounted) return;

  // 2. Check Announcements
  final service = ref.read(remoteConfigServiceProvider);
  final announcement = service.getActiveAppAnnouncement();
  if (announcement != null) {
    await RemoteConfigUI.showAnnouncementSheet(
      navContext,
      announcement: announcement,
    );
    await service.markAnnouncementAsSeen(announcement.id);
  }
}
