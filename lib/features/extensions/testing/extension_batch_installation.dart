import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart';

/// Package identity must follow the engine's install/uninstall unit, not labels.
bool sameBatchInstallUnit(ExtensionSource a, ExtensionSource b) {
  if (a.engineId != b.engineId) return false;
  if (a.id == b.id) return true;
  if (a.engineId == 'kotatsu') return false; // Individual parser selections.
  if (a.packageName != null && a.packageName == b.packageName) return true;
  if (a.engineId != 'cloudstream') return false;
  final aId = a.metadata['sourceId']?.toString() ?? a.id;
  final bId = b.metadata['sourceId']?.toString() ?? b.id;
  if (aId == bId || a.id == 'cs_$bId' || b.id == 'cs_$aId') return true;
  final aName = a.metadata['internalName']?.toString();
  final bName = b.metadata['internalName']?.toString();
  return aName != null && aName.isNotEmpty && aName == bName;
}

/// Records only installation units absent before a workbench install attempt.
/// Cleanup must also re-check the installed version and repository.
class BatchInstallLedger {
  final _temporary = <ExtensionSource>[];
  List<ExtensionSource> get temporary => List.unmodifiable(_temporary);

  void capture({
    required List<ExtensionSource> before,
    required List<ExtensionSource> attempted,
    required List<ExtensionSource> after,
  }) {
    for (final source in after) {
      if (!attempted.any((entry) => sameBatchInstallUnit(entry, source)) ||
          before.any((entry) => sameBatchInstallUnit(entry, source)) ||
          _temporary.any((entry) => sameBatchInstallUnit(entry, source)))
        continue;
      _temporary.add(source);
    }
  }

  bool unchanged(ExtensionSource installed, ExtensionSource recorded) =>
      sameBatchInstallUnit(installed, recorded) &&
      installed.version == recorded.version &&
      installed.repoUrl == recorded.repoUrl;

  void forget(ExtensionSource source) => _temporary.remove(source);
}

int _languagePriority(String language) {
  final lang = language.trim().toLowerCase().replaceAll('_', '-');
  if (lang == 'en' || lang.startsWith('en-') || lang == 'eng') return 0;
  if (lang.isEmpty || lang == 'all' || lang == 'multi') return 1;
  return 2;
}

List<ExtensionSource> selectBatchSources(
  Iterable<ExtensionSource> sources, {
  bool allLanguages = false,
}) {
  final unique = <String, ExtensionSource>{};
  for (final source in sources) {
    if (allLanguages) {
      unique.putIfAbsent(source.uniqueKey, () => source);
      continue;
    }
    final priority = _languagePriority(source.lang);
    if (priority == 2) continue;
    final grouped =
        (source.engineId == 'aniyomi' || source.engineId == 'mihon') &&
        source.packageName != null;
    final key = grouped
        ? '${source.packageKey}:${source.mediaType.name}'
        : source.uniqueKey;
    final previous = unique[key];
    if (previous == null || priority < _languagePriority(previous.lang)) {
      unique[key] = source;
    }
  }
  return unique.values.toList();
}
