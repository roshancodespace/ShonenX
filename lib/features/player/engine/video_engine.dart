import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shonenx/shared/models/video_stream.dart';

enum PlayerStatus { idle, loading, playing, paused, buffering, ended, error }

extension PlayerStatusPlayback on PlayerStatus {
  bool get playWhenReady =>
      this == PlayerStatus.playing || this == PlayerStatus.buffering;
}

typedef PlaybackControlState = ({PlayerStatus status, bool playWhenReady});

abstract interface class VideoSeekActivity {
  ValueListenable<bool> get activitySeeking;
}

abstract interface class VideoFrameGeometry {
  ValueListenable<Size> get videoSizeNotifier;
}

enum PlayerCapability {
  audioTracks,
  subtitles,
  colorAdjustments,
  shaders,
  videoEnhancement,
  audioEnhancement,
  secondarySubtitles,
  seekPreview,
}

abstract interface class VideoEnhancementSession {
  void setAnimeContent(bool anime);
}

abstract interface class SecondarySubtitleEngine {
  SubtitleTrack? get secondarySubtitle;
  Future<bool> setSecondarySubtitle(SubtitleTrack? track);
}

abstract interface class VideoSeekPreview {
  Future<Uint8List?> previewFrame(Duration position);
}

abstract interface class VideoEngineFeatures {
  String get engineName;
  Set<PlayerCapability> get capabilities;
  Future<Map<String, String>> playbackDetails();
}

extension VideoEngineCapabilities on VideoEngine {
  bool supports(PlayerCapability capability) {
    final engine = this;
    return engine is VideoEngineFeatures &&
        (engine as VideoEngineFeatures).capabilities.contains(capability);
  }
}

abstract class VideoEngine {
  // --- Lifecycle ---
  Future<void> initialize(
    VideoStream stream, {
    SubtitleTrack? subtitle,
    Duration? startAt,
    bool autoPlay = true,
  });
  Future<void> refresh();
  Future<void> dispose();
  void syncState();
  Future<Uint8List?> captureFrame();

  // --- Commands ---
  Future<void> play();
  Future<void> pause();
  Future<void> togglePlayback();
  Future<void> seekTo(Duration position);
  Future<void> seekRelative(Duration offset);
  Future<void> setSubtitle(SubtitleTrack? subtitle);
  Future<void> setAudioTrack(AudioTrack track);
  Future<void> setSpeed(double speed);
  Future<void> setVolume(double volume);
  Future<void> changeQuality(VideoStream newStream);

  // --- Video View ---
  Widget buildVideoView({
    BoxFit fit = BoxFit.contain,
    FilterQuality filterQuality = FilterQuality.low,
    bool inAppPip = false,
  });

  // --- Picture-in-Picture ---
  ValueListenable<bool> get isInSystemPipNotifier;
  bool get isInSystemPip;
  bool get isInAppPip;

  Future<void> configurePip({required bool autoSystemPip});
  Future<bool> enterSystemPip();
  void enterInAppPip({
    required VoidCallback onExpand,
    required Future<void> Function() onClose,
  });
  void hideInAppPip();

  // --- State Subscriptions ---
  // High-frequency
  ValueListenable<Duration> get positionNotifier;
  ValueListenable<Duration> get durationNotifier;
  ValueListenable<Duration> get bufferNotifier;

  // Low-frequency
  ValueListenable<PlayerStatus> get statusNotifier;
  ValueListenable<PlaybackControlState> get playbackNotifier;
  ValueListenable<List<SubtitleTrack>> get subtitleTracksNotifier;
  ValueListenable<List<AudioTrack>> get audioTracksNotifier;
  ValueListenable<SubtitleTrack?> get activeSubtitleNotifier;
  ValueListenable<AudioTrack?> get activeAudioNotifier;

  // Synchronous getters (for immediate checks when needed)
  Duration get currentPosition;
  Duration get currentDuration;
  double get currentVolume;
}
