import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

class AddonStreamBatch {
  final fw.ExtensionSource source;
  final List<VideoStream> streams;
  final Object? error;

  const AddonStreamBatch({
    required this.source,
    this.streams = const [],
    this.error,
  });

  bool get hasError => error != null;
}

/// Thin app adapter mapping `framework.resolveStreamsProgressive` batches into
/// ShonenX [VideoStream] models.
class AddonStreamResolver {
  final int maxConcurrency;
  final Duration perSourceTimeout;

  const AddonStreamResolver({
    this.maxConcurrency = 4,
    this.perSourceTimeout = const Duration(seconds: 25),
  });

  Stream<AddonStreamBatch> resolveProgressive(
    fw.MediaIdentity identity, {
    fw.CancellationToken? cancellationToken,
    List<fw.ExtensionSource>? sourcesOverride,
  }) {
    final service = ShonenXExtensionService.instance;
    if (service == null) return const Stream.empty();
    return service.framework
        .resolveStreamsProgressive(
          identity,
          sources: sourcesOverride,
          maxConcurrency: maxConcurrency,
          perSourceTimeout: perSourceTimeout,
          cancellationToken: cancellationToken,
        )
        .map(
          (batch) => AddonStreamBatch(
            source: batch.source,
            streams: batch.streams.map(_mapStream).toList(),
            error: batch.error,
          ),
        );
  }

  static VideoStream _mapStream(fw.VideoStream e) {
    final headers = {
      ...e.headers,
      if (!e.headers.keys.any((k) => k.toLowerCase() == 'user-agent'))
        'User-Agent':
            'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
    };
    return VideoStream(
      url: e.url,
      quality: e.title ?? e.quality,
      headers: headers,
      size: e.size,
      requiresProxy: e.requiresProxy,
      kind: e.kind,
      bingeGroup: e.bingeGroup,
      seeders: e.seeders,
      peers: e.peers,
      videoHash: e.videoHash,
      videoSize: e.videoSize,
      filename: e.filename,
      fileIdx: e.fileIdx,
      clearKeys: e.clearKeys,
      externalUrl: e.externalUrl,
      externalAudio: e.audios
          .where((a) => a.url.isNotEmpty)
          .map((a) => ExternalAudioTrack(url: a.url, label: a.label))
          .toList(),
      subtitles: e.subtitles
          .map(
            (s) => SubtitleTrack(
              url: s.url,
              language: s.lang ?? s.label,
              label: s.label,
              headers: s.headers.isEmpty ? null : s.headers,
            ),
          )
          .toList(),
    );
  }
}

final addonStreamResolverProvider = Provider.autoDispose<AddonStreamResolver>(
  (ref) => const AddonStreamResolver(),
);
