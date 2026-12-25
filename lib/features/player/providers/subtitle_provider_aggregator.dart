import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

/// Queries independent subtitle providers (e.g. Stremio subtitle addons)
/// matching [identity] and merges their tracks without failing playback.
class SubtitleProviderAggregator {
  static final _log = AppLogger.scope('SubtitleProviderAggregator');
  final Duration perSourceTimeout;

  const SubtitleProviderAggregator({
    this.perSourceTimeout = const Duration(seconds: 12),
  });

  List<fw.ExtensionSource> compatibleSources(fw.MediaIdentity identity) {
    final service = ShonenXExtensionService.instance;
    if (service == null) return const [];
    return service.installedSources.where((source) {
      if (!source.isEnabled) return false;
      return source.capabilities.supportsIdentity('subtitles', identity);
    }).toList();
  }

  Future<List<SubtitleTrack>> fetchSubtitles(
    fw.MediaIdentity identity, {
    fw.CancellationToken? cancellationToken,
  }) async {
    final service = ShonenXExtensionService.instance;
    if (service == null) return const [];
    final sources = compatibleSources(identity);
    if (sources.isEmpty) return const [];

    final lists = await Future.wait(
      sources.map((source) async {
        final session = service.framework.openSession(source);
        try {
          final tracks = await session
              .getSubtitles(identity, cancellationToken: cancellationToken)
              .timeout(perSourceTimeout);
          return tracks
              .where((t) => t.url.isNotEmpty)
              .map(
                (t) => SubtitleTrack(
                  url: t.url,
                  language: t.lang ?? t.label,
                  label: t.label,
                  headers: t.headers.isEmpty ? null : t.headers,
                ),
              )
              .toList();
        } catch (e) {
          _log.d('Subtitle lookup failed for ${source.name}: $e');
          return const <SubtitleTrack>[];
        } finally {
          await session.dispose();
        }
      }),
    );

    final byUrl = <String, SubtitleTrack>{};
    for (final list in lists) {
      for (final track in list) {
        byUrl.putIfAbsent(track.url, () => track);
      }
    }
    return byUrl.values.toList();
  }
}

final subtitleProviderAggregatorProvider =
    Provider.autoDispose<SubtitleProviderAggregator>(
      (ref) => const SubtitleProviderAggregator(),
    );
