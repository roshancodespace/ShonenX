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
import 'package:shonenx/features/tracking/providers/episode_tracking_provider.dart';

import 'package:shonenx/i18n/generated/translations.g.dart';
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
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/features/tv_mode/presentation/screens/tv_details_screen.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_split_button.dart';
import 'package:shonenx/shared/widgets/app_scaffold.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_page_insets.dart';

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
  late final ScrollController _scrollController;
  late final DiscordRpcNotifier _rpcNotifier;

  bool _isResolvingContinue = false;
  bool _showScrollToTop = false;
  double _collapseThreshold = 200;

  @override
  void initState() {
    super.initState();

    _rpcNotifier = ref.read(discordRpcProvider.notifier);
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 1),
    );
    _keyboardFocusNode = FocusNode();
    _scrollController = ScrollController()..addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      _rpcNotifier.updateMediaPresence(widget.media);
      autoLinkTrackers(ref: ref, media: widget.media, isMounted: () => mounted);
      if (!mounted || widget.autoPlayMode == null) return;
      UnifiedMedia? details;
      try {
        details = await ref.read(
          detailsProvider((
            origin: widget.media.detailsRef,
            type: widget.mediaType,
          )).future,
        );
      } catch (_) {}
      if (!mounted ||
          widget.media.merge(details, type: widget.mediaType).isUpcoming) {
        return;
      }
      if (widget.autoPlayMode is PlayerMode) {
        context.pushPlayer(widget.autoPlayMode as PlayerMode);
      } else if (widget.autoPlayMode is ReaderMode) {
        context.pushReader(widget.autoPlayMode as ReaderMode);
      }
    });
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _tabController.dispose();
    _keyboardFocusNode.dispose();
    _rpcNotifier.updateBrowsingPresence();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final show = _scrollController.offset > _collapseThreshold;
    if (show != _showScrollToTop) {
      setState(() => _showScrollToTop = show);
    }
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final onChangeMediaType = widget.onChangeMediaType;
    final mediaTypeAction = onChangeMediaType == null
        ? null
        : AppChip(
            label: widget.mediaType.displayName,
            icon: Icons.edit_outlined,
            tooltip: context.t.discovery.changeMediaType,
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
    final detailsArgs = (
      origin: widget.media.detailsRef,
      type: widget.mediaType,
    );

    final detailsState = ref.watch(detailsProvider(detailsArgs));

    ref.listen(detailsProvider(detailsArgs), (prev, next) {
      if (next.value != null) {
        final mergedMedia = widget.media.merge(
          next.value,
          type: widget.mediaType,
        );
        _rpcNotifier.updateMediaPresence(mergedMedia);
      }
    });

    final uiRoundness = GlobalUI.uiRoundness;

    final displayMedia = widget.media.merge(
      detailsState.value,
      type: widget.mediaType,
    );

    final historyList = ref
        .watch(currentSessionHistoryProvider((key: trackingMediaKey(displayMedia), mediaId: displayMedia.storageKey)))
        .asData
        ?.value;
    final HistoryEntry? continueEntry = displayMedia.isUpcoming
        ? null
        : historyList?.firstOrNull;
    final isManga =
        displayMedia.type == MediaType.MANGA ||
        displayMedia.type == MediaType.NOVEL;

    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWideScreen = screenWidth >= 840;
    final posterWidth = isWideScreen ? 152.0 : 110.0;
    final expandedHeight = isWideScreen ? 410.0 : 396.0;
    const hPad = AppPageInsets.horizontal;

    final secondaryTitle =
        displayMedia.title.native ?? displayMedia.title.romaji;
    final showSecondaryTitle =
        secondaryTitle != null &&
        secondaryTitle.trim().isNotEmpty &&
        secondaryTitle.trim().toLowerCase() !=
            displayMedia.title.getPreferedTitle.trim().toLowerCase();

    final countLabel = displayMedia.type == MediaType.MOVIE
        ? null
        : isManga
        ? (displayMedia.chapters != null
              ? '${displayMedia.chapters} chs'
              : null)
        : (displayMedia.episodes != null
              ? '${displayMedia.episodes} eps'
              : (displayMedia.nextEpisode != null &&
                        displayMedia.nextEpisode! > 1
                    ? '${displayMedia.nextEpisode! - 1}+ eps'
                    : null));

    Future<void> handleContinue() async {
      if (continueEntry == null) return;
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
    }

    Future<void> handleStartFromBeginning() async {
      if (continueEntry == null) return;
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
        } else if (mode is PlayerModeOffline) {
          context.pushPlayer(
            PlayerModeOffline(
              filePath: mode.filePath,
              title: mode.title,
              media: mode.media,
              episode: mode.episode,
              episodes: mode.episodes,
              episodeFilePaths: mode.episodeFilePaths,
              startPosition: Duration.zero,
            ),
          );
        } else if (mode is ReaderModeOffline) {
          context.pushReader(
            ReaderModeOffline(
              filePath: mode.filePath,
              title: mode.title,
              chapterTitle: mode.chapterTitle,
              media: mode.media,
              episode: mode.episode,
              sourceId: mode.sourceId,
              startPosition: 1,
            ),
          );
        } else if (mode is ReaderMode) {
          context.pushReader(mode);
        }
      } finally {
        if (mounted) {
          setState(() => _isResolvingContinue = false);
        }
      }
    }

    _collapseThreshold = (expandedHeight - kToolbarHeight - 12).clamp(
      40.0,
      double.infinity,
    );

    return AppScaffold(
      body: Stack(
        children: [
          NestedScrollView(
            controller: _scrollController,
            headerSliverBuilder: (context, innerBoxIsScrolled) => [
              SliverAppBar(
                pinned: false,
                elevation: 0,
                scrolledUnderElevation: 0,
                backgroundColor: Colors.transparent,
                automaticallyImplyLeading: false,
                expandedHeight: expandedHeight,
                leading: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Center(
                    child: AppIconButton(
                      size: 38,
                      radius: 19,
                      icon: const Icon(Icons.arrow_back_ios_new),
                      backgroundColor: colorScheme.surface.withValues(
                        alpha: 0.48,
                      ),
                      foregroundColor: colorScheme.onSurface,
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      onPressed: () => context.pop(),
                    ),
                  ),
                ),
                actions: const [_DownloadAppBarButton()],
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
                                Colors.white.withValues(alpha: 0.88),
                                Colors.white,
                                Colors.white.withValues(alpha: 0.28),
                                Colors.transparent,
                              ],
                              stops: const [0.0, 0.28, 0.72, 1.0],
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
                          padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 16),
                          alignment: Alignment.bottomLeft,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    width: posterWidth,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                        uiRoundness,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.35,
                                          ),
                                          blurRadius: 18,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: AspectRatio(
                                      aspectRatio: 2 / 3,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(
                                          uiRoundness,
                                        ),
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            SmartImage(
                                              heroTag: widget.tag,
                                              imageUrl:
                                                  widget.media.cover ??
                                                  displayMedia.cover ??
                                                  widget.media.banner ??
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
                                            DecoratedBox(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      uiRoundness,
                                                    ),
                                                border: Border.all(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.12),
                                                  width: 1,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: isWideScreen ? 20 : 14),
                                  Expanded(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if ((displayMedia.format != null &&
                                                displayMedia
                                                    .format!
                                                    .isNotEmpty) ||
                                            (displayMedia.status != null &&
                                                displayMedia
                                                    .status!
                                                    .isNotEmpty)) ...[
                                          Row(
                                            children: [
                                              if (displayMedia.status != null &&
                                                  displayMedia
                                                      .status!
                                                      .isNotEmpty)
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
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: textTheme.labelSmall
                                                      ?.copyWith(
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        letterSpacing: 1.1,
                                                        color: colorScheme
                                                            .onSurface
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
                                          style:
                                              (isWideScreen
                                                      ? textTheme.headlineMedium
                                                      : textTheme.headlineSmall)
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w800,
                                                    letterSpacing: -0.4,
                                                    height: 1.12,
                                                  ),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (showSecondaryTitle) ...[
                                          const SizedBox(height: 3),
                                          Text(
                                            secondaryTitle,
                                            style: textTheme.bodySmall
                                                ?.copyWith(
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
                                            if (countLabel != null)
                                              _HeaderMetaItem(
                                                icon:
                                                    displayMedia.type ==
                                                        MediaType.MANGA
                                                    ? Icons.menu_book_rounded
                                                    : Icons
                                                          .video_library_rounded,
                                                label: countLabel,
                                              ),
                                            if (displayMedia.season != null &&
                                                displayMedia.season!.isNotEmpty)
                                              _HeaderMetaItem(
                                                icon: Icons
                                                    .calendar_today_rounded,
                                                label: displayMedia.season!,
                                              ),
                                          ],
                                        ),
                                        if (isWideScreen) ...[
                                          const SizedBox(height: 16),
                                          Wrap(
                                            spacing: 10,
                                            runSpacing: 8,
                                            crossAxisAlignment:
                                                WrapCrossAlignment.center,
                                            children: [
                                              if (continueEntry != null)
                                                _ContinueSplitButton(
                                                  entry: continueEntry,
                                                  isManga: isManga,
                                                  isLoading:
                                                      _isResolvingContinue,
                                                  onContinue: handleContinue,
                                                  onStartFromBeginning:
                                                      handleStartFromBeginning,
                                                  onGoToEpisodes: () =>
                                                      _tabController.animateTo(
                                                        1,
                                                      ),
                                                ),
                                              _TrackerAppBarButton(
                                                media: displayMedia,
                                                uiRoundness: uiRoundness,
                                              ),
                                              AppActionButtonGroup(
                                                outlined: false,
                                                variant: AppActionGroupVariant
                                                    .surface,
                                                height: 36,
                                                gap: 3,
                                                outerRadius: 999,
                                                innerRadius: 6,
                                                backgroundColor: colorScheme
                                                    .surfaceContainerHighest
                                                    .withValues(alpha: 0.78),
                                                foregroundColor:
                                                    colorScheme.onSurface,
                                                items: [
                                                  AppActionItem(
                                                    icon:
                                                        Icons.comment_outlined,
                                                    tooltip: context
                                                        .t
                                                        .common
                                                        .comments,
                                                    onTap: () =>
                                                        _showCommentsSheet(
                                                          context,
                                                          displayMedia,
                                                        ),
                                                  ),
                                                  AppActionItem(
                                                    icon: Icons.share_rounded,
                                                    tooltip:
                                                        context.t.common.share,
                                                    onTap: () => shareMedia(
                                                      displayMedia,
                                                      mediaType:
                                                          widget.mediaType,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (!isWideScreen) ...[
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _TrackerAppBarButton(
                                        media: displayMedia,
                                        uiRoundness: uiRoundness,
                                        expandWidth: true,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    AppActionButtonGroup(
                                      outlined: false,
                                      variant: AppActionGroupVariant.surface,
                                      height: 36,
                                      gap: 3,
                                      outerRadius: 999,
                                      innerRadius: 6,
                                      backgroundColor: colorScheme
                                          .surfaceContainerHighest
                                          .withValues(alpha: 0.78),
                                      foregroundColor: colorScheme.onSurface,
                                      items: [
                                        AppActionItem(
                                          icon: Icons.comment_outlined,
                                          tooltip: context.t.common.comments,
                                          onTap: () => _showCommentsSheet(
                                            context,
                                            displayMedia,
                                          ),
                                        ),
                                        AppActionItem(
                                          icon: Icons.share_rounded,
                                          tooltip: context.t.common.share,
                                          onTap: () => shareMedia(
                                            displayMedia,
                                            mediaType: widget.mediaType,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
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
                  hasFloatingAction: !isWideScreen && continueEntry != null,
                ),
                EpisodesTabWidget(media: displayMedia),
              ],
            ),
          ),
          Positioned(
            right: 16,
            bottom: (!isWideScreen && continueEntry != null) ? 68 : 16,
            child: IgnorePointer(
              ignoring: !_showScrollToTop,
              child: AnimatedOpacity(
                opacity: _showScrollToTop ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                child: AnimatedScale(
                  scale: _showScrollToTop ? 1.0 : 0.88,
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  child: AppIconButton(
                    size: 40,
                    radius: 20,
                    icon: const Icon(Icons.keyboard_arrow_up_rounded, size: 22),
                    backgroundColor: colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.92),
                    foregroundColor: colorScheme.onSurface,
                    tooltip: context.t.discovery.backToTop,
                    onPressed: _scrollToTop,
                  ),
                ),
              ),
            ),
          ),
          if (!isWideScreen && continueEntry != null)
            Positioned(
              right: 16,
              bottom: 16,
              child: _ContinueSplitButton(
                entry: continueEntry,
                isManga: isManga,
                isLoading: _isResolvingContinue,
                onContinue: handleContinue,
                onStartFromBeginning: handleStartFromBeginning,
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
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.18),
                  width: 1,
                ),
              ),
            ),
            child: TabBar(
              dividerHeight: 0,
              controller: _tabController,
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              textScaler: const TextScaler.linear(1.12),
              tabs: [
                Tab(text: context.t.details.about),
                Tab(
                  text: isManga
                      ? context.t.details.chapters
                      : displayMedia.type == MediaType.MOVIE
                      ? context.t.details.watchNow
                      : context.t.details.episodes,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrackerAppBarButton extends ConsumerWidget {
  final UnifiedMedia media;
  final double uiRoundness;
  final bool expandWidth;

  const _TrackerAppBarButton({
    required this.media,
    required this.uiRoundness,
    this.expandWidth = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final activeTrackers = ref.watch(activeTrackersProvider(media.type));

    if (activeTrackers.isEmpty) return const SizedBox.shrink();

    final trackerLinksAsync = ref.watch(trackerLinkProvider(media.storageKey));
    final tracker = ref.watch(primaryTrackerProvider(media.type));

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
        label: context.t.common.loading,
        icon: Icons.hourglass_empty,
        isEnabled: false,
        uiRoundness: uiRoundness,
      ),
      error: (err, stack) => _buildButton(
        theme,
        label: context.t.details.syncError,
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

        String label = context.t.details.addTracker;
        IconData icon = Icons.add;

        if (!isAuthenticated) {
          label = 'Login to ${tracker.type.displayName}';
          icon = Icons.login;
        } else if (isTrackerLinked || tracker.type == TrackerType.local) {
          if (listItem != null) {
            label =
                '${(media.type == MediaType.MANGA || media.type == MediaType.NOVEL) ? "Ch" : "Ep"} ${listItem.progress.toInt()} • ${listItem.status.getLocalizedLabelForMedia(context, media.type)}';
            icon = Icons.bookmark_added;
          } else {
            label = 'Add to ${tracker.type.displayName}';
            icon = Icons.add_to_photos;
          }
        } else if (links.isNotEmpty) {
          label = context.t.details.manageTrackers;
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
              ? () => AppSheet.showContent(
                  context: context,
                  useRootNavigator: false,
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
    final cs = theme.colorScheme;
    return Material(
      color: cs.primaryContainer.withValues(alpha: 0.9),
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isEnabled ? onPressed : null,
        onLongPress: isEnabled ? onLongPress : null,
        child: SizedBox(
          height: 38,
          width: expandWidth ? double.infinity : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: expandWidth ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: cs.onPrimaryContainer),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: cs.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openManager(BuildContext context) {
    AppSheet.showContent(
      context: context,
      useRootNavigator: false,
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
  AppSheet.show(
    context: context,
    title: context.t.details.discussion,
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
