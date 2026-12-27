import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/episode_metadata/services/external_id_resolver.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_registry.dart';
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

class AddonStreams {
  final int maxConcurrency;
  final Duration perSourceTimeout;
  final Set<String>? enabledEngines;
  final Set<String> disabledSources;

  const AddonStreams({
    this.maxConcurrency = 4,
    this.perSourceTimeout = const Duration(seconds: 45),
    this.enabledEngines,
    this.disabledSources = const {},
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
    final identity = await idResolver.resolve(
      media,
      episode: episode,
      allowVideoIdLookup: true,
    );
    final seenUrls = <(String?, String)>{};
    final collected = <VideoStream>[];
    Object? lastError;

    await for (final batch in resolveProgressive(
      identity,
      cancellationToken: cancellationToken,
    )) {
      if (batch.hasError) {
        lastError ??= batch.error;
        continue;
      }
      for (final stream in batch.streams) {
        if (stream.url.isNotEmpty &&
            seenUrls.add((stream.providerKey, stream.url))) {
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
  }) async* {
    final service = ShonenXExtensionService.instance;
    if (service == null) return;
    final sources = sourcesOverride ?? await service.getInstalledSources();
    if (cancellationToken?.isCancelled == true) return;
    final compatible = sources.where((source) {
      final caps = source.capabilities;
      return source.isEnabled &&
          (enabledEngines?.contains(source.engineId) ?? true) &&
          !disabledSources.contains(source.uniqueKey) &&
          !disabledSources.contains(source.id) &&
          caps.directById &&
          caps.supportsIdentity('stream', identity);
    }).toList();
    yield* service.framework
        .resolveStreamsProgressive(
          identity,
          sources: compatible,
          maxConcurrency: maxConcurrency,
          perSourceTimeout: perSourceTimeout,
          cancellationToken: cancellationToken,
        )
        .map(
          (batch) => AddonStreamBatch(
            source: batch.source,
            streams: batch.streams
                .map((stream) => _mapStream(stream, batch.source))
                .toList(),
            error: batch.error,
          ),
        );
  }

  static VideoStream _mapStream(fw.VideoStream e, fw.ExtensionSource source) {
    final headers = {
      ...e.headers,
      if (!e.headers.keys.any((k) => k.toLowerCase() == 'user-agent'))
        'User-Agent':
            'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
    };
    return VideoStream(
      url: e.url,
      quality: e.title ?? e.quality,
      providerKey: source.uniqueKey,
      providerName: source.name,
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

final addonStreamsProvider = Provider.autoDispose<AddonStreams>(
  (ref) => AddonStreams(
    enabledEngines: ref.watch(enabledExtensionManagersProvider),
    disabledSources: ref.watch(disabledSourcesProvider),
  ),
);
