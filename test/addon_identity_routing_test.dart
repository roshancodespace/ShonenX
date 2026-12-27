import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/discovery/providers/discovery_sources_provider.dart';
import 'package:shonenx/features/episode_metadata/services/external_id_resolver.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/video_stream.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/cinemeta_source.dart';
import 'package:shonenx/features/discovery/domain/models/home_section.dart';
import 'package:shonenx/features/extensions/testing/capability_test_helper.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

void main() {
  test('CapabilityTestPlan skips unsupported steps for stream-only and subtitle-only sources', () {
    const streamOnly = fw.ExtensionSource(
      id: 'stream-only',
      engineId: 'stremio',
      name: 'Stream Only',
      mediaType: fw.MediaType.video,
      supportsPopular: false,
      supportsLatest: false,
      metadata: {
        'capabilities': {
          'streams': true,
          'directById': true,
        },
      },
    );
    final streamInfo = SourceInfo.fromExtension(streamOnly, MediaType.MOVIE);
    expect(isDiscoverySource(streamInfo), isFalse);
    expect(streamInfo.canPlay, isTrue);
    expect(streamInfo.directById, isTrue);
    final streamPlan = CapabilityTestPlan.forSource(streamOnly);
    expect(streamPlan.runSearch, isFalse);
    expect(streamPlan.runMetadata, isFalse);
    expect(streamPlan.runStreamsDirect, isTrue);
    expect(streamPlan.runSubtitlesDirect, isFalse);

    const subsOnly = fw.ExtensionSource(
      id: 'subs-only',
      engineId: 'stremio',
      name: 'Subs Only',
      mediaType: fw.MediaType.video,
      supportsPopular: false,
      supportsLatest: false,
      metadata: {
        'capabilities': {
          'subtitles': true,
          'directById': true,
        },
      },
    );
    final subsInfo = SourceInfo.fromExtension(subsOnly, MediaType.MOVIE);
    expect(isDiscoverySource(subsInfo), isFalse);
    expect(subsInfo.canPlay, isFalse);
    final subsPlan = CapabilityTestPlan.forSource(subsOnly);
    expect(subsPlan.runSearch, isFalse);
    expect(subsPlan.runMetadata, isFalse);
    expect(subsPlan.runStreamsDirect, isFalse);
    expect(subsPlan.runSubtitlesDirect, isTrue);
  });

  test('Cinemeta is a built-in metadata source for movies and series', () {
    for (final source in cinemetaSources) {
      expect(source.key, 'metadata:cinemeta');
      expect(source.isTrackerSource, isFalse);
      expect(source.canPlay, isFalse);
      expect(source.supportsType(MediaType.ANIME), isFalse);
      final runtime = cinemetaRuntimeSource(source.mediaType);
      expect(runtime.capabilities.catalog, isTrue);
      expect(runtime.capabilities.metadata, isTrue);
      expect(runtime.capabilities.search, isTrue);
      expect(runtime.capabilities.streams, isFalse);
    }
  });

  test('video identity lookup preserves IMDb and season while adding TMDB', () async {
    final resolver = ExternalIdResolver(
      lookupVideoIds: (ids, type) async {
        expect(ids.get('imdb'), 'tt1234567');
        expect(type, MediaType.TV);
        return const MediaExternalIds(tmdb: '123');
      },
    );
    final result = await resolver.resolve(
      UnifiedMedia(
        id: 'test',
        type: MediaType.TV,
        externalIds: const MediaExternalIds(extra: {'imdb': 'tt1234567'}),
      ),
      episode: const UnifiedEpisode(id: 'direct:s2e3', number: 3, season: 2),
      allowVideoIdLookup: true,
    );
    expect(result.imdbId, 'tt1234567');
    expect(result.tmdbId, '123');
    expect(result.season, 2);
    expect(result.episode, 3);
  });

  test('stream provider identity survives quality copying', () {
    const stream = VideoStream(
      url: 'https://example.org/video',
      providerKey: 'stremio:provider',
      providerName: 'Provider',
    );
    expect(stream.copyWith(quality: '1080p').providerKey, stream.providerKey);
    expect(stream.copyWith(quality: '1080p').providerName, stream.providerName);
  });

  test('HomeSection preserves optional addonCatalogRef without changing defaults', () {
    const defaultSection = HomeSection(
      id: 'trending',
      title: 'Trending',
      type: HomeSectionType.discovery,
    );
    expect(defaultSection.toMap().containsKey('addonCatalogRef'), isFalse);

    final addonSection = HomeSection.fromJson(
      const HomeSection(
        id: 'addon-top',
        title: 'Top Movies',
        type: HomeSectionType.discovery,
        addonCatalogRef: 'org.cinemeta@abc|movie|top',
      ).toJson(),
    );
    expect(addonSection.addonCatalogRef, 'org.cinemeta@abc|movie|top');
  });
}
