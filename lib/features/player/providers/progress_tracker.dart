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
import 'package:shonenx/shared/providers/security_prefs_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

// Holds current media info passed to ProgressTracker on each save tick.
class ProgressContext {
  final UnifiedMedia? media;
  final UnifiedEpisode? activeEpisode;
  final List<UnifiedEpisode> episodes;
  final SourceInfo? sourceInfo;
  final VideoEngine engine;
  final bool canCapture;

  const ProgressContext({
    this.media,
    this.activeEpisode,
    this.episodes = const [],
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
  int _saveRequest = 0;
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
    _contextProvider = null;
    _screenshotController = null;
    resetThumbnail();
  }

  void resetThumbnail() {
    _thumbnailGeneration++;
    _cachedThumbnail = null;
    _lastThumbnailTime = null;
  }

  Future<void> _saveCurrentProgress({bool skipCapture = false}) async {
    if (!_ref.mounted) {
      cancel();
      return;
    }

    final context = _contextProvider?.call();
    if (context == null) return;

    final media = context.media;
    final activeEpisode = context.activeEpisode;
    final sourceInfo = context.sourceInfo;

    if (media == null || activeEpisode == null) return;
    if (_ref.read(securityPrefsProvider).incognitoMode) return;

    final engine = context.engine;
    final position = engine.currentPosition;
    final duration = engine.currentDuration;

    // Don't save if the player hasn't started playing yet
    if (position == Duration.zero || duration == Duration.zero) return;

    final request = ++_saveRequest;
    final generation = _thumbnailGeneration;
    if (!skipCapture && context.canCapture && _shouldCaptureThumbnail) {
      await _captureThumbnail(engine, generation);
    }

    if (!_ref.mounted ||
        request != _saveRequest ||
        generation != _thumbnailGeneration) {
      return;
    }
    final entry = HistoryEntry()
      ..mediaType = media.type.id
      ..itemNumber = activeEpisode.number
      ..mediaId = media.storageKey
      ..mediaIdMal = media.idMal
      ..originJson = media.detailsRef?.encode()
      ..externalIds = media.externalIds
      ..mediaTitle = media.title.getPreferedTitle
      ..itemTitle = activeEpisode.title
      ..cover = media.cover
      ..banner = media.banner
      ..thumbnailUrl = _cachedThumbnail
      ..progress = position.inMilliseconds
      ..total = duration.inMilliseconds
      ..sourceId = sourceInfo?.id ?? media.sourceId
      ..sourceName = sourceInfo?.name ?? media.sourceName
      ..providerId = media.providerId != media.id ? media.providerId : null
      ..season = activeEpisode.season
      ..scanlator = activeEpisode.scanlator
      ..itemId = activeEpisode.id
      ..lastUpdated = DateTime.now();

    await _ref
        .read(historyRepositoryProvider)
        .saveProgress(entry, fallbackThumbnail: activeEpisode.thumbnailUrl);

    if (!_ref.mounted) return;
    await _ref
        .read(syncEngineProvider)
        .processPlayback(
          media: media,
          episodeNumber: activeEpisode.number,
          season: activeEpisode.season,
          position: position,
          duration: duration,
          episodes: context.episodes,
        );
  }

  bool get _shouldCaptureThumbnail {
    // Retry on every tick until we get one good frame.
    if (_cachedThumbnail == null) return true;
    final last = _lastThumbnailTime;
    return last == null ||
        DateTime.now().difference(last) >= _thumbnailRefreshInterval;
  }

  Future<void> _captureThumbnail(VideoEngine engine, int generation) async {
    const timeout = Duration(seconds: 2);
    Uint8List? thumbnail;
    try {
      thumbnail = await _prepareThumbnail(
        await engine.captureFrame().timeout(timeout, onTimeout: () => null),
      );
    } catch (_) {}

    if (generation != _thumbnailGeneration) return;
    if (thumbnail == null && !engine.isInAppPip) {
      try {
        final image = await _screenshotController
            ?.capture(pixelRatio: 0.25)
            .timeout(timeout, onTimeout: () => null);
        thumbnail = await _prepareThumbnail(image);
      } catch (_) {}
    }

    if (generation != _thumbnailGeneration) return;
    _lastThumbnailTime = DateTime.now();
    if (thumbnail != null) _cachedThumbnail = base64Encode(thumbnail);
  }

  Future<Uint8List?> _prepareThumbnail(Uint8List? bytes) async {
    if (bytes == null || bytes.isEmpty) return null;
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: 320,
      allowUpscaling: false,
    );
    try {
      final frame = await codec.getNextFrame();
      final image = frame.image;
      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        if (data == null || !_hasVisibleContent(data.buffer.asUint8List())) {
          return null;
        }
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        return png?.buffer.asUint8List();
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  bool _hasVisibleContent(Uint8List bytes) {
    final pixelCount = bytes.length ~/ 4;
    if (pixelCount == 0) return false;
    final step = (pixelCount / 2000).ceil();

    var samples = 0;
    var opaque = 0;
    var minLuma = 255;
    var maxLuma = 0;
    for (var i = 0; i < pixelCount; i += step) {
      samples++;
      final offset = i * 4;
      if (bytes[offset + 3] < 8) continue;
      opaque++;
      final luma =
          (bytes[offset] * 299 +
              bytes[offset + 1] * 587 +
              bytes[offset + 2] * 114) ~/
          1000;
      if (luma < minLuma) minLuma = luma;
      if (luma > maxLuma) maxLuma = luma;
    }

    return opaque * 20 >= samples && maxLuma - minLuma >= 6;
  }
}
