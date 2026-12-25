import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

export 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart'
    show CapabilityTestPlan;

/// Delegates capability-aware direct stream/subtitle checks to
/// `ExtensionFramework.probeDirectCapabilities`.
Future<({int streamCount, int subtitleCount})> runDirectCapabilityProbe(
  fw.ExtensionFramework framework,
  fw.ExtensionSource source,
  fw.MediaIdentity identity, {
  fw.CancellationToken? cancellationToken,
}) async {
  final result = await framework.probeDirectCapabilities(
    source,
    identity,
    cancellationToken: cancellationToken,
  );
  return (streamCount: result.streamCount, subtitleCount: result.subtitleCount);
}
