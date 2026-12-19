import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/player/engine/media_kit/mpv_engine_service.dart';

enum MpvEngineStatus {
  checking,
  notDownloaded,
  downloading,
  extracting,
  ready,
  error,
}

class MpvEngineState {
  final MpvEngineStatus status;
  final double? progress;
  final int downloadedBytes;
  final int totalBytes;
  final String? libraryPath;
  final int? sizeBytes;
  final String? errorMessage;
  final bool isBundled;

  const MpvEngineState({
    this.status = MpvEngineStatus.checking,
    this.progress,
    this.downloadedBytes = 0,
    this.totalBytes = -1,
    this.libraryPath,
    this.sizeBytes,
    this.errorMessage,
    this.isBundled = false,
  });

  bool get isReady => status == MpvEngineStatus.ready;
  bool get isBusy =>
      status == MpvEngineStatus.checking ||
      status == MpvEngineStatus.downloading ||
      status == MpvEngineStatus.extracting;

  MpvEngineState copyWith({
    MpvEngineStatus? status,
    double? progress,
    bool clearProgress = false,
    int? downloadedBytes,
    int? totalBytes,
    String? libraryPath,
    bool clearLibraryPath = false,
    int? sizeBytes,
    bool clearSizeBytes = false,
    String? errorMessage,
    bool clearError = false,
    bool? isBundled,
  }) {
    return MpvEngineState(
      status: status ?? this.status,
      progress: clearProgress ? null : (progress ?? this.progress),
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      libraryPath: clearLibraryPath ? null : (libraryPath ?? this.libraryPath),
      sizeBytes: clearSizeBytes ? null : (sizeBytes ?? this.sizeBytes),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isBundled: isBundled ?? this.isBundled,
    );
  }
}

final mpvEngineProvider =
    NotifierProvider.autoDispose<MpvEngineNotifier, MpvEngineState>(
      MpvEngineNotifier.new,
    );

class MpvEngineNotifier extends Notifier<MpvEngineState> {
  final _service = MpvEngineService.instance;
  Future<void>? _activeDownload;

  @override
  MpvEngineState build() {
    unawaited(refreshStatus());
    return const MpvEngineState(status: MpvEngineStatus.checking);
  }

  Future<void> refreshStatus() async {
    if (_activeDownload != null) return;
    if (_service.isBundledAvailable()) {
      state = const MpvEngineState(
        status: MpvEngineStatus.ready,
        isBundled: true,
      );
      return;
    }

    final path = await _service.getDownloadedLibraryPath();
    if (!ref.mounted) return;
    if (path != null) {
      final size = await _service.getDownloadedSizeBytes();
      if (!ref.mounted) return;
      state = MpvEngineState(
        status: MpvEngineStatus.ready,
        libraryPath: path,
        sizeBytes: size,
      );
    } else {
      state = const MpvEngineState(status: MpvEngineStatus.notDownloaded);
    }
  }

  Future<bool> downloadEngine() async {
    if (_activeDownload != null) {
      await _activeDownload;
      return state.isReady;
    }

    final completer = Completer<void>();
    _activeDownload = completer.future;

    state = const MpvEngineState(
      status: MpvEngineStatus.downloading,
      progress: 0,
      downloadedBytes: 0,
      totalBytes: -1,
    );

    try {
      final path = await _service.downloadEngine(
        onProgress: (received, total) {
          if (!ref.mounted) return;
          state = state.copyWith(
            status: MpvEngineStatus.downloading,
            downloadedBytes: received,
            totalBytes: total,
            progress: total > 0 ? (received / total).clamp(0.0, 1.0) : null,
          );
        },
        onExtracting: () {
          if (!ref.mounted) return;
          state = state.copyWith(
            status: MpvEngineStatus.extracting,
            clearProgress: true,
          );
        },
      );
      await _service.ensureMediaKitInitialized();
      final size = await _service.getDownloadedSizeBytes();
      if (!ref.mounted) return true;
      state = MpvEngineState(
        status: MpvEngineStatus.ready,
        libraryPath: path,
        sizeBytes: size,
      );
      return true;
    } catch (e) {
      if (ref.mounted) {
        state = MpvEngineState(
          status: MpvEngineStatus.error,
          errorMessage: e.toString(),
        );
      }
      return false;
    } finally {
      completer.complete();
      _activeDownload = null;
    }
  }

  Future<void> deleteEngine() async {
    if (_activeDownload != null) return;
    await _service.deleteDownloadedEngine();
    if (!ref.mounted) return;
    await refreshStatus();
  }
}
