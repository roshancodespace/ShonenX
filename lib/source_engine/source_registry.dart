import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/inbuilt_sources_provider.dart';

export 'addon_service.dart';
export 'models/addon_info.dart';

final extensionCatalogVersionProvider =
    NotifierProvider<ExtensionCatalogVersionNotifier, int>(
      ExtensionCatalogVersionNotifier.new,
    );

class ExtensionCatalogVersionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}

final extensionManagerProvider =
    NotifierProvider.autoDispose<ExtensionManagerNotifier, fw.ExtensionEngine?>(
      ExtensionManagerNotifier.new,
    );

class ExtensionManagerNotifier extends Notifier<fw.ExtensionEngine?> {
  SharedPreferences get _storage => ref.read(sharedPreferencesProvider);
  static const _key = 'currentManager';

  static String _normalizeEngineId(String id) {
    final clean = id.replaceAll('-desktop', '').toLowerCase();
    return switch (clean) {
      'mihon' || 'tachiyomi' => 'aniyomi',
      _ => clean,
    };
  }

  @override
  fw.ExtensionEngine? build() {
    final service = ShonenXExtensionService.instance;
    if (service == null) return null;
    final saved = _normalizeEngineId(_storage.getString(_key) ?? 'aniyomi');
    return service.framework.engines.find(saved) ??
        service.framework.engines.find('aniyomi') ??
        service.framework.engines.all.firstOrNull;
  }

  void setManager(String id) {
    final service = ShonenXExtensionService.instance;
    if (service == null) return;
    final normalized = _normalizeEngineId(id);
    final engine = service.framework.engines.find(normalized);
    if (engine != null && engine.id != state?.id) {
      state = engine;
      _storage.setString(_key, normalized);
    }
  }
}

final enabledExtensionManagersProvider =
    NotifierProvider.autoDispose<EnabledExtensionManagersNotifier, Set<String>>(
      EnabledExtensionManagersNotifier.new,
    );

class EnabledExtensionManagersNotifier extends Notifier<Set<String>> {
  SharedPreferences get _storage => ref.read(sharedPreferencesProvider);
  static const _key = 'enabledExtensionManagers';
  static const _defaultEngines = {'aniyomi', 'kotatsu', 'cloudstream', 'sora'};

  static String _normalizeEngineId(String id) =>
      ExtensionManagerNotifier._normalizeEngineId(id);

  @override
  Set<String> build() {
    final saved = _storage.getStringList(_key);
    if (saved == null) return _defaultEngines;
    final normalized = saved.map(_normalizeEngineId).toSet();
    return normalized.isEmpty ? _defaultEngines : normalized;
  }

  void toggleManager(String managerId, bool enabled) {
    final baseId = _normalizeEngineId(managerId);
    final next = Set<String>.from(state);
    if (enabled) {
      next.add(baseId);
    } else {
      next.remove(baseId);
    }
    state = next;
    _storage.setStringList(_key, next.toList());
  }

  void disableAll(List<String> managers) {
    final next = Set<String>.from(state);
    for (final manager in managers) {
      next.remove(_normalizeEngineId(manager));
    }
    state = next;
    _storage.setStringList(_key, next.toList());
  }

  void enableAll(List<String> managers) {
    final next = Set<String>.from(state)
      ..addAll(managers.map(_normalizeEngineId));
    state = next;
    _storage.setStringList(_key, next.toList());
  }

  void setAll(Set<String> managers) {
    state = managers.map((m) => m.replaceAll('-desktop', '')).toSet();
    _storage.setStringList(_key, state.toList());
  }
}

final disabledSourcesProvider =
    NotifierProvider<DisabledSourcesNotifier, Set<String>>(
      DisabledSourcesNotifier.new,
      name: 'disabledSourcesProvider',
    );

class DisabledSourcesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final service = ShonenXExtensionService.instance;
    if (service == null) return const {};
    Future.microtask(() async {
      final keys = await service.framework.getDisabledSourceKeys();
      if (ref.mounted && keys.any((k) => !state.contains(k))) {
        state = {...state, ...keys};
      }
    });
    return {
      for (final s in service.installedSources)
        if (!s.isEnabled) s.uniqueKey,
    };
  }

  Future<void> setEnabled(
    String sourceId,
    bool enabled, {
    String? engineId,
  }) async {
    final service = ShonenXExtensionService.instance;
    final key = engineId != null ? '$engineId:$sourceId' : sourceId;
    final next = Set<String>.from(state);
    if (enabled) {
      next.remove(key);
      next.remove(sourceId);
      final suffix = ':$sourceId';
      next.removeWhere((k) => k.endsWith(suffix));
    } else {
      next.add(key);
    }
    state = next;
    await service?.setSourceEnabled(sourceId, enabled, engineId: engineId);
  }

  Future<void> toggle(String sourceId, {String? engineId}) {
    final key = engineId != null ? '$engineId:$sourceId' : sourceId;
    final isDisabled = state.contains(key) || state.contains(sourceId);
    return setEnabled(sourceId, isDisabled, engineId: engineId);
  }
}

/// Groups [sources] by their owning extension package (`SourceInfo.groupKey`)
/// and orders variants consistently (`en`, `all`/`multi`, then alphabetical).
List<List<SourceInfo>> groupSourcesByPackage(List<SourceInfo> sources) {
  final grouped = <String, List<SourceInfo>>{};
  for (final source in sources) {
    grouped.putIfAbsent(source.groupKey, () => []).add(source);
  }
  for (final variants in grouped.values) {
    if (variants.length > 1) {
      variants.sort((a, b) {
        final rank = _langRank(a.lang).compareTo(_langRank(b.lang));
        if (rank != 0) return rank;
        final langCmp = (a.lang ?? '').toLowerCase().compareTo(
          (b.lang ?? '').toLowerCase(),
        );
        if (langCmp != 0) return langCmp;
        return a.name.compareTo(b.name);
      });
    }
  }
  return grouped.values.toList();
}

int _langRank(String? lang) {
  final l = (lang ?? '').toLowerCase();
  if (l == 'all' || l == 'multi') return 0;
  if (l == 'en' || l == 'english') return 1;
  return 2;
}

final installedExtensionCatalogProvider =
    FutureProvider.autoDispose<List<fw.ExtensionSource>>((ref) async {
      ref.watch(extensionCatalogVersionProvider);
      final service = await ref.watch(shonenXExtensionServiceProvider.future);
      return service.getInstalledSources();
    });

Future<List<SourceInfo>> _buildSourcesList(
  Ref ref, {
  required List<SourceInfo> inbuilt,
  required fw.MediaType frameworkType,
  required MediaType appType,
  required String orderPrefKey,
}) async {
  try {
    final enabledManagers = ref.watch(enabledExtensionManagersProvider);
    final prefs = ref.watch(sharedPreferencesProvider);
    final order = prefs.getStringList(orderPrefKey) ?? [];
    final installed = await ref.watch(installedExtensionCatalogProvider.future);

    final extensions = installed
        .where((ext) =>
            ext.mediaType == frameworkType && enabledManagers.contains(ext.engineId),
        )
        .map(
          (ext) => SourceInfo(
            id: ext.id,
            name: ext.name,
            type: SourceType.extension,
            mediaType: appType,
            iconUrl: ext.iconUrl,
            baseUrl: ext.baseUrl,
            lang: ext.lang,
            isNsfw: ext.isNsfw,
            pkgName:
                ext.metadata['pkgName']?.toString() ??
                ext.metadata['jarName']?.toString(),
            engineId: ext.engineId,
          ),
        )
        .toList();

    final allSources = [...inbuilt, ...extensions];
    try {
      if (order.isNotEmpty) {
        final orderMap = {for (int i = 0; i < order.length; i++) order[i]: i};
        allSources.sort((a, b) {
          final indexA = orderMap[a.id] ?? 9999;
          final indexB = orderMap[b.id] ?? 9999;
          return indexA.compareTo(indexB);
        });
      }
    } catch (_) {}
    return allSources;
  } catch (_) {
    return inbuilt;
  }
}

List<SourceInfo> _filterEnabled(
  List<SourceInfo> sources,
  Set<String> disabled,
) {
  if (disabled.isEmpty) return sources;
  return sources.where((s) {
    if (s.type == SourceType.inbuilt) return true;
    final uniqueKey = s.engineId != null ? '${s.engineId}:${s.id}' : s.id;
    return !disabled.contains(uniqueKey) && !disabled.contains(s.id);
  }).toList();
}

final installedAnimeSourcesProvider =
    FutureProvider.autoDispose<List<SourceInfo>>(
      retry: (retryCount, error) => null,
      (ref) async {
        final inbuilt = ref
            .read(inbuiltAnimeSourcesProvider)
            .map(
              (s) => SourceInfo(
                id: s.sourceInfo.id,
                name: s.sourceInfo.name,
                type: SourceType.inbuilt,
                mediaType: MediaType.ANIME,
                iconUrl: s.sourceInfo.iconUrl,
                baseUrl: s.sourceInfo.baseUrl,
              ),
            )
            .toList();
        return _buildSourcesList(
          ref,
          inbuilt: inbuilt,
          frameworkType: fw.MediaType.anime,
          appType: MediaType.ANIME,
          orderPrefKey: 'source_order_ANIME',
        );
      },
      name: 'installedAnimeSourcesProvider',
    );

final availableAnimeSourcesProvider =
    FutureProvider.autoDispose<List<SourceInfo>>(
      retry: (retryCount, error) => null,
      (ref) async {
        final disabled = ref.watch(disabledSourcesProvider);
        final sources = await ref.watch(installedAnimeSourcesProvider.future);
        return _filterEnabled(sources, disabled);
      },
      name: 'availableAnimeSourcesProvider',
    );

final installedMangaSourcesProvider =
    FutureProvider.autoDispose<List<SourceInfo>>(
      retry: (retryCount, error) => null,
      (ref) async {
        final inbuilt = ref
            .read(inbuiltMangaSourcesProvider)
            .map(
              (s) => SourceInfo(
                id: s.sourceInfo.id,
                name: s.sourceInfo.name,
                type: SourceType.inbuilt,
                baseUrl: s.sourceInfo.baseUrl,
                mediaType: MediaType.MANGA,
              ),
            )
            .toList();
        return _buildSourcesList(
          ref,
          inbuilt: inbuilt,
          frameworkType: fw.MediaType.manga,
          appType: MediaType.MANGA,
          orderPrefKey: 'source_order_MANGA',
        );
      },
      name: 'installedMangaSourcesProvider',
    );

final availableMangaSourcesProvider =
    FutureProvider.autoDispose<List<SourceInfo>>(
      retry: (retryCount, error) => null,
      (ref) async {
        final disabled = ref.watch(disabledSourcesProvider);
        final sources = await ref.watch(installedMangaSourcesProvider.future);
        return _filterEnabled(sources, disabled);
      },
      name: 'availableMangaSourcesProvider',
    );

final installedNovelSourcesProvider =
    FutureProvider.autoDispose<List<SourceInfo>>(
      retry: (retryCount, error) => null,
      (ref) async {
        return _buildSourcesList(
          ref,
          inbuilt: const [],
          frameworkType: fw.MediaType.novel,
          appType: MediaType.NOVEL,
          orderPrefKey: 'source_order_NOVEL',
        );
      },
      name: 'installedNovelSourcesProvider',
    );

final availableNovelSourcesProvider =
    FutureProvider.autoDispose<List<SourceInfo>>(
      retry: (retryCount, error) => null,
      (ref) async {
        final disabled = ref.watch(disabledSourcesProvider);
        final sources = await ref.watch(installedNovelSourcesProvider.future);
        return _filterEnabled(sources, disabled);
      },
      name: 'availableNovelSourcesProvider',
    );

final installedVideoSourcesProvider =
    FutureProvider.autoDispose<List<SourceInfo>>(
      retry: (retryCount, error) => null,
      (ref) async {
        return _buildSourcesList(
          ref,
          inbuilt: const [],
          frameworkType: fw.MediaType.video,
          appType: MediaType.MOVIE,
          orderPrefKey: 'source_order_VIDEO',
        );
      },
      name: 'installedVideoSourcesProvider',
    );

final availableVideoSourcesProvider =
    FutureProvider.autoDispose<List<SourceInfo>>(
      retry: (retryCount, error) => null,
      (ref) async {
        final disabled = ref.watch(disabledSourcesProvider);
        final sources = await ref.watch(installedVideoSourcesProvider.future);
        return _filterEnabled(sources, disabled);
      },
      name: 'availableVideoSourcesProvider',
    );

final installedVideoAndAnimeSourcesProvider =
    FutureProvider.autoDispose<List<SourceInfo>>(
      retry: (retryCount, error) => null,
      (ref) async {
        final videoFuture = ref.watch(installedVideoSourcesProvider.future);
        final animeFuture = ref.watch(installedAnimeSourcesProvider.future);
        final results = await Future.wait([videoFuture, animeFuture]);
        final videoSources = results[0];
        final animeSources = results[1];
        final seen = <(String?, String, SourceType)>{};
        return [
          for (final s in [...videoSources, ...animeSources])
            if (seen.add((s.engineId, s.id, s.type))) s,
        ];
      },
      name: 'installedVideoAndAnimeSourcesProvider',
    );

final availableVideoAndAnimeSourcesProvider =
    FutureProvider.autoDispose<List<SourceInfo>>(
      retry: (retryCount, error) => null,
      (ref) async {
        final disabled = ref.watch(disabledSourcesProvider);
        final sources = await ref.watch(
          installedVideoAndAnimeSourcesProvider.future,
        );
        return _filterEnabled(sources, disabled);
      },
      name: 'availableVideoAndAnimeSourcesProvider',
    );

final allAvailableSourcesProvider =
    FutureProvider.autoDispose<List<SourceInfo>>((ref) async {
      final futures = [
        ref.watch(availableAnimeSourcesProvider.future),
        ref.watch(availableMangaSourcesProvider.future),
        ref.watch(availableNovelSourcesProvider.future),
        ref.watch(availableVideoSourcesProvider.future),
      ];
      final results = await Future.wait(futures);
      return [for (final sources in results) ...sources];
    }, name: 'allAvailableSourcesProvider');
