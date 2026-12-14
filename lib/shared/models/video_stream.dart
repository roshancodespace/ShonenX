import 'package:shonenx/core/utils/stream_cleaner.dart';

class VideoStream {
  final String url;
  final Map<String, String>? headers;
  final String quality;
  final List<SubtitleTrack> subtitles;
  final List<ExternalAudioTrack> externalAudio;
  final String? size;
  final bool requiresProxy;

  const VideoStream({
    required this.url,
    this.headers,
    this.quality = 'Auto',
    this.subtitles = const [],
    this.externalAudio = const [],
    this.size,
    this.requiresProxy = false,
  });

  /// Clean, concise resolution string (e.g. '4K', '1080p', 'Auto').
  String get resolution => StreamCleaner.extractResolution(quality);

  /// Clean, human-readable display label for stream / server selection.
  /// E.g. 'FSL Server • 4K (13.13 GB)'
  String get displayTitle =>
      StreamCleaner.cleanStreamTitle(quality, explicitSize: size);

  /// Clean, human-readable display label for quality selection.
  /// E.g. '4K (13.13 GB) • FSL Server'
  String get displayQuality =>
      StreamCleaner.cleanQualityLabel(quality, explicitSize: size);

  /// Clean display title with optional explicit/cached size.
  String displayTitleWithSize(String? s) =>
      StreamCleaner.cleanStreamTitle(quality, explicitSize: s ?? size);

  VideoStream copyWith({
    String? url,
    Map<String, String>? headers,
    String? quality,
    List<SubtitleTrack>? subtitles,
    List<ExternalAudioTrack>? externalAudio,
    String? size,
    bool? requiresProxy,
  }) {
    return VideoStream(
      url: url ?? this.url,
      headers: headers ?? this.headers,
      quality: quality ?? this.quality,
      subtitles: subtitles ?? this.subtitles,
      externalAudio: externalAudio ?? this.externalAudio,
      size: size ?? this.size,
      requiresProxy: requiresProxy ?? this.requiresProxy,
    );
  }
}

class ExternalAudioTrack {
  final String url;
  final String label;

  const ExternalAudioTrack({required this.url, required this.label});
}

class SubtitleTrack {
  final String url;
  final String language;
  final String? label;

  final Map<String, String>? headers;

  const SubtitleTrack({
    required this.url,
    required this.language,
    this.label,
    this.headers,
  });

  static const none = SubtitleTrack(url: '', language: 'Off');

  SubtitleTrack copyWith({
    String? url,
    String? language,
    String? label,
    Map<String, String>? headers,
  }) {
    return SubtitleTrack(
      url: url ?? this.url,
      language: language ?? this.language,
      label: label ?? this.label,
      headers: headers ?? this.headers,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubtitleTrack &&
          runtimeType == other.runtimeType &&
          url == other.url &&
          language == other.language &&
          label == other.label;

  @override
  int get hashCode => url.hashCode ^ language.hashCode ^ label.hashCode;
}

class AudioTrack {
  final String id;
  final String label;
  final String? language;

  const AudioTrack({required this.id, required this.label, this.language});

  static const auto = AudioTrack(id: 'auto', label: 'Auto');
  static const none = AudioTrack(id: 'no', label: 'Off');

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AudioTrack &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          label == other.label;

  @override
  int get hashCode => id.hashCode ^ label.hashCode;
}
