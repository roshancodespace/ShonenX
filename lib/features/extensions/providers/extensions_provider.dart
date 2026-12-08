import 'package:collection/collection.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/extensions/models/unified_source.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx/source_engine/utils/source_invalidation.dart';

final extensionsControllerProvider =
    NotifierProvider<ExtensionsController, Set<String>>(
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
      final service = ShonenXExtensionService.instance;
      if (service == null) return;
      try {
        await service.refreshAvailableSources(forceRefresh: true);
        await service.refreshInstalledSources();
        ref.invalidateAllSources();
      } catch (_) {}
    });
  }

  Future<void> installSource(BuildContext context, UnifiedSource source) async {
    final ext = source.bridgeSource;
    final service = ShonenXExtensionService.instance;
    if (ext == null || service == null) return;
    state = {...state, source.id};
    try {
      await service.framework.install(ext);
      await service.refreshInstalledSources(engineId: ext.engineId);
      ref.invalidateAllSources();
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text('${source.name} installed successfully!'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text('Failed to install ${source.name}: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      state = {...state}..remove(source.id);
    }
  }

  Future<void> installVariantGroup(
    BuildContext context,
    String name,
    List<UnifiedSource> groupSources,
  ) async {
    final service = ShonenXExtensionService.instance;
    if (service == null) return;
    final ids = groupSources.map((s) => s.id).toSet();
    state = {...state, ...ids, name};
    try {
      for (final source in groupSources) {
        if (source.bridgeSource != null) {
          await service.framework.install(source.bridgeSource!);
        }
      }
      await service.refreshInstalledSources();
      ref.invalidateAllSources();
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text('Installed all variants of $name!'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text('Failed to install variants of $name: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      state = {...state}
        ..removeAll(ids)
        ..remove(name);
    }
  }

  void uninstallVariantGroup(
    BuildContext context,
    String name,
    List<UnifiedSource> groupSources,
    MediaType type,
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
        state = {...state, name};
        try {
          for (final s in groupSources) {
            if (s.bridgeSource != null) {
              await service.framework.uninstall(s.bridgeSource!);
            }
          }
          await service.refreshInstalledSources();
          ref.invalidateAllSources();
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.maybeOf(context)?.showSnackBar(
              SnackBar(
                content: Text('Failed to uninstall $name: $e'),
                backgroundColor: Theme.of(context).colorScheme.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        } finally {
          state = {...state}..remove(name);
        }
      },
    );
  }

  void uninstallSource(
    BuildContext context,
    UnifiedSource source,
    MediaType type,
  ) {
    ConfirmationBottomSheet.show(
      context,
      title: 'Uninstall ${source.name}',
      message: 'Are you sure you want to uninstall ${source.name}?',
      confirmText: 'Uninstall',
      isDestructive: true,
      onConfirm: () async {
        final service = ShonenXExtensionService.instance;
        final ext = source.bridgeSource ??
            service?.findInstalledSource(id: source.id, name: source.name);
        if (service == null || ext == null) {
          if (context.mounted) {
            ScaffoldMessenger.maybeOf(context)?.showSnackBar(
              SnackBar(
                content: Text('Could not locate installed source ${source.name}'),
                backgroundColor: Theme.of(context).colorScheme.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          return;
        }
        state = {...state, source.id};
        try {
          await service.framework.uninstall(ext);
          await service.refreshInstalledSources(engineId: ext.engineId);
          ref.invalidateAllSources();
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.maybeOf(context)?.showSnackBar(
              SnackBar(
                content: Text('Failed to uninstall ${source.name}: $e'),
                backgroundColor: Theme.of(context).colorScheme.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        } finally {
          state = {...state}..remove(source.id);
        }
      },
    );
  }

  Future<void> updateSource(
    BuildContext context,
    UnifiedSource source,
    MediaType type,
  ) async {
    final service = ShonenXExtensionService.instance;
    final ext = source.bridgeSource ??
        service?.findInstalledSource(id: source.id, name: source.name);
    if (service == null || ext == null) return;
    state = {...state, source.id};
    try {
      await service.framework.engines.require(ext.engineId).update(ext);
      await service.refreshInstalledSources(engineId: ext.engineId);
      ref.invalidateAllSources();
    } finally {
      state = {...state}..remove(source.id);
    }
  }

  Future<void> updateVariantGroup(
    BuildContext context,
    String name,
    MediaType type,
  ) async {
    final service = ShonenXExtensionService.instance;
    if (service == null) return;
    state = {...state, name};
    try {
      for (final s in service.installedSources.where(
        (e) => e.name == name,
      )) {
        await service.framework.engines.require(s.engineId).update(s);
      }
      await service.refreshInstalledSources();
      ref.invalidateAllSources();
    } finally {
      state = {...state}..remove(name);
    }
  }

  Future<void> updateAllSources(BuildContext context) async {
    final service = ShonenXExtensionService.instance;
    if (service == null) return;
    try {
      for (final ext in service.installedSources.where((s) => s.hasUpdate)) {
        await service.framework.engines.require(ext.engineId).update(ext);
      }
      await service.refreshInstalledSources();
      ref.invalidateAllSources();
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: const Text('Updated all extensions!'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text('Failed to update extensions: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> refreshAll(BuildContext context) async {
    final service = ShonenXExtensionService.instance;
    if (service == null) return;
    try {
      await service.refreshAvailableSources(forceRefresh: true);
      await service.refreshInstalledSources();
      ref.invalidateAllSources();
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(
            content: Text('Checked for extension updates'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text('Failed to check for updates: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> setDefaultSource(UnifiedSource source, MediaType type) async {
    final prefKey = type == MediaType.ANIME
        ? 'source_order_ANIME'
        : (type == MediaType.MANGA
              ? 'source_order_MANGA'
              : 'source_order_NOVEL');
    final order = _storage.getStringList(prefKey) ?? [];
    final newOrder = [source.id, ...order.where((id) => id != source.id)];
    await _storage.setStringList(prefKey, newOrder);
    ref.invalidate(availableAnimeSourcesProvider);
    ref.invalidate(availableMangaSourcesProvider);
    ref.invalidate(availableNovelSourcesProvider);
  }

  bool isDefaultSource(
    UnifiedSource source,
    MediaType type,
    List<SourceInfo>? availableList,
  ) {
    final prefKey = type == MediaType.ANIME
        ? 'source_order_ANIME'
        : (type == MediaType.MANGA
              ? 'source_order_MANGA'
              : 'source_order_NOVEL');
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
      for (final e in [...service.availableSources, ...service.installedSources]) {
        langs.add(e.lang);
      }
    }
    return langs.toList()..sort();
  }

  static fw.MediaType _toFrameworkType(MediaType type) => switch (type) {
    MediaType.ANIME => fw.MediaType.anime,
    MediaType.MANGA => fw.MediaType.manga,
    MediaType.NOVEL => fw.MediaType.novel,
    _ => fw.MediaType.anime,
  };

  static List<UnifiedSource> getFilteredSources({
    required MediaType type,
    required bool isInstalled,
    required String engineFilter,
    required String searchQuery,
    required String langFilter,
    required List<SourceInfo> animeSources,
    required List<SourceInfo> mangaSources,
    required List<SourceInfo> novelSources,
    required List<String> enabledManagers,
  }) {
    final service = ShonenXExtensionService.instance;
    final fwType = _toFrameworkType(type);
    final installedList = (service?.installedSources ?? const <fw.ExtensionSource>[])
        .where((e) => e.mediaType == fwType)
        .toList();
    final availableList = (service?.availableSources ?? const <fw.ExtensionSource>[])
        .where((e) => e.mediaType == fwType)
        .toList();

    List<UnifiedSource> unified = [];
    if (isInstalled) {
      final sources = switch (type) {
        MediaType.ANIME => animeSources,
        MediaType.MANGA => mangaSources,
        MediaType.NOVEL => novelSources,
        _ => animeSources,
      };
      final installedMap = {for (final e in installedList) e.id: e};
      final validSources = sources
          .where(
            (s) => s.type == SourceType.inbuilt || installedMap.containsKey(s.id),
          )
          .toList();
      unified = validSources
          .map((s) => UnifiedSource.fromSourceInfo(s, installedMap[s.id]))
          .toList();
    } else {
      final installedKeys = <String>{
        for (final e in installedList) ...[
          e.id.toLowerCase(),
          for (final key in const ['pkgName', 'internalName', 'sourceId', 'jarName'])
            if (e.metadata[key] != null &&
                e.metadata[key].toString().isNotEmpty)
              e.metadata[key].toString().toLowerCase(),
        ],
      };
      final uninstalledAvailable = availableList.where((s) {
        final keys = [
          s.id.toLowerCase(),
          for (final key in const ['pkgName', 'internalName', 'sourceId', 'jarName'])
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
      if (engineFilter != 'All') {
        var targetId = engineFilter.toLowerCase();
        if (targetId == 'tachiyomi') targetId = 'mihon';
        final mId = s.bridgeSource?.engineId ?? '';
        if (s.isInbuilt) {
          if (targetId != 'inbuilt') return false;
        } else if (mId.isNotEmpty && !mId.toLowerCase().contains(targetId)) {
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
    required MediaType type,
    required bool isInstalled,
    required String engineFilter,
    required String searchQuery,
    required String langFilter,
    required List<SourceInfo> animeSources,
    required List<SourceInfo> mangaSources,
    required List<SourceInfo> novelSources,
    required List<String> enabledManagers,
  }) {
    return getFilteredSources(
      type: type,
      isInstalled: isInstalled,
      engineFilter: engineFilter,
      searchQuery: searchQuery,
      langFilter: langFilter,
      animeSources: animeSources,
      mangaSources: mangaSources,
      novelSources: novelSources,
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
        final allVariant = sources
            .where(
              (s) =>
                  s.lang?.toLowerCase() == 'all' ||
                  s.lang?.toLowerCase() == 'multi',
            )
            .firstOrNull;
        if (allVariant != null) groupLang = allVariant.lang!;
        sources.removeWhere(
          (s) =>
              s.lang?.toLowerCase() == 'all' ||
              s.lang?.toLowerCase() == 'multi',
        );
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
      sortedResult[lang] = {for (final name in sortedNames) name: nameGroups[name]!};
    }

    return sortedResult;
  }
}
