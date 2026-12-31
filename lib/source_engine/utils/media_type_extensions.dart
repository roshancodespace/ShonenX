import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/source_registry.dart';

extension MediaTypeSourceResolution on MediaType {
  FutureProvider<List<SourceInfo>> get availableSourcesProvider {
    if (this == MediaType.ANIME ||
        this == MediaType.MOVIE ||
        this == MediaType.TV) {
      return availableVideoSourcesProvider;
    } else if (this == MediaType.NOVEL) {
      return availableNovelSourcesProvider;
    } else {
      return availableMangaSourcesProvider;
    }
  }

  FutureProvider<List<SourceInfo>> get playbackSourcesProvider =>
      _playbackSourcesProvider(this);

  bool get usesAnimeSources {
    return this == MediaType.ANIME ||
        this == MediaType.MOVIE ||
        this == MediaType.TV;
  }
}


final _playbackSourcesProvider = FutureProvider.autoDispose
    .family<List<SourceInfo>, MediaType>((ref, type) async {
      final sources = await ref.watch(type.availableSourcesProvider.future);
      final protocolType = switch (type) {
        MediaType.MOVIE => 'movie',
        MediaType.TV => 'series',
        MediaType.ANIME => 'anime',
        _ => type.id,
      };
      return sources.where((source) {
        if (!source.canPlay || !source.supportsType(type)) return false;
        if (!type.usesAnimeSources) return true;
        final caps = ShonenXExtensionService.instance?.capabilitiesFor(
          id: source.id,
          name: source.name,
          engineId: source.engineId,
        );
        return caps == null ||
            caps.supportsTypeFor('stream', protocolType) ||
            (type == MediaType.ANIME &&
                caps.supportsTypeFor('stream', 'series'));
      }).toList();
    });
