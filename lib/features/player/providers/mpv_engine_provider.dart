import 'dart:async';
import 'dart:io';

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
  static MpvEngineState? _cachedState;
  static Future<void>? _activeDownload;

  @override
  MpvEngineState build() {
    if (!Platform.isAndroid) {
      return const MpvEngineState(
        status: MpvEngineStatus.ready,
        isBundled: true,
      );
    }

    final cached = _cachedState;
    if (cached != null) {
      return cached;
    }

    unawaited(refreshStatus());
    return const MpvEngineState(status: MpvEngineStatus.checking);
  }

  void _setState(MpvEngineState next) {
    _cachedState = next;
    if (ref.mounted) {
      state = next;
    }
  }

  Future<void> refreshStatus() async {
    if (_activeDownload != null) return;
    if (_service.isBundledAvailable()) {
      _setState(
        const MpvEngineState(
          status: MpvEngineStatus.ready,
          isBundled: true,
        ),
      );
      return;
    }

    final path = await _service.getDownloadedLibraryPath();
    if (path != null) {
      final size = await _service.getDownloadedSizeBytes();
      _setState(
        MpvEngineState(
          status: MpvEngineStatus.ready,
          libraryPath: path,
          sizeBytes: size,
        ),
      );
    } else {
      _setState(const MpvEngineState(status: MpvEngineStatus.notDownloaded));
    }
  }

  Future<bool> downloadEngine() async {
    if (_activeDownload != null) {
      await _activeDownload;
      return (_cachedState ?? state).isReady;
    }

    final completer = Completer<void>();
    _activeDownload = completer.future;

    _setState(
      const MpvEngineState(
        status: MpvEngineStatus.downloading,
        progress: 0,
        downloadedBytes: 0,
        totalBytes: -1,
      ),
    );

    try {
      final path = await _service.downloadEngine(
        onProgress: (received, total) {
          final current = _cachedState ?? state;
          _setState(
            current.copyWith(
              status: MpvEngineStatus.downloading,
              downloadedBytes: received,
              totalBytes: total,
              progress: total > 0 ? (received / total).clamp(0.0, 1.0) : null,
            ),
          );
        },
        onExtracting: () {
          final current = _cachedState ?? state;
          _setState(
            current.copyWith(
              status: MpvEngineStatus.extracting,
              clearProgress: true,
            ),
          );
        },
      );
      await _service.ensureMediaKitInitialized();
      final size = await _service.getDownloadedSizeBytes();
      _setState(
        MpvEngineState(
          status: MpvEngineStatus.ready,
          libraryPath: path,
          sizeBytes: size,
        ),
      );
      return true;
    } catch (e) {
      _setState(
        MpvEngineState(
          status: MpvEngineStatus.error,
          errorMessage: e.toString(),
        ),
      );
      return false;
    } finally {
      completer.complete();
      _activeDownload = null;
    }
  }

  Future<void> deleteEngine() async {
    if (_activeDownload != null) return;
    await _service.deleteDownloadedEngine();
    _cachedState = null;
    await refreshStatus();
  }
}
