import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';

class PermissionsSettingsScreen extends ConsumerStatefulWidget {
  const PermissionsSettingsScreen({super.key});

  @override
  ConsumerState<PermissionsSettingsScreen> createState() =>
      _PermissionsSettingsScreenState();
}

class _PermissionsSettingsScreenState
    extends ConsumerState<PermissionsSettingsScreen>
    with WidgetsBindingObserver {
  PermissionStatus? _notificationStatus;
  PermissionStatus? _exactAlarmStatus;
  PermissionStatus? _storageStatus;
  PermissionStatus? _manageStorageStatus;
  PermissionStatus? _batteryOptimizationStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermissions();
    }
  }

  Future<void> _checkPermissions() async {
    if (!Platform.isAndroid && !Platform.isIOS) return;

    final notif = await Permission.notification.status;
    final exactAlarm = Platform.isAndroid
        ? await Permission.scheduleExactAlarm.status
        : PermissionStatus.granted;
    final storage = Platform.isAndroid
        ? await Permission.storage.status
        : PermissionStatus.granted;
    final manageStorage = Platform.isAndroid
        ? await Permission.manageExternalStorage.status
        : PermissionStatus.granted;
    final batteryOpt = Platform.isAndroid
        ? await Permission.ignoreBatteryOptimizations.status
        : PermissionStatus.granted;

    if (mounted) {
      setState(() {
        _notificationStatus = notif;
        _exactAlarmStatus = exactAlarm;
        _storageStatus = storage;
        _manageStorageStatus = manageStorage;
        _batteryOptimizationStatus = batteryOpt;
      });
    }
  }

  Future<void> _requestPermission(Permission permission) async {
    final status = await permission.request();
    if (status.isPermanentlyDenied) {
      await openAppSettings();
    } else {
      _checkPermissions();
    }
  }

  Widget _buildStatusBadge(
    BuildContext context,
    PermissionStatus? status,
    ColorScheme cs,
  ) {
    final t = context.t;
    if (status == null) {
      return Text(
        t.permissions.checking,
        style: TextStyle(
          fontSize: 12,
          color: cs.onSurfaceVariant.withValues(alpha: 0.7),
        ),
      );
    }
    if (status.isGranted) {
      return Text(
        t.permissions.granted,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.green.shade500,
        ),
      );
    }
    if (status.isDenied) {
      return Text(
        t.permissions.denied,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.orange.shade500,
        ),
      );
    }
    if (status.isPermanentlyDenied) {
      return Text(
        t.permissions.deniedLocked,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.red.shade500,
        ),
      );
    }
    if (status.isRestricted) {
      return Text(
        t.permissions.restricted,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.amber.shade500,
        ),
      );
    }
    return Text(
      t.common.unknown,
      style: TextStyle(
        fontSize: 12,
        color: cs.onSurfaceVariant.withValues(alpha: 0.7),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = context.t;

    return AppScaffold(
      title: t.settings.permissions,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 50),
        children: [
          SettingsSection(
            title: t.permissions.systemSection,
            children: [
              SettingsActionTile(
                icon: Icons.notifications_active_outlined,
                title: t.settings.notifications,
                subtitle: t.permissions.notifSubtitle,
                trailing: _buildStatusBadge(context, _notificationStatus, cs),
                onTap: () => _requestPermission(Permission.notification),
              ),
              if (Platform.isAndroid) ...[
                SettingsActionTile(
                  icon: Icons.battery_charging_full_rounded,
                  title: t.permissions.batteryTitle,
                  subtitle: t.permissions.batterySubtitle,
                  trailing: _buildStatusBadge(
                    context,
                    _batteryOptimizationStatus,
                    cs,
                  ),
                  onTap: () =>
                      _requestPermission(Permission.ignoreBatteryOptimizations),
                ),
                SettingsActionTile(
                  icon: Icons.alarm_rounded,
                  title: t.permissions.exactAlarmsTitle,
                  subtitle: t.permissions.exactAlarmsSubtitle,
                  trailing: _buildStatusBadge(context, _exactAlarmStatus, cs),
                  onTap: () =>
                      _requestPermission(Permission.scheduleExactAlarm),
                ),
                SettingsActionTile(
                  icon: Icons.folder_outlined,
                  title: t.permissions.storageLegacyTitle,
                  subtitle: t.permissions.storageLegacySubtitle,
                  trailing: _buildStatusBadge(context, _storageStatus, cs),
                  onTap: () => _requestPermission(Permission.storage),
                ),
                SettingsActionTile(
                  icon: Icons.manage_search_outlined,
                  title: t.permissions.manageStorageTitle,
                  subtitle: t.permissions.manageStorageSubtitle,
                  trailing: _buildStatusBadge(
                    context,
                    _manageStorageStatus,
                    cs,
                  ),
                  onTap: () =>
                      _requestPermission(Permission.manageExternalStorage),
                ),
              ],
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 24.0,
            ),
            child: Text(
              t.permissions.permanentlyDeniedNote,
              style: TextStyle(
                fontSize: 12,
                color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
