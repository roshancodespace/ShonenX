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
    NotifierProvider.autoDispose<ExtensionCatalogVersionNotifier, int>(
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

Future<List<SourceInfo>> _buildSourcesList(
  Ref ref, {
  required List<SourceInfo> inbuilt,
  required fw.MediaType frameworkType,
  required MediaType appType,
  required String orderPrefKey,
}) async {
  try {
    final enabledManagers = ref.watch(enabledExtensionManagersProvider);
    final service = await ref.watch(shonenXExtensionServiceProvider.future);
    final installed = await service.getInstalledSources(
      mediaType: frameworkType,
    );

    final extensions = installed
        .where((ext) => enabledManagers.contains(ext.engineId))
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
          ),
        )
        .toList();

    final allSources = [...inbuilt, ...extensions];
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      final order = prefs.getStringList(orderPrefKey) ?? [];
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

final availableAnimeSourcesProvider =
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
      name: 'availableAnimeSourcesProvider',
    );

final availableMangaSourcesProvider =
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
      name: 'availableMangaSourcesProvider',
    );

final availableNovelSourcesProvider =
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
      name: 'availableNovelSourcesProvider',
    );

final availableVideoSourcesProvider =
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
      name: 'availableVideoSourcesProvider',
    );

final availableVideoAndAnimeSourcesProvider =
    FutureProvider.autoDispose<List<SourceInfo>>(
      retry: (retryCount, error) => null,
      (ref) async {
        final videoSources = await ref.watch(
          availableVideoSourcesProvider.future,
        );
        final animeSources = await ref.watch(
          availableAnimeSourcesProvider.future,
        );
        final seen = <String>{};
        return [
          for (final s in [...videoSources, ...animeSources])
            if (seen.add(s.id)) s,
        ];
      },
      name: 'availableVideoAndAnimeSourcesProvider',
    );

final allAvailableSourcesProvider =
    FutureProvider.autoDispose<List<SourceInfo>>((ref) async {
      final animeSources = await ref.watch(
        availableAnimeSourcesProvider.future,
      );
      final mangaSources = await ref.watch(
        availableMangaSourcesProvider.future,
      );
      final novelSources = await ref.watch(
        availableNovelSourcesProvider.future,
      );
      final videoSources = await ref.watch(
        availableVideoSourcesProvider.future,
      );
      return [
        ...animeSources,
        ...mangaSources,
        ...novelSources,
        ...videoSources,
      ];
    }, name: 'allAvailableSourcesProvider');
