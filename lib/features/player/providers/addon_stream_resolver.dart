import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/episode_metadata/services/external_id_resolver.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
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

class AddonStreamResolver {
  final int maxConcurrency;
  final Duration perSourceTimeout;

  const AddonStreamResolver({
    this.maxConcurrency = 4,
    this.perSourceTimeout = const Duration(seconds: 45),
  });

  static bool isDirectEpisode(UnifiedEpisode episode, SourceInfo source) =>
      episode.id.startsWith('direct:') ||
      ShonenXExtensionService.instance?.isDirectByIdNoMetadata(
            id: source.id,
            name: source.name,
            engineId: source.engineId,
          ) ==
          true;

  Future<List<VideoStream>> resolveEpisodeStreams({
    required ExternalIdResolver idResolver,
    required UnifiedMedia media,
    required UnifiedEpisode episode,
    required SourceInfo source,
    fw.CancellationToken? cancellationToken,
  }) async {
    final identity = await idResolver.resolve(media, episode: episode);
    final service = ShonenXExtensionService.instance;
    final primary = service?.findInstalledSource(
      id: source.id,
      name: source.name,
      engineId: source.engineId,
    );

    final seenUrls = <String>{};
    final collected = <VideoStream>[];
    Object? lastError;

    await for (final batch in resolveProgressive(
      identity,
      cancellationToken: cancellationToken,
      sourcesOverride: primary == null ? null : [primary],
    )) {
      if (batch.hasError) {
        lastError ??= batch.error;
        continue;
      }
      for (final stream in batch.streams) {
        if (stream.url.isNotEmpty && seenUrls.add(stream.url)) {
          collected.add(stream);
        }
      }
    }

    if (collected.isEmpty && lastError != null) {
      throw lastError;
    }
    final playable = collected.where((s) => s.isPlayableDirectly).toList();
    return playable.isNotEmpty ? playable : collected;
  }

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
          .map(
            (a) => ExternalAudioTrack(
              url: a.url,
              label: a.label,
              language: a.lang,
              headers: a.headers.isEmpty ? null : a.headers,
            ),
          )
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
