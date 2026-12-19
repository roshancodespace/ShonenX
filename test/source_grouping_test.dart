import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/extensions/models/unified_source.dart';
import 'package:shonenx/features/extensions/providers/extensions_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/source_registry.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

void main() {
  test('All source pickers share runtime provider groups', () {
    const sharedArchive = {'jarName': 'VegaMovies'};
    const sources = [
      fw.ExtensionSource(
        id: 'vega',
        engineId: 'cloudstream',
        name: 'VegaMovies',
        mediaType: fw.MediaType.video,
        lang: 'hi',
        metadata: sharedArchive,
      ),
      fw.ExtensionSource(
        id: 'rog',
        engineId: 'cloudstream',
        name: 'Rogmovies',
        mediaType: fw.MediaType.video,
        lang: 'hi',
        metadata: sharedArchive,
      ),
      fw.ExtensionSource(
        id: 'goku',
        engineId: 'cloudstream',
        name: 'GokuHD',
        mediaType: fw.MediaType.video,
        lang: 'hi',
        metadata: sharedArchive,
      ),
    ];
    final infos = sources
        .map((source) => SourceInfo.fromExtension(source, MediaType.MOVIE))
        .toList();
    final groups = groupSourcesByProvider(infos);
    expect(groups.map((group) => group.sources.single.id), [
      'vega',
      'rog',
      'goku',
    ]);
    expect(groups.map((group) => group.key),
        sources.map((source) => source.sourceGroupKey));
    final settingsGroups = ExtensionsService.groupSourcesByLanguage(
      sources.map(UnifiedSource.fromBridgeSource).toList(),
      true,
      [],
    );
    expect(settingsGroups['HI']!.keys.toSet(),
        groups.map((group) => group.key).toSet());
    expect(infos.map((info) => info.pkgName).toSet(), {'VegaMovies'});
  });

  test('Explicit provider identities survive SourceInfo serialization', () {
    const source = fw.ExtensionSource(
      id: 'source',
      engineId: 'cloudstream',
      name: 'Provider',
      mediaType: fw.MediaType.video,
      lang: 'hi',
      metadata: {'jarName': 'archive', 'sourceGroupId': 'provider'},
    );
    final info = SourceInfo.fromExtension(source, MediaType.ANIME);
    final restored = SourceInfo.fromMap(info.toMap());
    expect(restored.groupKey, source.sourceGroupKey);
    expect(restored.pkgName, 'archive');
    expect(restored.runtimeMediaType, fw.MediaType.video);
  });

  test('Settings do not merge independently installed sources by name', () {
    const sources = [
      fw.ExtensionSource(
        id: 'same',
        engineId: 'cloudstream',
        name: 'Provider',
        mediaType: fw.MediaType.video,
        lang: 'en',
      ),
      fw.ExtensionSource(
        id: 'same',
        engineId: 'sora',
        name: 'Provider',
        mediaType: fw.MediaType.video,
        lang: 'en',
      ),
    ];
    final groups = ExtensionsService.groupSourcesByLanguage(
      sources.map(UnifiedSource.fromBridgeSource).toList(),
      false,
      [],
    );
    expect(groups['EN']!.length, 2);
  });
}
