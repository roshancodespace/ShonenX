import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/episode_metadata/services/external_id_resolver.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx/source_engine/providers/source_health_provider.dart';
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
  final void Function(fw.ExtensionSource source, Object? error)? onResult;

  const AddonStreams({
    this.maxConcurrency = 4,
    this.perSourceTimeout = const Duration(seconds: 45),
    this.enabledEngines,
    this.disabledSources = const {},
    this.onResult,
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
        if (stream.url.isNotEmpty) {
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
          (batch) {
            if (cancellationToken?.isCancelled != true) {
              onResult?.call(batch.source, batch.error);
            }
            return AddonStreamBatch(
              source: batch.source,
              streams: batch.streams
                  .map((stream) => _mapStream(stream, batch.source))
                  .toList(),
              error: batch.error,
            );
          },
        );
  }

  static VideoStream _mapStream(
    fw.VideoStream stream,
    fw.ExtensionSource source,
  ) => VideoStream.fromRuntime(stream, source: source, showProvider: true);
}

final addonStreamsProvider = Provider.autoDispose<AddonStreams>(
  (ref) => AddonStreams(
    enabledEngines: ref.watch(enabledExtensionManagersProvider),
    disabledSources: ref.watch(disabledSourcesProvider),
    onResult: (source, error) {
      scheduleMicrotask(() {
        if (!ref.mounted) return;
        ref.read(sourceHealthProvider.notifier).record(
          SourceInfo.fromExtension(source, MediaType.ANIME),
          'Streams',
          error,
        );
      });
    },
  ),
);
