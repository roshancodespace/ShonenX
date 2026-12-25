import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    final registered =
        ShonenXExtensionService.instance?.framework.engines.find(engine);
    if (registered != null && registered.isConfigurable) {
      try {
        return registered.normalizeRepositoryUrl(url);
      } on FormatException {
        return '';
      }
    }

    if (!url.startsWith('http://') &&
        !url.startsWith('https://') &&
        !url.startsWith('cloudstreamrepo://')) {
      url = 'https://$url';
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
