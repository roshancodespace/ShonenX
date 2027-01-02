import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:rhttp/rhttp.dart' as rhttp;
import 'package:shonenx/core/network/doh/doh_resolver.dart';

import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/utils/app_logger.dart';

/// ShonenX integration service wrapping [ExtensionFramework] via its public API.
class ShonenXExtensionService {
  static final _log = AppLogger.scope('ExtensionFramework');

  static const JvmBridgeArtifact defaultBridgeArtifact = JvmBridgeArtifact(
    version: '1.0.0',
    desktopJarUrl:
        'https://github.com/roshancodespace/shonenx_extension_runtime/releases/latest/download/extension_desktop_runtime.jar',
    androidApkUrl:
        'https://github.com/roshancodespace/shonenx_extension_runtime/releases/latest/download/extension_runtime_host.apk',
  );

  static ShonenXExtensionService? _instance;
  static Future<ShonenXExtensionService>? _initFuture;

  /// Active initialized service instance when bootstrapped via [create] or [ensureInitialized].
  static ShonenXExtensionService? get instance => _instance;

  final ExtensionFramework framework;
  final http.Client? _jsHttpClient;
  List<ExtensionSource> _installedCache = const [];
  List<ExtensionSource> _availableCache = const [];
  bool _hasLoadedInstalled = false;
  bool _checkedForUpdates = false;
  Future<void>? _updateCheck;

  ShonenXExtensionService._(this.framework, this._jsHttpClient);

  /// Cached installed sources across all registered engines.
  List<ExtensionSource> get installedSources => _installedCache;

  /// Cached available sources across all registered engines.
  List<ExtensionSource> get availableSources => _availableCache;

  /// Initializes [ExtensionFramework] with all supported ecosystems registered.
  static Future<ShonenXExtensionService> create({
    Directory? storageDirectory,
    ExtensionStorage? storage,
    List<RuntimeProvider> runtimes = const [],
    bool registerDefaultRuntimes = true,
    http.Client? jsHttpClient,
    CloudflareChallengeHandler? onSolveCloudflare,
  }) async {
    final framework = await ExtensionFramework.initialize(
      config: FrameworkConfig(
        storageDirectory: storageDirectory,
        storage: storage,
        jsHttpClient: jsHttpClient,
        runtimes: runtimes,
        registerDefaultRuntimes: registerDefaultRuntimes,
        onSolveCloudflare: onSolveCloudflare,
        logLevel: LogLevel.debug,
        onLog: (record) {
          final log = _log.child(record.scope);
          switch (record.level) {
            case LogLevel.debug:
              log.d(
                record.message,
                always: true,
                error: record.error,
                stackTrace: record.stackTrace,
              );
            case LogLevel.info:
              log.i(record.message, record.error, record.stackTrace);
            case LogLevel.warning:
              log.w(record.message, record.error, record.stackTrace);
            case LogLevel.error:
              log.e(record.message, record.error, record.stackTrace);
          }
        },
      ),
    );
    if (registerDefaultRuntimes && !runtimes.any((r) => r.id == 'jvm')) {
      final existingJvm = framework.runtimes.find('jvm');
      if (existingJvm is JvmRuntimeProvider &&
          existingJvm.bridgeArtifact == null) {
        framework.runtimes.register(
          JvmRuntimeProvider(
            rootDirectory: framework.rootDirectory,
            httpClient: existingJvm.httpClient,
            logger: framework.logger,
            bridgeArtifact: defaultBridgeArtifact,
          ),
        );
      }
    }
    final service = ShonenXExtensionService._(framework, jsHttpClient);
    _instance = service;
    return service;
  }

  /// Returns the shared [ShonenXExtensionService], initializing it once if needed.
  static Future<ShonenXExtensionService> ensureInitialized({
    CloudflareChallengeHandler? onSolveCloudflare,
  }) {
    if (_instance != null) return Future.value(_instance!);
    final pending = _initFuture;
    if (pending != null) return pending;

    final future = () async {
      http.Client? client;
      try {
        client = await rhttp.RhttpCompatibleClient.create(
          settings: rhttp.ClientSettings(
            throwOnStatusCode: false,
            redirectSettings: const rhttp.RedirectSettings.none(),
            cookieSettings: const rhttp.CookieSettings.none(),
            timeoutSettings: const rhttp.TimeoutSettings(
              timeout: Duration(seconds: 30),
              connectTimeout: Duration(seconds: 15),
            ),
            dnsSettings: rhttp.DnsSettings.dynamic(
              resolver: DohResolver.instance.resolve,
            ),
          ),
        );
        final service = await create(
          jsHttpClient: client,
          onSolveCloudflare: onSolveCloudflare,
        );
        await service.refreshInstalledSources();
        return service;
      } catch (_) {
        if (identical(_instance?._jsHttpClient, client) && _instance != null) {
          await _instance!.dispose();
        } else {
          client?.close();
        }
        rethrow;
      } finally {
        _initFuture = null;
      }
    }();
    _initFuture = future;
    return future;
  }

  /// Refreshes the in-memory [installedSources] cache from all engines.
  Future<List<ExtensionSource>> refreshInstalledSources({
    String? engineId,
    MediaType? mediaType,
  }) async {
    final list = await framework.fetchInstalled(
      engineId: engineId,
      mediaType: mediaType,
    );
    if (engineId == null && mediaType == null) {
      _installedCache = list;
      _hasLoadedInstalled = true;
    } else {
      final merged = <String, ExtensionSource>{
        for (final s in _installedCache)
          if (!((engineId == null || s.engineId == engineId) &&
              (mediaType == null || s.mediaType == mediaType)))
            s.uniqueKey: s,
      };
      for (final s in list) {
        merged[s.uniqueKey] = s;
      }
      _installedCache = merged.values.toList();
    }
    return list;
  }

  /// Refreshes the in-memory [availableSources] cache from all engines.
  Future<List<ExtensionSource>> refreshAvailableSources({
    String? engineId,
    MediaType? mediaType,
    bool forceRefresh = false,
  }) async {
    final list = await framework.fetchAvailable(
      engineId: engineId,
      mediaType: mediaType,
      forceRefresh: forceRefresh,
    );
    if (engineId == null && mediaType == null) {
      _availableCache = list;
    } else {
      final merged = <String, ExtensionSource>{
        for (final s in _availableCache)
          if (!((engineId == null || s.engineId == engineId) &&
              (mediaType == null || s.mediaType == mediaType)))
            s.uniqueKey: s,
      };
      for (final s in list) {
        merged[s.uniqueKey] = s;
      }
      _availableCache = merged.values.toList();
    }
    return list;
  }

  Future<void> checkForUpdates({bool force = false}) async {
    final pending = _updateCheck;
    if (pending != null) return pending;
    if (_checkedForUpdates && !force) return;
    final check = () async {
      await refreshAvailableSources(forceRefresh: true);
      await refreshInstalledSources();
      _checkedForUpdates = true;
    }();
    _updateCheck = check;
    try {
      await check;
    } finally {
      _updateCheck = null;
    }
  }

  /// Returns cached installed sources for [mediaType], loading once if not yet populated.
  Future<List<ExtensionSource>> getInstalledSources({
    MediaType? mediaType,
    bool includeDisabled = true,
  }) async {
    if (!_hasLoadedInstalled) {
      await refreshInstalledSources();
    }
    Iterable<ExtensionSource> result = _installedCache;
    if (mediaType != null) {
      result = result.where((s) => s.mediaType == mediaType);
    }
    if (!includeDisabled) {
      result = result.where((s) => s.isEnabled);
    }
    return result.toList();
  }

  /// Enables or disables an installed source variant via [ExtensionFramework]
  /// and updates [_installedCache] in place.
  Future<void> setSourceEnabled(
    String sourceId,
    bool enabled, {
    String? engineId,
  }) async {
    final match = _installedCache
        .where(
          (s) =>
              s.id == sourceId && (engineId == null || s.engineId == engineId),
        )
        .firstOrNull;
    if (match != null) {
      await framework.setSourceEnabled(match, enabled);
    } else {
      final key = engineId != null ? '$engineId:$sourceId' : sourceId;
      await framework.setSourceEnabledByKey(key, enabled);
    }
    _installedCache = [
      for (final s in _installedCache)
        if (s.id == sourceId && (engineId == null || s.engineId == engineId))
          s.copyWith(isEnabled: enabled)
        else
          s,
    ];
  }

  /// Looks up a cached installed source by [id] or [name] and optional [mediaType].
  ExtensionSource? findInstalledSource({
    required String id,
    String? name,
    MediaType? mediaType,
    String? engineId,
  }) {
    final candidates = _installedCache.where(
      (s) =>
          (mediaType == null || s.mediaType == mediaType) &&
          (engineId == null || s.engineId == engineId),
    );
    return candidates.where((s) => s.id == id).firstOrNull ??
        (name == null
            ? null
            : candidates.where((s) => s.name == name).firstOrNull);
  }

  SourceCapabilities? capabilitiesFor({
    required String id,
    String? name,
    String? engineId,
  }) =>
      findInstalledSource(id: id, name: name, engineId: engineId)?.capabilities;

  bool isDirectStreamOnly({
    required String id,
    String? name,
    String? engineId,
  }) =>
      capabilitiesFor(id: id, name: name, engineId: engineId)?.isStreamOnly ==
      true;

  bool isDirectByIdNoSearch({
    required String id,
    String? name,
    String? engineId,
  }) =>
      capabilitiesFor(
        id: id,
        name: name,
        engineId: engineId,
      )?.requiresDirectIdentity ==
      true;

  bool isDirectByIdNoMetadata({
    required String id,
    String? name,
    String? engineId,
  }) =>
      capabilitiesFor(id: id, name: name, engineId: engineId)?.lacksMetadata ==
      true;

  /// Checks whether [source] exposes a searchable catalog matching
  /// [mediaProtocolType] (`movie`, `series`, `anime`).
  ///
  /// Hybrid Stremio addons (such as PenguPlay) declare live-TV `tv` search
  /// catalogs alongside direct `movie`/`series` stream resources; those must
  /// route directly by external ID instead of searching live-TV catalogs.
  bool canSearchForMediaType({
    required String id,
    String? name,
    String? engineId,
    required String mediaProtocolType,
  }) {
    final source = findInstalledSource(id: id, name: name, engineId: engineId);
    if (source == null) return true;
    final caps = source.capabilities;
    if (!caps.search) return false;

    final rawManifest = source.metadata['manifest'];
    if (rawManifest is! Map) return true;
    final rawCatalogs = rawManifest['catalogs'];
    if (rawCatalogs is! List) return true;

    final targetTypes = switch (mediaProtocolType.toLowerCase()) {
      'movie' => const {'movie'},
      'tv' || 'series' => const {'series'},
      'anime' => const {'anime', 'series'},
      _ => <String>{mediaProtocolType.toLowerCase()},
    };

    return rawCatalogs.whereType<Map>().any((catalog) {
      final type = catalog['type']?.toString().toLowerCase() ?? '';
      if (!targetTypes.contains(type)) return false;
      final extra = catalog['extra'];
      if (extra is List) {
        return extra.whereType<Map>().any(
          (e) => e['name']?.toString() == 'search',
        );
      }
      final extraSupported = catalog['extraSupported'];
      if (extraSupported is List && extraSupported.contains('search')) {
        return true;
      }
      final extraRequired = catalog['extraRequired'];
      if (extraRequired is List && extraRequired.contains('search')) {
        return true;
      }
      return false;
    });
  }

  /// True when a source supports direct external-ID lookup and cannot search
  /// catalogs for [mediaProtocolType] (`movie`, `series`, `anime`).
  bool shouldUseDirectIdentity({
    required String id,
    String? name,
    String? engineId,
    required String mediaProtocolType,
  }) {
    final caps = capabilitiesFor(id: id, name: name, engineId: engineId);
    if (caps == null || !caps.directById) return false;
    return !canSearchForMediaType(
      id: id,
      name: name,
      engineId: engineId,
      mediaProtocolType: mediaProtocolType,
    );
  }

  /// Checks whether the JVM runtime is provisioned and ready.
  Future<bool> isJvmRuntimeAvailable() async {
    final jvm = framework.runtimes.find('jvm');
    if (jvm == null) return false;
    return jvm.isAvailable();
  }

  /// Provisions the JVM runtime with progress callbacks.
  Future<void> provisionJvmRuntime({
    bool force = false,
    bool forceJre = false,
    JvmBridgeArtifact? artifactOverride,
    void Function(RuntimeProvisionProgress progress)? onProgress,
  }) async {
    final jvm = framework.runtimes.require('jvm');
    if (jvm is JvmRuntimeProvider) {
      await jvm.provision(
        force: force,
        forceJre: forceJre,
        artifactOverride: artifactOverride,
        onProgress: onProgress,
      );
      return;
    }
    await jvm.provision(force: force, onProgress: onProgress);
  }

  /// Removes [runtimeId] and (by default) all extensions owned by engines that
  /// depend on it. Keeps the framework service usable for a later re-setup.
  Future<RuntimeRemovalReport> removeRuntime(
    String runtimeId, {
    bool removeDependentExtensions = true,
  }) async {
    final report = await framework.removeRuntime(
      runtimeId,
      removeDependentExtensions: removeDependentExtensions,
    );
    if (removeDependentExtensions) {
      final removedEngines = report.dependentEngineIds.toSet();
      _installedCache = _installedCache
          .where((source) => !removedEngines.contains(source.engineId))
          .toList();
      _hasLoadedInstalled = true;
    }
    return report;
  }

  /// Registers a repository URL for [engineId] and refreshes available extensions.
  Future<List<ExtensionSource>> addRepositoryAndRefresh({
    required String engineId,
    required String repoUrl,
    String? name,
  }) async {
    final normalizedId = switch (engineId.toLowerCase()) {
      'mihon' || 'tachiyomi' => 'aniyomi',
      _ => engineId,
    };
    final engine = framework.engines.require(normalizedId);
    await engine.addRepository(repoUrl, name: name);
    return framework.fetchAvailable(engineId: normalizedId, forceRefresh: true);
  }

  /// Executes a search across [source] with cooperative cancellation.
  Future<MediaPage> searchSource(
    ExtensionSource source,
    String query, {
    int page = 1,
    CancellationToken? cancellationToken,
  }) async {
    final session = framework.openSession(source);
    try {
      return await session.search(
        query,
        page,
        cancellationToken: cancellationToken,
      );
    } on ExtensionException catch (e) {
      _log.w('Search failed for ${source.name}: ${e.message}');
      rethrow;
    } finally {
      await session.dispose();
    }
  }

  /// Attempts a normal uninstall of [source], and if that fails, falls back to
  /// targeted local cleanup of its artifacts and cached catalog entries for
  /// that engine only.
  Future<ForceDeleteResult> forceDeleteSource(ExtensionSource source) async {
    Object? originalError;
    try {
      await framework.uninstall(source);
      _installedCache = _installedCache
          .where((s) => s.uniqueKey != source.uniqueKey)
          .toList();
      try {
        await refreshInstalledSources(engineId: source.engineId);
      } catch (e) {
        _log.w('Post-uninstall refresh failed for ${source.engineId}: $e');
      }
      return ForceDeleteResult(
        sourceName: source.name,
        usedFallback: false,
      );
    } catch (e) {
      originalError = e;
      _log.w(
        'Standard uninstall failed for ${source.name} (${source.engineId}); '
        'falling back to force delete: $e',
      );
    }

    final remainingErrors = <String>[];
    var removedFiles = 0;
    var removedCatalogEntries = 0;

    final candidates = _collectDeletionCandidates(source);

    // 1. Delete matching artifact files strictly inside extensions/<engineId>/
    final engineDir = Directory(
      p.join(framework.rootDirectory.path, 'extensions', source.engineId),
    );
    if (await engineDir.exists() && candidates.isNotEmpty) {
      try {
        await for (final entity in engineDir.list(followLinks: false)) {
          if (entity is! File) continue;
          final base = p.basename(entity.path);
          final stem = p.basenameWithoutExtension(base);
          if (!candidates.contains(base) && !candidates.contains(stem)) {
            continue;
          }
          try {
            await entity.delete();
            removedFiles++;
          } catch (e) {
            remainingErrors.add('Could not delete $base: $e');
          }
        }
      } catch (e) {
        remainingErrors.add('Could not scan ${source.engineId} folder: $e');
      }
    }

    // 2. Remove stale entries from engine installed catalog caches.
    for (final suffix in const ['installed', 'installed_meta']) {
      final key = 'catalog_${source.engineId}_$suffix';
      try {
        final raw = await framework.storage.getString(key);
        if (raw == null || raw.isEmpty) continue;
        final decoded = jsonDecode(raw);
        if (decoded is! List) continue;
        final filtered = <dynamic>[];
        var dropped = 0;
        for (final item in decoded) {
          if (item is Map && _catalogEntryMatchesSource(item, source, candidates)) {
            dropped++;
          } else {
            filtered.add(item);
          }
        }
        if (dropped > 0) {
          await framework.storage.setString(key, jsonEncode(filtered));
          removedCatalogEntries += dropped;
        }
      } catch (e) {
        remainingErrors.add('Could not clean cache $suffix: $e');
      }
    }

    // 3. Clear disabled flag if present (best-effort).
    try {
      await framework.setSourceEnabled(source, true);
    } catch (_) {}

    // 4. Update in-memory cache and try refreshing from the engine.
    _installedCache = _installedCache
        .where((s) => s.uniqueKey != source.uniqueKey)
        .toList();
    try {
      await refreshInstalledSources(engineId: source.engineId);
    } catch (e) {
      _log.w('Post-force-delete refresh failed for ${source.engineId}: $e');
    }

    return ForceDeleteResult(
      sourceName: source.name,
      usedFallback: true,
      removedFiles: removedFiles,
      removedCatalogEntries: removedCatalogEntries,
      originalError: originalError,
      remainingErrors: remainingErrors,
    );
  }

  Set<String> _collectDeletionCandidates(ExtensionSource source) {
    final result = <String>{};
    void add(Object? value) {
      final s = value?.toString().trim();
      if (s == null || s.isEmpty) return;
      if (s.contains('/') || s.contains('\\') || s == '.' || s == '..') return;
      result.add(s);
      final stem = p.basenameWithoutExtension(s);
      if (stem.isNotEmpty && stem != '.' && stem != '..') {
        result.add(stem);
      }
    }

    add(source.id);
    add(source.metadata['pkgName']);
    add(source.metadata['apkName']);
    add(source.metadata['jarName']);
    add(source.metadata['internalName']);
    add(source.metadata['sourceId']);
    return result;
  }

  bool _catalogEntryMatchesSource(
    Map<dynamic, dynamic> entry,
    ExtensionSource source,
    Set<String> candidates,
  ) {
    final id = entry['id']?.toString();
    if (id != null &&
        (id == source.id || 'cs_$id' == source.id || candidates.contains(id))) {
      return true;
    }
    final meta = entry['metadata'];
    if (meta is Map) {
      for (final field in const [
        'pkgName',
        'apkName',
        'jarName',
        'internalName',
        'sourceId',
      ]) {
        final val = meta[field]?.toString();
        if (val != null && val.isNotEmpty && candidates.contains(val)) {
          return true;
        }
      }
    }
    return false;
  }

  Future<void> dispose() async {
    _initFuture = null;
    if (identical(_instance, this)) {
      _instance = null;
    }
    try {
      await framework.dispose();
    } finally {
      _jsHttpClient?.close();
    }
  }
}

/// Summary of a [ShonenXExtensionService.forceDeleteSource] attempt.
class ForceDeleteResult {
  final String sourceName;
  final bool usedFallback;
  final int removedFiles;
  final int removedCatalogEntries;
  final Object? originalError;
  final List<String> remainingErrors;

  const ForceDeleteResult({
    required this.sourceName,
    required this.usedFallback,
    this.removedFiles = 0,
    this.removedCatalogEntries = 0,
    this.originalError,
    this.remainingErrors = const [],
  });

  bool get hasErrors => remainingErrors.isNotEmpty;
}

/// Riverpod provider exposing [ShonenXExtensionService] once initialized.
final shonenXExtensionServiceProvider =
    FutureProvider.autoDispose<ShonenXExtensionService>((ref) async {
      return ShonenXExtensionService.ensureInitialized();
    });
