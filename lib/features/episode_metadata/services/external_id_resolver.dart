import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/episode_metadata/providers/episode_metadata_providers.dart';
import 'package:shonenx/features/episode_metadata/services/anizip_metadata_client.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/trackers/trakt/trakt_tracker.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

class ExternalIdResolver {
  final AniZipEpisodeMetadataClient? _anizip;

  final Future<MediaExternalIds?> Function(MediaExternalIds, MediaType)?
      lookupVideoIds;

  ExternalIdResolver({
    AniZipEpisodeMetadataClient? anizip,
    this.lookupVideoIds,
  }) : _anizip = anizip;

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
    bool allowVideoIdLookup = false,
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
      final mappings = await (_anizip ?? AniZipEpisodeMetadataClient())
          .resolveMappings(media: media);
      imdbId ??= mappings['imdb_id'];
      tmdbId ??= mappings['themoviedb_id'];
      tvdbId ??= mappings['thetvdb_id'];
      kitsuId ??= mappings['kitsu_id'];
      malId ??= mappings['mal_id'];
      anilistId ??= mappings['anilist_id'];
    }

    if (allowVideoIdLookup &&
        needsMapping &&
        (media.type == MediaType.MOVIE || media.type == MediaType.TV)) {
      try {
        final lookup = lookupVideoIds;
        if (lookup != null) {
          final mapped = await lookup(ids, media.type)
              .timeout(const Duration(seconds: 5));
          if (imdbId == null || imdbId.isEmpty) imdbId = mapped?.get('imdb');
          if (tmdbId == null || tmdbId.isEmpty) tmdbId = mapped?.tmdb;
          tvdbId ??= mapped?.get('tvdb');
        }
      } catch (_) {}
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
  (ref) => ExternalIdResolver(
    anizip: ref.watch(anizipMetadataProvider),
    lookupVideoIds: (ids, type) {
      final tracker = TrackerType.trakt.getTracker(ref) as TraktTracker;
      return tracker.resolveExternalIds(ids, type);
    },
  ),
);
