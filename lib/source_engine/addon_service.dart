import 'dart:async';

import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/downloads/utils/download_url_helper.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/addon_info.dart';

class AddonNotInstalledException implements Exception {
  final String message;
  const AddonNotInstalledException(this.message);

  @override
  String toString() => message;
}

class AddonService {
  fw.AddonManager? get _manager =>
      ShonenXExtensionService.instance?.framework.addons;

  bool isTorrentUrl(String url) =>
      DownloadUrlHelper.isTorrent(DownloadUrlHelper.extractUrl(url));

  Future<bool> isAddonInstalled(String addonId) async {
    final addon = _manager?.byId(addonId);
    if (addon == null) return false;
    return addon.isInstalled();
  }

  Future<String> resolveTorrentStream({
    required String url,
    int? preferredFileIndex,
    String? episode,
    String? title,
    void Function(fw.TorrentPreparationStage)? onStage,
    bool Function()? isCancelled,
  }) async {
    final addon = _manager?.byId('torrserver');
    if (addon is! fw.TorrServerAddon) {
      throw const AddonNotInstalledException(
        'TorrServer addon is not registered in extension_framework.',
      );
    }

    if (!addon.isSupported) throw fw.UnsupportedPlatformException('TorrServer');
    if (!await addon.isInstalled()) {
      throw const AddonNotInstalledException(
        'TorrServer addon is required to play torrent streams. Please install it in Settings > Addons.',
      );
    }

    final target = DownloadUrlHelper.extractUrl(url);
    final uri = Uri.tryParse(target);
    final selectedFile =
        preferredFileIndex ??
        (uri?.scheme == 'magnet'
            ? int.tryParse(uri?.queryParameters['so'] ?? '')
            : null);
    return addon.startStream(
      url: target,
      preferredFileIndex: selectedFile == null || selectedFile < 0
          ? null
          : selectedFile + 1,
      title: title,
      episode: episode,
      onStage: onStage,
      isCancelled: isCancelled,
    );
  }

  Future<fw.TorrentStats?> torrentStats() async {
    final addon = _manager?.byId('torrserver');
    return addon is fw.TorrServerAddon ? addon.getActiveStats() : null;
  }

  Future<void> stopTorrentStream() async {
    try {
      final addon = _manager?.byId('torrserver');
      if (addon is fw.TorrServerAddon) {
        await addon.stop();
      }
    } catch (_) {}
  }
}

final addonServiceProvider = Provider.autoDispose<AddonService>(
  (ref) => AddonService(),
);

class AddonListNotifier extends Notifier<List<AddonInfo>> {
  final List<StreamSubscription<fw.AddonState>> _subscriptions = [];

  fw.AddonManager? get _manager =>
      ShonenXExtensionService.instance?.framework.addons;

  @override
  List<AddonInfo> build() {
    ref.onDispose(() {
      for (final sub in _subscriptions) {
        sub.cancel();
      }
      _subscriptions.clear();
    });

    final manager = _manager;
    if (manager == null) return const [];

    for (final addon in manager.all) {
      _subscriptions.add(addon.stateStream.listen((_) => _syncState()));
    }
    return _mapAddons(manager.all);
  }

  List<AddonInfo> _mapAddons(List<fw.FrameworkAddon> addons) {
    return addons.map((addon) {
      final s = addon.state;
      return AddonInfo(
        id: addon.id,
        name: addon.name,
        description: addon.description,
        icon: addon.id == 'torrserver'
            ? Icons.downloading_rounded
            : Icons.extension_rounded,
        isInstalled: s.isInstalled,
        isDownloading: s.isDownloading,
        downloadProgress: s.progress,
        hasUpdate: s.hasUpdate,
        version: s.installedVersion,
        error: s.error,
        isSupported: addon is! fw.TorrServerAddon || addon.isSupported,
        isRunning: addon is fw.TorrServerAddon && addon.isRunning,
      );
    }).toList();
  }

  void _syncState() {
    final manager = _manager;
    if (manager == null) return;
    if (ref.mounted) state = _mapAddons(manager.all);
  }

  Future<void> refresh() async {
    final manager = _manager;
    if (manager == null) return;
    for (final addon in manager.all) {
      await addon.isInstalled();
    }
    if (ref.mounted) _syncState();
  }

  Future<void> checkForUpdates() async {
    final manager = _manager;
    if (manager == null) return;
    await manager.checkForUpdates();
    if (ref.mounted) _syncState();
  }

  Future<void> install(String addonId) async {
    final addon = _manager?.byId(addonId);
    if (addon == null) return;
    await addon.install();
    if (ref.mounted) _syncState();
  }

  Future<void> uninstall(String addonId) async {
    final addon = _manager?.byId(addonId);
    if (addon == null) return;
    await addon.uninstall();
    if (ref.mounted) _syncState();
  }

  Future<void> update(String addonId) async {
    final addon = _manager?.byId(addonId);
    if (addon == null) return;
    await addon.update();
    if (ref.mounted) _syncState();
  }
}

final addonListProvider =
    NotifierProvider.autoDispose<AddonListNotifier, List<AddonInfo>>(
      AddonListNotifier.new,
    );
