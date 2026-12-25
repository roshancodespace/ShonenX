import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

/// Determines which workbench test steps apply to a source based on its
/// advertised [fw.SourceCapabilities].
class CapabilityTestPlan {
  final bool runSearch;
  final bool runMetadata;
  final bool runStreamsDirect;
  final bool runSubtitlesDirect;

  const CapabilityTestPlan({
    required this.runSearch,
    required this.runMetadata,
    required this.runStreamsDirect,
    required this.runSubtitlesDirect,
  });

  factory CapabilityTestPlan.forSource(fw.ExtensionSource source) {
    final caps = source.capabilities;
    return CapabilityTestPlan(
      runSearch: caps.search || caps.catalog,
      runMetadata: caps.metadata,
      runStreamsDirect: caps.directById && caps.streams,
      runSubtitlesDirect: caps.subtitles,
    );
  }
}

/// Executes direct ID-based stream and subtitle checks for workbench testing
/// without failing stream-only or subtitle-only addons on missing catalogs.
Future<({int streamCount, int subtitleCount})> runDirectCapabilityProbe(
  fw.ExtensionFramework framework,
  fw.ExtensionSource source,
  fw.MediaIdentity identity, {
  fw.CancellationToken? cancellationToken,
}) async {
  final plan = CapabilityTestPlan.forSource(source);
  final session = framework.openSession(source);
  try {
    var streamCount = 0;
    var subtitleCount = 0;
    if (plan.runStreamsDirect) {
      final streams = await session.getStreamsForIdentity(
        identity,
        cancellationToken: cancellationToken,
      );
      streamCount = streams.length;
    }
    if (plan.runSubtitlesDirect) {
      final subtitles = await session.getSubtitles(
        identity,
        cancellationToken: cancellationToken,
      );
      subtitleCount = subtitles.length;
    }
    return (streamCount: streamCount, subtitleCount: subtitleCount);
  } finally {
    await session.dispose();
  }
}
