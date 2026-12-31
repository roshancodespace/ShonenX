import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/extensions/presentation/utils/extension_discovery.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/providers/cinemeta_source.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

fw.ExtensionSource source(
  fw.MediaType type,
  fw.SourceCapabilities capabilities,
) => fw.ExtensionSource(
  id: 'extension',
  engineId: 'test',
  name: 'Extension',
  mediaType: type,
  metadata: {'capabilities': capabilities.toJson()},
);

void main() {
  test('stream-only video addon opens compatible Cinemeta media', () {
    final addon = source(
      fw.MediaType.video,
      const fw.SourceCapabilities(
        streams: true,
        directById: true,
        resourceTypes: {
          'stream': ['series'],
        },
      ),
    );
    expect(
      extensionDiscoveryTarget(addon, {MediaType.MOVIE, MediaType.TV}),
      cinemetaSources.last,
    );
    expect(extensionDiscoveryTarget(addon, {MediaType.MOVIE}), isNull);
  });

  test('extensions with catalogs open their own discovery source', () {
    final addon = source(
      fw.MediaType.video,
      const fw.SourceCapabilities(
        catalog: true,
        resourceTypes: {
          'catalog': ['series'],
        },
        streams: true,
        directById: true,
      ),
    );
    final target = extensionDiscoveryTarget(addon, {
      MediaType.TV,
      MediaType.MOVIE,
    });
    expect(target?.key, 'test:extension');
    expect(target?.mediaType, MediaType.TV);
  });

  test('novel catalogs respect enabled media types', () {
    final addon = source(
      fw.MediaType.novel,
      const fw.SourceCapabilities(catalog: true, search: true),
    );
    expect(
      extensionDiscoveryTarget(addon, {MediaType.NOVEL})?.mediaType,
      MediaType.NOVEL,
    );
    expect(extensionDiscoveryTarget(addon, {MediaType.MANGA}), isNull);
  });

  test('non-discovery and non-playback addons have no browse action', () {
    final addon = source(
      fw.MediaType.video,
      const fw.SourceCapabilities(subtitles: true),
    );
    expect(extensionDiscoveryTarget(addon, {MediaType.MOVIE}), isNull);
  });
}
