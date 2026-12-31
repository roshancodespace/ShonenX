import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show listEquals, visibleForTesting;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/player/domain/media_kit_prefs.dart';
import 'package:shonenx/features/player/domain/mpv_config.dart';
import 'package:shonenx/features/player/domain/subtitle_prefs.dart';
import 'package:shonenx/features/player/engine/video_engine.dart';
import 'package:shonenx/features/player/engine/media_kit/mpv_enhancement.dart';
import 'package:shonenx/features/player/engine/media_kit/local_seek_preview.dart';
import 'package:shonenx/features/player/engine/video_engine_pip.dart';
import 'package:shonenx/features/player/engine/video_engine_playback.dart';
import 'package:shonenx/features/player/providers/player_controller.dart';
import 'package:shonenx/features/player/providers/subtitle_prefs_provider.dart';
import 'package:shonenx/shared/models/video_stream.dart' as shonen_sub;
import 'package:shonenx/shared/models/video_stream.dart' as stream;

class MediaKitEngine
    with VideoEnginePipMixin, VideoEnginePlaybackMixin
    implements
        VideoEngine,
        VideoFrameGeometry,
        VideoEngineFeatures,
        VideoEnhancementSession,
        SecondarySubtitleEngine,
        VideoSeekPreview {
  @override
  String get engineName => 'MPV (MediaKit)';

  @override
  Set<PlayerCapability> get capabilities => {
    PlayerCapability.audioTracks,
    PlayerCapability.subtitles,
    PlayerCapability.colorAdjustments,
    PlayerCapability.shaders,
    PlayerCapability.audioEnhancement,
    if (MpvEnhancement.supported) PlayerCapability.videoEnhancement,
    if (_seekPreview.supported) PlayerCapability.seekPreview,
    if (prefs.libassEnabled &&
        _currentSubtitle != null &&
        _currentSubtitle!.url.isNotEmpty)
      PlayerCapability.secondarySubtitles,
  };

  final _enhancement = MpvEnhancement();
  final _seekPreview = LocalSeekPreview();

  @override
  Future<Uint8List?> previewFrame(Duration position) =>
      _seekPreview.frame(position);
  bool _animeContent = false;

  @override
  void setAnimeContent(bool anime) => _animeContent = anime;

  stream.SubtitleTrack? _secondarySubtitle;
  @override
  stream.SubtitleTrack? get secondarySubtitle => _secondarySubtitle;

  @override
  Future<bool> setSecondarySubtitle(stream.SubtitleTrack? track) async {
    final native = _player.platform;
    if (native is! NativePlayer || _disposed || !prefs.libassEnabled)
      return false;
    final id = track == null || track.url.isEmpty
        ? 'no'
        : track.url.startsWith('internal:')
        ? track.url.substring('internal:'.length)
        : '';
    if (id.isEmpty ||
        (track != null &&
            track.url.isNotEmpty &&
            track.url == _currentSubtitle?.url))
      return false;
    try {
      await native.setProperty('secondary-sid', id);
      if (await native.getProperty('secondary-sid') != id) return false;
      _secondarySubtitle = id == 'no' ? null : track;
      return true;
    } catch (_) {
      return false;
    }
  }

  static final _log = AppLogger.scope('MediaKitEngine');

  late Player _player;
  late final Future<void> _initialPreferences;
  late VideoController _controller;
  final ValueNotifier<int> _playerVersion = ValueNotifier(0);

  stream.VideoStream? _currentStream;
  stream.SubtitleTrack? _currentSubtitle;

  MediaKitPrefs prefs;

  bool _disposed = false;
  double _volume = 1.0;

  Completer<void>? _ready;
  Timer? _errorCheck;
  int _openGeneration = 0;

  void _cancelErrorCheck() {
    _errorCheck?.cancel();
    _errorCheck = null;
    ++_openGeneration;
  }

  void _checkNativeError() {
    if (_disposed || _currentStream == null || _errorCheck != null) return;
    final player = _player;
    final generation = _openGeneration;
    final position = player.state.position;
    _errorCheck = Timer(const Duration(seconds: 2), () async {
      try {
        if (_disposed || generation != _openGeneration) return;
        final native = player.platform;
        if (native is! NativePlayer) return;
        final idle = await native.getProperty('idle-active');
        if (_disposed || generation != _openGeneration) return;
        if (isTerminalError(
          idle: idle == 'yes',
          positionBefore: position,
          positionAfter: player.state.position,
          completed: player.state.completed,
          duration: player.state.duration,
        )) {
          statusNotifier.value = PlayerStatus.error;
        }
      } catch (error) {
        _log.d('Could not check playback state: $error');
      } finally {
        if (generation == _openGeneration) _errorCheck = null;
      }
    });
  }

  @visibleForTesting
  static bool isTerminalError({
    required bool idle,
    required Duration positionBefore,
    required Duration positionAfter,
    required bool completed,
    required Duration duration,
  }) {
    final ended =
        completed &&
        duration > Duration.zero &&
        positionAfter >= duration - const Duration(seconds: 1);
    return idle && positionAfter <= positionBefore && !ended;
  }

  /// Merges stream and external audio HTTP headers, preferring [audioHeaders]
  /// when keys collide case-insensitively.
  @visibleForTesting
  static Map<String, String> mergeAudioHeaders(
    Map<String, String>? streamHeaders,
    Map<String, String>? audioHeaders,
  ) {
    final merged = <String, String>{};
    final keyByLower = <String, String>{};
    void putAll(Map<String, String>? source) {
      if (source == null) return;
      for (final entry in source.entries) {
        final key = entry.key.trim();
        if (key.isEmpty) continue;
        final lower = key.toLowerCase();
        final previous = keyByLower[lower];
        if (previous != null && previous != key) {
          merged.remove(previous);
        }
        keyByLower[lower] = key;
        merged[key] = entry.value;
      }
    }

    putAll(streamHeaders);
    putAll(audioHeaders);
    return merged;
  }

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
  final ValueNotifier<List<stream.SubtitleTrack>> subtitleTracksNotifier =
      ValueNotifier([]);
  @override
  final ValueNotifier<List<stream.AudioTrack>> audioTracksNotifier =
      ValueNotifier([]);
  @override
  final ValueNotifier<stream.SubtitleTrack?> activeSubtitleNotifier =
      ValueNotifier(null);
  @override
  final ValueNotifier<stream.AudioTrack?> activeAudioNotifier = ValueNotifier(
    null,
  );

  @override
  Future<Map<String, String>> playbackDetails() async {
    final player = _player.platform;
    if (player is! NativePlayer || _disposed) return {};
    final details = <String, String>{
      if (MpvEnhancement.supported) 'Enhancement preset': _enhancement.status,
    };
    for (final (label, property) in const [
      ('Video codec', 'video-codec'),
      ('Video bitrate (bps)', 'video-bitrate'),
      ('Audio bitrate (bps)', 'audio-bitrate'),
      ('Cache ahead (s)', 'demuxer-cache-duration'),
      ('Renderer dropped frames', 'vo-drop-frame-count'),
      ('Audio codec', 'audio-codec-name'),
      ('Frame rate', 'estimated-vf-fps'),
      ('Hardware decoder', 'hwdec-current'),
      ('Dropped frames', 'frame-drop-count'),
      ('Container', 'file-format'),
      ('Audio channels', 'audio-params/channel-count'),
    ]) {
      if (_disposed || !identical(player, _player.platform)) break;
      try {
        final value = await player.getProperty(property);
        if (value.isNotEmpty && value != 'unavailable') details[label] = value;
      } catch (_) {}
    }
    return details;
  }

  Future<void> updatePrefs(MediaKitPrefs newPrefs) async {
    final changes = prefs.diff(newPrefs);
    if (changes.isNotEmpty) {
      _log.d('Updating preferences: ${changes.join(', ')}');
    }
    if (_disposed) return;

    final requiresReinit =
        prefs.hwdec != newPrefs.hwdec ||
        prefs.enableHardwareAcceleration !=
            newPrefs.enableHardwareAcceleration ||
        prefs.vo != newPrefs.vo ||
        prefs.rawConfiguration != newPrefs.rawConfiguration ||
        !listEquals(prefs.shaders, newPrefs.shaders) ||
        !listEquals(prefs.disabledShaders, newPrefs.disabledShaders) ||
        prefs.libassEnabled != newPrefs.libassEnabled;

    prefs = newPrefs;

    if (requiresReinit && _currentStream != null) {
      _log.i('Preferences require player reinitialization');
      await refresh();
      return;
    }

    final player = _player.platform;
    if (player is! NativePlayer) return;

    Future<void> setPropSafe(String key, String value) async {
      if (_disposed) return;
      try {
        await player.setProperty(key, value);
      } catch (e) {
        _log.w('Failed to set property $key=$value: $e');
      }
    }

    await setPropSafe('audio-channels', prefs.audioChannel.value);
    await setPropSafe('sub-ass-scale-with-window', 'yes');
    await setPropSafe('sub-visibility', prefs.libassEnabled ? 'yes' : 'no');
    await setPropSafe('volume-max', '200');

    await setPropSafe('cache', 'yes');
    await setPropSafe('cache-secs', prefs.maxBuffer.inSeconds.toString());
    await setPropSafe('cache-on-disk', 'no');
    await setPropSafe(
      'demuxer-max-bytes',
      Platform.isLinux ? '33554432' : '67108864',
    );
    await setPropSafe(
      'demuxer-max-back-bytes',
      Platform.isLinux ? '8388608' : '16777216',
    );

    await setPropSafe('autosync', '30');
    await setPropSafe('framedrop', 'no');
    await setPropSafe('seg_max_retry', '5');
    await setPropSafe('network-timeout', '30');

    try {
      await _player.setVolume(_volume * (prefs.boostVolume ? 140.0 : 100.0));
    } catch (_) {}

    if (prefs.audioNormalizePreset != MediaKitAudioNormalizePreset.none) {
      await setPropSafe('af', prefs.audioNormalizePreset.filter);
    } else {
      await setPropSafe('af', '');
    }

    await setPropSafe('brightness', prefs.brightness.toString());
    await setPropSafe('contrast', prefs.contrast.toString());
    await setPropSafe('saturation', prefs.saturation.toString());
    await setPropSafe('gamma', prefs.gamma.toString());
    await setPropSafe('hue', prefs.hue.toString());

    await _enhancement.configure(
      player,
      prefs,
      anime: _animeContent,
      isPlaying: () => statusNotifier.value == PlayerStatus.playing,
    );
    for (final entry in parseMpvConfig(prefs.rawConfiguration).entries) {
      await setPropSafe(entry.key, entry.value);
    }
  }

  final List<StreamSubscription> _subscriptions = [];

  @override
  Future<void> refresh() async {
    if (_currentStream == null || _disposed) return;
    _log.i('Refreshing MediaKitEngine');
    await settlePlayback();
    if (_disposed) return;
    final isPlaying = playbackNotifier.value.playWhenReady;
    statusNotifier.value = PlayerStatus.loading;

    final position = currentPosition;

    for (var s in _subscriptions) {
      await s.cancel();
    }
    _subscriptions.clear();

    _cancelReadyWait();
    _cancelErrorCheck();
    await _player.dispose();
    if (_disposed) return;

    _initPlayerAndController();

    await updatePrefs(prefs);
    _setupSubscriptions();

    _playerVersion.value++;

    await initialize(
      _currentStream!,
      subtitle: _currentSubtitle,
      startAt: position,
      autoPlay: isPlaying,
    );
  }

  MediaKitEngine(this.prefs, {String? libmpvPath}) {
    _initPlayerAndController(libmpvPath: libmpvPath);
    _initialPreferences = updatePrefs(prefs);
    _setupSubscriptions();
  }

  void _initPlayerAndController({String? libmpvPath}) {
    MediaKit.ensureInitialized(libmpv: libmpvPath);
    _player = Player(
      configuration: PlayerConfiguration(
        libass: prefs.libassEnabled,
        bufferSize: 32 * 1024 * 1024,
      ),
    );
    _controller = VideoController(
      _player,
      configuration: VideoControllerConfiguration(
        hwdec: prefs.hwdec,
        enableHardwareAcceleration: prefs.enableHardwareAcceleration,
        vo: prefs.vo != 'auto' ? prefs.vo : null,
      ),
    );
    final rect = _controller.rect;
    rect.addListener(() {
      if (!_disposed && identical(rect, _controller.rect)) {
        final size = rect.value?.size ?? Size.zero;
        videoSizeNotifier.value = size.shortestSide > 1 ? size : Size.zero;
      }
    });
  }

  void _setupSubscriptions() {
    _subscriptions.addAll([
      _player.stream.position.listen((pos) {
        if (!_disposed) {
          final previous = positionNotifier.value;
          positionNotifier.value = pos;
          if (statusNotifier.value == PlayerStatus.error && pos > previous) {
            statusNotifier.value = _player.state.playing
                ? PlayerStatus.playing
                : PlayerStatus.paused;
            syncState();
          }
        }
      }),
      _player.stream.duration.listen((dur) {
        if (!_disposed) {
          durationNotifier.value = dur;
        }
      }),
      _player.stream.buffer.listen((buf) {
        if (!_disposed) {
          bufferNotifier.value = buf;
        }
      }),
      _player.stream.playing.listen((_) => syncState()),
      _player.stream.buffering.listen((_) => syncState()),
      _player.stream.completed.listen((_) => syncState()),
      _player.stream.tracks.listen((tracks) {
        if (!_disposed) {
          audioTracksNotifier.value = tracks.audio
              .map((t) => _mapAudioTrack(t))
              .toList();
          subtitleTracksNotifier.value = tracks.subtitle
              .map((t) => _mapSubtitleTrack(t))
              .toList();
        }
      }),
      _player.stream.track.listen((track) {
        if (!_disposed) {
          activeAudioNotifier.value = _mapAudioTrack(track.audio);
        }
      }),
      _player.stream.error.listen((error) {
        if (!_disposed) {
          _log.e('Player stream error: $error');
          _checkNativeError();
        }
      }),
      _player.stream.log.listen((event) {
        if (!_disposed && event.level == 'error') {
          _log.e('MPV: [${event.level}] ${event.prefix}: ${event.text}');
        } else if (!_disposed && event.level == 'warn') {
          _log.w('MPV: [${event.level}] ${event.prefix}: ${event.text}');
        }
      }),
    ]);

    Future.microtask(() {
      if (!_disposed) {
        syncState();
        audioTracksNotifier.value = _player.state.tracks.audio
            .map((t) => _mapAudioTrack(t))
            .toList();
        activeAudioNotifier.value = _mapAudioTrack(_player.state.track.audio);
        subtitleTracksNotifier.value = _player.state.tracks.subtitle
            .map((t) => _mapSubtitleTrack(t))
            .toList();
      }
    });
  }

  void _cancelReadyWait() {
    final ready = _ready;
    _ready = null;
    if (ready != null && !ready.isCompleted) ready.complete();
  }

  Future<bool> _waitUntilReady(Player player, {required bool autoPlay}) async {
    if (player.state.position > Duration.zero ||
        (!autoPlay && player.state.duration > Duration.zero))
      return true;
    _cancelReadyWait();
    final ready = _ready = Completer<void>();
    void checkReady(Duration value) {
      if (value > Duration.zero && !ready.isCompleted) ready.complete();
    }

    final positionSubscription = player.stream.position.listen(checkReady);
    final durationSubscription = autoPlay
        ? null
        : player.stream.duration.listen(checkReady);
    try {
      await ready.future.timeout(const Duration(seconds: 3), onTimeout: () {});
      return !_disposed && identical(_ready, ready);
    } finally {
      if (identical(_ready, ready)) _ready = null;
      await positionSubscription.cancel();
      await durationSubscription?.cancel();
    }
  }

  @override
  Future<void> initialize(
    stream.VideoStream videoStream, {
    stream.SubtitleTrack? subtitle,
    Duration? startAt,
    bool autoPlay = true,
  }) async {
    await settlePlayback();
    if (_disposed) return;
    await _initialPreferences;
    if (_disposed) return;
    final player = _player;
    _cancelErrorCheck();
    _seekPreview.setSource(videoStream.url);
    _currentStream = videoStream;
    _currentSubtitle = subtitle;
    _secondarySubtitle = null;
    final native = player.platform;
    if (native is NativePlayer) {
      await _enhancement.configure(
        native,
        prefs,
        anime: _animeContent,
        isPlaying: () => statusNotifier.value == PlayerStatus.playing,
        newStream: true,
      );
      try {
        await native.setProperty('secondary-sid', 'no');
      } catch (_) {}
    }
    statusNotifier.value = PlayerStatus.loading;

    _log.i('Initializing player with URL: ${videoStream.url}');
    final media = Media(videoStream.url, httpHeaders: videoStream.headers);

    await player.open(media, play: autoPlay);
    if (_disposed || !identical(player, _player)) return;
    syncState();
    if (videoStream.externalAudio.isEmpty &&
        subtitle == null &&
        startAt == null) {
      return;
    }
    if (!await _waitUntilReady(player, autoPlay: autoPlay) || _disposed) return;
    if (!identical(player, _player)) return;
    if (videoStream.externalAudio.isNotEmpty) {
      final audio = videoStream.externalAudio.first;
      try {
        final native = player.platform;
        final audioHeaders = mergeAudioHeaders(
          videoStream.headers,
          audio.headers,
        );
        if (native is NativePlayer && audioHeaders.isNotEmpty) {
          await native.command([
            'change-list',
            'http-header-fields',
            'clr',
            '',
          ]);
          for (final entry in audioHeaders.entries) {
            await native.command([
              'change-list',
              'http-header-fields',
              'append',
              '${entry.key}: ${entry.value}',
            ]);
          }
        }
        await player.setAudioTrack(
          AudioTrack.uri(
            audio.url,
            title: audio.label,
            language: audio.language,
          ),
        );
        _log.d('Selected extension-provided external audio');
      } catch (e) {
        _log.w('Failed to select extension-provided external audio: $e');
      }
    }
    if (subtitle != null && !_disposed) {
      try {
        await setSubtitle(subtitle);
      } catch (error) {
        _log.w('Failed to select subtitle: $error');
      }
    }
    if (startAt != null && !_disposed && identical(player, _player)) {
      try {
        await player.seek(startAt);
      } catch (error) {
        _log.w('Failed to restore playback position: $error');
      }
    }
  }

  @override
  void onPipVisibilityChanged(bool inPip) {
    if (_disposed) return;
    // Desktop NativeVideoController supports downscaling the output texture
    // buffer; Android/iOS/Web throw UnsupportedError for setSize.
    if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      unawaited(
        (inPip
                ? _controller.setSize(width: 480, height: 270)
                : _controller.setSize())
            .catchError((_) {}),
      );
    }
  }

  @override
  Widget buildVideoView({
    BoxFit fit = BoxFit.contain,
    FilterQuality filterQuality = FilterQuality.low,
    bool inAppPip = false,
  }) {
    return Consumer(
      builder: (context, ref, _) {
        final subtitlePrefs = ref.watch(subtitlePrefsProvider);
        final screenWidth = MediaQuery.sizeOf(context).width;
        final responsiveFontSize = getResponsiveSubtitleSize(
          screenWidth,
          subtitlePrefs.fontSize,
        );

        final shonen_sub.SubtitleTrack? activeSub = ref.watch(
          playerControllerProvider.select((s) => s.activeSubtitle),
        );
        final isSubOff =
            activeSub == null || activeSub == shonen_sub.SubtitleTrack.none;
        final isCustomExternal =
            subtitlePrefs.useCustomSubtitle &&
            !isSubOff &&
            !activeSub.url.startsWith('internal:');
        final bool shouldShowFlutterSubtitle =
            !prefs.libassEnabled && !isSubOff && !isCustomExternal;

        return ValueListenableBuilder<int>(
          valueListenable: _playerVersion,
          builder: (context, version, _) {
            return Video(
              key: ValueKey('media-kit-video-$version'),
              controller: _controller,
              controls: NoVideoControls,
              fit: fit,
              filterQuality: filterQuality,
              wakelock: false,
              pauseUponEnteringBackgroundMode: false,
              resumeUponEnteringForegroundMode: false,
              subtitleViewConfiguration: shouldShowFlutterSubtitle
                  ? SubtitleViewConfiguration(
                      padding: EdgeInsets.only(
                        bottom: subtitlePrefs.bottomPadding,
                      ),
                      style: getSubtitleStrokeStyleInShadowForm(
                        subtitlePrefs,
                        responsiveFontSize,
                        appStyle: Theme.of(context).textTheme.bodyMedium,
                      ),
                    )
                  : const SubtitleViewConfiguration(visible: false),
            );
          },
        );
      },
    );
  }

  @override
  Future<Uint8List?> captureFrame() async {
    if (_disposed || _currentStream == null) return null;
    try {
      final frame = await _player.screenshot();
      if (frame != null) return frame;
    } catch (_) {
      if (_disposed) return null;
    }
    return super.captureFrame();
  }

  @override
  Future<void> playNative() => _player.play();

  @override
  Future<void> pauseNative() => _player.pause();

  @override
  void syncState() {
    if (_disposed ||
        _currentStream == null ||
        statusNotifier.value == PlayerStatus.error)
      return;
    if (_player.state.completed) {
      statusNotifier.value = PlayerStatus.ended;
    } else if (_player.state.playing && _player.state.buffering) {
      statusNotifier.value = PlayerStatus.buffering;
    } else {
      statusNotifier.value = _player.state.playing
          ? PlayerStatus.playing
          : PlayerStatus.paused;
    }
  }

  @override
  Future<void> seekTo(Duration position) =>
      activitySeek(() => _player.seek(position));

  @override
  Future<void> seekRelative(Duration offset) async {
    final currentPos = _player.state.position;
    await seekTo(currentPos + offset);
  }

  @override
  Future<void> changeQuality(stream.VideoStream newStream) async {
    await initialize(
      newStream,
      subtitle: _currentSubtitle,
      startAt: currentPosition,
      autoPlay: playbackNotifier.value.playWhenReady,
    );
  }

  @override
  Future<void> setSubtitle(stream.SubtitleTrack? subtitle) async {
    if (_secondarySubtitle != null &&
        (subtitle == null ||
            subtitle.url.isEmpty ||
            subtitle.url == _secondarySubtitle?.url)) {
      await setSecondarySubtitle(null);
    }
    _currentSubtitle = subtitle;

    final player = _player.platform;

    if (subtitle == null ||
        subtitle == stream.SubtitleTrack.none ||
        subtitle.url.isEmpty) {
      _log.d('Disabling subtitle');
      await _player.setSubtitleTrack(SubtitleTrack.no());
      if (player is NativePlayer) {
        try {
          await player.setProperty('sub-visibility', 'no');
        } catch (_) {}
      }
    } else if (subtitle.url.startsWith('internal:')) {
      final trackId = subtitle.url.replaceFirst('internal:', '');
      _log.d(
        'Setting internal subtitle: $trackId (lang: ${subtitle.language})',
      );

      final target = _player.state.tracks.subtitle.firstWhere(
        (t) => t.id == trackId,
        orElse: () => SubtitleTrack(trackId, null, subtitle.language),
      );
      await _player.setSubtitleTrack(target);
      if (player is NativePlayer) {
        try {
          await player.setProperty(
            'sub-visibility',
            prefs.libassEnabled ? 'yes' : 'no',
          );
          await player.setProperty(
            'sub-ass',
            prefs.libassEnabled ? 'yes' : 'no',
          );
        } catch (_) {}
      }
    } else {
      _log.d('Setting subtitle: ${subtitle.url} (lang: ${subtitle.language})');
      await _player.setSubtitleTrack(
        SubtitleTrack.uri(subtitle.url, language: subtitle.language),
      );
      if (player is NativePlayer) {
        try {
          await player.setProperty(
            'sub-visibility',
            prefs.libassEnabled ? 'yes' : 'no',
          );
          await player.setProperty(
            'sub-ass',
            prefs.libassEnabled ? 'yes' : 'no',
          );
        } catch (_) {}
      }
    }
  }

  stream.SubtitleTrack _mapSubtitleTrack(SubtitleTrack track) {
    if (track.id == 'no' || track.id == 'auto') {
      return stream.SubtitleTrack.none;
    }

    final title = track.title?.trim();
    final lang = track.language?.trim();

    String label;
    if (title != null && title.isNotEmpty) {
      if (lang != null &&
          lang.isNotEmpty &&
          !title.toLowerCase().contains(lang.toLowerCase())) {
        label = '$title ($lang)';
      } else {
        label = title;
      }
    } else if (lang != null && lang.isNotEmpty) {
      label = lang.toUpperCase();
    } else {
      label = 'Track ${track.id}';
    }

    return stream.SubtitleTrack(
      url: 'internal:${track.id}',
      language: lang ?? 'Unknown',
      label: label,
    );
  }

  stream.AudioTrack _mapAudioTrack(AudioTrack track) {
    if (track.id == 'auto' && track.title == null && track.language == null) {
      return stream.AudioTrack.auto;
    }
    if (track.id == 'no' && track.title == null && track.language == null) {
      return stream.AudioTrack.none;
    }

    final title = track.title?.trim();
    final lang = track.language?.trim();

    String label;
    if (title != null && title.isNotEmpty) {
      if (lang != null &&
          lang.isNotEmpty &&
          !title.toLowerCase().contains(lang.toLowerCase())) {
        label = '$title ($lang)';
      } else {
        label = title;
      }
    } else if (lang != null && lang.isNotEmpty) {
      label = lang.toUpperCase();
    } else {
      label = 'Track ${track.id}';
    }

    return stream.AudioTrack(id: track.id, label: label, language: lang);
  }

  @override
  Future<void> setAudioTrack(stream.AudioTrack track) async {
    if (track == stream.AudioTrack.auto) {
      _log.d('Setting audio track: auto');
      await _player.setAudioTrack(AudioTrack.auto());
    } else if (track == stream.AudioTrack.none) {
      _log.d('Disabling audio track');
      await _player.setAudioTrack(AudioTrack.no());
    } else {
      final target = _player.state.tracks.audio.firstWhere(
        (t) => t.id == track.id,
        orElse: () => AudioTrack.auto(),
      );
      _log.d('Setting audio track: ${target.id} (${target.title})');
      await _player.setAudioTrack(target);
    }
  }

  @override
  Future<void> setSpeed(double speed) async {
    await _player.setRate(speed);
  }

  @override
  double get currentVolume => _volume;

  @override
  Future<void> setVolume(double volume) async {
    if (_disposed) return;
    _volume = volume.clamp(0.0, 1.0);
    await _player.setVolume(_volume * (prefs.boostVolume ? 140.0 : 100.0));
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _log.i('Disposing engine');
    _disposed = true;
    _enhancement.dispose();
    _seekPreview.cancel();
    _cancelErrorCheck();
    _cancelReadyWait();
    disposePlayback();
    await disposePip();
    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    await _player.dispose();

    _playerVersion.dispose();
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
  Duration get currentPosition => _player.state.position;

  @override
  Duration get currentDuration => _player.state.duration;
}
