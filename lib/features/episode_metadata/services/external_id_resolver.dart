import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/episode_metadata/providers/episode_metadata_providers.dart';
import 'package:shonenx/features/episode_metadata/services/anizip_metadata_client.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

/// Builds a [fw.MediaIdentity] from ShonenX's existing metadata (`externalIds`
/// + cached AniZip mappings) so stream-only and subtitle-only addons can
/// resolve directly without running redundant source searches.
class ExternalIdResolver {
  final AniZipEpisodeMetadataClient _anizip;

  ExternalIdResolver({AniZipEpisodeMetadataClient? anizip})
    : _anizip = anizip ?? AniZipEpisodeMetadataClient();

  String _protocolType(MediaType type) => switch (type) {
    MediaType.MOVIE => 'movie',
    MediaType.TV => 'series',
    MediaType.ANIME => 'anime',
    _ => 'series',
  };

  Future<fw.MediaIdentity> resolve(
    UnifiedMedia media, {
    UnifiedEpisode? episode,
    bool allowAniZipLookup = true,
  }) async {
    final ids = media.externalIds;
    var imdbId = ids.get('imdb');
    var tmdbId = ids.tmdb;
    var tvdbId = ids.get('tvdb');
    var kitsuId = ids.kitsu;
    var malId = ids.mal ?? media.idMal;
    var anilistId = ids.anilist;

    final needsMapping =
        (imdbId == null || imdbId.isEmpty) ||
        (tmdbId == null || tmdbId.isEmpty);
    if (allowAniZipLookup &&
        needsMapping &&
        media.type == MediaType.ANIME) {
      final mappings = await _anizip.resolveMappings(media: media);
      imdbId ??= mappings['imdb_id'];
      tmdbId ??= mappings['themoviedb_id'];
      tvdbId ??= mappings['thetvdb_id'];
      kitsuId ??= mappings['kitsu_id'];
      malId ??= mappings['mal_id'];
      anilistId ??= mappings['anilist_id'];
    }

    final epNumber = episode == null
        ? null
        : (episode.number > 0 ? episode.number.toInt() : null);

    return fw.MediaIdentity(
      type: _protocolType(media.type),
      imdbId: imdbId,
      tmdbId: tmdbId,
      tvdbId: tvdbId,
      kitsuId: kitsuId,
      malId: malId,
      anilistId: anilistId,
      season: episode?.season ?? (media.type == MediaType.MOVIE ? null : 1),
      episode: epNumber,
      title: media.title.getPreferedTitle,
      year: media.year,
    );
  }
}

final externalIdResolverProvider = Provider.autoDispose<ExternalIdResolver>(
  (ref) => ExternalIdResolver(anizip: ref.watch(anizipMetadataProvider)),
);
