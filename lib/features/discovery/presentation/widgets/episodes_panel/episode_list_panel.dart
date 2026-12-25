import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/network/source_request_failure.dart';
import 'package:shonenx/shared/widgets/source_failure_actions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:shonenx/core/utils/responsive.dart';
import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/presentation/widgets/episodes_panel/episode_tiles.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/batch_download/batch_download_sheet.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/manual_match_sheet.dart';
import 'package:shonenx/features/discovery/providers/episodes_provider.dart';
import 'package:shonenx/features/discovery/providers/matched_media_provider.dart';
import 'package:shonenx/features/discovery/providers/media_preference_provider.dart';
import 'package:shonenx/features/reader/providers/preferred_scanlator_provider.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_grid.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';
import 'package:shonenx/shared/widgets/app_group.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/selection_card_group.dart';
import 'package:shonenx/shared/widgets/staggered_fade_in.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';

import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/features/downloads/services/download_metadata_store.dart';
import 'package:shonenx/features/history/providers/history_provider.dart';
import 'package:shonenx/features/tracking/providers/media_tracking_provider.dart';
import 'package:shonenx/features/tracking/providers/episode_tracking_provider.dart';
import 'package:shonenx/features/tracking/engine/sync_engine.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/features/episode_metadata/providers/episode_metadata_providers.dart';
import 'package:shonenx/features/tv_mode/presentation/widgets/tv_episode_list_panel.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

export 'episode_tiles.dart';

class _Chunk {
  final String label;
  final double? min;
  final double? max;
  _Chunk(this.label, this.min, this.max);
}

class EpisodeListPanel extends ConsumerStatefulWidget {
  final UnifiedMedia? media;
  final List<UnifiedEpisode>? localEpisodes;
  final String? currentEpisodeId;
  final ValueChanged<UnifiedEpisode>? onLocalEpisodeTap;

  final double? currentEpisodeNumber;
  final double watchedProgress;

  final bool useScrollController;
  final bool isTv;
  final bool showWebsiteAction;

  final void Function(UnifiedEpisode episode, SourceInfo sourceInfo)?
  onEpisodeTap;

  final List<Widget> Function(
    BuildContext context,
    UnifiedEpisode episode,
    bool isCurrent,
    bool isWatched,
  )?
  episodeActionsBuilder;

  final EpisodeImageFadeDirection imageFadeDirection;
  final List<double>? imageFadeStops;
  final double imageOpacity;
  final double imageBlurSigma;

  const EpisodeListPanel({
    super.key,
    required UnifiedMedia this.media,
    required void Function(UnifiedEpisode, SourceInfo) this.onEpisodeTap,
    this.currentEpisodeNumber,
    this.watchedProgress = 0,
    this.episodeActionsBuilder,
    this.imageFadeDirection = EpisodeImageFadeDirection.left,
    this.useScrollController = true,
    this.isTv = false,
    this.showWebsiteAction = true,
    this.imageFadeStops,
    this.imageOpacity = 0.3,
    this.imageBlurSigma = 0,
  }) : localEpisodes = null,
       currentEpisodeId = null,
       onLocalEpisodeTap = null;

  const EpisodeListPanel.offline({
    super.key,
    this.media,
    required List<UnifiedEpisode> episodes,
    required this.currentEpisodeId,
    required ValueChanged<UnifiedEpisode> this.onLocalEpisodeTap,
  }) : localEpisodes = episodes,
       onEpisodeTap = null,
       currentEpisodeNumber = null,
       watchedProgress = 0,
       useScrollController = true,
       isTv = false,
       showWebsiteAction = false,
       episodeActionsBuilder = null,
       imageFadeDirection = EpisodeImageFadeDirection.left,
       imageFadeStops = null,
       imageOpacity = 0.3,
       imageBlurSigma = 0;

  @override
  ConsumerState<EpisodeListPanel> createState() => _EpisodeListPanelState();
}

class _EpisodeListPanelState extends ConsumerState<EpisodeListPanel> {
  bool _descending = false;
  int _chunkIndex = 0;
  int? _selectedSeason;
  bool _hasInitializedSeason = false;
  final ScrollController _scrollController = ScrollController();
  bool _hasAutoScrolled = false;
  bool _isRetrying = false;
  int? _lastAutoChunkEpisode;
  bool _hasInitializedSort = false;

  @override
  void didUpdateWidget(covariant EpisodeListPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentEpisodeNumber != widget.currentEpisodeNumber ||
        oldWidget.currentEpisodeId != widget.currentEpisodeId ||
        oldWidget.media?.id != widget.media?.id) {
      _hasAutoScrolled = false;
      _lastAutoChunkEpisode = null;
      _hasInitializedSort = false;
    }
    if (oldWidget.media?.id != widget.media?.id) {
      _hasInitializedSeason = false;
      _selectedSeason = null;
    }
  }

  static int? _inferSeasonFromMedia(UnifiedMedia media) {
    final candidates = [
      media.title.english,
      media.title.romaji,
      media.title.native,
    ];
    final patterns = [
      RegExp(r'\b(?:season|s)\s*0*(\d+)\b', caseSensitive: false),
      RegExp(r'\b(\d+)(?:st|nd|rd|th)\s+season\b', caseSensitive: false),
      RegExp(r'\s0*(\d+)\s*$'),
    ];
    for (final raw in candidates) {
      if (raw == null || raw.trim().isEmpty) continue;
      final title = raw.trim();
      for (final re in patterns) {
        final m = re.firstMatch(title);
        if (m != null) {
          final parsed = int.tryParse(m.group(1) ?? '');
          if (parsed != null && parsed > 0 && parsed <= 50) {
            return parsed;
          }
        }
      }
    }
    return null;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _triggerRetry(MediaArgs matchArgs) async {
    if (_isRetrying) return;
    setState(() {
      _isRetrying = true;
    });

    try {
      final match = ref.read(matchedMediaProvider(matchArgs)).value;
      if (match?.matchedMedia == null) {
        ref.invalidate(matchedMediaProvider(matchArgs));
        await ref.read(matchedMediaProvider(matchArgs).future);
      } else {
        await ref
            .read(episodesListProvider(matchArgs).notifier)
            .refreshEpisodes();
      }
      if (!mounted) return;
      await ref.read(episodesListProvider(matchArgs).future);
    } catch (_) {
      // The providers expose the request failure to the panel.
    } finally {
      if (mounted) {
        setState(() => _isRetrying = false);
      }
    }
  }

  void _openManualMatch(BuildContext context, MediaArgs matchArgs) {
    AppSheet.showContent(
      context: context,
      useRootNavigator: false,
      builder: (_) => ManualMatchSheet(
        mediaTitle: widget.media!.title.getPreferedTitle,
        type: widget.media!.type,
        matchArgs: matchArgs,
      ),
    );
  }

  Widget _buildStatusView(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    bool isError = false,
    List<Widget> actions = const [],
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: isError ? cs.errorContainer : cs.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  icon,
                  size: 30,
                  color: isError ? cs.onErrorContainer : cs.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              if (subtitle != null && subtitle.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingView(BuildContext context, {String? message}) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: cs.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(14),
              child: AppProgressIndicator(
                type: AppProgressType.circular,
                strokeWidth: 3,
                color: cs.primary,
              ),
            ),
            if (message != null && message.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildRecoveryActions(
    BuildContext context,
    MediaArgs matchArgs, {
    required bool isBusy,
    String retryLabel = 'Retry Search',
    String busyLabel = 'Fetching...',
  }) {
    return [
      _buildRetryButton(
        isBusy: isBusy,
        onPressed: () => _triggerRetry(matchArgs),
        label: retryLabel,
        busyLabel: busyLabel,
      ),
      _buildManualMatchButton(context, matchArgs),
    ];
  }

  Widget _buildRetryButton({
    required bool isBusy,
    required VoidCallback onPressed,
    required String label,
    required String busyLabel,
  }) {
    return AppButton(
      label: isBusy ? busyLabel : label,
      icon: Icons.refresh_rounded,
      variant: AppButtonVariant.tonal,
      isLoading: isBusy,
      onPressed: isBusy ? null : onPressed,
    );
  }

  Widget _buildManualMatchButton(BuildContext context, MediaArgs matchArgs) {
    return AppButton(
      label: context.t.details.manualMatch,
      icon: Icons.tune_rounded,
      onPressed: () => _openManualMatch(context, matchArgs),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewMode = ref.watch(
      uiPrefsProvider.select((s) => s.episodeViewMode),
    );
    final localEpisodes = widget.localEpisodes;
    if (localEpisodes != null) {
      return SafeArea(
        child: _buildEpisodeView(
          context,
          episodes: localEpisodes,
          viewMode: viewMode,
          effectiveWatchedProgress: 0,
          historyWatchedSet: const {},
          currentIndex: localEpisodes.indexWhere(
            (ep) => ep.id == widget.currentEpisodeId,
          ),
        ),
      );
    }
    final media = widget.media!;
    final matchArgs = MediaArgs.fromMedia(media);
    final selectedSource = ref.watch(
      mediaPreferenceProvider(
        matchArgs,
      ).select((prefs) => prefs.value?.sourceInfo),
    );
    final matchedMediaState = ref.watch(matchedMediaProvider(matchArgs));
    final episodesAsync = ref.watch(episodesListProvider(matchArgs));
    final match = matchedMediaState.value;
    final activeSource = selectedSource ?? match?.sourceInfo;

    final isMatching =
        matchedMediaState.isLoading ||
        (!matchedMediaState.hasError &&
            ((match?.isLoading ?? false) ||
                (match != null && match.sourceInfo != activeSource)));
    final isSourceMismatch =
        (!episodesAsync.hasError || episodesAsync.isLoading) &&
        activeSource != null &&
        episodesAsync.value != null &&
        episodesAsync.value!.source != activeSource;
    final isBusy =
        _isRetrying ||
        episodesAsync.isRefreshing ||
        episodesAsync.isLoading ||
        isMatching ||
        isSourceMismatch;

    final primaryTracker = ref.watch(primaryTrackerProvider);
    final trackingState = ref.watch(
      mediaTrackingProvider(TrackingQuery(primaryTracker.type, media)),
    );
    final trackedProgress = trackingState.value?.progress.toDouble() ?? 0;

    final historyEntries =
        ref.watch(currentSessionHistoryProvider((key: trackingMediaKey(media), mediaId: media.storageKey))).value ?? [];

    final syncThreshold = ref.watch(trackingPrefsProvider).syncThreshold;

    final completion = ref.watch(
      episodeTrackingForMediaProvider(trackingMediaKey(media)),
    );
    final effectiveWatchedProgress =
        completion != null || media.type == MediaType.TV
        ? 0.0
        : [widget.watchedProgress, trackedProgress].reduce((a, b) => a > b ? a : b);

    final effectiveCurrentEpisodeNumber =
        widget.currentEpisodeNumber ?? historyEntries.firstOrNull?.itemNumber;

    if (matchedMediaState.hasError && !isMatching) {
      final failure = SourceRequestFailure.from(
        matchedMediaState.error,
        sourceName: activeSource?.name,
        baseUrl: activeSource?.baseUrl,
      );
      return _buildStatusView(
        context,
        icon: Icons.error_outline_rounded,
        isError: true,
        title: context.t.discovery.matchFailed,
        subtitle: failure.message,
        actions: [
          ..._buildRecoveryActions(
            context,
            matchArgs,
            isBusy: _isRetrying || matchedMediaState.isLoading,
          ),
          if (widget.showWebsiteAction && failure.canOpenWebsite)
            OpenSourceWebsiteButton(
              failure: failure,
              onRetry: () => _triggerRetry(matchArgs),
            ),
        ],
      );
    }

    if (isMatching || isSourceMismatch) {
      final sourceName = activeSource?.name;
      return _buildLoadingView(
        context,
        message: isMatching
            ? (sourceName != null
                  ? 'Searching match on $sourceName...'
                  : 'Searching match...')
            : (sourceName != null
                  ? 'Fetching episodes from $sourceName...'
                  : 'Fetching episodes...'),
      );
    }

    if (!isMatching &&
        matchedMediaState.value != null &&
        matchedMediaState.value!.matchedMedia == null) {
      final sourceName = matchedMediaState.value!.sourceInfo.name;
      return _buildStatusView(
        context,
        icon: Icons.folder_open_rounded,
        title: 'No match found on $sourceName',
        subtitle:
            'Try performing a manual match for "${media.title.getPreferedTitle}"',
        actions: _buildRecoveryActions(
          context,
          matchArgs,
          isBusy: isBusy,
          busyLabel: 'Retrying...',
        ),
      );
    }

    return episodesAsync.when(
      skipLoadingOnReload: false,
      skipError: episodesAsync.isLoading,
      loading: () {
        final progressMsg = ref.watch(episodeMetadataProgressProvider).value;
        return _buildLoadingView(context, message: progressMsg);
      },
      error: (e, _) {
        final source = activeSource;
        final failure = SourceRequestFailure.from(
          e,
          sourceName: source?.name,
          baseUrl: source?.baseUrl,
        );
        return _buildStatusView(
          context,
          icon: Icons.error_outline_rounded,
          isError: true,
          title: media.type.usesAnimeSources
              ? 'Unable to Load Episodes'
              : 'Unable to Load Chapters',
          subtitle: failure.message,
          actions: [
            ..._buildRecoveryActions(
              context,
              matchArgs,
              isBusy: _isRetrying || episodesAsync.isLoading,
            ),
            if (widget.showWebsiteAction && failure.canOpenWebsite)
              OpenSourceWebsiteButton(
                failure: failure,
                onRetry: () => _triggerRetry(matchArgs),
              ),
          ],
        );
      },
      data: (state) {
        if (state.episodes.isEmpty) {
          if (isBusy) {
            return _buildLoadingView(context);
          }
          return _buildStatusView(
            context,
            icon: Icons.folder_open_rounded,
            title: !media.type.usesAnimeSources
                ? 'No chapters found'
                : 'No episodes found',
            subtitle: context.t.discovery.providerMayStillIndexingMatch,
            actions: _buildRecoveryActions(
              context,
              matchArgs,
              isBusy: isBusy,
              retryLabel: 'Retry Fetching',
            ),
          );
        }

        final uniqueSeasons = state.episodes
            .map((e) => e.season)
            .toSet()
            .toList();
        uniqueSeasons.sort((a, b) {
          if (a == null && b == null) return 0;
          if (a == null) return 1;
          if (b == null) return -1;
          return a.compareTo(b);
        });

        if (!_hasInitializedSeason && uniqueSeasons.isNotEmpty) {
          _hasInitializedSeason = true;
          final historySeason = historyEntries.firstOrNull?.season;
          final inferred = _inferSeasonFromMedia(media);
          if (historySeason != null && uniqueSeasons.contains(historySeason)) {
            _selectedSeason = historySeason;
          } else if (inferred != null && uniqueSeasons.contains(inferred)) {
            _selectedSeason = inferred;
          } else {
            _selectedSeason = uniqueSeasons.firstOrNull;
          }
        }

        int? activeSeason = _selectedSeason;
        if (!uniqueSeasons.contains(activeSeason)) {
          activeSeason = uniqueSeasons.firstOrNull;
        }

        final seasonEpisodes = state.episodes
            .where((e) => e.season == activeSeason)
            .toList();

        final historyWatchedSet = completion != null
            ? seasonEpisodes.where(completion.contains).map((e) => e.number).toSet()
            : historyEntries
                  .where((entry) =>
                      entry.season == activeSeason &&
                      entry.total > 0 &&
                      entry.progress >= entry.total * syncThreshold)
                  .map((entry) => entry.itemNumber)
                  .toSet();

        final uniqueNums = seasonEpisodes.map((e) => e.number).toSet().toList()
          ..sort();

        if (!_hasInitializedSort && uniqueNums.isNotEmpty) {
          _hasInitializedSort = true;
          final maxEpNum = uniqueNums.last;
          final currentProgress =
              effectiveCurrentEpisodeNumber ?? effectiveWatchedProgress;
          if (maxEpNum > 0 && currentProgress >= maxEpNum * 0.5) {
            _descending = true;
          }
        }

        final chunks = <_Chunk>[_Chunk('All', null, null)];

        if (uniqueNums.length > 100) {
          String fmt(num n) => n % 1 == 0 ? n.toInt().toString() : n.toString();
          final rawChunks = <_Chunk>[];
          for (int i = 0; i < uniqueNums.length; i += 100) {
            final min = uniqueNums[i];
            final max = uniqueNums[(i + 99).clamp(0, uniqueNums.length - 1)];
            rawChunks.add(_Chunk('${fmt(min)} – ${fmt(max)}', min, max));
          }
          if (_descending) {
            chunks.addAll(rawChunks.reversed);
          } else {
            chunks.addAll(rawChunks);
          }
        }

        if (chunks.length > 1 &&
            effectiveCurrentEpisodeNumber != null &&
            _lastAutoChunkEpisode != effectiveCurrentEpisodeNumber.toInt()) {
          _lastAutoChunkEpisode = effectiveCurrentEpisodeNumber.toInt();
          final target = effectiveCurrentEpisodeNumber;
          final autoIdx = chunks.indexWhere(
            (c) =>
                c.min != null &&
                c.max != null &&
                target >= c.min! &&
                target <= c.max!,
          );
          if (autoIdx > 0) {
            _chunkIndex = autoIdx;
          }
        }

        final safeIdx = _chunkIndex < chunks.length ? _chunkIndex : 0;
        final activeChunk = chunks[safeIdx];
        final prefScanlator = ref.read(preferredScanlatorProvider(media.id));

        final dedupedMap = <double, UnifiedEpisode>{};

        for (final ep in seasonEpisodes) {
          if (activeChunk.min != null &&
              (ep.number < activeChunk.min! || ep.number > activeChunk.max!)) {
            continue;
          }
          if (!dedupedMap.containsKey(ep.number) ||
              ep.scanlator == prefScanlator) {
            dedupedMap[ep.number] = ep;
          }
        }

        final finalEpisodes = dedupedMap.values.toList()
          ..sort(
            (a, b) => _descending
                ? b.number.compareTo(a.number)
                : a.number.compareTo(b.number),
          );

        int staggerIndex = 2;
        final cs = Theme.of(context).colorScheme;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StaggeredFadeIn(
              index: staggerIndex++,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        clipBehavior: Clip.none,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (uniqueSeasons.length > 1) ...[
                              AppDropdown<int>(
                                value: activeSeason,
                                compact: true,
                                leadingIcon: Icons.layers_rounded,
                                highlighted: activeSeason != null,
                                items: [
                                  for (final season in uniqueSeasons)
                                    DropdownMenuItem(
                                      value: season,
                                      child: Text(
                                        season == null
                                            ? 'Specials'
                                            : 'S$season',
                                      ),
                                    ),
                                ],
                                onChanged: (season) => setState(() {
                                  _selectedSeason = season;
                                  _chunkIndex = 0;
                                }),
                              ),
                              const SizedBox(width: 8),
                            ],
                            if (chunks.length > 1) ...[
                              AppDropdown<int>(
                                value: safeIdx,
                                compact: true,
                                leadingIcon: Icons.tag_rounded,
                                highlighted: safeIdx > 0,
                                items: [
                                  for (final (index, chunk) in chunks.indexed)
                                    DropdownMenuItem(
                                      value: index,
                                      child: Text(chunk.label),
                                    ),
                                ],
                                onChanged: (index) {
                                  if (index != null) {
                                    setState(() => _chunkIndex = index);
                                  }
                                },
                              ),
                              const SizedBox(width: 8),
                            ],
                            Container(
                              height: 34,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              alignment: Alignment.center,
                              decoration: ShapeDecoration(
                                color: cs.surfaceContainer,
                                shape: const StadiumBorder(),
                              ),
                              child: Text(
                                '${finalEpisodes.where((ep) => historyWatchedSet.contains(ep.number) || effectiveWatchedProgress >= ep.number).length}/${finalEpisodes.length}',
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: cs.onSurfaceVariant,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!widget.isTv) ...[
                          _ViewModeToggle(
                            current: viewMode,
                            onChanged: (m) => ref
                                .read(uiPrefsProvider.notifier)
                                .updateEpisodeViewMode(m),
                          ),
                          const SizedBox(width: 6),
                        ],
                        AppActionButtonGroup(
                          height: 34,
                          outlined: false,
                          items: [
                            if (!widget.isTv && finalEpisodes.isNotEmpty)
                              AppActionItem(
                                icon: Icons.checklist_rounded,
                                tooltip: 'Mark completed',
                                onTap: () => _showCompletionSheet(
                                  media,
                                  finalEpisodes,
                                  historyWatchedSet,
                                  effectiveWatchedProgress,
                                ),
                              ),
                            if (!widget.isTv &&
                                media.type != MediaType.NOVEL &&
                                finalEpisodes.isNotEmpty)
                              AppActionItem(
                                icon: Icons.download_for_offline_outlined,
                                tooltip: context.t.downloads.batchDownload,
                                onTap: () => BatchDownloadSheet.show(
                                  context,
                                  finalEpisodes,
                                  effectiveWatchedProgress,
                                  state.source,
                                  media,
                                  watchedEpisodeNumbers: historyWatchedSet,
                                ),
                              ),
                            if (!widget.isTv)
                              AppActionItem(
                                icon: Icons.refresh_rounded,
                                tooltip: context.t.discovery.refreshEpisodes,
                                onTap: () => _triggerRetry(matchArgs),
                              ),
                            AppActionItem(
                              icon: _descending
                                  ? Icons.arrow_downward_rounded
                                  : Icons.arrow_upward_rounded,
                              tooltip: _descending
                                  ? 'Sorted Newest First'
                                  : 'Sorted Oldest First',
                              onTap: () {
                                setState(() {
                                  _descending = !_descending;
                                  _chunkIndex = 0;
                                });
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            StaggeredFadeIn(
              index: staggerIndex++,
              child: Divider(
                height: 1,
                thickness: 1,
                color: cs.surfaceContainerHighest,
              ),
            ),
            Expanded(
              child: StaggeredFadeIn(
                index: staggerIndex++,
                child: RefreshIndicator(
                  elevation: 0,
                  backgroundColor: cs.surfaceContainerHigh,
                  color: cs.primary,
                  onRefresh: () => _triggerRetry(MediaArgs.fromMedia(media)),
                  child: _buildEpisodeView(
                    context,
                    episodes: finalEpisodes,
                    source: state.source,
                    viewMode: viewMode,
                    effectiveWatchedProgress: effectiveWatchedProgress,
                    historyWatchedSet: historyWatchedSet,
                    currentIndex: finalEpisodes.indexWhere(
                      (ep) => ep.number == effectiveCurrentEpisodeNumber,
                    ),
                    currentEpisodeNumber: effectiveCurrentEpisodeNumber,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showCompletionSheet(
    UnifiedMedia media,
    List<UnifiedEpisode> episodes,
    Set<double> completed,
    double trackedProgress,
  ) {
    AppSheet.showContent(
      context: context,
      builder: (_) => _BatchCompletionSheet(
        media: media,
        episodes: episodes,
        completed: completed,
        trackedProgress: trackedProgress,
      ),
    );
  }

  Widget _buildEpisodeView(
    BuildContext context, {
    required List<UnifiedEpisode> episodes,
    SourceInfo? source,
    required EpisodeViewMode viewMode,
    required double effectiveWatchedProgress,
    required Set<double> historyWatchedSet,
    int currentIndex = -1,
    double? currentEpisodeNumber,
  }) {
    final media = widget.media;
    final mediaType = media?.type ?? MediaType.ANIME;
    void onTap(UnifiedEpisode episode) {
      if (source != null) {
        widget.onEpisodeTap!(episode, source);
      } else {
        widget.onLocalEpisodeTap!(episode);
      }
    }

    if (widget.isTv) {
      return TvEpisodeListPanel(
        episodes: episodes,
        media: media!,
        source: source!,
        effectiveWatchedProgress: effectiveWatchedProgress,
        historyWatchedSet: historyWatchedSet,
        currentEpisodeNumber: currentEpisodeNumber,
        onEpisodeTap: widget.onEpisodeTap!,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final panelWidth = constraints.maxWidth;

        final WidthTier panelTier;
        if (panelWidth >= 1600) {
          panelTier = WidthTier.ultraLarge;
        } else if (panelWidth >= 1200) {
          panelTier = WidthTier.large;
        } else if (panelWidth >= 640) {
          panelTier = WidthTier.expanded;
        } else if (panelWidth >= 500) {
          panelTier = WidthTier.medium;
        } else {
          panelTier = WidthTier.compact;
        }

        if (currentIndex >= 0 && !_hasAutoScrolled) {
          _hasAutoScrolled = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            final activeScrollController = widget.useScrollController
                ? _scrollController
                : (PrimaryScrollController.maybeOf(context) ??
                      _scrollController);

            if (!activeScrollController.hasClients) return;
            final position = activeScrollController.positions.lastOrNull;
            if (position == null) return;
            final maxExt = position.maxScrollExtent;
            if (maxExt <= 0) return;

            double offset;
            switch (viewMode) {
              case EpisodeViewMode.classic:
                offset = currentIndex * 72.0;
              case EpisodeViewMode.compact:
                offset = 8.0 + currentIndex * 60.0;
              case EpisodeViewMode.cover:
                final cols = panelTier.pick(
                  compact: 1,
                  medium: 1,
                  expanded: 2,
                  large: 2,
                  ultraLarge: 3,
                );
                final pad = panelTier.pickOrFold(
                  compact: 10.0,
                  medium: 12.0,
                  large: 16.0,
                );
                final spacing = panelTier.pickOrFold(
                  compact: 8.0,
                  medium: 10.0,
                  large: 12.0,
                );
                final row = currentIndex ~/ cols;
                offset = pad + row * (94.0 + spacing);
              case EpisodeViewMode.grid:
                final cols = panelTier.pick(
                  compact: 2,
                  medium: 3,
                  expanded: 4,
                  large: 5,
                  ultraLarge: 6,
                );
                final pad = panelTier.pickOrFold(
                  compact: 10.0,
                  medium: 12.0,
                  large: 16.0,
                );
                final spacing = panelTier.pickOrFold(
                  compact: 8.0,
                  medium: 10.0,
                  large: 14.0,
                );
                final cellW =
                    (panelWidth - pad * 2 - spacing * (cols - 1)) / cols;
                final cellH = cellW * (10 / 16);
                final row = currentIndex ~/ cols;
                offset = pad + row * (cellH + spacing);
              case EpisodeViewMode.box:
                final boxSize = panelTier.pickOrFold(
                  compact: 48.0,
                  medium: 52.0,
                  large: 58.0,
                );
                final boxPad = panelTier.pickOrFold(
                  compact: 10.0,
                  medium: 12.0,
                  large: 16.0,
                );
                final boxSpacing = panelTier.pickOrFold(
                  compact: 6.0,
                  medium: 8.0,
                  large: 10.0,
                );
                final cols = (panelWidth / boxSize).floor().clamp(1, 50);
                final row = currentIndex ~/ cols;
                offset = boxPad + row * (boxSize + boxSpacing);
            }

            final targetOffset = offset.clamp(0.0, maxExt);
            final delta = (targetOffset - position.pixels).abs();

            if (delta > 200) {
              final preOffset = (targetOffset - 60.0).clamp(0.0, maxExt);
              position.jumpTo(preOffset);
              position.animateTo(
                targetOffset,
                duration: const Duration(milliseconds: 150),
                curve: Curves.easeOut,
              );
            } else if (delta > 0) {
              position.animateTo(
                targetOffset,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
              );
            }
          });
        }

        final fallbackThumbnailUrl = media?.banner ?? media?.cover;
        final isOffline = widget.localEpisodes != null;
        final downloadedNums = <double>{};
        if (!isOffline && media != null && media.type != MediaType.NOVEL) {
          final tasks =
              ref.watch(downloadTasksProvider).value ?? const <DownloadTask>[];
          downloadedNums.addAll(
            ref.watch(downloadedDiskEpisodesProvider(media)).value ?? const {},
          );
          downloadedNums.addAll(
            tasks
                .where(
                  (task) =>
                      task.status == DownloadStatus.completed &&
                      task.isManga == !mediaType.usesAnimeSources &&
                      task.mediaId == media.id.toString(),
                )
                .map((task) => task.episodeNumber),
          );
        }

        final isClassic =
            ref.watch(uiPrefsProvider.select((s) => s.settingsStyle)) ==
            SettingsStyle.classic;

        final coverColumns = panelTier.pick(
          compact: 1,
          medium: 1,
          expanded: 2,
          large: 2,
          ultraLarge: 3,
        );
        final gridColumns = panelTier.pick(
          compact: 2,
          medium: 3,
          expanded: 4,
          large: 5,
          ultraLarge: 6,
        );
        final boxSize = panelTier.pickOrFold(
          compact: 48.0,
          medium: 52.0,
          large: 58.0,
        );
        final boxPad = panelTier.pickOrFold(
          compact: 10.0,
          medium: 12.0,
          large: 16.0,
        );
        final boxSpacing = isClassic
            ? panelTier.pickOrFold(compact: 6.0, medium: 8.0, large: 10.0)
            : 3.0;
        final boxColumns =
            ((panelWidth - boxPad * 2 + boxSpacing) / (boxSize + boxSpacing))
                .floor()
                .clamp(1, 20);

        final activeColumns = switch (viewMode) {
          EpisodeViewMode.classic => 1,
          EpisodeViewMode.compact => 1,
          EpisodeViewMode.cover => coverColumns,
          EpisodeViewMode.grid => gridColumns,
          EpisodeViewMode.box => boxColumns,
        };

        Widget buildItem(BuildContext context, int i) {
          final ep = episodes[i];
          final borderRadius = AppCardGrid.radiusForIndex(
            index: i,
            itemCount: episodes.length,
            crossAxisCount: activeColumns,
            isClassic: isClassic,
            outerRadius: 20.0,
            innerRadius: 6.0,
            classicRadius: 12.0,
          );
          final isCurrent = isOffline
              ? widget.currentEpisodeId == ep.id
              : currentEpisodeNumber == ep.number;
          final isWatched =
              effectiveWatchedProgress >= ep.number ||
              historyWatchedSet.contains(ep.number);
          final isDownloaded =
              isOffline ||
              downloadedNums.any((n) => (n - ep.number).abs() < 0.01);
          final actions =
              widget.episodeActionsBuilder?.call(
                context,
                ep,
                isCurrent,
                isWatched,
              ) ??
              const [];

          switch (viewMode) {
            case EpisodeViewMode.classic:
              return EpisodeClassicTile(
                episode: ep,
                mediaType: mediaType,
                isCurrent: isCurrent,
                isWatched: isWatched,
                isDownloaded: isDownloaded,
                imageFadeDirection: widget.imageFadeDirection,
                imageFadeStops: widget.imageFadeStops,
                imageOpacity: widget.imageOpacity,
                imageBlurSigma: widget.imageBlurSigma,
                isFiller: ep.isFiller,
                fallbackThumbnailUrl: fallbackThumbnailUrl,
                actions: actions,
                onTap: () => onTap(ep),
              );
            case EpisodeViewMode.compact:
              return EpisodeCompactTile(
                episode: ep,
                mediaType: mediaType,
                isCurrent: isCurrent,
                isWatched: isWatched,
                isDownloaded: isDownloaded,
                isFiller: ep.isFiller,
                fallbackThumbnailUrl: fallbackThumbnailUrl,
                borderRadius: borderRadius,
                actions: actions,
                onTap: () => onTap(ep),
              );
            case EpisodeViewMode.cover:
              return EpisodeCoverTile(
                episode: ep,
                mediaType: mediaType,
                isCurrent: isCurrent,
                isWatched: isWatched,
                isDownloaded: isDownloaded,
                isFiller: ep.isFiller,
                fallbackThumbnailUrl: fallbackThumbnailUrl,
                borderRadius: borderRadius,
                actions: actions,
                onTap: () => onTap(ep),
              );
            case EpisodeViewMode.grid:
              return EpisodeGridTile(
                episode: ep,
                mediaType: mediaType,
                isCurrent: isCurrent,
                isWatched: isWatched,
                isDownloaded: isDownloaded,
                isFiller: ep.isFiller,
                fallbackThumbnailUrl: fallbackThumbnailUrl,
                borderRadius: borderRadius,
                actions: actions,
                onTap: () => onTap(ep),
              );
            case EpisodeViewMode.box:
              return EpisodeBoxTile(
                episode: ep,
                mediaType: mediaType,
                isCurrent: isCurrent,
                isFiller: ep.isFiller,
                isWatched: isWatched,
                isDownloaded: isDownloaded,
                fallbackThumbnailUrl: fallbackThumbnailUrl,
                borderRadius: borderRadius,
                onTap: () => onTap(ep),
              );
          }
        }

        switch (viewMode) {
          case EpisodeViewMode.classic:
            return ListView.builder(
              padding: EdgeInsets.only(bottom: 100),
              controller: widget.useScrollController ? _scrollController : null,
              itemCount: episodes.length,
              itemBuilder: buildItem,
            );

          case EpisodeViewMode.compact:
            return ListView.separated(
              controller: widget.useScrollController ? _scrollController : null,
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
              itemCount: episodes.length,
              separatorBuilder: (_, __) => SizedBox(height: isClassic ? 6 : 3),
              itemBuilder: buildItem,
            );

          case EpisodeViewMode.cover:
            final coverPad = panelTier.pickOrFold(
              compact: 10.0,
              medium: 12.0,
              large: 16.0,
            );
            final coverSpacing = isClassic
                ? panelTier.pickOrFold(compact: 8.0, medium: 10.0, large: 12.0)
                : 3.0;

            return GridView.builder(
              controller: widget.useScrollController ? _scrollController : null,
              padding: EdgeInsets.all(coverPad).copyWith(bottom: 100),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: coverColumns,
                crossAxisSpacing: coverSpacing,
                mainAxisSpacing: coverSpacing,
                mainAxisExtent: 94.0,
              ),
              itemCount: episodes.length,
              itemBuilder: buildItem,
            );

          case EpisodeViewMode.grid:
            final gridPad = panelTier.pickOrFold(
              compact: 10.0,
              medium: 12.0,
              large: 16.0,
            );
            final gridSpacing = isClassic
                ? panelTier.pickOrFold(compact: 8.0, medium: 10.0, large: 14.0)
                : 3.0;

            return GridView.builder(
              controller: widget.useScrollController ? _scrollController : null,
              padding: EdgeInsets.all(gridPad).copyWith(bottom: 100),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: gridColumns,
                crossAxisSpacing: gridSpacing,
                mainAxisSpacing: gridSpacing,
                childAspectRatio: 16 / 10,
              ),
              itemCount: episodes.length,
              itemBuilder: buildItem,
            );

          case EpisodeViewMode.box:
            return GridView.builder(
              controller: widget.useScrollController ? _scrollController : null,
              padding: EdgeInsets.all(boxPad).copyWith(bottom: 100),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: boxColumns,
                crossAxisSpacing: boxSpacing,
                mainAxisSpacing: boxSpacing,
                childAspectRatio: 1,
              ),
              itemCount: episodes.length,
              itemBuilder: buildItem,
            );
        }
      },
    );
  }
}

class _ViewModeToggle extends ConsumerWidget {
  final EpisodeViewMode current;
  final ValueChanged<EpisodeViewMode> onChanged;

  const _ViewModeToggle({required this.current, required this.onChanged});

  static IconData _iconForMode(EpisodeViewMode mode) => switch (mode) {
    EpisodeViewMode.classic => Icons.view_list_rounded,
    EpisodeViewMode.grid => Icons.grid_view_rounded,
    EpisodeViewMode.box => Icons.apps_rounded,
    EpisodeViewMode.compact => Icons.format_list_bulleted_rounded,
    EpisodeViewMode.cover => Icons.photo_library_rounded,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;

    return AppIconButton(
      icon: Icon(_iconForMode(current)),
      tooltip: 'View: ${current.displayName}',
      backgroundColor: cs.surfaceContainerHighest,
      foregroundColor: cs.primary,
      size: 34,
      radius: 999,
      onPressed: () {
        final values = EpisodeViewMode.values;
        final nextIndex = (values.indexOf(current) + 1) % values.length;
        onChanged(values[nextIndex]);
      },
    );
  }
}

class _BatchCompletionSheet extends ConsumerStatefulWidget {
  final UnifiedMedia media;
  final List<UnifiedEpisode> episodes;
  final Set<double> completed;
  final double trackedProgress;

  const _BatchCompletionSheet({
    required this.media,
    required this.episodes,
    required this.completed,
    required this.trackedProgress,
  });

  @override
  ConsumerState<_BatchCompletionSheet> createState() =>
      _BatchCompletionSheetState();
}

class _BatchCompletionSheetState extends ConsumerState<_BatchCompletionSheet> {
  final Set<UnifiedEpisode> _selected = {};

  bool _isCompleted(UnifiedEpisode episode) =>
      widget.completed.contains(episode.number) ||
      widget.trackedProgress >= episode.number;

  String _formatNumber(double number) =>
      number % 1 == 0 ? number.toInt().toString() : number.toString();

  void _apply(bool completed) {
    if (_selected.isEmpty) return;
    ref
        .read(syncEngineProvider)
        .markEpisodes(widget.media, _selected, completed: completed);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final style = ref.watch(settingsStyleProvider);
    final isClassic = !style.isExpressive;
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isAnime = widget.media.type.usesAnimeSources;
    final unitLabel = isAnime ? 'Episode' : 'Chapter';
    final doneLabel = isAnime ? context.t.discovery.watched : 'Read';
    final todoLabel = isAnime ? 'Unwatched' : 'Unread';
    final allSelected =
        widget.episodes.isNotEmpty && _selected.length == widget.episodes.length;
    final uncompleted = widget.episodes.where((ep) => !_isCompleted(ep)).toSet();
    final alreadyDone = widget.episodes.where(_isCompleted).toSet();

    final listView = ListView.separated(
      shrinkWrap: true,
      itemCount: widget.episodes.length,
      separatorBuilder: (_, _) =>
          isClassic ? const SizedBox.shrink() : const SizedBox(height: 3),
      itemBuilder: (_, index) {
        final episode = widget.episodes[index];
        final isSelected = _selected.contains(episode);
        final isDone = _isCompleted(episode);
        final epNum = _formatNumber(episode.number);
        final rawTitle = episode.title?.trim();
        final hasTitle = rawTitle != null && rawTitle.isNotEmpty;

        return AppCardScope(
          style: style,
          position: AppCardPosition.at(index, widget.episodes.length),
          child: SelectionCardTile(
            title: hasTitle ? rawTitle : '$unitLabel $epNum',
            subtitle: hasTitle ? '$unitLabel $epNum' : null,
            isSelected: isSelected,
            showDivider: isClassic && index < widget.episodes.length - 1,
            trailing: isDone
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      doneLabel,
                      style: textTheme.labelSmall?.copyWith(
                        color: cs.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : null,
            onTap: () => setState(() {
              if (isSelected) {
                _selected.remove(episode);
              } else {
                _selected.add(episode);
              }
            }),
          ),
        );
      },
    );

    return AppSheet(
      title: isAnime ? 'Mark episodes' : 'Mark chapters',
      subtitle: '${_selected.length} / ${widget.episodes.length} selected',
      footer: Row(
        children: [
          Expanded(
            child: AppButton(
              label: 'Mark incomplete',
              icon: Icons.remove_done_rounded,
              variant: AppButtonVariant.tonal,
              isExpanded: true,
              onPressed: _selected.isEmpty ? null : () => _apply(false),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AppButton(
              label: 'Mark complete',
              icon: Icons.done_all_rounded,
              isExpanded: true,
              onPressed: _selected.isEmpty ? null : () => _apply(true),
            ),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: AppGroup(
              children: [
                AppChip(
                  label: 'Select all',
                  selected: allSelected,
                  onSelected: (_) => setState(() {
                    if (allSelected) {
                      _selected.clear();
                    } else {
                      _selected
                        ..clear()
                        ..addAll(widget.episodes);
                    }
                  }),
                ),
                if (uncompleted.isNotEmpty)
                  AppChip(
                    label: todoLabel,
                    selected:
                        _selected.length == uncompleted.length &&
                        _selected.containsAll(uncompleted),
                    onSelected: (selected) => setState(() {
                      _selected.clear();
                      if (selected) _selected.addAll(uncompleted);
                    }),
                  ),
                if (alreadyDone.isNotEmpty)
                  AppChip(
                    label: doneLabel,
                    selected:
                        _selected.length == alreadyDone.length &&
                        _selected.containsAll(alreadyDone),
                    onSelected: (selected) => setState(() {
                      _selected.clear();
                      if (selected) _selected.addAll(alreadyDone);
                    }),
                  ),
                AppChip(
                  label: 'Clear',
                  icon: Icons.close_rounded,
                  enabled: _selected.isNotEmpty,
                  onTap: () => setState(_selected.clear),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: isClassic
                ? Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLow.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(GlobalUI.uiRoundness),
                      border: Border.all(
                        color: cs.outline.withValues(alpha: 0.15),
                        width: 1.0,
                      ),
                    ),
                    child: listView,
                  )
                : listView,
          ),
        ],
      ),
    );
  }
}
