import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screenshot/screenshot.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';

import 'package:shonenx/features/history/providers/history_provider.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/tracking/engine/sync_engine.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/models/video_server.dart';
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

// Holds current media info passed to ProgressTracker on each save tick.
class ProgressContext {
  final UnifiedMedia? media;
  final UnifiedEpisode? activeEpisode;
  final VideoServer? activeServer;
  final SourceInfo? sourceInfo;
  final VideoEngine engine;
  final bool canCapture;

  const ProgressContext({
    this.media,
    this.activeEpisode,
    this.activeServer,
    this.sourceInfo,
    required this.engine,
    this.canCapture = true,
  });
}

// Handles periodic watch history saves and thumbnail generation.
class ProgressTracker {
  final Ref _ref;

  Timer? _progressTimer;
  bool _isSavingPeriodicProgress = false;
  ScreenshotController? _screenshotController;

  ProgressContext Function()? _contextProvider;

  // Cache thumbnail and refresh every 2 mins to avoid heavy screenshot captures
  String? _cachedThumbnail;
  DateTime? _lastThumbnailTime;
  int _thumbnailGeneration = 0;
  static const _thumbnailRefreshInterval = Duration(minutes: 2);

  ProgressTracker(this._ref);

  void setScreenshotController(ScreenshotController controller) {
    _screenshotController = controller;
  }

  // Save progress periodically (throttled to 25 seconds to minimize flash writes & Isar churn)
  void start(ProgressContext Function() contextProvider) {
    _contextProvider = contextProvider;
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(
      const Duration(seconds: 25),
      (_) => unawaited(_savePeriodicProgress()),
    );
  }

  /// Immediately flushes current playback progress to disk.
  Future<void> flushProgress({bool skipCapture = true}) async {
    await _saveCurrentProgress(skipCapture: skipCapture);
  }

  Future<void> _savePeriodicProgress() async {
    if (_isSavingPeriodicProgress) return;
    _isSavingPeriodicProgress = true;
    try {
      await _saveCurrentProgress();
    } finally {
      _isSavingPeriodicProgress = false;
    }
  }

  void cancel() {
    _progressTimer?.cancel();
    _progressTimer = null;
  }

  void resetThumbnail() {
    _thumbnailGeneration++;
    _cachedThumbnail = null;
    _lastThumbnailTime = null;
  }

  // Quickly updates history and syncs tracking before player closes without thumbnail capture delay.
  Future<void> saveExitProgress({
    required UnifiedMedia? media,
    required UnifiedEpisode? activeEpisode,
    required VideoServer? activeServer,
    required SourceInfo? sourceInfo,
    required VideoEngine engine,
  }) async {
    await _saveCurrentProgress(
      skipCapture: true,
      ctx: ProgressContext(
        media: media,
        activeEpisode: activeEpisode,
        activeServer: activeServer,
        sourceInfo: sourceInfo,
        engine: engine,
      ),
    );
  }

  // Captures one final thumbnail and updates history before player closes.
  Future<void> captureExitThumbnail({
    required UnifiedMedia? media,
    required UnifiedEpisode? activeEpisode,
    required VideoServer? activeServer,
    required SourceInfo? sourceInfo,
    required VideoEngine engine,
  }) async {
    if (!engine.isInSystemPip && !engine.isInAppPip) {
      await _captureThumbnail();
    }
    await _saveCurrentProgress(
      skipCapture: true,
      ctx: ProgressContext(
        media: media,
        activeEpisode: activeEpisode,
        activeServer: activeServer,
        sourceInfo: sourceInfo,
        engine: engine,
      ),
    );
  }

  Future<void> _saveCurrentProgress({
    bool skipCapture = false,
    ProgressContext? ctx,
  }) async {
    if (!_ref.mounted) {
      cancel();
      return;
    }

    // Use provided context or fetch from the controller
    final context = ctx ?? _contextProvider?.call();
    if (context == null) return;

    final media = context.media;
    final activeEpisode = context.activeEpisode;
    final activeServer = context.activeServer;
    final sourceInfo = context.sourceInfo;

    if (activeServer == null || media == null) return;
    if (_ref.read(securityPrefsProvider).incognitoMode) return;

    final engine = context.engine;
    final position = engine.currentPosition;
    final duration = engine.currentDuration;

    // Don't save if the player hasn't started playing yet
    if (position == Duration.zero || duration == Duration.zero) return;

    if (!skipCapture && context.canCapture && _shouldCaptureThumbnail) {
      await _captureThumbnail();
    }

    final thumbnail = _cachedThumbnail ?? '';

    final entry = HistoryEntry()
      ..mediaType = MediaType.ANIME.id
      ..itemNumber = activeEpisode?.number ?? 1
      ..mediaId = media.id
      ..mediaIdMal = media.idMal
      ..externalIds = media.externalIds
      ..mediaTitle = media.title.getPreferedTitle
      ..itemTitle = activeEpisode?.title
      ..cover = media.cover
      ..banner = media.banner
      ..thumbnailUrl = thumbnail.isNotEmpty
          ? thumbnail
          : activeEpisode?.thumbnailUrl
      ..progress = position.inMilliseconds
      ..total = duration.inMilliseconds
      ..sourceId = sourceInfo?.id ?? media.sourceId
      ..sourceName = sourceInfo?.name ?? media.sourceName
      ..providerId = media.providerId != media.id ? media.providerId : null
      ..season = activeEpisode?.season
      ..scanlator = activeEpisode?.scanlator
      ..itemId = activeEpisode?.id
      ..lastUpdated = DateTime.now();

    await _ref.read(historyRepositoryProvider).saveProgress(entry);

    // Also sync to tracking services (MAL, AniList, etc.)
    if (activeEpisode != null) {
      await _ref
          .read(syncEngineProvider)
          .processPlayback(
            media: media,
            episodeNumber: activeEpisode.number,
            position: position,
            duration: duration,
          );
    }
  }

  bool get _shouldCaptureThumbnail {
    // Retry on every tick until we get one good frame.
    if (_cachedThumbnail == null) return true;
    final last = _lastThumbnailTime;
    return last == null ||
        DateTime.now().difference(last) >= _thumbnailRefreshInterval;
  }

  Future<bool> _captureThumbnail() async {
    final controller = _screenshotController;
    if (controller == null) return false;

    final generation = _thumbnailGeneration;
    try {
      final image = await controller.capture(pixelRatio: 0.25);
      // A blank/transparent frame (offstage, backgrounded or PiP) is worse
      // than no thumbnail, so validate before caching it.
      if (image == null || !(await _isUsableThumbnail(image))) {
        _lastThumbnailTime = DateTime.now();
        return false;
      }
      if (generation != _thumbnailGeneration) return false; // episode changed
      _cachedThumbnail = base64Encode(image);
      _lastThumbnailTime = DateTime.now();
      return true;
    } catch (_) {
      _lastThumbnailTime = DateTime.now();
      return false;
    }
  }

  /// Rejects captures that are blank, transparent or near-uniform (typical
  /// when the video texture wasn't painted into the snapshot).
  Future<bool> _isUsableThumbnail(Uint8List pngBytes) async {
    if (pngBytes.lengthInBytes < 1024) return false;
    try {
      final codec = await ui.instantiateImageCodec(pngBytes, targetWidth: 64);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      codec.dispose();
      if (data == null) return false;

      final bytes = data.buffer.asUint8List();
      final pixelCount = bytes.length ~/ 4;
      if (pixelCount == 0) return false;
      final step = (pixelCount / 2000).ceil().clamp(1, pixelCount).toInt();

      var samples = 0;
      var opaque = 0;
      var minLuma = 255;
      var maxLuma = 0;
      for (var i = 0; i < pixelCount; i += step) {
        samples++;
        final o = i * 4;
        if (bytes[o + 3] < 8) continue; // transparent
        opaque++;
        final luma =
            (bytes[o] * 299 + bytes[o + 1] * 587 + bytes[o + 2] * 114) ~/ 1000;
        if (luma < minLuma) minLuma = luma;
        if (luma > maxLuma) maxLuma = luma;
      }

      if (samples == 0 || opaque * 20 < samples) return false; // < 5% opaque
      return maxLuma - minLuma >= 6; // near-uniform = blank frame
    } catch (_) {
      return false;
    }
  }
}
