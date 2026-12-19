import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;
import 'package:shonenx/source_engine/models/source_info.dart';

class UnifiedSource {
  final String id;
  final String name;
  final String? lang;
  final String? iconUrl;
  final bool isInbuilt;

  final bool isNsfw;
  final SourceInfo? sourceInfo;
  final fw.ExtensionSource? bridgeSource;

  UnifiedSource.fromSourceInfo(this.sourceInfo, [this.bridgeSource])
    : id = sourceInfo!.id,
      name = sourceInfo.name,
      lang = sourceInfo.lang,
      iconUrl = sourceInfo.iconUrl,
      isInbuilt = sourceInfo.type == SourceType.inbuilt,
      isNsfw = sourceInfo.isNsfw;

  UnifiedSource.fromBridgeSource(this.bridgeSource)
    : id = bridgeSource!.id,
      name = bridgeSource.name,
      lang = bridgeSource.lang,
      iconUrl = bridgeSource.iconUrl,
      isInbuilt = false,
      isNsfw = bridgeSource.isNsfw,
      sourceInfo = null;

  bool get hasUpdate => bridgeSource?.hasUpdate ?? false;
  String? get version => bridgeSource?.version;
  String? get versionLast => bridgeSource?.latestVersion;
  String? get pkgName =>
      bridgeSource?.metadata['pkgName']?.toString() ??
      bridgeSource?.metadata['jarName']?.toString() ??
      sourceInfo?.pkgName;
  String? get engineId => bridgeSource?.engineId ?? sourceInfo?.engineId;
  fw.ExtensionSource get runtimeSource => isInbuilt
      ? sourceInfo!.toRuntimeSource()
      : bridgeSource ?? sourceInfo!.toRuntimeSource();

  String get extensionGroupKey =>
      isInbuilt ? 'inbuilt:$id' : runtimeSource.packageKey;

  bool get effectiveNsfw {
    if (isNsfw) return true;
    final lowerName = name.toLowerCase();
    final lowerId = id.toLowerCase();
    const keywords = [
      '18+',
      'nsfw',
      'hentai',
      'doujin',
      'porn',
      'xvideos',
      'xnxx',
      'hanime',
      'nhentai',
      'rule34',
      'erotic',
      'smut',
    ];
    for (final kw in keywords) {
      if (lowerName.contains(kw) || lowerId.contains(kw)) return true;
    }
    return false;
  }
}
