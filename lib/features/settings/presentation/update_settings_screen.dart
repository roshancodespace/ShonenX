import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/features/updates/models/github_release.dart';
import 'package:shonenx/features/updates/services/update_service.dart';
import 'package:shonenx/features/updates/ui/linux_update_widget.dart';
import 'package:shonenx/features/updates/ui/update_ui.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

class UpdateSettingsScreen extends ConsumerStatefulWidget {
  const UpdateSettingsScreen({super.key});

  @override
  ConsumerState<UpdateSettingsScreen> createState() =>
      _UpdateSettingsScreenState();
}

class _UpdateSettingsScreenState extends ConsumerState<UpdateSettingsScreen> {
  bool _isChecking = false;

  Future<void> _manualCheck() async {
    if (_isChecking) return;
    setState(() => _isChecking = true);

    try {
      final service = ref.read(updateServiceProvider);
      final release = await service.checkForUpdate(force: true);

      if (!mounted) return;

      if (release != null) {
        await UpdateUI.showReleaseUpdateSheet(
          context,
          release: release,
          onDismiss: () {
            if (!mounted) return;
            ref
                .read(updatePrefsProvider.notifier)
                .setLastDismissedReleaseId(release.id);
          },
          onDownload: () {
            if (!mounted) return;
            ref
                .read(updatePrefsProvider.notifier)
                .setLastSeenReleaseId(release.id);
          },
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.t.updates.latestVersion)),
        );
      }
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
  }

  void _showReleaseDetails(BuildContext context, GitHubRelease release) {
    UpdateUI.showReleaseSheet(context, release: release);
  }

  String _formatDate(DateTime dt) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(updatePrefsProvider);
    final notifier = ref.read(updatePrefsProvider.notifier);
    final releasesAsync = ref.watch(releasesListProvider);

    final t = context.t;

    return AppScaffold(
      title: t.settings.updates,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(releasesListProvider);
          await ref.read(releasesListProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.only(bottom: 50),
          children: [
            if (Platform.isLinux)
              SettingsSection(
                title: t.updates.linuxSection,
                child: SettingsActionTile(
                  icon: Icons.terminal_rounded,
                  title: t.updates.linuxOpenTitle,
                  subtitle: t.updates.linuxOpenSubtitle,
                  onTap: () => LinuxUpdateWidget.show(context),
                ),
              ),
            SettingsSection(
              title: t.settings.checkUpdates,
              child: SettingsActionTile(
                icon: Icons.sync_rounded,
                title: t.updates.checkNow,
                subtitle: t.updates.checkNowSubtitle,
                trailing: _isChecking
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: AppProgressIndicator(
                          type: AppProgressType.circular,
                          strokeWidth: 2.5,
                        ),
                      )
                    : FilledButton.icon(
                        onPressed: _manualCheck,
                        icon: const Icon(Icons.sync_rounded, size: 18),
                        label: Text(t.updates.checkButton),
                      ),
                onTap: _manualCheck,
              ),
            ),
            SettingsSection(
              title: t.updates.preferences,
              children: [
                SettingsChoiceTile<bool>(
                  icon: Icons.new_releases_outlined,
                  title: t.updates.includePrerelease,
                  subtitle: t.updates.includePrereleaseSubtitle,
                  value: prefs.includePrerelease,
                  segments: [
                    ButtonSegment<bool>(
                      value: false,
                      label: Text(context.t.settings.stable),
                    ),
                    ButtonSegment<bool>(
                      value: true,
                      label: Text(context.t.settings.preRelease),
                    ),
                  ],
                  onChanged: notifier.setIncludePrerelease,
                ),
                SettingsSwitchTile(
                  icon: Icons.update_rounded,
                  title: t.updates.autoCheck,
                  subtitle: t.updates.autoCheckSubtitle,
                  value: prefs.autoCheckOnStartup,
                  onChanged: (v) => notifier.setAutoCheckOnStartup(v),
                ),
                SettingsSwitchTile(
                  icon: Icons.extension_outlined,
                  title: context.t.settings.checkForExtensionUpdates,
                  subtitle:
                      context.t.settings.checkInstalledExtensionsOnStartup,
                  value: prefs.autoCheckExtensions,
                  onChanged: notifier.setAutoCheckExtensions,
                ),
              ],
            ),
            SettingsSection(
              title: t.updates.browseReleases,
              subtitle: t.updates.browseReleasesSubtitle,
              children: releasesAsync.when(
                loading: () => const [
                  Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Center(
                      child: AppProgressIndicator(
                        type: AppProgressType.circular,
                      ),
                    ),
                  ),
                ],
                error: (err, _) => [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      t.updates.loadFailed,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ],
                data: (releases) {
                  if (releases.isEmpty) {
                    return [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          t.updates.noneFound,
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ),
                    ];
                  }

                  return releases.map((r) {
                    return SettingsActionTile(
                      icon: r.prerelease
                          ? Icons.extension_outlined
                          : Icons.verified_outlined,
                      title: r.name,
                      subtitle: '${r.tagName} • ${_formatDate(r.publishedAt)}',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (r.prerelease)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .colorScheme
                                    .tertiaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'PRE',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onTertiaryContainer,
                                ),
                              ),
                            ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ],
                      ),
                      onTap: () => _showReleaseDetails(context, r),
                    );
                  }).toList();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
