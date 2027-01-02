import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/core/router/app_router.dart';
import 'package:shonenx/features/extensions/models/unified_source.dart';
import 'package:shonenx/features/extensions/presentation/utils/extension_discovery.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/utils/source_invalidation.dart';

final extensionsControllerProvider =
    NotifierProvider.autoDispose<ExtensionsController, Set<String>>(
      ExtensionsController.new,
    );

final extensionOperationCountProvider =
    NotifierProvider<ExtensionOperationCount, int>(ExtensionOperationCount.new);

class ExtensionOperationCount extends Notifier<int> {
  @override
  int build() => 0;

  void started() {
    state++;
  }
  void finished() {
    if (state > 0) state--;
  }
}

class ExtensionsController extends Notifier<Set<String>> {
  static const updateOperation = 'extension-update-operation';
  static const checkOperation = 'extension-check-operation';

  @override
  Set<String> build() {
    _checkForUpdatesInBackground();
    return {};
  }

  void _checkForUpdatesInBackground() {
    Future.microtask(() async {
      if (!ref.mounted) return;
      final service = ShonenXExtensionService.instance;
      if (service == null) return;
      try {
        await service.checkForUpdates();
        if (!ref.mounted) return;
        _invalidateSourcesIfMounted();
      } catch (_) {}
    });
  }

  void _invalidateSourcesIfMounted() {
    if (ref.mounted) {
      ref.invalidateAllSources();
    }
  }

  void _addProcessing(Iterable<String> keys) {
    if (!ref.mounted || keys.isEmpty) return;
    state = {...state, ...keys};
  }

  void _removeProcessing(Iterable<String> keys) {
    if (!ref.mounted || keys.isEmpty) return;
    state = {...state}..removeAll(keys);
  }

  Future<void> _runTrackedOperation({
    required Iterable<String> processingKeys,
    required Future<void> Function() action,
    void Function(Object error)? onError,
  }) async {
    // Keep the autoDispose provider alive until in-flight operations finish so
    // background installs still update state and invalidate sources cleanly.
    if (!ref.mounted || processingKeys.any(state.contains)) return;
    final keepAlive = ref.keepAlive();
    _addProcessing(processingKeys);
    final activity = ref.read(extensionOperationCountProvider.notifier);
    activity.started();
    try {
      await action();
    } catch (e) {
      if (onError != null) {
        onError(e);
      } else {
        rethrow;
      }
    } finally {
      _removeProcessing(processingKeys);
      activity.finished();
      keepAlive.close();
    }
  }

  void _notify(BuildContext context, String message, AppSnackbarType type) {
    if (!context.mounted) return;
    AppSnackbar.show(context, message: message, type: type);
  }

  Future<void> installSource(BuildContext context, UnifiedSource source) async {
    final notificationContext = rootNavigatorKey.currentContext ?? context;
    final ext = source.bridgeSource;
    final service = ShonenXExtensionService.instance;
    if (ext == null || service == null) return;
    await _runTrackedOperation(
      processingKeys: [source.id],
      action: () async {
        await service.framework.install(ext);
        await service.refreshInstalledSources(engineId: ext.engineId);
        _invalidateSourcesIfMounted();
        if (notificationContext.mounted) {
          final installed =
              service.installedSources
                  .where((item) => item.uniqueKey == ext.uniqueKey)
                  .firstOrNull ??
              ext;
          if (ref.mounted) {
            showExtensionInstalled(
              notificationContext,
              installed,
              ref.read(contentPrefsProvider).enabledMediaTypes,
            );
          } else {
            _notify(
              notificationContext,
              '${source.name} installed',
              AppSnackbarType.success,
            );
          }
        }
      },
      onError: (e) {
        if (context.mounted) {
          _notify(
            context,
            'Failed to install ${source.name}: $e',
            AppSnackbarType.error,
          );
        }
      },
    );
  }

  Future<void> installVariantGroup(
    BuildContext context,
    String name,
    List<UnifiedSource> groupSources,
  ) async {
    final service = ShonenXExtensionService.instance;
    if (service == null) return;
    final keys = {...groupSources.map((s) => s.id), name};
    await _runTrackedOperation(
      processingKeys: keys,
      action: () async {
        for (final source in groupSources) {
          if (source.bridgeSource != null) {
            await service.framework.install(source.bridgeSource!);
          }
        }
        await service.refreshInstalledSources();
        _invalidateSourcesIfMounted();
        if (context.mounted) {
          _notify(
            context,
            'Installed all variants of $name',
            AppSnackbarType.success,
          );
        }
      },
      onError: (e) {
        if (context.mounted) {
          _notify(
            context,
            'Failed to install variants of $name: $e',
            AppSnackbarType.error,
          );
        }
      },
    );
  }

  void uninstallVariantGroup(
    BuildContext context,
    String name,
    List<UnifiedSource> groupSources,
    fw.MediaType type,
  ) {
    ConfirmationBottomSheet.show(
      context,
      title: 'Uninstall $name',
      message: 'Are you sure you want to uninstall all variants of $name?',
      confirmText: 'Uninstall',
      isDestructive: true,
      onConfirm: () async {
        final service = ShonenXExtensionService.instance;
        if (service == null) return;
        await _runTrackedOperation(
          processingKeys: [name],
          action: () async {
            final seenPackages = <String>{};
            for (final s in groupSources) {
              if (!seenPackages.add(s.extensionGroupKey)) continue;
              if (s.bridgeSource != null) {
                await service.framework.uninstall(s.bridgeSource!);
              }
            }
            await service.refreshInstalledSources();
            _invalidateSourcesIfMounted();
          },
          onError: (e) {
            if (context.mounted) {
              _notify(
                context,
                'Failed to uninstall $name: $e',
                AppSnackbarType.error,
              );
            }
          },
        );
      },
    );
  }

  void uninstallSource(
    BuildContext context,
    UnifiedSource source,
    fw.MediaType type,
  ) {
    ConfirmationBottomSheet.show(
      context,
      title: 'Uninstall ${source.name}',
      message: 'Are you sure you want to uninstall ${source.name}?',
      confirmText: 'Uninstall',
      isDestructive: true,
      onConfirm: () async {
        final service = ShonenXExtensionService.instance;
        final ext =
            source.bridgeSource ??
            service?.findInstalledSource(id: source.id, name: source.name);
        if (service == null || ext == null) {
          if (context.mounted) {
            _notify(
              context,
              'Could not locate installed source ${source.name}',
              AppSnackbarType.error,
            );
          }
          return;
        }
        await _runTrackedOperation(
          processingKeys: [source.id],
          action: () async {
            await service.framework.uninstall(ext);
            await service.refreshInstalledSources(engineId: ext.engineId);
            _invalidateSourcesIfMounted();
          },
          onError: (e) {
            if (!context.mounted) return;
            _showForceDeleteFallbackSheet(context, service, ext, source.name, e);
          },
        );
      },
    );
  }

  void _showForceDeleteFallbackSheet(
    BuildContext context,
    ShonenXExtensionService service,
    fw.ExtensionSource ext,
    String displayName,
    Object error,
  ) {
    ConfirmationBottomSheet.show(
      context,
      title: 'Force delete $displayName?',
      message:
          'Normal uninstall failed:\n$error\n\n'
          'Force delete removes only this extension\'s local files and cached '
          'entry without affecting your other extensions. If a file is locked '
          'by the runtime, restart ShonenX and try again.',
      confirmText: 'Force delete',
      isDestructive: true,
      onConfirm: () async {
        await _runTrackedOperation(
          processingKeys: [ext.id],
          action: () async {
            final result = await service.forceDeleteSource(ext);
            _invalidateSourcesIfMounted();
            if (!context.mounted) return;
            if (result.hasErrors) {
              _notify(
                context,
                'Force delete partially completed for $displayName: '
                '${result.remainingErrors.join('; ')}',
                AppSnackbarType.error,
              );
            } else {
              _notify(
                context,
                'Force deleted $displayName',
                AppSnackbarType.success,
              );
            }
          },
          onError: (e) {
            if (context.mounted) {
              _notify(
                context,
                'Force delete failed for $displayName: $e',
                AppSnackbarType.error,
              );
            }
          },
        );
      },
    );
  }

  Future<void> updateSource(
    BuildContext context,
    UnifiedSource source,
    fw.MediaType type,
  ) => _updateSources(context, [if (source.bridgeSource != null) source.bridgeSource!]);

  Future<void> updateVariantGroup(
    BuildContext context,
    String name,
    List<UnifiedSource> groupSources,
  ) => _updateSources(context, groupSources.map((s) => s.bridgeSource).nonNulls);

  Future<void> updateAllSources(BuildContext context) async {
    final service = ShonenXExtensionService.instance;
    if (service == null) return;
    await _updateSources(context, service.installedSources);
  }

  Future<void> _updateSources(
    BuildContext context,
    Iterable<fw.ExtensionSource> sources,
  ) async {
    final service = ShonenXExtensionService.instance;
    if (service == null) return;
    String packageKey(fw.ExtensionSource s) =>
        s.packageName == null ? s.uniqueKey : s.packageKey;
    final outdated = sources.where((s) => s.hasUpdate).toList();
    if (outdated.isEmpty) return;
    final packages = {for (final s in outdated) packageKey(s): s};
    final keys = {
      updateOperation,
      for (final s in service.installedSources)
        if (packages.containsKey(packageKey(s))) ...[s.id, s.name],
      for (final s in outdated) ...[s.id, s.name],
    };

    await _runTrackedOperation(
      processingKeys: keys,
      action: () async {
        final failed = <String>[];
        try {
          await service.checkForUpdates();
          for (final source in packages.values) {
            try {
              await service.framework.update(source);
            } catch (e, st) {
              failed.add(source.name);
              AppLogger.w('Extensions', 'Failed to update ${source.name}', e, st);
            }
          }
        } finally {
          await service.refreshInstalledSources();
          _invalidateSourcesIfMounted();
        }

        final updated = packages.length - failed.length;
        _notify(
          context,
          failed.isEmpty
              ? 'Updated $updated extension(s)'
              : 'Updated $updated. Failed: ${failed.join(', ')}',
          failed.isEmpty ? AppSnackbarType.success : AppSnackbarType.error,
        );
      },
      onError: (e) => _notify(context, 'Failed to update extensions: $e', AppSnackbarType.error),
    );
  }

  Future<void> refreshAll(BuildContext context) async {
    final service = ShonenXExtensionService.instance;
    if (service == null || state.isNotEmpty) return;
    await _runTrackedOperation(
      processingKeys: const [checkOperation],
      action: () async {
        await service.checkForUpdates(force: true);
        _invalidateSourcesIfMounted();
        if (context.mounted) {
          _notify(
            context,
            'Checked for extension updates',
            AppSnackbarType.info,
          );
        }
      },
      onError: (e) {
        if (context.mounted) {
          _notify(
            context,
            'Failed to check for updates: $e',
            AppSnackbarType.error,
          );
        }
      },
    );
  }

  static bool isWatchType(fw.MediaType type) =>
      type == fw.MediaType.video || type == fw.MediaType.anime;

  static String orderPrefKey(fw.MediaType type) => switch (type) {
    fw.MediaType.anime || fw.MediaType.video => 'source_order_VIDEO',
    fw.MediaType.manga => 'source_order_MANGA',
    fw.MediaType.novel => 'source_order_NOVEL',
  };
}

class ExtensionsService {
  static List<String> getAvailableLanguages() {
    final langs = <String>{'All'};
    final service = ShonenXExtensionService.instance;
    if (service != null) {
      for (final e in [
        ...service.availableSources,
        ...service.installedSources,
      ]) {
        langs.add(e.lang);
      }
    }
    return langs.toList()..sort();
  }

  static List<UnifiedSource> getFilteredSources({
    required fw.MediaType type,
    required bool isInstalled,
    required String engineFilter,
    required String repoFilter,
    required String searchQuery,
    required String langFilter,
    required List<SourceInfo> mangaSources,
    required List<SourceInfo> novelSources,
    required List<SourceInfo> videoSources,
    required List<String> enabledManagers,
  }) {
    final service = ShonenXExtensionService.instance;
    bool matches(fw.MediaType candidate) =>
        ExtensionsController.isWatchType(type)
        ? ExtensionsController.isWatchType(candidate)
        : candidate == type;

    final installedList =
        (service?.installedSources ?? const <fw.ExtensionSource>[])
            .where((e) => matches(e.mediaType))
            .toList();
    final availableList =
        (service?.availableSources ?? const <fw.ExtensionSource>[])
            .where((e) => matches(e.mediaType))
            .toList();

    List<UnifiedSource> unified = [];
    if (isInstalled) {
      final sources = switch (type) {
        fw.MediaType.anime || fw.MediaType.video => videoSources,
        fw.MediaType.manga => mangaSources,
        fw.MediaType.novel => novelSources,
      };
      final installedMap = {
        for (final e in installedList) (e.engineId, e.id): e,
      };
      final validSources = sources
          .where(
            (s) =>
                s.type == SourceType.inbuilt ||
                installedMap.containsKey((s.engineId, s.id)),
          )
          .toList();
      unified = validSources
          .map(
            (s) => UnifiedSource.fromSourceInfo(
              s,
              s.type == SourceType.inbuilt
                  ? null
                  : installedMap[(s.engineId, s.id)],
            ),
          )
          .toList();
    } else {
      final installedKeys = <String>{
        for (final e in installedList) ...[
          e.id.toLowerCase(),
          for (final key in const [
            'pkgName',
            'internalName',
            'sourceId',
            'jarName',
          ])
            if (e.metadata[key] != null &&
                e.metadata[key].toString().isNotEmpty)
              e.metadata[key].toString().toLowerCase(),
        ],
      };
      final uninstalledAvailable = availableList.where((s) {
        final keys = [
          s.id.toLowerCase(),
          for (final key in const [
            'pkgName',
            'internalName',
            'sourceId',
            'jarName',
          ])
            if (s.metadata[key] != null &&
                s.metadata[key].toString().isNotEmpty)
              s.metadata[key].toString().toLowerCase(),
        ];
        if (keys.any(installedKeys.contains)) return false;
        return enabledManagers.contains(s.engineId);
      }).toList();
      unified = uninstalledAvailable
          .map((s) => UnifiedSource.fromBridgeSource(s))
          .toList();
    }

    final normalizedEngine = engineFilter.toLowerCase();
    final normalizedRepo = repoFilter == 'All'
        ? null
        : ExtensionAdapter.repoKey(repoFilter);
    final filteredSources = unified.where((s) {
      final name = s.name.toLowerCase();
      final id = s.id.toLowerCase();
      final query = searchQuery.toLowerCase();
      if (langFilter != 'All') {
        final sLang = s.lang ?? 'all';
        if (sLang.toLowerCase() != langFilter.toLowerCase()) {
          return false;
        }
      }
      if (normalizedEngine != 'all') {
        final mId = s.bridgeSource?.engineId.toLowerCase() ?? '';
        if (s.isInbuilt) {
          if (normalizedEngine != 'inbuilt') return false;
        } else if (mId != normalizedEngine) {
          return false;
        }
      }
      if (normalizedRepo != null) {
        final rUrl = s.bridgeSource?.repoUrl;
        if (s.isInbuilt || rUrl == null || rUrl.isEmpty) return false;
        if (ExtensionAdapter.repoKey(rUrl) != normalizedRepo) {
          return false;
        }
      }
      return name.contains(query) || id.contains(query);
    }).toList();

    final uniqueSources = <String, UnifiedSource>{};
    for (final s in filteredSources) {
      uniqueSources[s.id] = s;
    }
    return uniqueSources.values.toList();
  }

  static int getSourcesTabCount({
    required fw.MediaType type,
    required bool isInstalled,
    required String engineFilter,
    required String repoFilter,
    required String searchQuery,
    required String langFilter,
    required List<SourceInfo> mangaSources,
    required List<SourceInfo> novelSources,
    required List<SourceInfo> videoSources,
    required List<String> enabledManagers,
  }) {
    return getFilteredSources(
      type: type,
      isInstalled: isInstalled,
      engineFilter: engineFilter,
      repoFilter: repoFilter,
      searchQuery: searchQuery,
      langFilter: langFilter,
      mangaSources: mangaSources,
      novelSources: novelSources,
      videoSources: videoSources,
      enabledManagers: enabledManagers,
    ).length;
  }

  static Map<String, Map<String, List<UnifiedSource>>> groupSourcesByLanguage(
    List<UnifiedSource> filteredSources,
    bool isInstalled,
    List<String> order,
  ) {
    final byRuntimeSource = {
      for (final source in filteredSources) source.runtimeSource: source,
    };
    final groupedByLang = <String, Map<String, List<UnifiedSource>>>{};
    for (final group in fw.ExtensionSource.groupBySource(byRuntimeSource.keys)) {
      final sources = [
        for (final source in group.sources) byRuntimeSource[source]!,
      ];
      final lang = group.languages.length == 1 ? group.languages.single : 'all';
      final displayLang = sources.first.isInbuilt
          ? 'Inbuilt'
          : (lang == 'all' || lang == 'multi' ? 'All' : lang.toUpperCase());
      groupedByLang.putIfAbsent(displayLang, () => {})[group.key] = sources;
    }

    final sortedLangs = groupedByLang.keys.toList()
      ..sort((a, b) {
        if (a == 'Inbuilt') return -1;
        if (b == 'Inbuilt') return 1;
        if (a == 'All') return -1;
        if (b == 'All') return 1;
        return a.compareTo(b);
      });

    final sortedResult = <String, Map<String, List<UnifiedSource>>>{};
    for (final lang in sortedLangs) {
      final nameGroups = groupedByLang[lang]!;
      final sortedNames = nameGroups.keys.toList();
      if (isInstalled && order.isNotEmpty) {
        final orderMap = {for (int i = 0; i < order.length; i++) order[i]: i};
        sortedNames.sort((a, b) {
          final minA = nameGroups[a]!
              .map((s) => orderMap[s.id] ?? 9999)
              .reduce((v, e) => v < e ? v : e);
          final minB = nameGroups[b]!
              .map((s) => orderMap[s.id] ?? 9999)
              .reduce((v, e) => v < e ? v : e);
          return minA.compareTo(minB);
        });
      } else {
        sortedNames.sort((a, b) {
          final nameCmp = nameGroups[a]!.first.name.compareTo(
            nameGroups[b]!.first.name,
          );
          return nameCmp != 0 ? nameCmp : a.compareTo(b);
        });
      }
      sortedResult[lang] = {
        for (final name in sortedNames) name: nameGroups[name]!,
      };
    }

    return sortedResult;
  }
}

