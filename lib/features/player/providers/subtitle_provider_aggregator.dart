import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

/// Thin app adapter mapping `framework.resolveSubtitles` results into ShonenX
/// [SubtitleTrack] models.
class SubtitleProviderAggregator {
  final Duration perSourceTimeout;

  const SubtitleProviderAggregator({
    this.perSourceTimeout = const Duration(seconds: 12),
  });

  Future<List<SubtitleTrack>> fetchSubtitles(
    fw.MediaIdentity identity, {
    fw.CancellationToken? cancellationToken,
  }) async {
    final service = ShonenXExtensionService.instance;
    if (service == null) return const [];
    final tracks = await service.framework.resolveSubtitles(
      identity,
      perSourceTimeout: perSourceTimeout,
      cancellationToken: cancellationToken,
    );
    return tracks
        .map(
          (t) => SubtitleTrack(
            url: t.url,
            language: t.lang ?? t.label,
            label: t.label,
            headers: t.headers.isEmpty ? null : t.headers,
          ),
        )
        .toList();
  }
}

final subtitleProviderAggregatorProvider =
    Provider.autoDispose<SubtitleProviderAggregator>(
      (ref) => const SubtitleProviderAggregator(),
    );
