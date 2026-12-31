import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/core/utils/app_logger.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/providers/matched_media_provider.dart';
import 'package:shonenx/features/episode_metadata/domain/models/episode_metadata.dart';
import 'package:shonenx/features/episode_metadata/providers/episode_metadata_providers.dart';
import 'package:shonenx/features/episode_metadata/services/external_id_resolver.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/content_prefs_provider.dart';
import 'package:shonenx/source_engine/framework_integration.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/providers/cinemeta_source.dart';
import 'package:shonenx/source_engine/providers/source_settings_provider.dart';
import 'package:shonenx/source_engine/source_engine_provider.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';
import 'package:shonenx_extension_runtime/shonenx_extension_runtime.dart' as fw;

class EpisodesListState {
  final SourceInfo source;
  final List<UnifiedEpisode> episodes;

  EpisodesListState({required this.source, required this.episodes});
}

typedef SourceEpisodeArgs = ({
  String providerId,
  String sourceId,
  SourceType? sourceType,
  MediaType type,
});

class EpisodesListNotifier extends AsyncNotifier<EpisodesListState> {
  final MediaArgs arg;

  EpisodesListNotifier(this.arg);

  @override
  Future<EpisodesListState> build() async {
    final log = AppLogger.scope('EpisodesListProvider').child('fetch');
    final title = arg.mediaTitle;
    final buildRef = ref;

    final contentPrefs = ref.watch(
      contentPrefsProvider.select(
        (prefs) => (
          episodeMetadataProvider: prefs.episodeMetadataProvider,
          titlePreference: prefs.titlePreference,
        ),
      ),
    );
    final metadataService = ref.watch(episodeMetadataServiceProvider);

    try {
      final matchState = await ref.watch(matchedMediaProvider(arg).future);

      if (!buildRef.mounted) throw StateError('Episode request superseded');
      if (matchState.matchedMedia == null) {
        return EpisodesListState(
          source: matchState.sourceInfo,
          episodes: const [],
        );
      }

      final protocolType = switch (arg.type) {
        MediaType.MOVIE => 'movie',
        MediaType.TV => 'series',
        MediaType.ANIME => 'anime',
        _ => arg.type.id,
      };
      final isFromSameSource =
          arg.sourceId != null &&
          arg.providerId != null &&
          arg.sourceId == matchState.sourceInfo.id &&
          !matchState.matchedMedia!.id.startsWith('direct:');
      final isDirect =
          !isFromSameSource &&
          (matchState.matchedMedia!.id.startsWith('direct:') ||
              ShonenXExtensionService.instance?.isDirectByIdNoMetadata(
                    id: matchState.sourceInfo.id,
                    name: matchState.sourceInfo.name,
                    engineId: matchState.sourceInfo.engineId,
                  ) ==
                  true ||
              ShonenXExtensionService.instance?.shouldUseDirectIdentity(
                    id: matchState.sourceInfo.id,
                    name: matchState.sourceInfo.name,
                    engineId: matchState.sourceInfo.engineId,
                    mediaProtocolType: protocolType,
                  ) ==
                  true);
      if (isDirect) {
        if (arg.type == MediaType.MOVIE) {
          return EpisodesListState(
            source: matchState.sourceInfo,
            episodes: [
              UnifiedEpisode(
                id: 'direct:movie:1',
                number: 1,
                season: 1,
                title: arg.mediaTitle,
              ),
            ],
          );
        }
        final media = arg.toMedia();
        final meta = await _fetchDirectEpisodeMetadata(
          buildRef,
          media,
          matchState.sourceInfo,
        );
        if (!buildRef.mounted) throw StateError('Episode request superseded');
        if (meta.isEmpty) {
          final count = arg.episodeCount;
          final fallbackEpisodes = count != null && count > 0
              ? List<UnifiedEpisode>.generate(
                  count,
                  (i) => UnifiedEpisode(
                    id: 'direct:s1e${i + 1}',
                    number: (i + 1).toDouble(),
                    season: 1,
                    title: 'Episode ${i + 1}',
                  ),
                )
              : const [
                  UnifiedEpisode(
                    id: 'direct:s1e1',
                    number: 1,
                    season: 1,
                    title: 'Episode 1',
                  ),
                ];
          return EpisodesListState(
            source: matchState.sourceInfo,
            episodes: fallbackEpisodes,
          );
        }
        final episodes = meta.map((m) {
          final season = m.season ?? 1;
          final numLabel = m.number % 1 == 0
              ? m.number.toInt().toString()
              : m.number.toString();
          return UnifiedEpisode(
            id: 'direct:s${season}e$numLabel',
            number: m.number,
            season: season,
            title: m.title,
            description: m.description,
            thumbnailUrl: m.thumbnailUrl,
            airDate: m.airDate,
            isFiller: m.isFiller ?? false,
          );
        }).toList()
          ..sort((a, b) {
            final seasonCmp = compareEpisodeSeasons(a.season, b.season);
            return seasonCmp != 0 ? seasonCmp : a.number.compareTo(b.number);
          });
        return EpisodesListState(
          source: matchState.sourceInfo,
          episodes: episodes,
        );
      }

      final sourceEpisodesState = await buildRef.watch(
        sourceEpisodesProvider((
          providerId: matchState.matchedMedia!.id,
          sourceId: matchState.sourceInfo.id,
          sourceType: matchState.sourceInfo.type,
          type: arg.type,
        )).future,
      );

      if (!buildRef.mounted) throw StateError('Episode request superseded');
      if (sourceEpisodesState.episodes.isEmpty &&
          isFromSameSource &&
          matchState.matchedMedia!.id.contains('/')) {
        return EpisodesListState(
          source: sourceEpisodesState.source,
          episodes: [
            UnifiedEpisode(
              id: '${matchState.matchedMedia!.id}##1',
              number: 1,
              season: 1,
              title: arg.mediaTitle,
            ),
          ],
        );
      }
      if (!arg.type.usesAnimeSources || sourceEpisodesState.episodes.isEmpty) {
        return sourceEpisodesState;
      }

      try {
        final enrichedEpisodes = await metadataService.enrichEpisodes(
          media: arg.toMedia(),
          sourceEpisodes: sourceEpisodesState.episodes,
          mode: contentPrefs.episodeMetadataProvider,
          titlePreference: contentPrefs.titlePreference,
        );

        if (!buildRef.mounted) throw StateError('Episode request superseded');
        return EpisodesListState(
          source: sourceEpisodesState.source,
          episodes: enrichedEpisodes,
        );
      } catch (enrichErr, enrichSt) {
        if (!buildRef.mounted) rethrow;
        log.w('Episode enrichment failed, keeping raw source episodes', [
          enrichErr,
          enrichSt,
        ]);
        return sourceEpisodesState;
      }
    } catch (e, st) {
      if (buildRef.mounted) {
        log.e('Failed to fetch episodes for "$title"', [e, st]);
      }
      rethrow;
    }
  }

  Future<List<EpisodeMetadata>> _fetchDirectEpisodeMetadata(
    Ref buildRef,
    UnifiedMedia media,
    SourceInfo sourceInfo,
  ) async {
    final service = ShonenXExtensionService.instance;
    final runtimeSource = media.detailsRef?.provider == cinemetaId &&
            media.detailsRef?.engineId == 'stremio'
        ? cinemetaRuntimeSource(media.type)
        : service?.findInstalledSource(
            id: sourceInfo.id,
            name: sourceInfo.name,
            engineId: sourceInfo.engineId,
          );
    if (service != null &&
        runtimeSource != null &&
        runtimeSource.capabilities.metadata) {
      try {
        final identity = await buildRef
            .read(externalIdResolverProvider)
            .resolve(media);
        final matchId = identity.matchForPrefixes(
          runtimeSource.capabilities.idPrefixesFor('meta'),
        );
        final type = media.type == MediaType.MOVIE ? 'movie' : 'series';
        if (matchId != null && matchId.isNotEmpty) {
          final session = service.framework.openSession(runtimeSource);
          try {
            final detail = await session
                .getDetail(
                  fw.MediaItem(
                    url: '$type/${Uri.encodeComponent(matchId)}',
                    title: media.title.getPreferedTitle,
                  ),
                )
                .timeout(const Duration(seconds: 20));
            final parsed = [
              for (final ep in detail.episodes)
                if ((ep.number ?? 0) > 0)
                  EpisodeMetadata(
                    season: ep.season ?? 1,
                    number: ep.number!,
                    title: ep.name,
                    description: ep.description,
                    thumbnailUrl: ep.metadata['thumbnail']?.toString(),
                    airDate: ep.dateUpload != null
                        ? DateTime.fromMillisecondsSinceEpoch(ep.dateUpload!)
                              .toIso8601String()
                              .split('T')
                              .first
                        : null,
                  ),
            ];
            if (parsed.isNotEmpty) return parsed;
          } finally {
            await session.dispose();
          }
        }
      } catch (_) {
        // Fall through to external metadata lookup when addon meta fails.
      }
      if (!buildRef.mounted) return const [];
    }

    if (arg.type == MediaType.TV) {
      return buildRef.read(tvmazeMetadataProvider).fetchEpisodes(media: media);
    }

    var meta = await buildRef
        .read(anizipMetadataProvider)
        .fetchEpisodes(media: media);
    if (meta.isEmpty && buildRef.mounted) {
      meta = await buildRef
          .read(tenraiMetadataProvider)
          .fetchEpisodes(media: media);
    }
    if (meta.isEmpty && buildRef.mounted) {
      meta = await buildRef
          .read(kitsuMetadataProvider)
          .fetchEpisodes(media: media);
    }
    return meta;
  }

  Future<void> refreshEpisodes() async {
    final requestRef = ref;
    final matchState = await requestRef.read(matchedMediaProvider(arg).future);
    if (!requestRef.mounted) return;
    if (matchState.matchedMedia == null) return;
    if (matchState.matchedMedia!.id.startsWith('direct:') ||
        ShonenXExtensionService.instance?.isDirectByIdNoMetadata(
              id: matchState.sourceInfo.id,
              name: matchState.sourceInfo.name,
              engineId: matchState.sourceInfo.engineId,
            ) ==
            true) {
      ref.invalidateSelf();
      return;
    }
    ref
        .read(
          sourceEpisodesProvider((
            providerId: matchState.matchedMedia!.id,
            sourceId: matchState.sourceInfo.id,
            sourceType: matchState.sourceInfo.type,
            type: arg.type,
          )).notifier,
        )
        .forceRefreshFetch();
  }
}

final episodesListProvider = AsyncNotifierProvider.family
    .autoDispose<EpisodesListNotifier, EpisodesListState, MediaArgs>(
      EpisodesListNotifier.new,
      retry: (_, _) => null,
    );

class SourceEpisodesNotifier extends AsyncNotifier<EpisodesListState> {
  final SourceEpisodeArgs arg;
  SourceEpisodesNotifier(this.arg);

  bool _forceRefresh = false;

  @override
  Future<EpisodesListState> build() async {
    final log = AppLogger.scope('SourceEpisodesProvider').child('fetch');
    final buildRef = ref;
    final force = _forceRefresh;
    _forceRefresh = false;

    ref.watch(sourceSettingsProvider(arg.sourceId));

    try {
      final allSources = await buildRef.watch(
        arg.type.playbackSourcesProvider.future,
      );
      if (!buildRef.mounted) throw StateError('Source request superseded');

      final sourceInfo = allSources
          .where(
            (s) =>
                s.id == arg.sourceId &&
                (arg.sourceType == null || s.type == arg.sourceType),
          )
          .firstOrNull;

      if (sourceInfo == null) {
        throw Exception('Source "${arg.sourceId}" not found');
      }

      if (ShonenXExtensionService.instance?.isDirectByIdNoMetadata(
            id: sourceInfo.id,
            name: sourceInfo.name,
            engineId: sourceInfo.engineId,
          ) ==
          true) {
        return EpisodesListState(source: sourceInfo, episodes: const []);
      }

      List<UnifiedEpisode> episodes = [];

      try {
        if (arg.type.usesAnimeSources) {
          final animeSource = buildRef.watch(animeSourceProvider(sourceInfo));
          log.i('Fetching episodes directly from ${sourceInfo.name}');
          episodes = await animeSource.getEpisodes(
            arg.providerId,
            forceRefresh: force,
          );
        } else {
          final readingSource = buildRef.watch(readingSourceProvider(sourceInfo));
          log.i('Fetching chapters directly from ${sourceInfo.name}');
          final chapters = await readingSource.getChapters(
            arg.providerId,
            forceRefresh: force,
          );
          episodes = chapters.map((c) => UnifiedEpisode.fromChapter(c)).toList();
        }
      } catch (error, stackTrace) {
        if (!buildRef.mounted) rethrow;
        Error.throwWithStackTrace(
          SourceRequestFailure.from(
            error,
            sourceName: sourceInfo.name,
            baseUrl: sourceInfo.baseUrl,
          ),
          stackTrace,
        );
      }

      if (!buildRef.mounted) throw StateError('Source request superseded');
      episodes = [...episodes]
        ..sort((a, b) {
          final seasonCmp = compareEpisodeSeasons(a.season, b.season);
          return seasonCmp != 0 ? seasonCmp : a.number.compareTo(b.number);
        });

      log.s(
        'Fetched ${episodes.length} episodes/chapters from ${sourceInfo.name}',
      );

      return EpisodesListState(source: sourceInfo, episodes: episodes);
    } catch (e, st) {
      if (buildRef.mounted) {
        log.e('Failed to fetch episodes for source ${arg.sourceId}', [e, st]);
      }
      rethrow;
    }
  }

  void forceRefreshFetch() {
    _forceRefresh = true;
    ref.invalidateSelf();
  }
}

final sourceEpisodesProvider = AsyncNotifierProvider.family
    .autoDispose<SourceEpisodesNotifier, EpisodesListState, SourceEpisodeArgs>(
      SourceEpisodesNotifier.new,
      retry: (_, _) => null,
    );
