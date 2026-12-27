
import 'dart:io';

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shonenx/core/router/app_navigator.dart';

import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/presentation/widgets/sheets/download_sheet.dart';
import 'package:shonenx/features/discovery/presentation/widgets/episodes_panel/episode_list_panel.dart';

import 'package:shonenx/features/discovery/presentation/widgets/sheets/manual_match_sheet.dart';
import 'package:shonenx/features/discovery/providers/matched_media_provider.dart';
import 'package:shonenx/features/discovery/providers/media_preference_provider.dart';
import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/features/downloads/services/download_metadata_store.dart';
import 'package:shonenx/features/history/providers/history_provider.dart';
import 'package:shonenx/features/tracking/providers/episode_tracking_provider.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/features/discovery/providers/episodes_provider.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_focus_hover.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/source_selector_list.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:shonenx/shared/widgets/staggered_fade_in.dart';
import 'package:shonenx/core/widgets/cloudflare_webview.dart';
import 'package:shonenx/source_engine/models/source_info.dart';
import 'package:shonenx/source_engine/utils/media_type_extensions.dart';
import 'package:shonenx/features/comments/presentation/widgets/comments_tab.dart';
import 'package:shonenx/features/tracking/providers/tracking_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

bool _isReadable(MediaType type) =>
    type == MediaType.MANGA || type == MediaType.NOVEL;

String _formatNumber(num value) =>
    value.toInt() == value ? value.toInt().toString() : value.toString();

class EpisodesTabWidget extends ConsumerStatefulWidget {
  const EpisodesTabWidget({super.key, required this.media});

  final UnifiedMedia media;

  @override
  ConsumerState<EpisodesTabWidget> createState() => _EpisodesTabWidgetState();
}

class _EpisodesTabWidgetState extends ConsumerState<EpisodesTabWidget>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  bool get _isReading => _isReadable(widget.media.type);

  String get _unitLabel => _isReading ? 'Chapter' : 'Episode';

  DownloadTask? _findCompletedDownload(UnifiedEpisode episode) {
    if (widget.media.type == MediaType.NOVEL) return null;
    final tasks = ref.read(downloadTasksProvider).value;
    if (tasks == null) return null;
    final mediaId = widget.media.id.toString();
    for (final t in tasks) {
      if (t.status == DownloadStatus.completed &&
          t.isManga == _isReading &&
          t.mediaId == mediaId &&
          (t.episodeNumber - episode.number).abs() < 0.01) {
        return t;
      }
    }
    return null;
  }

  Future<void> _onEpisodeTap(
    UnifiedEpisode episode,
    SourceInfo sourceInfo,
  ) async {
    if (widget.media.isUpcoming) return;
    final entries =
        ref.read(currentSessionHistoryProvider((key: trackingMediaKey(widget.media), mediaId: widget.media.storageKey))).value ?? [];
    final entry = entries
        .where(
          (e) =>
              e.itemNumber == episode.number &&
              (widget.media.type != MediaType.NOVEL ||
                  e.mediaType == MediaType.NOVEL.id),
        )
        .firstOrNull;

    if (_isReading) {
      final int startPosition;
      if (entry != null &&
          entry.progress > 0 &&
          entry.progress <= entry.total) {
        startPosition = entry.progress.toInt();
      } else {
        startPosition = 1;
      }

      context.pushReader(
        ReaderModeOnline(
          media: widget.media,
          episode: episode,
          sourceInfo: sourceInfo,
          startPosition: startPosition,
        ),
      );
      return;
    }

    final threshold = ref.read(trackingPrefsProvider).syncThreshold;
    final isFinished =
        entry != null &&
        entry.total > 0 &&
        entry.progress >= entry.total * threshold;

    final Duration? startPosition;
    if (entry != null && entry.progress > 0 && !isFinished) {
      startPosition = Duration(milliseconds: entry.progress.toInt());
    } else {
      startPosition = null;
    }

    final downloaded = _findCompletedDownload(episode);
    String? existingLocalPath =
        downloaded != null && File(downloaded.savePath).existsSync()
        ? downloaded.savePath
        : null;
    if (existingLocalPath == null) {
      final prefs = await ref.read(downloadPrefsProvider.future);
      existingLocalPath = await DownloadMetadataStore.findLocalEpisodeFile(
        rootPath: prefs.downloadPath,
        media: widget.media,
        episodeNumber: episode.number,
        season: episode.season,
      );
    }

    String? localFilePath;
    if (existingLocalPath != null) {
      final mode =
          ref.read(downloadPrefsProvider).value?.offlinePlaybackMode ??
          OfflinePlaybackMode.ask;
      switch (mode) {
        case OfflinePlaybackMode.preferLocal:
          localFilePath = existingLocalPath;
        case OfflinePlaybackMode.preferStream:
          localFilePath = null;
        case OfflinePlaybackMode.ask:
          final useLocal = await _askPlaybackSource(episode);
          if (!mounted || useLocal == null) return;
          localFilePath = useLocal ? existingLocalPath : null;
      }
    }

    if (!mounted) return;
    context.pushPlayer(
      PlayerModeOnline(
        media: widget.media,
        episode: episode,
        sourceInfo: sourceInfo,
        startPosition: startPosition,
        localFilePath: localFilePath,
      ),
    );
  }

  Future<bool?> _askPlaybackSource(UnifiedEpisode episode) {
    final epLabel = _formatNumber(episode.number);
    return AppSheet.show<bool>(
      context: context,
      title: 'Episode $epLabel is Downloaded',
      titleIcon: Icons.offline_pin_outlined,
      child: AppCardGroup(
        padding: EdgeInsets.zero,
        children: [
          AppCardSurface(
            onTap: () => Navigator.of(context).pop(true),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.download_done_rounded),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.t.discovery.playDownloaded),
                      Text(
                        context.t.discovery.saveBandwidthSwitchStreamAnytime,
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 20),
              ],
            ),
          ),
          AppCardSurface(
            onTap: () => Navigator.of(context).pop(false),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.wifi_rounded),
                SizedBox(width: 14),
                Expanded(child: Text(context.t.discovery.streamOnline)),
                Icon(Icons.chevron_right_rounded, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openDiscussion(BuildContext sheetContext, UnifiedEpisode episode) {
    final epNum = episode.number.toInt();
    AppSheet.show(
      context: sheetContext,
      title: '$_unitLabel $epNum Discussion',
      contentPadding: EdgeInsets.zero,
      child: SizedBox(
        height: MediaQuery.sizeOf(sheetContext).height * 0.78,
        child: CommentsTabWidget(
          media: widget.media,
          initialEpisodeNumber: epNum,
        ),
      ),
    );
  }

  void _openEpisodeMenu(
    BuildContext sheetContext,
    UnifiedEpisode episode,
    List<SourceInfo> sources,
  ) {
    AppSheet.show(
      context: sheetContext,
      title: '$_unitLabel ${_formatNumber(episode.number)}',
      child: AppCardGroup(
        padding: EdgeInsets.zero,
        children: [
          AppCardSurface(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: () {
              sheetContext.pop();
              _openDiscussion(sheetContext, episode);
            },
            child: Row(
              children: [
                Icon(Icons.forum_rounded),
                SizedBox(width: 14),
                Expanded(child: Text(context.t.details.discussion)),
                Icon(Icons.chevron_right_rounded, size: 20),
              ],
            ),
          ),
          if (!_isReading)
            AppCardSurface(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              onTap: () {
                sheetContext.pop();
                DownloadSheet.show(
                  context,
                  episode,
                  ref
                          .read(
                            mediaPreferenceProvider(
                              MediaArgs.fromMedia(widget.media),
                            ),
                          )
                          .value
                          ?.sourceInfo ??
                      sources.first,
                  widget.media,
                );
              },
              child: Row(
                children: [
                  Icon(Icons.tune_rounded),
                  SizedBox(width: 14),
                  Expanded(child: Text(context.t.discovery.streamDownload)),
                  Icon(Icons.chevron_right_rounded, size: 20),
                ],
              ),
            ),
          if (widget.media.type == MediaType.MANGA)
            AppCardSurface(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              onTap: () {
                sheetContext.pop();
                final sourceInfo =
                    ref
                        .read(
                          mediaPreferenceProvider(
                            MediaArgs.fromMedia(widget.media),
                          ),
                        )
                        .value
                        ?.sourceInfo ??
                    sources.first;
                ref
                    .read(downloadManagerProvider.notifier)
                    .enqueueMangaChapter(
                      media: widget.media,
                      chapter: episode,
                      sourceInfo: sourceInfo,
                    );
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Queued $_unitLabel ${_formatNumber(episode.number)} for download',
                      ),
                    ),
                  );
                }
              },
              child: Row(
                children: [
                  Icon(Icons.download_rounded),
                  SizedBox(width: 14),
                  Expanded(child: Text(context.t.downloads.downloadChapter)),
                  Icon(Icons.chevron_right_rounded, size: 20),
                ],
              ),
            ),
          if (_findCompletedDownload(episode) case final downloadedTask?)
            AppCardSurface(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              onTap: () {
                sheetContext.pop();
                _confirmDeleteDownload(context, episode, downloadedTask);
              },
              child: Row(
                children: [
                  Icon(
                    Icons.delete_outline_rounded,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      context.t.downloads.deleteDownload,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 20),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteDownload(
    BuildContext context,
    UnifiedEpisode episode,
    DownloadTask task,
  ) async {
    final epLabel = _formatNumber(episode.number);
    final confirmed = await AppSheet.show<bool>(
      context: context,
      title: 'Delete $_unitLabel $epLabel?',
      titleIcon: Icons.delete_outline_rounded,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.t.discovery.removeDownloadedFileDevice,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: context.t.common.cancel,
                  variant: AppButtonVariant.tonal,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: context.t.common.delete,
                  variant: AppButtonVariant.destructive,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final file = File(task.savePath);
      if (await file.exists()) {
        await file.delete();
      } else {
        final dir = Directory(task.savePath);
        if (await dir.exists()) await dir.delete(recursive: true);
      }
    } catch (_) {}

    await ref.read(downloadManagerProvider.notifier).cancelDownload(task.id);
    if (mounted) {
      ScaffoldMessenger.of(this.context).showSnackBar(
        SnackBar(content: Text('Deleted $_unitLabel $epLabel download')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (widget.media.isUpcoming) {
      return AppEmptyState(
        icon: Icons.schedule_rounded,
        title: context.t.details.notReleased,
        subtitle: _isReading
            ? 'Chapters will be available after this title is released.'
            : 'Episodes will be available after this title is released.',
      );
    }
    final cs = Theme.of(context).colorScheme;
    final sourcesAsync = ref.watch(widget.media.type.playbackSourcesProvider);

    if (sourcesAsync.isLoading) {
      return const Center(
        child: AppProgressIndicator(type: AppProgressType.circular),
      );
    }

    final sources = sourcesAsync.value ?? [];

    if (sources.isEmpty) {
      return _NoExtensionsPlaceholder(mediaType: widget.media.type);
    }

    return Column(
      children: [
        if (!sources.any((source) =>
            source.id == widget.media.sourceId &&
            (widget.media.detailsRef?.engineId == null ||
                source.engineId == widget.media.detailsRef?.engineId))) ...[
          StaggeredFadeIn(
            index: 0,
            child: _EpisodesHeader(media: widget.media),
          ),
          Container(
            width: double.maxFinite,
            height: 1,
            color: cs.surfaceContainerHighest,
          ),
        ],
        Expanded(
          child: EpisodeListPanel(
            media: widget.media,
            useScrollController: false,
            showWebsiteAction: false,
            onEpisodeTap: _onEpisodeTap,
            episodeActionsBuilder:
                (episodeActionsContext, episode, isCurrent, isWatched) {
                  return [
                    AppIconButton(
                      size: 32,
                      radius: 999,
                      tooltip: context.t.details.discussion,
                      onPressed: () =>
                          _openDiscussion(episodeActionsContext, episode),
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 18,
                      ),
                    ),
                    AppIconButton(
                      size: 32,
                      radius: 999,
                      tooltip: context.t.common.more,
                      onPressed: () => _openEpisodeMenu(
                        episodeActionsContext,
                        episode,
                        sources,
                      ),
                      icon: const Icon(Icons.more_horiz_rounded),
                    ),
                  ];
                },
          ),
        ),
      ],
    );
  }
}

class _EpisodesHeader extends ConsumerWidget {
  final UnifiedMedia media;

  const _EpisodesHeader({required this.media});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final title = media.title.getPreferedTitle;

    final availableSources =
        ref.watch(media.type.playbackSourcesProvider).value ?? [];

    if (availableSources.isEmpty) return const SizedBox.shrink();

    final matchArgs = MediaArgs.fromMedia(media);
    final sourceState = ref.watch(mediaPreferenceProvider(matchArgs)).value;
    final matchedMediaState = ref.watch(matchedMediaProvider(matchArgs));

    final activeSourceInfo =
        sourceState?.sourceInfo ?? matchedMediaState.value?.sourceInfo;
    final direct = matchedMediaState.value?.matchedMedia?.id.startsWith('direct:') == true &&
        activeSourceInfo?.directById == true;
    final sourceName = direct ? 'All addons' : activeSourceInfo?.name ?? 'Unknown';

    final isMatchingNewSource =
        sourceState != null &&
        matchedMediaState.value != null &&
        matchedMediaState.value!.sourceInfo != sourceState.sourceInfo;

    final bool hasError =
        matchedMediaState.hasError && !matchedMediaState.isLoading;
    final String matchedTitle;

    if (hasError) {
      matchedTitle = 'Failed to match';
    } else if (matchedMediaState.isLoading ||
        isMatchingNewSource ||
        (matchedMediaState.value?.isLoading ?? false)) {
      matchedTitle = 'Searching...';
    } else {
      matchedTitle =
          matchedMediaState.value?.matchedMedia?.title ?? 'No match found';
    }

    final String? sourceIconUrl = direct ? null : activeSourceInfo?.iconUrl;

    Widget fallbackIcon(IconData icon, Color color) =>
        Icon(icon, size: 18, color: color);

    final iconWidget = Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: hasError ? cs.errorContainer : cs.secondaryContainer,
      ),
      clipBehavior: Clip.antiAlias,
      child: hasError
          ? fallbackIcon(Icons.error_outline_rounded, cs.onErrorContainer)
          : (sourceIconUrl != null && sourceIconUrl.isNotEmpty)
          ? SmartImage(
              imageUrl: sourceIconUrl,
              fit: BoxFit.cover,
              errorWidget: (context, url, error) => fallbackIcon(
                Icons.auto_awesome_rounded,
                cs.onSecondaryContainer,
              ),
            )
          : fallbackIcon(Icons.auto_awesome_rounded, cs.onSecondaryContainer),
    );

    final titleWidget = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: hasError ? 'Error' : direct ? 'All addons' : 'Matched',
                style: TextStyle(
                  color: hasError ? cs.error : cs.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (!direct) TextSpan(
                text: ' on $sourceName',
                style: TextStyle(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelMedium,
        ),
        if (!direct) Text(
          matchedTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: hasError ? cs.error : null,
          ),
        ),
      ],
    );

    final buttonsWidget = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _HeaderButton(
          icon: Icons.swap_horiz_rounded,
          label: 'Source',
          onTap: () =>
              _showSourceSelector(context, ref, media, sourceState?.sourceInfo),
        ),
        const SizedBox(width: 8),
        if (!direct && activeSourceInfo?.baseUrl?.isNotEmpty == true) ...[
          _HeaderButton(
            icon: Icons.security_rounded,
            label: 'CF Bypass',
            onTap: () =>
                CloudflareWebView.open(context, activeSourceInfo!.baseUrl!),
          ),
          const SizedBox(width: 8),
        ],
        if (!direct) _HeaderButton(
          icon: Icons.help_outline_rounded,
          label: 'Fix',
          onTap: () {
            AppSheet.showContent(
              context: context,
              useRootNavigator: false,
              builder: (_) => ManualMatchSheet(
                mediaTitle: title,
                type: media.type,
                matchArgs: matchArgs,
              ),
            );
          },
        ),
      ],
    );

    return Padding(
      padding: AppPageInsets.sides.copyWith(top: 10, bottom: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 600) {
            return Row(
              children: [
                iconWidget,
                const SizedBox(width: 12),
                Expanded(child: titleWidget),
                const SizedBox(width: 16),
                buttonsWidget,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  iconWidget,
                  const SizedBox(width: 12),
                  Expanded(child: titleWidget),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: buttonsWidget,
              ),
            ],
          );
        },
      ),
    );
  }

  void _showSourceSelector(
    BuildContext context,
    WidgetRef ref,
    UnifiedMedia media,
    SourceInfo? currentSource,
  ) {
    final availableSources =
        ref.read(media.type.playbackSourcesProvider).value ?? [];

    AppSheet.show(
      context: context,
      title: context.t.source.selectSource,
      child: SourceSelectorList(
        availableSources: availableSources,
        aggregateDirectSources: (media.type == MediaType.MOVIE || media.type == MediaType.TV) &&
            (media.externalIds.get('imdb') != null || media.externalIds.tmdb != null),
        currentSource: currentSource,
        mediaType: media.type,
        onSourceSelected: (sheetContext, source) {
          final matchArgs = MediaArgs.fromMedia(media);
          ref
              .read(mediaPreferenceProvider(matchArgs).notifier)
              .updateSource(source);
          Navigator.pop(sheetContext);
        },
        onSettingsClosed: () {
          if (media.sourceId != null) {
            ref.invalidate(
              sourceEpisodesProvider((
                providerId: media.id,
                sourceId: media.sourceId!,
                sourceType: null,
                type: media.type,
              )),
            );
          }
        },
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _HeaderButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppFocusHover(
      onTap: onTap,
      scaleFactor: 1.05,
      builder: (context, isFocused, isHovered) {
        final active = isFocused || isHovered;
        final foreground = active ? cs.onPrimary : cs.onSurfaceVariant;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: ShapeDecoration(
            color: active ? cs.primary : cs.surfaceContainerHighest,
            shape: const StadiumBorder(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 6),
              Text(
                label,
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: foreground,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NoExtensionsPlaceholder extends StatelessWidget {
  final MediaType mediaType;
  const _NoExtensionsPlaceholder({required this.mediaType});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: cs.primaryContainer,
              ),
              child: Icon(
                Icons.extension_off_rounded,
                size: 30,
                color: cs.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              context.t.extensions.noInstalled,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isReadable(mediaType)
                  ? 'Install an extension to start reading chapters.'
                  : 'Install an extension to start streaming episodes.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            AppButton(
              onPressed: () => context.pushSettingsExtensions(),
              icon: Icons.extension_rounded,
              label: context.t.discovery.getExtensions,
              variant: AppButtonVariant.primary,
              size: AppButtonSize.medium,
            ),
          ],
        ),
      ),
    );
  }
}
