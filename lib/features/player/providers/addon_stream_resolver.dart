import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/utils/app_logger.dart';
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

/// Resolves streams concurrently across installed direct-by-ID providers
/// (such as Stremio stream addons and Nuvio plugins), emitting each provider's
/// results progressively without blocking the UI.
class AddonStreamResolver {
  static final _log = AppLogger.scope('AddonStreamResolver');
  final int maxConcurrency;
  final Duration perSourceTimeout;

  const AddonStreamResolver({
    this.maxConcurrency = 4,
    this.perSourceTimeout = const Duration(seconds: 25),
  });

  /// Lists enabled installed video sources capable of answering [identity]
  /// directly without a search round-trip.
  List<fw.ExtensionSource> compatibleSources(fw.MediaIdentity identity) {
    final service = ShonenXExtensionService.instance;
    if (service == null) return const [];
    return service.installedSources.where((source) {
      if (!source.isEnabled) return false;
      final caps = source.capabilities;
      return caps.directById && caps.supportsIdentity('stream', identity);
    }).toList();
  }

  Stream<AddonStreamBatch> resolveProgressive(
    fw.MediaIdentity identity, {
    fw.CancellationToken? cancellationToken,
    List<fw.ExtensionSource>? sourcesOverride,
  }) {
    final service = ShonenXExtensionService.instance;
    if (service == null) return const Stream.empty();
    final sources = sourcesOverride ?? compatibleSources(identity);
    if (sources.isEmpty) return const Stream.empty();

    final controller = StreamController<AddonStreamBatch>();
    final token = cancellationToken ?? fw.CancellationToken();
    var nextIndex = 0;
    var active = 0;
    var done = 0;

    void schedule() {
      while (!controller.isClosed &&
          !token.isCancelled &&
          active < maxConcurrency &&
          nextIndex < sources.length) {
        final source = sources[nextIndex++];
        active++;
        unawaited(() async {
          final session = service.framework.openSession(source);
          try {
            final raw = await session
                .getStreamsForIdentity(identity, cancellationToken: token)
                .timeout(perSourceTimeout);
            if (!controller.isClosed && !token.isCancelled) {
              controller.add(
                AddonStreamBatch(
                  source: source,
                  streams: raw.map(_mapStream).toList(),
                ),
              );
            }
          } catch (e) {
            _log.d('Direct stream lookup failed for ${source.name}: $e');
            if (!controller.isClosed && !token.isCancelled) {
              controller.add(AddonStreamBatch(source: source, error: e));
            }
          } finally {
            await session.dispose();
            active--;
            done++;
            if (done >= sources.length || token.isCancelled) {
              if (!controller.isClosed) await controller.close();
            } else {
              schedule();
            }
          }
        }());
      }
    }

    controller.onCancel = () => unawaited(token.cancel());
    schedule();
    return controller.stream;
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
