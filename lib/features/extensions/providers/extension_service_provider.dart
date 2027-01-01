import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/source_engine/framework_integration.dart';

class ExtRepo {
  final String name;
  final String url;
  final String managerId;
  final Set<fw.MediaType> mediaTypes;

  ExtRepo({
    required this.name,
    required this.url,
    required this.managerId,
    this.mediaTypes = const {},
  });
}

final extensionAdapterProvider = Provider.autoDispose<ExtensionAdapter>(
  (ref) => ExtensionAdapter(),
);

final activeExtReposProvider = FutureProvider.autoDispose<List<ExtRepo>>((
  ref,
) async {
  final adapter = ref.watch(extensionAdapterProvider);
  return adapter.getAllRepos();
});

final jvmRuntimeReadyProvider = FutureProvider.autoDispose<bool>((ref) async {
  final service =
      ShonenXExtensionService.instance ??
      await ShonenXExtensionService.ensureInitialized();
  final jvm = service.framework.runtimes.find('jvm');
  if (jvm == null) return false;
  if (jvm.status.isReady) return true;
  if (await jvm.isAvailable()) {
    try {
      await jvm.initialize();
      return jvm.status.isReady;
    } catch (_) {
      return false;
    }
  }
  return false;
});

class ExtensionAdapter {
  fw.ExtensionFramework? get _framework =>
      ShonenXExtensionService.instance?.framework;

  static final _log = AppLogger.scope('ExtensionAdapter');

  List<fw.ExtensionEngine> get supportedEngines =>
      _framework?.engines.supported ?? const [];

  bool isEngineRuntimeReady(fw.ExtensionEngine engine) {
    if (!engine.requiresExternalRuntime) return true;
    final runtimeId = engine.requiredRuntimeId;
    if (runtimeId == null) return true;
    return _framework?.runtimes.find(runtimeId)?.status.isReady ?? false;
  }

  Future<bool> ensureEngineRuntimeReady(fw.ExtensionEngine engine) async {
    if (!engine.requiresExternalRuntime) return true;
    final runtimeId = engine.requiredRuntimeId;
    if (runtimeId == null) return true;
    final runtime = _framework?.runtimes.find(runtimeId);
    if (runtime == null) return false;
    if (runtime.status.isReady) return true;
    if (await runtime.isAvailable()) {
      await runtime.initialize();
      return runtime.status.isReady;
    }
    return false;
  }

  static String repoKey(String url) {
    var key = url.trim().toLowerCase();
    final original = Uri.tryParse(url.trim());
    if (original != null && original.path.endsWith('/manifest.json')) {
      return original.removeFragment().toString();
    }
    final uri = Uri.tryParse(key);
    if (uri != null && uri.hasScheme) {
      key = uri.replace(fragment: '', query: '').toString();
    }
    if (key.endsWith('/')) key = key.substring(0, key.length - 1);
    return key;
  }

  static String normalizeRepoUrl(String input, String engineId) {
    var url = input.trim();
    if (url.isEmpty) return url;

    if (url.startsWith('https://github.com/') &&
        (url.contains('/blob/') || url.contains('/tree/'))) {
      url = url
          .replaceFirst(
            'https://github.com/',
            'https://raw.githubusercontent.com/',
          )
          .replaceFirst('/blob/', '/')
          .replaceFirst('/tree/', '/');
    }

    final engine = engineId.replaceAll('-desktop', '').toLowerCase();
    final registered = ShonenXExtensionService.instance?.framework.engines.find(
      engine,
    );
    if (registered != null && registered.isConfigurable) {
      try {
        return registered.normalizeRepositoryUrl(url);
      } on FormatException {
        return '';
      }
    }

    final scheme = url.contains(':')
        ? url.substring(0, url.indexOf(':')).toLowerCase()
        : '';
    if (scheme.isEmpty) {
      // No explicit scheme: the input is a bare host or path.
      url = 'https://$url';
    } else if (scheme != 'http' &&
        scheme != 'https' &&
        scheme != 'cloudstreamrepo') {
      // A scheme other than http/https or cloudstreamrepo:
      // never silently mask it behind a forced https:// prefix.
      // Closes roshancodespace/ShonenX#274.
      return '';
    }

    final lower = url.toLowerCase();
    if (engine == 'aniyomi' || engine == 'mihon' || engine == 'tachiyomi') {
      if (!lower.endsWith('.json') &&
          !lower.endsWith('.pb') &&
          !lower.endsWith('.pb.gz')) {
        url = url.endsWith('/')
            ? '${url}index.min.json'
            : '$url/index.min.json';
      }
    } else if (engine == 'cloudstream') {
      if (url.startsWith('cloudstreamrepo://')) {
        url = url.replaceFirst('cloudstreamrepo://', '');
      }
    }

    return url;
  }

  static String extractRepoDisplayName(String url, [String? fallback]) {
    if (fallback != null && fallback.trim().isNotEmpty) {
      final clean = fallback.trim();
      final lower = clean.toLowerCase();
      final isGenericHostOrUrl =
          lower.startsWith('http://') ||
          lower.startsWith('https://') ||
          lower == 'raw.githubusercontent.com' ||
          lower == 'github.com' ||
          lower == 'gitlab.com' ||
          lower == 'codeberg.org' ||
          lower == 'bitbucket.org' ||
          lower == 'custom repo' ||
          lower.endsWith('.json') ||
          lower.endsWith('.pb') ||
          lower.endsWith('.pb.gz');
      if (!isGenericHostOrUrl) {
        return clean;
      }
    }

    final uri = Uri.tryParse(url);
    if (uri == null) {
      return fallback?.trim().isNotEmpty == true ? fallback! : 'Custom Repo';
    }

    final host = uri.host.toLowerCase();
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();

    // *.github.io or *.gitlab.io user pages.
    if (host.endsWith('.github.io') || host.endsWith('.gitlab.io')) {
      final parts = host.split('.');
      if (parts.isNotEmpty && parts.first.isNotEmpty) {
        final username = parts.first;
        if (segments.isNotEmpty &&
            !segments[0].endsWith('.json') &&
            !segments[0].endsWith('.pb') &&
            !segments[0].endsWith('.gz')) {
          return '$username / ${segments[0]}';
        }
        return username;
      }
    }

    // Known Git platforms.
    const gitHosts = {
      'github.com',
      'raw.githubusercontent.com',
      'gitlab.com',
      'codeberg.org',
      'bitbucket.org',
      'gist.github.com',
      'gist.githubusercontent.com',
    };

    if (gitHosts.contains(host) && segments.isNotEmpty) {
      final username = segments[0];
      if (username.isNotEmpty) {
        if (segments.length >= 2 &&
            !segments[1].endsWith('.json') &&
            !segments[1].endsWith('.pb') &&
            !segments[1].endsWith('.gz')) {
          return '$username / ${segments[1]}';
        }
        return username;
      }
    }

    return uri.host.isNotEmpty
        ? uri.host
        : (fallback?.trim().isNotEmpty == true ? fallback! : 'Custom Repo');
  }

  // --- Repo CRUD ---

  Future<List<ExtRepo>> getAllRepos() async {
    final fwInstance = _framework;
    if (fwInstance == null) return const [];
    final seen = <String>{};
    final repos = <ExtRepo>[];

    for (final engine in fwInstance.engines.supported) {
      for (final r in await engine.getRepositories()) {
        if (seen.add("${engine.id}:${repoKey(r.url)}")) {
          repos.add(
            ExtRepo(
              name: extractRepoDisplayName(r.url, r.name),
              url: r.url,
              managerId: r.engineId,
              mediaTypes: r.mediaTypes,
            ),
          );
        }
      }
    }

    return repos;
  }

  Future<
    ({
      String engineId,
      String displayName,
      int sourceCount,
      bool installed,
      fw.ExtensionSource? installedSource,
    })
  >
  addAddonUrl(
    String rawUrl, {
    required String preferredEngineId,
    HTTP? http,
  }) async {
    final fwInstance = _framework;
    if (fwInstance == null) {
      throw Exception('Extension framework is not initialized.');
    }

    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) {
      throw Exception('Please enter a manifest URL.');
    }

    final normalizedInput = preferredEngineId == 'nuvio'
        ? fw.normalizeNuvioManifestUri(trimmed).toString()
        : fw.normalizeAddonManifestUri(trimmed).toString();

    final client = http ?? HTTP();
    final res = await client
        .get(normalizedInput, forceRefresh: true)
        .timeout(const Duration(seconds: 25));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Failed to fetch manifest (HTTP ${res.statusCode}).');
    }

    final detected = fw.detectAddonManifestKind(res.body);
    final targetEngineId = switch (detected) {
      fw.AddonManifestKind.stremio => 'stremio',
      fw.AddonManifestKind.nuvio => 'nuvio',
      fw.AddonManifestKind.unknown => preferredEngineId,
    };

    final engine = _resolveManager(targetEngineId);
    if (engine == null) {
      throw Exception(
        '${_getEngineDisplayName(targetEngineId)} engine is not initialized.',
      );
    }

    final normalizedUrl = targetEngineId == 'nuvio'
        ? fw.normalizeNuvioManifestUri(trimmed).toString()
        : fw.normalizeAddonManifestUri(trimmed).toString();

    final List<fw.ExtensionSource> parsed;
    if (engine is fw.StremioEngine) {
      parsed = engine.parseCatalog(res.body, normalizedUrl);
    } else if (engine is fw.NuvioEngine) {
      parsed = engine.parseCatalog(res.body, normalizedUrl);
    } else {
      throw Exception(
        '${engine.displayName} is not a Stremio or Nuvio engine.',
      );
    }

    if (parsed.isEmpty) {
      throw Exception(
        targetEngineId == 'nuvio'
            ? 'No compatible Nuvio plugins found in this manifest.'
            : 'Invalid Stremio addon manifest.',
      );
    }

    final repoName = targetEngineId == 'stremio' ? parsed.first.name : null;
    await engine.addRepository(
      normalizedUrl,
      name: repoName,
      mediaTypes: const {fw.MediaType.video},
    );
    await ShonenXExtensionService.instance?.refreshAvailableSources(
      engineId: targetEngineId,
      forceRefresh: true,
    );

    if (targetEngineId == 'stremio') {
      final addon = parsed.first;
      await fwInstance.install(addon);
      await ShonenXExtensionService.instance?.refreshInstalledSources(
        engineId: targetEngineId,
      );
      return (
        engineId: targetEngineId,
        displayName: addon.name,
        sourceCount: parsed.length,
        installed: true,
        installedSource: addon,
      );
    }

    return (
      engineId: targetEngineId,
      displayName: engine.displayName,
      sourceCount: parsed.length,
      installed: false,
      installedSource: null,
    );
  }

  Future<fw.ExtensionSource> replaceStremioAddonUrl(
    fw.ExtensionSource current,
    String rawNewUrl, {
    HTTP? http,
  }) async {
    final fwInstance = _framework;
    if (fwInstance == null) {
      throw Exception('Extension framework is not initialized.');
    }
    final engine = _resolveManager('stremio');
    if (engine is! fw.StremioEngine) {
      throw Exception('Stremio engine is not initialized.');
    }

    final normalizedUrl = fw.normalizeAddonManifestUri(rawNewUrl).toString();
    final client = http ?? HTTP();
    final res = await client
        .get(normalizedUrl, forceRefresh: true)
        .timeout(const Duration(seconds: 25));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Failed to fetch manifest (HTTP ${res.statusCode}).');
    }

    final parsed = engine.parseCatalog(res.body, normalizedUrl);
    if (parsed.isEmpty) {
      throw Exception('Invalid Stremio addon manifest.');
    }
    final updated = parsed.first;

    await engine.addRepository(
      normalizedUrl,
      name: updated.name,
      mediaTypes: {current.mediaType},
    );
    await fwInstance.install(updated);

    final oldUrl = current.repoUrl?.trim();
    if (oldUrl != null &&
        oldUrl.isNotEmpty &&
        repoKey(oldUrl) != repoKey(normalizedUrl)) {
      try {
        await engine.removeRepository(oldUrl);
      } catch (e) {
        _log.child('replaceStremioAddonUrl').w('Failed to remove old URL: $e');
      }
    }

    await ShonenXExtensionService.instance?.refreshAvailableSources(
      engineId: 'stremio',
      forceRefresh: true,
    );
    await ShonenXExtensionService.instance?.refreshInstalledSources(
      engineId: 'stremio',
    );
    return updated;
  }

  Future<bool> addRepo(String url, String engineId, fw.MediaType type) async {
    final normalizedUrl = normalizeRepoUrl(url, engineId);
    final engine = _resolveManager(engineId);

    if (engine == null) {
      final name = _getEngineDisplayName(engineId);
      throw Exception('$name engine is not initialized.');
    }

    final types = engine.mediaTypesForCategory(type);
    if (types.isEmpty) {
      throw Exception(
        '${engine.displayName} does not support ${type.label} repositories.',
      );
    }

    if (!await ensureEngineRuntimeReady(engine)) {
      throw Exception(
        '${engine.displayName} requires the JVM Runtime to be set up first.',
      );
    }

    try {
      await engine.addRepository(normalizedUrl, mediaTypes: types);
      return true;
    } catch (e, st) {
      _log
          .child('addRepo')
          .e('Failed to add $normalizedUrl to $engineId', e, st);
      rethrow;
    }
  }

  Future<List<fw.ExtensionSource>> getRepoDependents(
    String url,
    String engineId,
  ) async {
    final engine = _resolveManager(engineId);
    if (engine == null) return const [];
    return engine.getRepositoryDependents(url.trim());
  }

  Future<bool> removeRepo(
    String url,
    String engineId, [
    fw.MediaType? type,
    bool force = false,
  ]) async {
    final engine = _resolveManager(engineId);
    if (engine == null) {
      _log.child('removeRepo').w('Engine not found for $engineId');
      return false;
    }

    final cleanUrl = url.trim();
    try {
      await engine.removeRepository(cleanUrl, force: force);
      return true;
    } on fw.RepositoryInUseException {
      rethrow;
    } catch (e, st) {
      _log.child('removeRepo').e('Failed to remove $url from $engineId', e, st);
      return false;
    }
  }

  Future<void> clearAllRepos({bool force = false}) async {
    final fwInstance = _framework;
    if (fwInstance == null) return;
    if (!force) {
      final dependents = <fw.ExtensionSource>[];
      String? blockedEngine;
      String? blockedUrl;
      for (final engine in fwInstance.engines.supported) {
        final repos = await engine.getRepositories();
        for (final r in repos) {
          final deps = await engine.getRepositoryDependents(r.url);
          if (deps.isNotEmpty) {
            blockedEngine ??= engine.id;
            blockedUrl ??= r.url;
            dependents.addAll(deps);
          }
        }
      }
      if (dependents.isNotEmpty) {
        throw fw.RepositoryInUseException(
          engineId: blockedEngine!,
          repositoryUrl: blockedUrl!,
          dependentExtensions: dependents,
          message:
              'Cannot delete all repositories because ${dependents.length} installed extension(s) depend on repository bundles.',
        );
      }
    }
    for (final engine in fwInstance.engines.supported) {
      final repos = await engine.getRepositories();
      for (final r in repos) {
        try {
          await engine.removeRepository(r.url, force: force);
        } catch (e) {
          _log.child('clearAllRepos').w('Failed to remove ${r.url}: $e');
        }
      }
    }
  }

  Future<void> uninstallAllExtensions() async {
    final fwInstance = _framework;
    if (fwInstance == null) return;
    for (final engine in fwInstance.engines.supported) {
      final installed = await engine.fetchInstalled();
      for (final source in installed) {
        try {
          await engine.uninstall(source);
        } catch (e) {
          _log
              .child('uninstallAllExtensions')
              .w('Failed to uninstall ${source.name}: $e');
        }
      }
    }
    await ShonenXExtensionService.instance?.refreshInstalledSources();
  }

  Future<void> resetExtensionPreferencesAndCache() async {
    final fwInstance = _framework;
    if (fwInstance == null) return;
    await fwInstance.storage.clear();
    for (final engine in fwInstance.engines.supported) {
      try {
        unawaited(engine.fetchAvailable(forceRefresh: true));
      } catch (e) {
        _log
            .child('resetExtensionPreferencesAndCache')
            .w('Re-fetch failed for ${engine.id}: $e');
      }
    }
  }

  fw.ExtensionEngine? _resolveManager(String engineId) {
    final clean = switch (engineId.replaceAll('-desktop', '').toLowerCase()) {
      'mihon' || 'tachiyomi' => 'aniyomi',
      final other => other,
    };
    return _framework?.engines.find(clean);
  }

  String _getEngineDisplayName(String id) => engineDisplayName(id);

  static String engineDisplayName(String id) {
    final clean = id.replaceAll('-desktop', '').toLowerCase();
    return ShonenXExtensionService.instance?.framework.engines
            .find(clean)
            ?.displayName ??
        switch (clean) {
          'aniyomi' || 'mihon' || 'tachiyomi' => 'Aniyomi',
          'cloudstream' => 'CloudStream',
          'kotatsu' => 'Kotatsu',
          'sora' => 'Sora',
          'lnreader' => 'LNReader',
          'stremio' => 'Stremio',
          'nuvio' => 'Nuvio',
          _ => id.toUpperCase(),
        };
  }

  static IconData engineIcon(String id) {
    return switch (id.replaceAll('-desktop', '').toLowerCase()) {
      'aniyomi' || 'mihon' || 'tachiyomi' => Icons.video_library_rounded,
      'kotatsu' => Icons.auto_stories_outlined,
      'cloudstream' => Icons.live_tv_rounded,
      'sora' || 'nuvio' => Icons.javascript_rounded,
      'stremio' => Icons.live_tv_rounded,
      'lnreader' => Icons.auto_stories_outlined,
      _ => Icons.extension_rounded,
    };
  }

  static IconData mediaTypeIcon(fw.MediaType type) {
    return switch (type) {
      fw.MediaType.anime => Icons.movie_outlined,
      fw.MediaType.manga => Icons.menu_book_outlined,
      fw.MediaType.novel => Icons.auto_stories_outlined,
      fw.MediaType.video => Icons.live_tv_outlined,
    };
  }
}
