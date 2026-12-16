import 'package:collection/collection.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/extensions/models/unified_source.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx/source_engine/utils/source_invalidation.dart';

final extensionsControllerProvider =
    NotifierProvider.autoDispose<ExtensionsController, Set<String>>(
      ExtensionsController.new,
    );

class ExtensionsController extends Notifier<Set<String>> {
  SharedPreferences get _storage => ref.read(sharedPreferencesProvider);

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
        await service.refreshAvailableSources(forceRefresh: true);
        if (!ref.mounted) return;
        await service.refreshInstalledSources();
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
    final keepAlive = ref.mounted ? ref.keepAlive() : null;
    _addProcessing(processingKeys);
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
      keepAlive?.close();
    }
  }

  void _notify(BuildContext context, String message, AppSnackbarType type) {
    if (!context.mounted) return;
    AppSnackbar.show(context, message: message, type: type);
  }

  Future<void> installSource(BuildContext context, UnifiedSource source) async {
    final ext = source.bridgeSource;
    final service = ShonenXExtensionService.instance;
    if (ext == null || service == null) return;
    await _runTrackedOperation(
      processingKeys: [source.id],
      action: () async {
        await service.framework.install(ext);
        await service.refreshInstalledSources(engineId: ext.engineId);
        _invalidateSourcesIfMounted();
        if (context.mounted) {
          _notify(context, '${source.name} installed', AppSnackbarType.success);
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
            if (context.mounted) {
              _notify(
                context,
                'Failed to uninstall ${source.name}: $e',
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
  ) async {
    final service = ShonenXExtensionService.instance;
    final ext =
        source.bridgeSource ??
        service?.findInstalledSource(id: source.id, name: source.name);
    if (service == null || ext == null) return;
    await _runTrackedOperation(
      processingKeys: [source.id],
      action: () async {
        await service.framework.engines.require(ext.engineId).update(ext);
        await service.refreshInstalledSources(engineId: ext.engineId);
        _invalidateSourcesIfMounted();
      },
    );
  }

  Future<void> updateVariantGroup(
    BuildContext context,
    String name,
    fw.MediaType type,
  ) async {
    final service = ShonenXExtensionService.instance;
    if (service == null) return;
    await _runTrackedOperation(
      processingKeys: [name],
      action: () async {
        final seenPackages = <String>{};
        for (final s in service.installedSources.where((e) => e.name == name)) {
          final pkgKey =
              '${s.engineId}:${s.metadata['pkgName'] ?? s.metadata['jarName'] ?? s.id}';
          if (!seenPackages.add(pkgKey)) continue;
          await service.framework.engines.require(s.engineId).update(s);
        }
        await service.refreshInstalledSources();
        _invalidateSourcesIfMounted();
      },
    );
  }

  Future<void> updateAllSources(BuildContext context) async {
    final service = ShonenXExtensionService.instance;
    if (service == null) return;
    await _runTrackedOperation(
      processingKeys: const [],
      action: () async {
        for (final ext in service.installedSources.where((s) => s.hasUpdate)) {
          await service.framework.engines.require(ext.engineId).update(ext);
        }
        await service.refreshInstalledSources();
        _invalidateSourcesIfMounted();
        if (context.mounted) {
          _notify(context, 'Updated all extensions', AppSnackbarType.success);
        }
      },
      onError: (e) {
        if (context.mounted) {
          _notify(
            context,
            'Failed to update extensions: $e',
            AppSnackbarType.error,
          );
        }
      },
    );
  }

  Future<void> refreshAll(BuildContext context) async {
    final service = ShonenXExtensionService.instance;
    if (service == null) return;
    await _runTrackedOperation(
      processingKeys: const [],
      action: () async {
        await service.refreshAvailableSources(forceRefresh: true);
        await service.refreshInstalledSources();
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
    fw.MediaType.anime => 'source_order_ANIME',
    fw.MediaType.manga => 'source_order_MANGA',
    fw.MediaType.novel => 'source_order_NOVEL',
    fw.MediaType.video => 'source_order_VIDEO',
  };

  Future<void> setDefaultSource(UnifiedSource source, fw.MediaType type) async {
    await _runTrackedOperation(
      processingKeys: const [],
      action: () async {
        if (!ref.mounted) return;
        final storage = _storage;
        final keys = isWatchType(type)
            ? const ['source_order_VIDEO', 'source_order_ANIME']
            : [orderPrefKey(type)];
        for (final prefKey in keys) {
          final order = storage.getStringList(prefKey) ?? [];
          final newOrder = [source.id, ...order.where((id) => id != source.id)];
          await storage.setStringList(prefKey, newOrder);
        }
        if (!ref.mounted) return;
        if (isWatchType(type)) {
          ref.invalidate(installedAnimeSourcesProvider);
          ref.invalidate(installedVideoSourcesProvider);
        } else if (type == fw.MediaType.manga) {
          ref.invalidate(installedMangaSourcesProvider);
        } else {
          ref.invalidate(installedNovelSourcesProvider);
        }
      },
    );
  }

  bool isDefaultSource(
    UnifiedSource source,
    fw.MediaType type,
    List<SourceInfo>? availableList,
  ) {
    if (!ref.mounted) return false;
    final prefKey = orderPrefKey(type);
    final order = _storage.getStringList(prefKey) ?? [];
    if (order.isNotEmpty) {
      return order.first == source.id;
    }
    return availableList != null &&
        availableList.isNotEmpty &&
        availableList.first.id == source.id;
  }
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
    required List<SourceInfo> animeSources,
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
        fw.MediaType.anime || fw.MediaType.video => () {
          final seen = <String>{};
          return [
            for (final s in [...videoSources, ...animeSources])
              if (seen.add(s.id)) s,
          ];
        }(),
        fw.MediaType.manga => mangaSources,
        fw.MediaType.novel => novelSources,
      };
      final installedMap = {for (final e in installedList) e.id: e};
      final validSources = sources
          .where(
            (s) =>
                s.type == SourceType.inbuilt || installedMap.containsKey(s.id),
          )
          .toList();
      unified = validSources
          .map((s) => UnifiedSource.fromSourceInfo(s, installedMap[s.id]))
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
    required List<SourceInfo> animeSources,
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
      animeSources: animeSources,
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
    final inbuiltGroupedByName = <String, List<UnifiedSource>>{};
    final extensionGroupedByName = <String, List<UnifiedSource>>{};

    for (final s in filteredSources) {
      if (s.isInbuilt) {
        inbuiltGroupedByName.putIfAbsent(s.name, () => []).add(s);
      } else {
        extensionGroupedByName.putIfAbsent(s.name, () => []).add(s);
      }
    }

    final groupedByLang = <String, Map<String, List<UnifiedSource>>>{};
    if (inbuiltGroupedByName.isNotEmpty) {
      groupedByLang['Inbuilt'] = inbuiltGroupedByName;
    }

    for (final name in extensionGroupedByName.keys) {
      final sources = extensionGroupedByName[name]!;
      var groupLang = 'All';
      if (sources.length > 1) {
        sources.sort((a, b) {
          int rank(String? lang) {
            final l = (lang ?? '').toLowerCase();
            if (l == 'all' || l == 'multi') return 0;
            if (l == 'en' || l == 'english') return 1;
            return 2;
          }

          final r = rank(a.lang).compareTo(rank(b.lang));
          if (r != 0) return r;
          return (a.lang ?? '').compareTo(b.lang ?? '');
        });
        final distinctLangs = sources
            .map((s) => (s.lang ?? 'all').toLowerCase())
            .toSet();
        if (distinctLangs.length == 1) {
          groupLang = sources.first.lang ?? 'All';
        } else {
          final allVariant = sources
              .where(
                (s) =>
                    s.lang?.toLowerCase() == 'all' ||
                    s.lang?.toLowerCase() == 'multi',
              )
              .firstOrNull;
          groupLang = allVariant?.lang ?? 'All';
        }
      } else {
        groupLang = sources.first.lang ?? 'All';
      }

      final displayLang =
          (groupLang.toLowerCase() == 'all' ||
              groupLang.toLowerCase() == 'multi')
          ? 'All'
          : groupLang.toUpperCase();
      groupedByLang.putIfAbsent(displayLang, () => {})[name] = sources;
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
        sortedNames.sort();
      }
      sortedResult[lang] = {
        for (final name in sortedNames) name: nameGroups[name]!,
      };
    }

    return sortedResult;
  }
}
