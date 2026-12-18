import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/network/http_client.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/engine/video_engine_pip.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:shonenx/features/player/providers/better_player_prefs_provider.dart';

class BetterPlayerEngine
    with VideoEnginePipMixin
    implements VideoEngine, VideoFrameGeometry {
  static final _log = AppLogger.scope('BetterPlayerEngine');

  BetterPlayerController? _controller;
  BetterPlayerPrefsState _prefs;

  VideoStream? _currentStream;
  SubtitleTrack? _currentSubtitle;
  BoxFit? _lastFit;
  final _controllerVersion = ValueNotifier(0);
  bool _disposed = false;
  double _volume = 1.0;

  @override
  final ValueNotifier<Size> videoSizeNotifier = ValueNotifier(Size.zero);
  @override
  final ValueNotifier<Duration> positionNotifier = ValueNotifier(Duration.zero);
  @override
  final ValueNotifier<Duration> durationNotifier = ValueNotifier(Duration.zero);
  @override
  final ValueNotifier<Duration> bufferNotifier = ValueNotifier(Duration.zero);
  @override
  final ValueNotifier<PlayerStatus> statusNotifier = ValueNotifier(
    PlayerStatus.idle,
  );
  @override
  final ValueNotifier<List<SubtitleTrack>> subtitleTracksNotifier =
      ValueNotifier([]);
  @override
  final ValueNotifier<List<AudioTrack>> audioTracksNotifier = ValueNotifier([]);
  @override
  final ValueNotifier<SubtitleTrack?> activeSubtitleNotifier = ValueNotifier(
    null,
  );
  @override
  final ValueNotifier<AudioTrack?> activeAudioNotifier = ValueNotifier(null);

  BetterPlayerEngine(this._prefs);

  Future<void> updatePrefs(BetterPlayerPrefsState prefs) async {
    final needsRefresh =
        _prefs.enableCache != prefs.enableCache ||
        _prefs.maxCacheSizeMb != prefs.maxCacheSizeMb ||
        _prefs.useAsmsSubtitles != prefs.useAsmsSubtitles ||
        _prefs.useAsmsAudioTracks != prefs.useAsmsAudioTracks;
    _prefs = prefs;

    if (needsRefresh) {
      await refresh();
    }
  }

  Future<BetterPlayerVideoFormat> detectVideoFormat(
    String url, {
    Map<String, String>? headers,
  }) async {
    final cleanPath = url.split('?').first.split('#').first.toLowerCase();

    if (cleanPath.endsWith('.mpd')) {
      return BetterPlayerVideoFormat.dash;
    } else if (cleanPath.endsWith('.m3u8') || cleanPath.endsWith('.m3u')) {
      return BetterPlayerVideoFormat.hls;
    } else if (cleanPath.endsWith('.ism') || cleanPath.endsWith('.isml')) {
      return BetterPlayerVideoFormat.ss;
    }

    if (_detectDataSourceType(url) == BetterPlayerDataSourceType.network) {
      try {
        final response = await HTTP().head(url, headers: headers);
        final contentType = response.headers?['content-type']?.toLowerCase();

        if (contentType != null) {
          if (contentType.contains('mpegurl') ||
              contentType.contains('x-mpegurl')) {
            return BetterPlayerVideoFormat.hls;
          } else if (contentType.contains('dash+xml')) {
            return BetterPlayerVideoFormat.dash;
          } else if (contentType.contains('vnd.ms-sstr+xml')) {
            return BetterPlayerVideoFormat.ss;
          }
        }
      } catch (_) {
        // Fallback or ignore
      }
    }

    return BetterPlayerVideoFormat.other;
  }

  BetterPlayerDataSourceType _detectDataSourceType(String url) {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      if (uri.scheme == 'http' || uri.scheme == 'https') {
        return BetterPlayerDataSourceType.network;
      } else if (uri.scheme == 'file') {
        return BetterPlayerDataSourceType.file;
      }
    }
    if (url.startsWith('/')) {
      return BetterPlayerDataSourceType.file;
    }
    return BetterPlayerDataSourceType.network;
  }

  BetterPlayerSubtitlesSource _subtitleSource(SubtitleTrack subtitle) {
    final uri = Uri.tryParse(subtitle.url);
    final isFile =
        uri?.scheme == 'file' ||
        _detectDataSourceType(subtitle.url) == BetterPlayerDataSourceType.file;
    return BetterPlayerSubtitlesSource(
      type: isFile
          ? BetterPlayerSubtitlesSourceType.file
          : BetterPlayerSubtitlesSourceType.network,
      urls: [uri?.scheme == 'file' ? uri!.toFilePath() : subtitle.url],
      headers: subtitle.headers,
      selectedByDefault: true,
    );
  }

  @override
  Future<void> initialize(
    VideoStream stream, {
    SubtitleTrack? subtitle,
    Duration? startAt,
  }) => _initialize(stream, subtitle: subtitle, startAt: startAt);

  Future<void> _initialize(
    VideoStream stream, {
    SubtitleTrack? subtitle,
    Duration? startAt,
    bool autoPlay = true,
  }) async {
    if (_disposed) return;
    _currentStream = stream;
    _currentSubtitle = subtitle;
    videoSizeNotifier.value = Size.zero;
    statusNotifier.value = PlayerStatus.loading;

    _log.i('Initializing player with URL: ${stream.url}');
    _disposeController();
    _lastFit = null;
    _controllerVersion.value++;

    final headers = <String, String>{...?stream.headers};

    List<BetterPlayerSubtitlesSource> subtitles = [];
    if (subtitle != null &&
        subtitle.url.isNotEmpty &&
        !subtitle.url.startsWith('internal:')) {
      subtitles.add(_subtitleSource(subtitle));
    }

    final dataSourceType = _detectDataSourceType(stream.url);
    final videoFormat = await detectVideoFormat(stream.url, headers: headers);
    if (_disposed) return;

    final dataSource = BetterPlayerDataSource(
      dataSourceType,
      stream.url,
      videoFormat: videoFormat,
      headers: headers,
      subtitles: subtitles,
      useAsmsSubtitles: _prefs.useAsmsSubtitles,
      useAsmsAudioTracks: _prefs.useAsmsAudioTracks,
      cacheConfiguration: _prefs.enableCache
          ? BetterPlayerCacheConfiguration(
              useCache: true,
              maxCacheSize: _prefs.maxCacheSizeMb * 1024 * 1024,
              maxCacheFileSize: _prefs.maxCacheSizeMb * 1024 * 1024,
            )
          : const BetterPlayerCacheConfiguration(useCache: false),
    );

    final config = BetterPlayerConfiguration(
      autoPlay: autoPlay,
      autoDispose: false,
      startAt: startAt,
      handleLifecycle: false,
      controlsConfiguration: const BetterPlayerControlsConfiguration(
        showControls: false,
      ),
      fit: BoxFit.contain,
    );

    final controller = _controller = BetterPlayerController(config);
    controller.addEventsListener(_listener);
    final setup = controller.setupDataSource(dataSource);
    controller.videoPlayerController?.addListener(syncState);
    await setup;
    if (!_disposed && identical(_controller, controller)) {
      syncState();
      _controllerVersion.value++;
    }
  }

  void _disposeController() {
    final controller = _controller;
    _controller = null;
    controller?.videoPlayerController?.removeListener(syncState);
    controller?.removeEventsListener(_listener);
    controller?.dispose(forceDispose: true);
  }

  void _listener(BetterPlayerEvent event) {
    if (_controller == null) return;

    if (event.betterPlayerEventType == BetterPlayerEventType.pipStart) {
      setSystemPipState(true);
    } else if (event.betterPlayerEventType == BetterPlayerEventType.pipStop) {
      setSystemPipState(false);
    }

    List<AudioTrack>? parsedAudioTracks;
    final availableTracks = _controller!.betterPlayerAsmsAudioTracks;
    if (availableTracks != null && availableTracks.isNotEmpty) {
      parsedAudioTracks = [AudioTrack.auto];
      parsedAudioTracks.addAll(
        availableTracks.map((t) {
          return AudioTrack(
            id: t.id?.toString() ?? t.label ?? t.language ?? 'unknown',
            label: t.label ?? t.language ?? 'Unknown Track',
            language: t.language,
          );
        }),
      );
    }

    AudioTrack? parsedActiveAudioTrack;
    final activeAsms = _controller!.betterPlayerAsmsAudioTrack;
    if (activeAsms != null) {
      parsedActiveAudioTrack = AudioTrack(
        id:
            activeAsms.id?.toString() ??
            activeAsms.label ??
            activeAsms.language ??
            'unknown',
        label: activeAsms.label ?? activeAsms.language ?? 'Unknown Track',
        language: activeAsms.language,
      );
    }

    if (parsedAudioTracks != null &&
        !listEquals(audioTracksNotifier.value, parsedAudioTracks)) {
      audioTracksNotifier.value = parsedAudioTracks;
    }
    if (activeAudioNotifier.value != parsedActiveAudioTrack) {
      activeAudioNotifier.value = parsedActiveAudioTrack;
    }
  }

  @override
  Future<void> refresh() async {
    if (_currentStream == null) return;
    _log.i('Refreshing BetterPlayerEngine');

    final currentPos = currentPosition;
    await _initialize(
      _currentStream!,
      subtitle: _currentSubtitle,
      startAt: currentPos,
      autoPlay: _controller?.videoPlayerController?.value.isPlaying ?? false,
    );
  }

  @override
  Widget buildVideoView({
    BoxFit fit = BoxFit.contain,
    FilterQuality filterQuality = FilterQuality.low,
  }) {
    return ValueListenableBuilder<int>(
      valueListenable: _controllerVersion,
      builder: (context, version, _) {
        final controller = _controller;
        if (controller == null ||
            controller.videoPlayerController?.value.initialized != true) {
          return const ColoredBox(color: Colors.black);
        }
        if (_lastFit != fit) {
          _lastFit = fit;
          controller.setOverriddenFit(fit);
        }
        return ColoredBox(
          color: Colors.black,
          child: BetterPlayer(key: ValueKey(version), controller: controller),
        );
      },
    );
  }

  @override
  Future<void> play() async {
    await _controller?.play();
    syncState();
  }

  @override
  Future<void> pause() async {
    final controller = _controller;
    if (controller?.videoPlayerController == null) return;
    await controller!.pause();
    syncState();
  }

  @override
  void syncState() {
    if (_disposed) return;
    final value = _controller?.videoPlayerController?.value;
    if (value == null) return;

    videoSizeNotifier.value = value.size ?? Size.zero;
    positionNotifier.value = value.position;
    final duration = value.duration ?? Duration.zero;
    durationNotifier.value = duration;
    bufferNotifier.value = value.buffered.lastOrNull?.end ?? Duration.zero;

    statusNotifier.value = switch (value) {
      _ when value.hasError => PlayerStatus.error,
      _ when !value.initialized => PlayerStatus.loading,
      _ when value.isBuffering => PlayerStatus.buffering,
      _ when value.isPlaying => PlayerStatus.playing,
      _ when duration > Duration.zero && value.position >= duration =>
        PlayerStatus.ended,
      _ => PlayerStatus.paused,
    };
  }

  @override
  Future<void> seekTo(Duration position) async {
    await _controller?.seekTo(position);
  }

  @override
  Future<void> seekRelative(Duration offset) async {
    final current =
        _controller?.videoPlayerController?.value.position ?? Duration.zero;
    await seekTo(current + offset);
  }

  @override
  Future<void> changeQuality(VideoStream newStream) async {
    _log.i('Changing quality to URL: ${newStream.url}');
    final playback = _controller?.videoPlayerController?.value;
    await _initialize(
      newStream,
      subtitle: _currentSubtitle,
      startAt: playback?.position,
      autoPlay: playback?.isPlaying ?? false,
    );
  }

  @override
  Future<void> setSubtitle(SubtitleTrack? subtitle) async {
    if (_controller == null) return;
    _currentSubtitle = subtitle;
    if (subtitle == null || subtitle.url.isEmpty) {
      _log.d('Disabling subtitle');
      await _controller?.setupSubtitleSource(
        BetterPlayerSubtitlesSource(type: BetterPlayerSubtitlesSourceType.none),
      );
      return;
    }
    if (subtitle.url.startsWith('internal:')) {
      _log.d('Internal subtitles are not supported in BetterPlayerEngine');
      return;
    }

    _log.d('Setting subtitle: ${subtitle.url}');
    await _controller?.setupSubtitleSource(_subtitleSource(subtitle));
  }

  @override
  Future<void> setAudioTrack(AudioTrack track) async {
    if (_controller == null) return;

    final availableTracks = _controller!.betterPlayerAsmsAudioTracks;
    if (availableTracks == null || availableTracks.isEmpty) return;

    if (track == AudioTrack.auto) {
      _controller!.setAudioTrack(availableTracks.first);
      return;
    }

    final trackToSelect = availableTracks.firstWhere(
      (t) =>
          t.id?.toString() == track.id ||
          t.label == track.label ||
          t.language == track.language,
      orElse: () => availableTracks.first,
    );

    _controller!.setAudioTrack(trackToSelect);
    _log.i(
      'Set audio track to: ${trackToSelect.label ?? trackToSelect.language}',
    );
  }

  @override
  Future<void> setSpeed(double speed) async => _controller?.setSpeed(speed);

  @override
  double get currentVolume => _volume;

  @override
  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    await _controller?.setVolume(_volume);
  }

  @override
  Future<bool> enterSystemPip() async {
    if (Platform.isIOS && _controller != null) {
      try {
        final key = _controller!.betterPlayerGlobalKey;
        final supported = await _controller!.isPictureInPictureSupported();
        if (supported && key != null) {
          await _controller!.enablePictureInPicture(key);
          return true;
        }
      } catch (e) {
        _log.w('BetterPlayer iOS PiP failed: $e');
      }
      return false;
    }
    return super.enterSystemPip();
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _log.i('Disposing engine');
    await disposePip();
    _disposeController();

    _controllerVersion.dispose();
    positionNotifier.dispose();
    videoSizeNotifier.dispose();
    durationNotifier.dispose();
    bufferNotifier.dispose();
    statusNotifier.dispose();
    subtitleTracksNotifier.dispose();
    audioTracksNotifier.dispose();
    activeSubtitleNotifier.dispose();
    activeAudioNotifier.dispose();
  }

  @override
  Duration get currentPosition =>
      _controller?.videoPlayerController?.value.position ?? Duration.zero;

  @override
  Duration get currentDuration =>
      _controller?.videoPlayerController?.value.duration ?? Duration.zero;
}
