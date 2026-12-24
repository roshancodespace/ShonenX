import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/source_engine/addon_service.dart';
import 'package:shonenx/source_engine/models/addon_info.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

class AddonsSettingsScreen extends ConsumerStatefulWidget {
  const AddonsSettingsScreen({super.key});

  @override
  ConsumerState<AddonsSettingsScreen> createState() =>
      _AddonsSettingsScreenState();
}

class _AddonsSettingsScreenState extends ConsumerState<AddonsSettingsScreen> {
  bool _isCheckingUpdates = false;

  Future<void> _checkForUpdates() async {
    if (_isCheckingUpdates) return;
    setState(() => _isCheckingUpdates = true);

    try {
      await ref.read(addonListProvider.notifier).checkForUpdates();
      if (!mounted) return;

      final addons = ref.read(addonListProvider);
      final hasAnyUpdate = addons.any((a) => a.hasUpdate);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            hasAnyUpdate
                ? context.t.addons.updatesAvailable
                : context.t.addons.upToDate,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.t.addons.checkFailed(error: e.toString())),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isCheckingUpdates = false);
      }
    }
  }

  Future<void> _handleTap(AddonInfo addon) async {
    if (!addon.isSupported || addon.isRunning) return;
    if (addon.isDownloading) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.t.addons.downloadInProgress),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!addon.isInstalled) {
      try {
        await ref.read(addonListProvider.notifier).install(addon.id);
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.t.addons.installFailed(
                name: addon.name,
                error: e.toString(),
              ),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    final cs = Theme.of(context).colorScheme;
    final t = context.t;
    final action = await AppDialog.show<String>(
      context: context,
      title: addon.name,
      child: Text(
        addon.hasUpdate
            ? t.addons.updateAvailableDialog(name: addon.name)
            : t.addons.installedActiveDialog(name: addon.name),
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.common.cancel),
        ),
        if (addon.hasUpdate)
          FilledButton(
            onPressed: () => Navigator.of(context).pop('update'),
            child: Text(t.addons.actionUpdate),
          ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: cs.error,
            foregroundColor: cs.onError,
          ),
          onPressed: () => Navigator.of(context).pop('uninstall'),
          child: Text(t.addons.actionUninstall),
        ),
      ],
    );

    if (!mounted || action == null) return;

    if (action == 'update') {
      try {
        await ref.read(addonListProvider.notifier).update(addon.id);
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.t.addons.updateFailed(
                name: addon.name,
                error: e.toString(),
              ),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else if (action == 'uninstall') {
      try {
        await ref.read(addonListProvider.notifier).uninstall(addon.id);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.t.addons.uninstalled(name: addon.name)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.t.addons.uninstallFailed(
                name: addon.name,
                error: e.toString(),
              ),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Widget _buildTrailing(AddonInfo addon, ColorScheme cs) {
    if (!addon.isSupported) {
      return Text(
        context.t.settings.unsupported,
        style: TextStyle(color: cs.onSurfaceVariant),
      );
    }
    if (addon.isRunning) {
      return Text(
        context.t.settings.running,
        style: TextStyle(color: cs.primary),
      );
    }
    if (addon.isDownloading) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 14,
            height: 14,
            child: AppProgressIndicator(
              type: AppProgressType.circular,
              strokeWidth: 2,
              value: addon.downloadProgress > 0 ? addon.downloadProgress : null,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            addon.downloadProgress > 0
                ? '${(addon.downloadProgress * 100).toInt()}%'
                : 'Downloading',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: cs.primary,
            ),
          ),
        ],
      );
    }

    if (addon.isInstalled) {
      if (addon.hasUpdate) {
        return Text(
          context.t.addons.actionUpdate,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: cs.primary,
          ),
        );
      }
      return Text(
        context.t.addons.actionInstalled,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.green.shade500,
        ),
      );
    }

    return Text(
      context.t.addons.actionInstall,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: cs.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final addons = ref.watch(addonListProvider);
    final cs = Theme.of(context).colorScheme;
    final t = context.t;

    return AppScaffold(
      title: t.settings.addons,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 50),
        children: [
          SettingsSection(
            title: t.addons.availableSection,
            children: [
              if (addons.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
                  ),
                  child: Text(
                    t.addons.noneRegistered,
                    style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                  ),
                )
              else
                ...addons.map(
                  (addon) => SettingsActionTile(
                    icon: addon.icon,
                    title: addon.name,
                    subtitle: [
                      if (addon.id == 'torrserver')
                        'Plays torrent streams on this device'
                      else
                        addon.description,
                      if (addon.version != null) addon.version!,
                      if (addon.error != null) 'Last operation failed',
                    ].join(' · '),
                    trailing: _buildTrailing(addon, cs),
                    onTap:
                        !addon.isSupported ||
                            addon.isRunning ||
                            addon.isDownloading
                        ? null
                        : () => _handleTap(addon),
                  ),
                ),
            ],
          ),
          SettingsSection(
            title: t.addons.maintenanceSection,
            child: SettingsActionTile(
              icon: Icons.sync_rounded,
              title: t.settings.checkUpdates,
              subtitle: t.addons.checkUpdatesSubtitle,
              trailing: _isCheckingUpdates
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: AppProgressIndicator(
                        type: AppProgressType.circular,
                        strokeWidth: 2,
                      ),
                    )
                  : null,
              onTap: _isCheckingUpdates ? null : _checkForUpdates,
            ),
          ),
        ],
      ),
    );
  }
}
