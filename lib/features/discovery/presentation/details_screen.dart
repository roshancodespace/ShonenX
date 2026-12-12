import 'package:collection/collection.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shonenx/core/utils/media_share_helper.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';
import 'package:shonenx/features/history/providers/continue_history_resolver.dart';
import 'package:shonenx/features/history/providers/history_provider.dart';

import 'package:shonenx/core/localization/l10n_extension.dart';
import 'package:shonenx/core/router/app_navigator.dart';
import 'package:shonenx/features/tracking/providers/tracker_auth_provider.dart';
import 'package:shonenx/features/comments/presentation/widgets/comments_tab.dart';
import 'package:shonenx/features/discovery/presentation/widgets/tabs/about_tab.dart';
import 'package:shonenx/features/discovery/presentation/widgets/tabs/episodes_tab.dart';
import 'package:shonenx/features/discord/providers/discord_rpc_provider.dart';
import 'package:shonenx/features/discovery/providers/details_provider.dart';
import 'package:shonenx/features/downloads/domain/models/download_task.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/features/player/domain/player_mode.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/features/tracking/domain/isar_tracker_link.dart';
import 'package:shonenx/features/tracking/domain/models/tracked_list_item.dart';
import 'package:shonenx/features/tracking/domain/models/tracker_type.dart';
import 'package:shonenx/features/tracking/engine/remote_tracker.dart';
import 'package:shonenx/features/tracking/engine/tracking_service.dart';
import 'package:shonenx/features/tracking/presentation/widgets/edit_tracker_sheet.dart';
import 'package:shonenx/features/tracking/presentation/widgets/tracker_manager_sheet.dart';
import 'package:shonenx/features/tracking/providers/media_tracking_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_link_provider.dart';
import 'package:shonenx/features/tracking/providers/tracker_registry.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/theme_prefs_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/features/tv_mode/presentation/screens/tv_details_screen.dart';
import 'package:shonenx/shared/widgets/app_bottom_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_split_button.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

class DetailsScreen extends ConsumerStatefulWidget {
  final String tag;
  final MediaType mediaType;
  final UnifiedMedia media;
  final int initialTabIndex;
  final Object? autoPlayMode;
  final VoidCallback? onChangeMediaType;

  const DetailsScreen({
    super.key,
    required this.tag,
    required this.mediaType,
    required this.media,
    this.initialTabIndex = 0,
    this.autoPlayMode,
    this.onChangeMediaType,
  });

  @override
  ConsumerState<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends ConsumerState<DetailsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final FocusNode _keyboardFocusNode;
  late final DiscordRpcNotifier _rpcNotifier;
  late final ProviderContainer _container;
  bool _isResolvingContinue = false;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    _rpcNotifier = ref.read(discordRpcProvider.notifier);
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 1),
    );
    _keyboardFocusNode = FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _rpcNotifier.updateMediaPresence(widget.media);
      autoLinkTrackers(ref: ref, media: widget.media, isMounted: () => mounted);
      if (!mounted) return;
      if (widget.autoPlayMode is PlayerMode) {
        context.pushPlayer(widget.autoPlayMode as PlayerMode);
      } else if (widget.autoPlayMode is ReaderModeOnline) {
        context.pushReader(widget.autoPlayMode as ReaderModeOnline);
      }
    });
  }

  @override
  void dispose() {
    cleanupUnusedTrackerLinks(container: _container, media: widget.media);
    _tabController.dispose();
    _keyboardFocusNode.dispose();
    _rpcNotifier.updateBrowsingPresence();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onChangeMediaType = widget.onChangeMediaType;
    final mediaTypeAction = onChangeMediaType == null
        ? null
        : AppChip(
            label: widget.mediaType.displayName,
            icon: Icons.edit_outlined,
            tooltip: 'Change media type',
            onTap: onChangeMediaType,
          );
    final useNewUi = ref.watch(uiPrefsProvider.select((p) => p.useNewUi));
    if (useNewUi) {
      return TvDetailsScreen(
        media: widget.media,
        tag: widget.tag,
        mediaTypeAction: mediaTypeAction,
      );
    }

    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final detailsArgs = DetailsArgs(
      widget.media.id,
      widget.mediaType,
      sourceId: widget.media.sourceId,
      trackerId: widget.media.providerId,
    );

    final detailsState = ref.watch(detailsProvider(detailsArgs));

    ref.listen(detailsProvider(detailsArgs), (prev, next) {
      if (next.value != null) {
        final mergedMedia = next.value!.merge(widget.media);
        _rpcNotifier.updateMediaPresence(mergedMedia);
      }
    });

    final uiRoundness = ref.watch(
      themePrefsProvider.select((s) => s.uiRoundness),
    );

    final displayMedia =
        detailsState.value?.merge(widget.media) ?? widget.media;

    final historyList = ref
        .watch(historyForMediaProvider(displayMedia.id))
        .asData
        ?.value;
    final HistoryEntry? continueEntry = historyList?.firstOrNull;
    final isManga =
        displayMedia.type == MediaType.MANGA ||
        displayMedia.type == MediaType.NOVEL;

    return AppScaffold(
      body: Stack(
        children: [
          NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverAppBar(
                backgroundColor: Colors.transparent,
                automaticallyImplyLeading: false,
                expandedHeight: 350.0,
                leading: AppIconButton(
                  icon: const Icon(Icons.arrow_back_ios_new),
                  onPressed: () => context.pop(),
                ),
                actions: [
                  const _DownloadAppBarButton(),
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: AppActionButtonGroup(
                      height: 36,
                      backgroundColor: theme.colorScheme.secondaryContainer
                          .withValues(alpha: 0.9),
                      foregroundColor: theme.colorScheme.onSecondaryContainer,
                      items: [
                        AppActionItem(
                          icon: Icons.share_rounded,
                          tooltip: 'Share',
                          onTap: () => shareMedia(
                            displayMedia,
                            mediaType: widget.mediaType,
                          ),
                        ),
                        AppActionItem(
                          icon: Icons.comment_outlined,
                          tooltip: 'Comments',
                          onTap: () =>
                              _showCommentsSheet(context, displayMedia),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: _TrackerAppBarButton(
                      media: displayMedia,
                      uiRoundness: uiRoundness,
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: EdgeInsets.zero,
                  background: Stack(
                    children: [
                      Positioned.fill(
                        child: ShaderMask(
                          shaderCallback: (Rect bounds) {
                            return LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white,
                                Colors.white,
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.3, 1.0],
                            ).createShader(bounds);
                          },
                          blendMode: BlendMode.dstIn,
                          child: SmartImage(
                            imageUrl:
                                displayMedia.banner ?? displayMedia.cover ?? '',
                            fit: BoxFit.cover,
                            placeholder: (_, __) => const Center(
                              child: AppProgressIndicator(
                                type: AppProgressType.circular,
                              ),
                            ),
                            errorWidget: (_, __, ___) =>
                                const Center(child: Icon(Icons.error)),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                          alignment: Alignment.bottomLeft,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              SizedBox(
                                width: 112,
                                child: AspectRatio(
                                  aspectRatio: 2 / 3,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      uiRoundness,
                                    ),
                                    child: Hero(
                                      tag: widget.tag,
                                      child: SmartImage(
                                        imageUrl:
                                            widget.media.cover ??
                                            displayMedia.cover ??
                                            '',
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) =>
                                            Container(
                                              color: colorScheme
                                                  .surfaceContainerHighest,
                                            ),
                                        errorWidget: (_, __, ___) =>
                                            const Icon(Icons.error),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if ((displayMedia.format != null &&
                                            displayMedia.format!.isNotEmpty) ||
                                        (displayMedia.status != null &&
                                            displayMedia
                                                .status!
                                                .isNotEmpty)) ...[
                                      Row(
                                        children: [
                                          if (displayMedia.status != null &&
                                              displayMedia.status!.isNotEmpty)
                                            Container(
                                              width: 6,
                                              height: 6,
                                              margin: const EdgeInsets.only(
                                                right: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color:
                                                    displayMedia.status!
                                                            .toLowerCase() ==
                                                        'releasing'
                                                    ? Colors.greenAccent
                                                    : colorScheme.primary,
                                              ),
                                            ),
                                          Expanded(
                                            child: Text(
                                              [
                                                if (displayMedia.format !=
                                                        null &&
                                                    displayMedia
                                                        .format!
                                                        .isNotEmpty)
                                                  displayMedia.format!
                                                      .toUpperCase(),
                                                if (displayMedia.status !=
                                                        null &&
                                                    displayMedia
                                                        .status!
                                                        .isNotEmpty)
                                                  displayMedia.status!
                                                      .toUpperCase()
                                                      .replaceAll('_', ' '),
                                              ].join(' · '),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.labelSmall
                                                  ?.copyWith(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w800,
                                                    letterSpacing: 1.1,
                                                    color: colorScheme.onSurface
                                                        .withValues(
                                                          alpha: 0.85,
                                                        ),
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 5),
                                    ],
                                    Text(
                                      displayMedia.title.getPreferedTitle,
                                      style: textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.4,
                                        height: 1.12,
                                      ),
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (displayMedia.title.native != null ||
                                        displayMedia.title.romaji != null) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        displayMedia.title.native ??
                                            displayMedia.title.romaji ??
                                            '',
                                        style: textTheme.bodySmall?.copyWith(
                                          color: colorScheme.onSurface
                                              .withValues(alpha: 0.78),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 12,
                                      runSpacing: 6,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        if (mediaTypeAction != null)
                                          mediaTypeAction,
                                        if (displayMedia.score != null &&
                                            displayMedia.score! > 0)
                                          _HeaderMetaItem(
                                            icon: Icons.star_rounded,
                                            label: displayMedia.score!
                                                .toStringAsFixed(1),
                                            highlight: true,
                                          ),
                                        _HeaderMetaItem(
                                          icon:
                                              displayMedia.type ==
                                                  MediaType.MANGA
                                              ? Icons.menu_book_rounded
                                              : Icons.video_library_rounded,
                                          label:
                                              displayMedia.type ==
                                                  MediaType.MANGA
                                              ? '${displayMedia.chapters ?? '?'} chs'
                                              : '${displayMedia.episodes ?? '?'} eps',
                                        ),
                                        if (displayMedia.season != null &&
                                            displayMedia.season!.isNotEmpty)
                                          _HeaderMetaItem(
                                            icon: Icons.calendar_today_rounded,
                                            label: displayMedia.season!,
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            body: TabBarView(
              controller: _tabController,
              children: [
                AboutTabWidget(
                  media: displayMedia,
                  onEpisodesTabRequested: () => _tabController.animateTo(1),
                  uiRoundness: uiRoundness,
                ),
                EpisodesTabWidget(media: displayMedia),
              ],
            ),
          ),
          if (continueEntry != null)
            Positioned(
              right: 16,
              bottom: 16,
              child: _ContinueSplitButton(
                entry: continueEntry,
                isManga: isManga,
                isLoading: _isResolvingContinue,
                onContinue: () async {
                  setState(() => _isResolvingContinue = true);
                  try {
                    final mode = await ref
                        .read(continueHistoryResolverProvider)
                        .resolve(continueEntry);
                    if (!context.mounted) return;
                    if (mode is PlayerMode) {
                      context.pushPlayer(mode);
                    } else if (mode is ReaderMode) {
                      context.pushReader(mode);
                    }
                  } finally {
                    if (mounted) {
                      setState(() => _isResolvingContinue = false);
                    }
                  }
                },
                onStartFromBeginning: () async {
                  setState(() => _isResolvingContinue = true);
                  try {
                    final mode = await ref
                        .read(continueHistoryResolverProvider)
                        .resolve(continueEntry);
                    if (!context.mounted) return;
                    if (mode is PlayerModeOnline) {
                      context.pushPlayer(
                        PlayerModeOnline(
                          media: mode.media,
                          sourceInfo: mode.sourceInfo,
                          episode: mode.episode,
                          localFilePath: mode.localFilePath,
                          startPosition: Duration.zero,
                        ),
                      );
                    } else if (mode is PlayerMode) {
                      context.pushPlayer(mode);
                    } else if (mode is ReaderMode) {
                      context.pushReader(mode);
                    }
                  } finally {
                    if (mounted) {
                      setState(() => _isResolvingContinue = false);
                    }
                  }
                },
                onGoToEpisodes: () => _tabController.animateTo(1),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: KeyboardListener(
          focusNode: _keyboardFocusNode,
          autofocus: true,
          onKeyEvent: (event) {
            if (event is! KeyDownEvent) {
              return;
            }

            switch (event.logicalKey) {
              case LogicalKeyboardKey.digit1:
                _tabController.animateTo(0);
                break;
              case LogicalKeyboardKey.digit2:
                _tabController.animateTo(1);
                break;
              case LogicalKeyboardKey.digit3:
                _showCommentsSheet(context, displayMedia);
                break;
            }
          },
          child: TabBar(
            dividerHeight: 0,
            controller: _tabController,
            dividerColor: Colors.transparent,
            indicatorSize: TabBarIndicatorSize.tab,
            textScaler: const TextScaler.linear(1.15),
            tabs: [
              Tab(text: context.l10n.detailsAbout),
              Tab(
                text: widget.mediaType == MediaType.MANGA
                    ? context.l10n.detailsChapters
                    : context.l10n.detailsEpisodes,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrackerAppBarButton extends ConsumerWidget {
  final UnifiedMedia media;
  final double uiRoundness;

  const _TrackerAppBarButton({required this.media, required this.uiRoundness});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final activeTrackers = ref.watch(activeTrackersProvider(media.type));

    if (activeTrackers.isEmpty) return const SizedBox.shrink();

    final trackerLinksAsync = ref.watch(trackerLinkProvider(media.id));
    final tracker = ref.watch(primaryTrackerProvider);

    final trackingState = ref.watch(
      mediaTrackingProvider(TrackingQuery(tracker.type, media)),
    );

    return _buildUI(
      context,
      ref,
      theme,
      tracker,
      trackingState,
      trackerLinksAsync,
      uiRoundness,
    );
  }

  Widget _buildUI(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    TrackingService tracker,
    AsyncValue<TrackedListItem?> trackingState,
    AsyncValue<Map<TrackerType, TrackerMapping>> trackerLinksAsync,
    double uiRoundness,
  ) {
    return trackingState.when(
      loading: () => _buildButton(
        theme,
        label: context.l10n.commonLoading,
        icon: Icons.hourglass_empty,
        isEnabled: false,
        uiRoundness: uiRoundness,
      ),
      error: (err, stack) => _buildButton(
        theme,
        label: context.l10n.detailsSyncError,
        icon: Icons.sync_problem,
        onPressed: () => _openManager(context),
        uiRoundness: uiRoundness,
      ),
      data: (listItem) {
        final links = trackerLinksAsync.value ?? {};
        final isTrackerLinked = tracker.type == TrackerType.local
            ? true
            : links.containsKey(tracker.type);
        final isAuthenticated = tracker.type.isAuthenticated(ref);

        String label = context.l10n.detailsAddTracker;
        IconData icon = Icons.add;

        if (!isAuthenticated) {
          label = 'Login to ${tracker.type.displayName}';
          icon = Icons.login;
        } else if (isTrackerLinked || tracker.type == TrackerType.local) {
          if (listItem != null) {
            label =
                '${media.type == MediaType.MANGA ? "Ch" : "Ep"} ${listItem.progress.toInt()} • ${listItem.status.getLocalizedLabelForMedia(context, media.type)}';
            icon = Icons.bookmark_added;
          } else {
            label = 'Add to ${tracker.type.displayName}';
            icon = Icons.add_to_photos;
          }
        } else if (links.isNotEmpty) {
          label = context.l10n.detailsManageTrackers;
          icon = Icons.bookmarks;
        }

        return _buildButton(
          theme,
          label: label,
          icon: icon,
          onPressed: () {
            if (tracker is RemoteTracker && !isAuthenticated) {
              ref.read(authTokensProvider.notifier).login(tracker);
              return;
            }
            _openManager(context);
          },
          onLongPress: (isTrackerLinked && listItem != null)
              ? () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  builder: (_) => EditTrackerSheet(
                    media: media,
                    initialItem: listItem,
                    tracker: tracker,
                  ),
                )
              : null,
          uiRoundness: uiRoundness,
        );
      },
    );
  }

  Widget _buildButton(
    ThemeData theme, {
    required String label,
    required IconData icon,
    required double uiRoundness,
    bool isEnabled = true,
    VoidCallback? onPressed,
    VoidCallback? onLongPress,
  }) {
    return AppButton(
      label: label,
      icon: icon,
      size: AppButtonSize.small,
      variant: AppButtonVariant.primary,
      borderRadius: 20,
      onPressed: isEnabled ? onPressed : null,
      onLongPress: isEnabled ? onLongPress : null,
    );
  }

  void _openManager(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => TrackerManagerSheet(media: media),
    );
  }
}

class _DownloadAppBarButton extends ConsumerWidget {
  const _DownloadAppBarButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(downloadTasksProvider);
    final activeTasks =
        tasksAsync.value
            ?.where(
              (t) =>
                  t.status == DownloadStatus.downloading ||
                  t.status == DownloadStatus.pending,
            )
            .toList() ??
        [];
    final activeCount = activeTasks.length;

    if (activeCount == 0) return const SizedBox.shrink();

    double? averageProgress;
    double totalProgress = 0.0;
    int validCount = 0;
    for (final t in activeTasks) {
      if (t.progress >= 0.0) {
        totalProgress += t.progress;
        validCount++;
      }
    }
    averageProgress = validCount > 0 ? totalProgress / validCount : null;

    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Badge(
        isLabelVisible: activeCount > 0,
        label: Text(activeCount.toString()),
        offset: const Offset(2, -2),
        child: AppIconButton(
          onPressed: () => context.goDownloads(),
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimaryContainer,
          icon: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 22,
                height: 22,
                child: AppProgressIndicator(
                  type: AppProgressType.circular,
                  value: averageProgress,
                  strokeWidth: 2.0,
                  trackColor: colorScheme.primaryContainer.withValues(
                    alpha: 0.12,
                  ),
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const Icon(Icons.download_rounded, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

void _showCommentsSheet(BuildContext context, UnifiedMedia media) {
  AppBottomSheet.show(
    context: context,
    title: context.l10n.detailsDiscussion,
    contentPadding: EdgeInsets.zero,
    child: SizedBox(
      height: MediaQuery.of(context).size.height * 0.78,
      child: CommentsTabWidget(media: media),
    ),
  );
}

class _HeaderMetaItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlight;

  const _HeaderMetaItem({
    required this.icon,
    required this.label,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = highlight ? cs.primary : cs.onSurface.withValues(alpha: 0.88);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: fg),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: fg,
            fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ContinueSplitButton extends StatelessWidget {
  final HistoryEntry entry;
  final bool isManga;
  final bool isLoading;
  final VoidCallback onContinue;
  final VoidCallback onStartFromBeginning;
  final VoidCallback onGoToEpisodes;

  const _ContinueSplitButton({
    required this.entry,
    required this.isManga,
    required this.isLoading,
    required this.onContinue,
    required this.onStartFromBeginning,
    required this.onGoToEpisodes,
  });

  String _formattedNumber() {
    final num = entry.itemNumber;
    return num % 1 == 0 ? num.toInt().toString() : num.toString();
  }

  String _formatPosition(int ms) {
    final d = Duration(milliseconds: ms);
    final h = d.inHours;
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final numStr = _formattedNumber();
    final label = isManga ? 'Continue Ch $numStr' : 'Continue Ep $numStr';
    final posMs = entry.progress;

    return AppSplitButton<String>(
      label: label,
      icon: isManga ? Icons.menu_book_rounded : Icons.play_arrow_rounded,
      isLoading: isLoading,
      size: AppButtonSize.small,
      variant: AppButtonVariant.primary,
      leadingTooltip: (!isManga && posMs > 0)
          ? 'Resume at ${_formatPosition(posMs)}'
          : label,
      onPressed: onContinue,
      items: [
        AppSplitButtonItem(
          value: 'resume',
          group: 'playback',
          label: label,
          trailingText: (!isManga && posMs > 0) ? _formatPosition(posMs) : null,
          icon: isManga ? Icons.menu_book_rounded : Icons.play_arrow_rounded,
        ),
        if (!isManga)
          AppSplitButtonItem(
            value: 'restart',
            group: 'playback',
            label: 'Watch Ep $numStr from start',
            icon: Icons.replay_rounded,
          ),
        AppSplitButtonItem(
          value: 'list',
          group: 'browse',
          label: isManga ? 'All Chapters' : 'All Episodes',
          icon: Icons.list_rounded,
        ),
      ],
      onSelected: (value) {
        switch (value) {
          case 'resume':
            onContinue();
          case 'restart':
            onStartFromBeginning();
          case 'list':
            onGoToEpisodes();
        }
      },
    );
  }
}
