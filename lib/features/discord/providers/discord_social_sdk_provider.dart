import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:discord_social_rpc/discord_social_rpc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shared runtime bundle configuration for Android Discord Social SDK.
///
/// Fill in hosted URLs and SHA-256 checksums once the per-ABI release bundles
/// are published. While empty, the UI shows the official option cleanly as
/// unavailable for download without breaking existing RPC methods.
final Map<Abi, DiscordRuntimeSpec> discordSocialSdkBundles = {
  // Abi.androidArm64: DiscordRuntimeSpec(
  //   abi: 'arm64-v8a',
  //   url: Uri.parse('https://.../discord-sdk-1.11.25943-arm64-v8a.zip'),
  //   sha256: '...',
  //   version: '1.11.25943',
  //   estimatedSizeBytes: 3695931,
  //   entries: const {'libdiscord_partner_sdk.so': 'libdiscord_partner_sdk.so'},
  // ),
};

final discordSocialRpcClientProvider = Provider<DiscordSocialRpc>((ref) {
  final client = DiscordSocialRpc(
    runtimeBundles: discordSocialSdkBundles.isEmpty
        ? null
        : discordSocialSdkBundles,
  );
  ref.onDispose(() => unawaited(client.dispose()));
  return client;
});

class DiscordSocialSdkState {
  final DiscordRuntimeState runtime;
  final bool isDiscordAppInstalled;
  final int? estimatedSizeBytes;

  const DiscordSocialSdkState({
    this.runtime = const DiscordRuntimeState(),
    this.isDiscordAppInstalled = false,
    this.estimatedSizeBytes,
  });

  bool get isReady => runtime.isReady;
  bool get isBusy => runtime.isBusy;
  bool get isConfigured =>
      runtime.isBundled || runtime.status != DiscordRuntimeStatus.notConfigured;

  DiscordSocialSdkState copyWith({
    DiscordRuntimeState? runtime,
    bool? isDiscordAppInstalled,
    int? estimatedSizeBytes,
  }) {
    return DiscordSocialSdkState(
      runtime: runtime ?? this.runtime,
      isDiscordAppInstalled:
          isDiscordAppInstalled ?? this.isDiscordAppInstalled,
      estimatedSizeBytes: estimatedSizeBytes ?? this.estimatedSizeBytes,
    );
  }
}

final discordSocialSdkProvider =
    NotifierProvider.autoDispose<DiscordSocialSdkNotifier, DiscordSocialSdkState>(
      DiscordSocialSdkNotifier.new,
    );

class DiscordSocialSdkNotifier extends Notifier<DiscordSocialSdkState> {
  static Future<void>? _activeDownload;

  DiscordSocialRpc get _client => ref.read(discordSocialRpcClientProvider);

  @override
  DiscordSocialSdkState build() {
    if (!Platform.isAndroid) {
      return const DiscordSocialSdkState(
        runtime: DiscordRuntimeState(status: DiscordRuntimeStatus.notConfigured),
      );
    }

    unawaited(refreshStatus());
    return const DiscordSocialSdkState(
      runtime: DiscordRuntimeState(status: DiscordRuntimeStatus.checking),
    );
  }

  void _setState(DiscordSocialSdkState next) {
    if (ref.mounted) {
      state = next;
    }
  }

  Future<void> refreshStatus() async {
    if (!Platform.isAndroid || _activeDownload != null) return;

    final installed = await _client.isDiscordAppInstalled();
    final bundled = await _client.isBundled();

    if (bundled) {
      _setState(
        DiscordSocialSdkState(
          runtime: const DiscordRuntimeState(
            status: DiscordRuntimeStatus.ready,
            isBundled: true,
          ),
          isDiscordAppInstalled: installed,
        ),
      );
      return;
    }

    final manager = _client.runtime;
    final spec = manager?.currentSpec;
    if (manager == null || spec == null) {
      _setState(
        DiscordSocialSdkState(
          runtime: const DiscordRuntimeState(
            status: DiscordRuntimeStatus.notConfigured,
          ),
          isDiscordAppInstalled: installed,
        ),
      );
      return;
    }

    final path = await manager.getInstalledDirectoryPath();
    if (path != null) {
      final size = await manager.getInstalledSizeBytes();
      _setState(
        DiscordSocialSdkState(
          runtime: DiscordRuntimeState(
            status: DiscordRuntimeStatus.ready,
            directoryPath: path,
            sizeBytes: size,
          ),
          isDiscordAppInstalled: installed,
          estimatedSizeBytes: spec.estimatedSizeBytes,
        ),
      );
    } else {
      _setState(
        DiscordSocialSdkState(
          runtime: const DiscordRuntimeState(
            status: DiscordRuntimeStatus.notDownloaded,
          ),
          isDiscordAppInstalled: installed,
          estimatedSizeBytes: spec.estimatedSizeBytes,
        ),
      );
    }
  }

  Future<bool> download() async {
    final manager = _client.runtime;
    final spec = manager?.currentSpec;
    if (manager == null || spec == null) return false;

    if (_activeDownload != null) {
      await _activeDownload;
      return state.isReady;
    }

    final completer = Completer<void>();
    _activeDownload = completer.future;

    _setState(
      state.copyWith(
        runtime: const DiscordRuntimeState(
          status: DiscordRuntimeStatus.downloading,
          progress: 0,
        ),
      ),
    );

    try {
      final path = await manager.download(
        userAgent: 'ShonenX',
        onProgress: (received, total) {
          _setState(
            state.copyWith(
              runtime: state.runtime.copyWith(
                status: DiscordRuntimeStatus.downloading,
                downloadedBytes: received,
                totalBytes: total,
                progress: total > 0 ? (received / total).clamp(0.0, 1.0) : null,
              ),
            ),
          );
        },
        onExtracting: () {
          _setState(
            state.copyWith(
              runtime: state.runtime.copyWith(
                status: DiscordRuntimeStatus.extracting,
                clearProgress: true,
              ),
            ),
          );
        },
      );

      final loaded = await _client.ensureRuntimeLoaded();
      final size = await manager.getInstalledSizeBytes();
      _setState(
        state.copyWith(
          runtime: loaded
              ? DiscordRuntimeState(
                  status: DiscordRuntimeStatus.ready,
                  directoryPath: path,
                  sizeBytes: size,
                )
              : const DiscordRuntimeState(
                  status: DiscordRuntimeStatus.error,
                  errorMessage: 'Downloaded module could not be loaded.',
                ),
        ),
      );
      return loaded;
    } catch (e) {
      _setState(
        state.copyWith(
          runtime: DiscordRuntimeState(
            status: DiscordRuntimeStatus.error,
            errorMessage: e.toString(),
          ),
        ),
      );
      return false;
    } finally {
      completer.complete();
      _activeDownload = null;
    }
  }

  Future<void> delete() async {
    if (_activeDownload != null) return;
    await _client.dispose();
    await _client.runtime?.delete();
    await refreshStatus();
  }
}
