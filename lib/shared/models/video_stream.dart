import 'package:shonenx/core/utils/stream_cleaner.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart'
    as fw
    show StreamKind, VideoStream, ExtensionSource;

class VideoStream {
  final String url;
  final Map<String, String>? headers;
  final String quality;
  final String? name;
  final String? title;
  final String? description;
  final Map<String, String> responseHeaders;
  final String? language;
  final String? provider;
  final String? sourceEngine;
  final String? infoHash;
  final String? fileMustInclude;
  final String? ytId;
  final List<String> countryWhitelist;
  final List<SubtitleTrack> subtitles;
  final List<ExternalAudioTrack> externalAudio;
  final String? size;
  final bool requiresProxy;
  final fw.StreamKind kind;
  final String? bingeGroup;
  final int? seeders;
  final int? peers;
  final String? videoHash;
  final int? videoSize;
  final String? filename;
  final int? fileIdx;
  final String? clearKeys;
  final String? externalUrl;
  final String? providerKey;
  final String? providerName;

  const VideoStream({
    required this.url,
    this.headers,
    this.quality = 'Auto',
    this.name,
    this.title,
    this.description,
    this.responseHeaders = const {},
    this.language,
    this.provider,
    this.sourceEngine,
    this.infoHash,
    this.fileMustInclude,
    this.ytId,
    this.countryWhitelist = const [],
    this.subtitles = const [],
    this.externalAudio = const [],
    this.size,
    this.requiresProxy = false,
    this.kind = fw.StreamKind.http,
    this.bingeGroup,
    this.seeders,
    this.peers,
    this.videoHash,
    this.videoSize,
    this.filename,
    this.fileIdx,
    this.clearKeys,
    this.externalUrl,
    this.providerKey,
    this.providerName,
  });

  bool get isPlayableDirectly =>
      kind == fw.StreamKind.http ||
      kind == fw.StreamKind.hls ||
      kind == fw.StreamKind.dash ||
      kind == fw.StreamKind.torrent;

  factory VideoStream.fromRuntime(
    fw.VideoStream stream, {
    required fw.ExtensionSource source,
    bool showProvider = false,
  }) => VideoStream(
    url: stream.url,
    quality: stream.quality,
    name: stream.name,
    title: stream.title,
    description: stream.description,
    headers: {
      ...stream.headers,
      if (!stream.headers.keys.any((key) => key.toLowerCase() == 'user-agent'))
        'User-Agent':
            'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
    },
    responseHeaders: stream.responseHeaders,
    sourceEngine: source.engineId,
    providerKey: showProvider ? source.uniqueKey : null,
    providerName: showProvider ? source.name : null,
    provider: stream.provider,
    language: stream.language,
    infoHash: stream.infoHash,
    fileMustInclude: stream.fileMustInclude,
    countryWhitelist: stream.countryWhitelist,
    ytId: stream.ytId,
    kind: stream.kind,
    requiresProxy: stream.requiresProxy,
    size: stream.size,
    bingeGroup: stream.bingeGroup,
    seeders: stream.seeders,
    peers: stream.peers,
    videoHash: stream.videoHash,
    videoSize: stream.videoSize,
    filename: stream.filename,
    fileIdx: stream.fileIdx,
    clearKeys: stream.clearKeys,
    externalUrl: stream.externalUrl,
    externalAudio: [
      for (final audio in stream.audios)
        if (audio.url.isNotEmpty)
          ExternalAudioTrack(
            url: audio.url,
            label: audio.label,
            language: audio.lang,
            headers: audio.headers.isEmpty ? null : audio.headers,
          ),
    ],
    subtitles: [
      for (final sub in stream.subtitles)
        SubtitleTrack(
          url: sub.url,
          language: sub.lang ?? sub.label,
          label: sub.label,
          headers: sub.headers.isEmpty ? null : sub.headers,
        ),
    ],
  );

  bool get nativeAddonStream =>
      sourceEngine == 'stremio' || sourceEngine == 'nuvio';

  // Addon proxy hints describe browser compatibility, not native HLS rewriting.
  bool get needsHlsProxy =>
      requiresProxy && kind == fw.StreamKind.hls && !nativeAddonStream;

  String get resolution => StreamCleaner.extractResolution(
    [
      quality,
      if (title != null) title!,
      if (description != null) description!,
    ].join(' '),
  );

  String get displayTitle => displayTitleWithSize(size);

  String get displayQuality =>
      StreamCleaner.cleanQualityLabel(quality, explicitSize: size);

  String displayTitleWithSize(String? s) {
    final parts = <String>{
      if (name?.trim().isNotEmpty == true) name!.trim(),
      if (title?.trim().isNotEmpty == true) title!.trim(),
      if (description?.trim().isNotEmpty == true) description!.trim(),
      if (quality.trim().isNotEmpty &&
          quality != 'Default' &&
          quality != 'Auto')
        quality.trim(),
      if (filename?.trim().isNotEmpty == true) filename!.trim(),
      if (language?.trim().isNotEmpty == true) language!.trim(),
      if (provider?.trim().isNotEmpty == true) provider!.trim(),
      if (seeders != null) 'Seeders: $seeders',
      if (peers != null) 'Peers: $peers',
    };
    return StreamCleaner.cleanStreamTitle(
      parts.isEmpty ? quality : parts.join('\n'),
      explicitSize: s ?? size,
    );
  }

  VideoStream copyWith({
    String? url,
    Map<String, String>? headers,
    String? quality,
    String? name,
    String? title,
    String? description,
    Map<String, String>? responseHeaders,
    String? language,
    String? provider,
    String? sourceEngine,
    String? infoHash,
    String? fileMustInclude,
    String? ytId,
    List<String>? countryWhitelist,
    List<SubtitleTrack>? subtitles,
    List<ExternalAudioTrack>? externalAudio,
    String? size,
    bool? requiresProxy,
    fw.StreamKind? kind,
    String? bingeGroup,
    int? seeders,
    int? peers,
    String? videoHash,
    int? videoSize,
    String? filename,
    int? fileIdx,
    String? clearKeys,
    String? externalUrl,
    String? providerKey,
    String? providerName,
  }) {
    return VideoStream(
      url: url ?? this.url,
      headers: headers ?? this.headers,
      quality: quality ?? this.quality,
      name: name ?? this.name,
      title: title ?? this.title,
      description: description ?? this.description,
      responseHeaders: responseHeaders ?? this.responseHeaders,
      language: language ?? this.language,
      provider: provider ?? this.provider,
      sourceEngine: sourceEngine ?? this.sourceEngine,
      infoHash: infoHash ?? this.infoHash,
      fileMustInclude: fileMustInclude ?? this.fileMustInclude,
      ytId: ytId ?? this.ytId,
      countryWhitelist: countryWhitelist ?? this.countryWhitelist,
      subtitles: subtitles ?? this.subtitles,
      externalAudio: externalAudio ?? this.externalAudio,
      size: size ?? this.size,
      requiresProxy: requiresProxy ?? this.requiresProxy,
      kind: kind ?? this.kind,
      bingeGroup: bingeGroup ?? this.bingeGroup,
      seeders: seeders ?? this.seeders,
      peers: peers ?? this.peers,
      videoHash: videoHash ?? this.videoHash,
      videoSize: videoSize ?? this.videoSize,
      filename: filename ?? this.filename,
      fileIdx: fileIdx ?? this.fileIdx,
      clearKeys: clearKeys ?? this.clearKeys,
      externalUrl: externalUrl ?? this.externalUrl,
      providerKey: providerKey ?? this.providerKey,
      providerName: providerName ?? this.providerName,
    );
  }
}

class ExternalAudioTrack {
  final String url;
  final String label;
  final String? language;
  final Map<String, String>? headers;

  const ExternalAudioTrack({
    required this.url,
    required this.label,
    this.language,
    this.headers,
  });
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
