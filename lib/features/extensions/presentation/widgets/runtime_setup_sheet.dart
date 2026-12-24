
import 'dart:io';

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/features/extensions/providers/runtime_update_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_grid.dart';
import 'package:shonenx/shared/widgets/app_dialog.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx/source_engine/utils/source_invalidation.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart';

Future<void> showRuntimeSetupSheet(
  BuildContext context,
  WidgetRef ref, {
  VoidCallback? onComplete,
  String? updateVersion,
}) {
  return AppSheet.showContent(
    context: context,
    useRootNavigator: false,
    builder: (context) =>
        RuntimeSetupSheet(onComplete: onComplete, updateVersion: updateVersion),
  );
}

class RuntimeSetupSheet extends ConsumerStatefulWidget {
  final VoidCallback? onComplete;
  final String? updateVersion;

  const RuntimeSetupSheet({super.key, this.onComplete, this.updateVersion});

  @override
  ConsumerState<RuntimeSetupSheet> createState() => _RuntimeSetupSheetState();
}

class _RuntimeSetupSheetState extends ConsumerState<RuntimeSetupSheet> {
  bool _busy = false;
  bool _checkingUpdate = false;
  String _status = 'Checking runtime...';
  double? _progress;
  String? _error;
  String? _installedVersion;
  String? _latestVersion;
  String? _selectedVersion;
  List<RuntimeHostRelease> _releases = const [];
  bool _isAvailable = false;

  @override
  void initState() {
    super.initState();
    _latestVersion = widget.updateVersion;
    _installedVersion = ref
        .read(sharedPreferencesProvider)
        .getString(kRuntimeHostVersionKey);
    _checkInitialState();
  }

  bool get _hasUpdate =>
      _latestVersion != null && _latestVersion != _installedVersion;

  String get _platformBackendLabel {
    if (Platform.isAndroid) return 'Android • DexClassLoader';
    if (Platform.isIOS) return 'iOS • OpenJDK Zero';
    return '${Platform.operatingSystem} • JVM Sidecar';
  }

  Future<void> _checkInitialState() async {
    final service = await ShonenXExtensionService.ensureInitialized();
    final jvm = service.framework.runtimes.find('jvm');
    if (jvm == null) {
      if (mounted) setState(() => _status = 'JVM runtime not registered');
      return;
    }
    if (!jvm.supportedPlatforms.contains(HostPlatform.current)) {
      if (mounted) {
        setState(
          () => _status =
              'JVM runtime is not supported on ${Platform.operatingSystem}',
        );
      }
      return;
    }

    final avail = await jvm.isAvailable();
    if (mounted) {
      setState(() {
        _isAvailable = avail;
        _checkingUpdate = true;
        _status = avail
            ? (_hasUpdate
                  ? 'Update available ($_latestVersion)'
                  : (jvm.status.isReady
                        ? 'JVM Runtime Ready'
                        : 'Provisioned (ready to initialize)'))
            : 'Provisioning required';
      });
    }

    final results = await Future.wait([
      widget.updateVersion != null
          ? Future.value(widget.updateVersion)
          : fetchLatestRuntimeHostTag(),
      fetchRuntimeHostReleases(),
    ]);
    if (!mounted) return;

    final releases = results[1] as List<RuntimeHostRelease>;
    final latest =
        (results[0] as String?) ??
        (releases.isNotEmpty ? releases.first.tag : null);

    final hasUpdateNow = avail && latest != null && latest != _installedVersion;
    if (avail && !jvm.status.isReady && !hasUpdateNow) {
      await jvm.initialize();
      await service.refreshInstalledSources();
      ref.invalidate(jvmRuntimeReadyProvider);
      ref.invalidateAllSources();
    }

    if (!mounted) return;
    setState(() {
      _checkingUpdate = false;
      _releases = releases;
      _latestVersion = latest;
      _selectedVersion ??= widget.updateVersion ?? latest ?? _installedVersion;
      _status = hasUpdateNow
          ? 'Update available ($latest)'
          : (jvm.status.isReady
                ? 'JVM Runtime Ready'
                : (avail
                      ? 'Provisioned (ready to initialize)'
                      : 'Provisioning required'));
    });

    if (jvm.status.isReady && !hasUpdateNow) {
      widget.onComplete?.call();
    }
  }

  RuntimeHostRelease? get _selectedRelease {
    final tag = _selectedVersion;
    if (tag == null) return null;
    for (final r in _releases) {
      if (r.tag == tag) return r;
    }
    return null;
  }

  Future<void> _provisionAndInit({bool forceJre = false}) async {
    setState(() {
      _busy = true;
      _error = null;
      _status = forceJre
          ? 'Force reinitializing runtime...'
          : 'Provisioning runtime...';
      _progress = null;
    });
    try {
      final service = await ShonenXExtensionService.ensureInitialized();
      final jvm = service.framework.runtimes.find('jvm');
      final selected = _selectedRelease;
      final selectedTag = selected?.tag ?? _selectedVersion;
      final isSwitchingVersion =
          selectedTag != null && selectedTag != _installedVersion;
      final shouldForceBridge =
          forceJre ||
          (jvm?.status.isReady ?? false) ||
          _hasUpdate ||
          isSwitchingVersion;

      final artifactOverride = selected == null
          ? null
          : JvmBridgeArtifact(
              version: selected.tag,
              desktopJarUrl: Platform.isAndroid
                  ? ShonenXExtensionService.defaultBridgeArtifact.desktopJarUrl
                  : selected.downloadUrl,
              androidApkUrl: Platform.isAndroid
                  ? selected.downloadUrl
                  : ShonenXExtensionService.defaultBridgeArtifact.androidApkUrl,
            );

      await service.provisionJvmRuntime(
        force: shouldForceBridge,
        forceJre: forceJre,
        artifactOverride: artifactOverride,
        onProgress: (p) {
          if (!mounted) return;
          setState(() {
            _status = p.stage;
            _progress = p.progress;
          });
        },
      );
      await service.framework.runtimes.acquireTransport('jvm');
      await service.refreshAvailableSources(forceRefresh: true);
      await service.refreshInstalledSources();
      final installedTag = selectedTag ?? _latestVersion;
      if (installedTag != null) {
        await ref
            .read(sharedPreferencesProvider)
            .setString(kRuntimeHostVersionKey, installedTag);
      }
      ref.invalidate(runtimeUpdateProvider);
      ref.invalidate(jvmRuntimeReadyProvider);
      ref.read(enabledExtensionManagersProvider.notifier).enableAll([
        'aniyomi',
        'kotatsu',
        'cloudstream',
        'sora',
      ]);
      ref.invalidateAllSources();
      if (!mounted) return;
      setState(() {
        _busy = false;
        _progress = null;
        _isAvailable = true;
        if (installedTag != null) {
          _installedVersion = installedTag;
          _selectedVersion = installedTag;
        }
        _status = 'JVM Runtime Ready';
      });
      widget.onComplete?.call();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _progress = null;
        _error = e.toString();
        _status = 'Setup failed';
      });
    }
  }

  Future<void> _removeRuntime() async {
    final service = ShonenXExtensionService.instance;
    if (service == null) return;

    final dependents = service.framework.enginesRequiringRuntime('jvm');
    final engineNames = dependents.isEmpty
        ? 'no engines'
        : dependents.map((e) => e.displayName).join(', ');
    final dependentIds = dependents.map((e) => e.id).toSet();
    final installedCount = service.installedSources
        .where((s) => dependentIds.contains(s.engineId))
        .length;

    final theme = Theme.of(context);
    final confirmed = await AppDialog.show<bool>(
      context: context,
      title: context.t.extensions.removeJvmRuntime,
      icon: Icon(Icons.delete_forever_rounded, color: theme.colorScheme.error),
      child: Text(
        'This deletes the provisioned Java runtime and all extensions that '
        'depend on it ($engineNames). '
        '${installedCount > 0 ? '$installedCount installed extension(s) will be removed. ' : ''}'
        'Repositories are kept, but extensions must be reinstalled after '
        'setting the runtime up again.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.t.common.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(context.t.common.remove),
        ),
      ],
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _busy = true;
      _error = null;
      _status = 'Removing runtime and dependent extensions...';
      _progress = null;
    });

    try {
      final report = await service.removeRuntime('jvm');
      await ref.read(sharedPreferencesProvider).remove(kRuntimeHostVersionKey);
      ref
          .read(enabledExtensionManagersProvider.notifier)
          .disableAll(report.dependentEngineIds);
      ref.invalidate(runtimeUpdateProvider);
      ref.invalidate(jvmRuntimeReadyProvider);
      ref.invalidateAllSources();

      if (!mounted) return;
      setState(() {
        _busy = false;
        _isAvailable = false;
        _installedVersion = null;
        _progress = null;
        _status = report.runtimeRemoved
            ? 'Runtime removed'
            : 'Runtime partially removed';
        if (report.hasWarnings) {
          _error = report.warnings.join('\n');
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _progress = null;
        _error = e.toString();
        _status = 'Removal failed';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final jvm = ShonenXExtensionService.instance?.framework.runtimes.find(
      'jvm',
    );
    final isReady = jvm?.status.isReady ?? false;
    final isSupported =
        jvm == null || jvm.supportedPlatforms.contains(HostPlatform.current);

    final (containerColor, onContainerColor, statusIcon) = _error != null
        ? (cs.errorContainer, cs.onErrorContainer, Icons.error_outline_rounded)
        : _hasUpdate
        ? (
            cs.tertiaryContainer,
            cs.onTertiaryContainer,
            Icons.system_update_rounded,
          )
        : isReady
        ? (
            cs.primaryContainer,
            cs.onPrimaryContainer,
            Icons.check_circle_rounded,
          )
        : (
            cs.surfaceContainerHigh,
            cs.onSurface,
            Icons.download_for_offline_rounded,
          );

    return AppSheet(
      title: context.t.extensions.extensionRuntime,
      subtitle: _platformBackendLabel,
      titleIcon: Icons.memory_rounded,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardGrid(
            rows: [
              [
                AppCardGridItem(
                  color: containerColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Icon(statusIcon, size: 22, color: onContainerColor),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _status,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: onContainerColor,
                          ),
                        ),
                      ),
                      if (_checkingUpdate)
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: onContainerColor,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              [
                AppCardGridItem(
                  child: _GridMetricTile(
                    icon: Icons.inventory_2_rounded,
                    label: 'Installed',
                    value:
                        _installedVersion ??
                        (isReady ? 'Legacy / Unknown' : 'Not installed'),
                  ),
                ),
                AppCardGridItem(
                  child: _GridMetricTile(
                    icon: Icons.new_releases_rounded,
                    label: 'Latest',
                    value:
                        _latestVersion ??
                        (_checkingUpdate ? 'Checking...' : 'Unavailable'),
                    valueColor: _hasUpdate ? cs.tertiary : null,
                  ),
                ),
              ],
              if (_releases.isNotEmpty)
                [
                  AppCardGridItem(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.history_rounded,
                          size: 18,
                          color: cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          context.t.extensions.release,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        AppDropdown<String>(
                          value: _releases.any((r) => r.tag == _selectedVersion)
                              ? _selectedVersion
                              : _releases.first.tag,
                          isExpanded: false,
                          compact: true,
                          hint: 'Select release',
                          items: _releases
                              .map(
                                (r) => DropdownMenuItem<String>(
                                  value: r.tag,
                                  child: Text(
                                    r.tag == _latestVersion
                                        ? '${r.tag} (latest)'
                                        : r.tag,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: _busy
                              ? null
                              : (val) {
                                  if (val != null) {
                                    setState(() => _selectedVersion = val);
                                  }
                                },
                        ),
                      ],
                    ),
                  ),
                ],
              if (jvm is JvmRuntimeProvider)
                [
                  AppCardGridItem(
                    child: _GridMetricTile(
                      icon: Icons.folder_rounded,
                      label: 'Bridge Path',
                      value: jvm.defaultBridgePath,
                      monospace: true,
                    ),
                  ),
                ],
              if (_error != null)
                [
                  AppCardGridItem(
                    color: cs.errorContainer.withValues(alpha: 0.6),
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      _error!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onErrorContainer,
                      ),
                    ),
                  ),
                ],
            ],
          ),
          if (_progress != null) ...[
            const SizedBox(height: 14),
            AppProgressIndicator(
              type: AppProgressType.linear,
              value: _progress,
            ),
          ],
          const SizedBox(height: 16),
          if (isSupported && isReady)
            AppActionButtonGroup(
              expandItems: true,
              variant: AppActionGroupVariant.tonal,
              items: [
                AppActionItem(
                  icon:
                      (_selectedVersion != null &&
                          _selectedVersion != _installedVersion)
                      ? Icons.download_rounded
                      : (_hasUpdate
                            ? Icons.system_update_rounded
                            : Icons.refresh_rounded),
                  label:
                      (_selectedVersion != null &&
                          _selectedVersion != _installedVersion)
                      ? 'Install $_selectedVersion'
                      : (_hasUpdate
                            ? 'Update ($_latestVersion)'
                            : 'Reinitialize Bridge'),
                  backgroundColor: _hasUpdate ? cs.tertiary : cs.primary,
                  foregroundColor: _hasUpdate ? cs.onTertiary : cs.onPrimary,
                  enabled: !_busy,
                  onTap: _busy
                      ? null
                      : () => _provisionAndInit(forceJre: false),
                ),
                AppActionItem(
                  icon: Icons.restart_alt_rounded,
                  label: context.t.extensions.forceReinitialize,
                  tooltip: context.t.extensions.reDownloadBridgeJre,
                  isDestructive: true,
                  enabled: !_busy,
                  onTap: _busy ? null : () => _provisionAndInit(forceJre: true),
                ),
              ],
            )
          else
            AppButton(
              label: !isSupported
                  ? 'Unsupported Platform'
                  : (_selectedVersion != null &&
                        _selectedVersion != _installedVersion)
                  ? 'Install $_selectedVersion'
                  : _hasUpdate
                  ? 'Update Runtime ($_latestVersion)'
                  : 'Provision & Initialize',
              isLoading: _busy,
              onPressed: (_busy || !isSupported)
                  ? null
                  : () => _provisionAndInit(forceJre: false),
            ),
          if (isSupported && _isAvailable) ...[
            const SizedBox(height: 6),
            Center(
              child: AppButton(
                label: context.t.extensions.removeRuntimeExtensions,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                foregroundColor: cs.error,
                onPressed: _busy ? null : _removeRuntime,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GridMetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool monospace;

  const _GridMetricTile({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.monospace = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(icon, size: 15, color: cs.onSurfaceVariant),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          value,
          maxLines: monospace ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: monospace ? 11 : null,
            fontFamily: monospace ? 'monospace' : null,
            color: valueColor ?? cs.onSurface,
          ),
        ),
      ],
    );
  }
}
