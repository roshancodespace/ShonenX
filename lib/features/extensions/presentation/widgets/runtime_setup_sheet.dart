import 'dart:io';

import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/extensions/providers/runtime_update_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx/source_engine/utils/source_invalidation.dart';

Future<void> showRuntimeSetupSheet(
  BuildContext context,
  WidgetRef ref, {
  VoidCallback? onComplete,
  String? updateVersion,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => RuntimeSetupSheet(
      onComplete: onComplete,
      updateVersion: updateVersion,
    ),
  );
}

class RuntimeSetupSheet extends ConsumerStatefulWidget {
  final VoidCallback? onComplete;
  final String? updateVersion;

  const RuntimeSetupSheet({
    super.key,
    this.onComplete,
    this.updateVersion,
  });

  @override
  ConsumerState<RuntimeSetupSheet> createState() => _RuntimeSetupSheetState();
}

class _RuntimeSetupSheetState extends ConsumerState<RuntimeSetupSheet> {
  bool _busy = false;
  String _status = 'Checking runtime...';
  double? _progress;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkInitialState();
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
    if (avail && !jvm.status.isReady) {
      await jvm.initialize();
      await service.refreshInstalledSources();
      ref.invalidateAllSources();
    }
    if (!mounted) return;
    setState(() {
      if (widget.updateVersion != null) {
        _status = 'Runtime update available (${widget.updateVersion})';
      } else {
        _status = jvm.status.isReady
            ? 'JVM Runtime Ready'
            : (avail ? 'Provisioned (ready to initialize)' : 'Provisioning required');
      }
    });
    if (jvm.status.isReady && widget.updateVersion == null) {
      widget.onComplete?.call();
    }
  }

  Future<void> _provisionAndInit() async {
    setState(() {
      _busy = true;
      _error = null;
      _status = 'Provisioning runtime...';
      _progress = null;
    });
    try {
      final service = await ShonenXExtensionService.ensureInitialized();
      final jvm = service.framework.runtimes.find('jvm');
      final shouldForce =
          (jvm?.status.isReady ?? false) || widget.updateVersion != null;
      await service.provisionJvmRuntime(
        force: shouldForce,
        onProgress: (p) {
          if (!mounted) return;
          setState(() {
            _status = p.stage;
            _progress = p.progress;
          });
        },
      );
      await service.framework.runtimes.acquireTransport('jvm');
      await service.refreshInstalledSources();
      final installedTag =
          widget.updateVersion ?? await fetchLatestRuntimeHostTag();
      if (installedTag != null) {
        await ref
            .read(sharedPreferencesProvider)
            .setString(kRuntimeHostVersionKey, installedTag);
      }
      ref.invalidate(runtimeUpdateProvider);
      ref.read(enabledExtensionManagersProvider.notifier).enableAll([
        'aniyomi',
        'mihon',
        'kotatsu',
        'cloudstream',
        'sora',
      ]);
      ref.invalidateAllSources();
      if (!mounted) return;
      setState(() {
        _busy = false;
        _progress = null;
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

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final jvm = ShonenXExtensionService.instance?.framework.runtimes.find('jvm');
    final isReady = jvm?.status.isReady ?? false;
    final isSupported =
        jvm == null || jvm.supportedPlatforms.contains(HostPlatform.current);

    return AppBottomSheet(
      title: 'Extension Runtime Setup (${Platform.operatingSystem.toUpperCase()})',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_status, style: Theme.of(context).textTheme.titleSmall),
          if (jvm is JvmRuntimeProvider) ...[
            const SizedBox(height: 4),
            Text(
              jvm.defaultBridgePath,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
          if (_progress != null) ...[
            const SizedBox(height: 12),
            AppProgressIndicator(
              type: AppProgressType.linear,
              value: _progress,
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(color: cs.error, fontSize: 12),
            ),
          ],
          const SizedBox(height: 16),
          AppButton(
            label: !isSupported
                ? 'Unsupported Platform'
                : widget.updateVersion != null
                ? 'Update Runtime (${widget.updateVersion})'
                : (isReady ? 'Reinitialize Runtime' : 'Provision & Initialize'),
            isLoading: _busy,
            onPressed: (_busy || !isSupported) ? null : _provisionAndInit,
          ),
        ],
      ),
    );
  }
}
