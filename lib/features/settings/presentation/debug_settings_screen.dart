import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/notifications/domain/models/app_notification_item.dart';
import 'package:shonenx/features/notifications/providers/notification_center_provider.dart';
import 'package:shonenx/features/updates/models/github_release.dart';
import 'package:shonenx/features/updates/ui/android_update_widget.dart';
import 'package:shonenx/features/updates/ui/linux_update_widget.dart';
import 'package:shonenx/features/updates/ui/update_ui.dart';
import 'package:shonenx/features/updates/ui/windows_update_widget.dart';
import 'package:shonenx/features/discord/presentation/discord_login_page.dart';
import 'package:shonenx/features/onboarding/onboarding_provider.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_title_bar.dart';
import 'package:shonenx/shared/widgets/privacy_policy_dialog.dart';

class DebugSettingsScreen extends ConsumerWidget {
  const DebugSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      title: 'Debug Settings',
      body: ListView(
        padding: const EdgeInsets.only(bottom: 50),
        children: [
          SettingsSection(
            title: 'Web & Webview Debug',
            child: SettingsActionTile(
              icon: Icons.discord,
              title: 'Test Discord Webview Login',
              subtitle: 'Launch Discord login webview directly',
              onTap: () {
                context.showDiscordLogin((token) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Token Extracted: ${token.substring(0, 10)}...',
                      ),
                    ),
                  );
                });
              },
            ),
          ),

          SettingsSection(
            title: 'Media Player Debug',
            child: SettingsActionTile(
              icon: Icons.subtitles_outlined,
              title: 'Subtitle Renderer',
              subtitle: 'Stress-test subtitle parser and active cue overlay',
              onTap: () {
                context.push('/settings/debug/subtitles');
              },
            ),
          ),

          SettingsSection(
            title: 'Activity',
            children: [
              SettingsActionTile(
                icon: Icons.insights_rounded,
                title: 'Activity Inspector',
                subtitle: 'Inspect live recording and saved sessions',
                onTap: () => context.push('/settings/debug/activity'),
              ),
              SettingsActionTile(
                icon: Icons.blur_circular_rounded,
                title: 'Insights & Wrap preview',
                subtitle: 'Explore an animated recap with sample data',
                onTap: () => context.push('/settings/debug/insights'),
              ),
            ],
          ),

          SettingsSection(
            title: 'Tracker Debug',
            child: SettingsActionTile(
              icon: Icons.person_search_outlined,
              title: 'Tracker Bio Renderer',
              subtitle: 'Test Markdown rendering for tracker profiles',
              onTap: () {
                context.push('/settings/debug/tracker-bio');
              },
            ),
          ),

          SettingsSection(
            title: 'Extension Framework Debug',
            child: SettingsActionTile(
              icon: Icons.extension_outlined,
              title: 'Extension Runtime Workbench',
              subtitle:
                  'Test JVM provisioning, engines, repos, install, and execution',
              onTap: () {
                context.push('/settings/debug/extension-framework');
              },
            ),
          ),

          SettingsSection(
            title: 'App State & Onboarding',
            children: [
              SettingsActionTile(
                icon: Icons.restart_alt_rounded,
                title: 'Reset Onboarding Status',
                subtitle: 'Mark onboarding as incomplete and launch screen',
                onTap: () {
                  ref.read(onboardingProvider.notifier).resetOnboarding();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Onboarding status reset!'),
                      action: SnackBarAction(
                        label: 'Launch Now',
                        onPressed: () => context.goOnboarding(),
                      ),
                    ),
                  );
                },
              ),
              if (kDebugMode)
                SettingsSwitchTile(
                  icon: Icons.web_asset_rounded,
                  title: 'Force Custom Title Bar',
                  subtitle: 'Override tiling WM detection live for testing',
                  value: ref.watch(debugForceCustomTitleBarProvider),
                  onChanged: ref
                      .read(debugForceCustomTitleBarProvider.notifier)
                      .setEnabled,
                ),
              if (kDebugMode)
                SettingsActionTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Reset Privacy Policy Acceptance',
                  subtitle:
                      'Current: ${ref.watch(privacyPolicyAcceptedProvider) ? 'Accepted' : 'Not Accepted'} — tap to reset',
                  onTap: () async {
                    if (!kDebugMode) return;
                    await ref
                        .read(privacyPolicyAcceptedProvider.notifier)
                        .reset();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Privacy policy acceptance reset!'),
                        action: SnackBarAction(
                          label: 'Test Dialog',
                          onPressed: () =>
                              showPrivacyPolicyDialog(context, ref),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),

          SettingsSection(
            title: 'UI Feedback',
            child: SettingsActionTile(
              icon: Icons.notifications_active_outlined,
              title: 'Trigger Snackbar',
              subtitle: 'Show a floating snackbar with an action',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Debug Snackbar Triggered!'),
                    action: SnackBarAction(label: 'Dismiss', onPressed: () {}),
                  ),
                );
              },
            ),
          ),

          SettingsSection(
            title: 'System Notifications',
            children: [
              SettingsActionTile(
                icon: Icons.notification_important_outlined,
                title: 'Immediate Notification',
                subtitle: 'Push to OS + Notification Center Inbox',
                onTap: () {
                  ref
                      .read(notificationCenterProvider.notifier)
                      .pushImmediate(
                        uid:
                            'debug:immediate:${DateTime.now().millisecondsSinceEpoch}',
                        category: AppNotificationCategory.system,
                        title: 'Immediate Test',
                        body: 'Triggered from Debug Settings.',
                      );
                },
              ),
              SettingsActionTile(
                icon: Icons.timer_outlined,
                title: 'Scheduled Notification (10s)',
                subtitle: 'Add to Upcoming tab & schedule OS alert in 10s',
                onTap: () async {
                  final scheduled = await ref
                      .read(notificationCenterProvider.notifier)
                      .scheduleNotification(
                        uid:
                            'debug:scheduled:${DateTime.now().millisecondsSinceEpoch}',
                        category: AppNotificationCategory.reminder,
                        title: 'Scheduled Test',
                        body: 'This was scheduled 10 seconds ago.',
                        scheduleTime: DateTime.now().add(
                          const Duration(seconds: 10),
                        ),
                      );

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          scheduled
                              ? 'Added to Upcoming & OS scheduled for 10s'
                              : 'Added to Upcoming (OS scheduling unsupported here)',
                        ),
                      ),
                    );
                  }
                },
              ),
              SettingsActionTile(
                icon: Icons.history_toggle_off_rounded,
                title: 'Simulate Missed Notification',
                subtitle: 'Create an overdue alert to test Missed badge & Skip',
                onTap: () async {
                  final notifier = ref.read(
                    notificationCenterProvider.notifier,
                  );
                  await notifier.pushImmediate(
                    uid:
                        'debug:missed:${DateTime.now().millisecondsSinceEpoch}',
                    category: AppNotificationCategory.airing,
                    title: 'Missed Episode Alert',
                    body: 'Episode 12 aired while you were away.',
                    showOsNotification: false,
                  );
                  if (context.mounted) {
                    context.pushSettingsNotifications();
                  }
                },
              ),
              SettingsActionTile(
                icon: Icons.notifications_rounded,
                title: 'Open Notification Center',
                subtitle: 'View Inbox, Upcoming, and Subscriptions',
                onTap: () => context.pushSettingsNotifications(),
              ),
            ],
          ),
          SettingsSection(
            title: 'Updater UI Previews (Debug)',
            children: [
              SettingsActionTile(
                icon: Icons.window_rounded,
                title: 'Preview Windows Updater UI',
                subtitle:
                    'Simulate Windows in-app installer download, progress, and auto-launch',
                onTap: () {
                  WindowsUpdateWidget.show(
                    context,
                    release: _mockRelease,
                    isPreview: true,
                  );
                },
              ),
              SettingsActionTile(
                icon: Icons.terminal_rounded,
                title: 'Preview Linux Updater UI',
                subtitle:
                    'Simulate Linux 1-click update, download progress, and restart',
                onTap: () {
                  LinuxUpdateWidget.show(
                    context,
                    release: _mockRelease,
                    autoStart: false,
                    isPreview: true,
                  );
                },
              ),
              SettingsActionTile(
                icon: Icons.install_mobile_rounded,
                title: 'Preview Android Updater UI',
                subtitle: 'Open Android APK download and install sheet',
                onTap: () {
                  AndroidUpdateWidget.show(context, release: _mockRelease);
                },
              ),
              SettingsActionTile(
                icon: Icons.system_update_rounded,
                title: 'Preview Update Available Sheet',
                subtitle:
                    'Open the full release announcement sheet with markdown changelog',
                onTap: () {
                  UpdateUI.showReleaseSheet(
                    context,
                    release: _mockRelease,
                    onDismiss: () {},
                    onDownload: () {},
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  static final _mockRelease = GitHubRelease(
    id: 999999,
    tagName: 'v2.2.0-preview',
    name: 'ShonenX v2.2.0 (Preview Release)',
    body:
        '### What\'s New in v2.2.0\n'
        '- **Windows In-App Updater**: Direct .exe download and auto-launch\n'
        '- **Linux Live Terminal**: Real-time installation logs and 1-click restart\n'
        '- **Performance**: Optimized startup time and extensions bridge\n'
        '- **Bug Fixes**: Clean uninstallation and cache purging',
    prerelease: true,
    draft: false,
    publishedAt: DateTime(2026, 9, 8),
    htmlUrl: 'https://github.com/roshancodespace/ShonenX/releases',
    assets: const [
      ReleaseAsset(
        name: 'ShonenX-x86_64-2.2.0-Installer.exe',
        downloadUrl:
            'https://github.com/roshancodespace/ShonenX/releases/download/v2.2.0/ShonenX-x86_64-2.2.0-Installer.exe',
        size: 50855936,
      ),
      ReleaseAsset(
        name: 'ShonenX-linux.zip',
        downloadUrl:
            'https://github.com/roshancodespace/ShonenX/releases/download/v2.2.0/ShonenX-linux.zip',
        size: 54525952,
      ),
      ReleaseAsset(
        name: 'ShonenX-arm64-v8a-release.apk',
        downloadUrl:
            'https://github.com/roshancodespace/ShonenX/releases/download/v2.2.0/ShonenX-arm64-v8a-release.apk',
        size: 33554432,
      ),
    ],
  );
}
