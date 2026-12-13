import 'package:shonenx/features/extensions/models/unified_source.dart';
import 'package:shonenx/features/extensions/providers/extension_service_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

class ExtensionGroupSummary {
  final String? commonVersion;
  final String? commonEngine;
  final bool hasAnyUpdate;

  const ExtensionGroupSummary({
    this.commonVersion,
    this.commonEngine,
    this.hasAnyUpdate = false,
  });
}

bool isExtensionSourceEnabled(
  UnifiedSource source,
  Set<String> disabledIds,
) {
  if (source.isInbuilt) return true;
  final uniqueKey =
      source.engineId != null ? '${source.engineId}:${source.id}' : source.id;
  return !disabledIds.contains(uniqueKey) && !disabledIds.contains(source.id);
}

String formatExtensionLang(UnifiedSource source) {
  return (source.lang ??
          (source.sourceInfo?.type == SourceType.inbuilt ? 'inbuilt' : 'all'))
      .toUpperCase();
}

String? formatExtensionVersion(UnifiedSource source) {
  final versionStr = source.version ?? source.versionLast;
  if (source.hasUpdate &&
      source.versionLast != null &&
      source.version != null &&
      source.version != source.versionLast) {
    return 'v${source.version} → v${source.versionLast}';
  }
  if (versionStr != null && versionStr.isNotEmpty) {
    return 'v$versionStr';
  }
  return null;
}

String? formatExtensionEngine(UnifiedSource source) {
  if (source.isInbuilt) return 'Inbuilt';
  final bridge = source.bridgeSource;
  if (bridge == null) return null;
  return ExtensionAdapter.engineDisplayName(bridge.engineId);
}

ExtensionGroupSummary summarizeExtensionGroup(List<UnifiedSource> sources) {
  if (sources.isEmpty) return const ExtensionGroupSummary();

  final versions = sources.map(formatExtensionVersion).toSet();
  final engines = sources.map(formatExtensionEngine).toSet();
  final hasAnyUpdate = sources.any((s) => s.hasUpdate);

  return ExtensionGroupSummary(
    commonVersion: versions.length == 1 ? versions.first : null,
    commonEngine: engines.length == 1 ? engines.first : null,
    hasAnyUpdate: hasAnyUpdate,
  );
}
