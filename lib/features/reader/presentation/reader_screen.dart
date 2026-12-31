import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/features/insights/activity_recorder.dart';
import 'package:shonenx/features/insights/insights_repository.dart';
import 'package:shonenx/features/insights/reading_activity.dart';

import 'dart:async';

import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shonenx/core/utils/immersive_mode.dart';
import 'package:shonenx/core/utils/desktop_fullscreen_controller.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:shonenx/features/discovery/domain/media_args.dart';
import 'package:shonenx/features/discovery/providers/episodes_provider.dart';
import 'package:shonenx/features/downloads/providers/download_provider.dart';
import 'package:shonenx/features/reader/domain/reader_mode.dart';
import 'package:shonenx/features/reader/providers/preferred_scanlator_provider.dart';
import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';
import 'package:shonenx/features/reader/providers/reader_provider.dart';
import 'package:shonenx/shared/models/unified_episode.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/source_engine/models/chapter_page.dart';
import 'package:shonenx/features/discord/providers/discord_rpc_provider.dart';
import 'package:shonenx/source_engine/models/source_info.dart';

import 'package:shonenx/features/reader/engine/paged_reader_view.dart';
import 'package:shonenx/features/reader/engine/webtoon_reader_view.dart';

import 'widgets/chapters_bottom_sheet.dart';
import 'widgets/reader_app_bar.dart';
import 'widgets/reader_bottom_overlay.dart';
import 'widgets/reader_theme_info.dart';
import 'widgets/reader_translation_sheet.dart';

import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/app_empty_state.dart';
import 'package:shonenx/shared/widgets/app_icon_button.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/shared/widgets/app_snackbar.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  final ReaderMode mode;

  const ReaderScreen({super.key, required this.mode});

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  late final FocusNode _focusNode;
  late final ReadingActivity _activity;
  ModalRoute<dynamic>? _activityRoute;

  ReadingSample? _readingSample() {
    final state = ref.read(readerProvider(widget.mode));
    if (state.pages.isLoading || state.pages.hasError || state.totalPages <= 0)
      return null;
    final chapter = state.activeChapter;
    if (chapter == null || chapter.isLoading || chapter.error != null)
      return null;
    final mode = widget.mode;
    final media = switch (mode) {
      ReaderModeOnline() => mode.media,
      ReaderModeOffline() => mode.media,
    };
    final episode = state.activeEpisode;
    final item = media != null && episode != null
        ? ActivityItem.media(media, episode)
        : mode is ReaderModeOffline
        ? ActivityItem.local(
            path: mode.filePath,
            mediaType: MediaType.MANGA.id,
            title: mode.title ?? 'Offline manga',
            episode: episode,
          )
        : null;
    if (item == null) return null;
    return (
      item: item,
      visible: [state.currentPage],
      total: state.totalPages,
      manga: true,
      atEnd: state.currentPage == state.totalPages - 1,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _activityRoute = ModalRoute.of(context);
  }

  MediaArgs? _matchArgs;
  GlobalKey<WebtoonReaderViewState> _webtoonKey = GlobalKey();
  GlobalKey<PagedReaderViewState> _pageViewKey = GlobalKey();

  bool _autoScrollEnabled = false;
  bool _autoScrollPaused = false;
  Timer? _pagedAutoScrollTimer;
  bool _appImmersive = false;
  bool _replacingWithReader = false;

  ReaderModeOnline? get _onlineMode =>
      widget.mode is ReaderModeOnline ? widget.mode as ReaderModeOnline : null;

  @override
  void initState() {
    super.initState();
    _activity = ReadingActivity(
      repository: ref.read(insightsRepositoryProvider),
      sample: _readingSample,
      visible: () => mounted && (_activityRoute?.isCurrent ?? false),
    );
    _appImmersive = ref.read(uiPrefsProvider).immersiveMode;
    _enableImmersiveMode();
    _tryEnableWakelock();

    _focusNode = FocusNode()..requestFocus();
    HardwareKeyboard.instance.addHandler(_onKeyEvent);

    if (_onlineMode != null) {
      _matchArgs = MediaArgs.fromMedia(_onlineMode!.media);
    }
  }

  @override
  void didUpdateWidget(covariant ReaderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldKey = switch (oldWidget.mode) {
      ReaderModeOnline(:final episode) => episode.id,
      ReaderModeOffline(:final filePath) => filePath,
    };
    final newKey = switch (widget.mode) {
      ReaderModeOnline(:final episode) => episode.id,
      ReaderModeOffline(:final filePath) => filePath,
    };
    if (oldKey != newKey) {
      _webtoonKey = GlobalKey<WebtoonReaderViewState>();
      _pageViewKey = GlobalKey<PagedReaderViewState>();
    }
  }

  @override
  void dispose() {
    _activity.dispose();
    _pagedAutoScrollTimer?.cancel();
    HardwareKeyboard.instance.removeHandler(_onKeyEvent);
    _focusNode.dispose();
    if (!_replacingWithReader) {
      _disableImmersiveMode();
    }
    if (_onlineMode != null) {
      try {
        ref
            .read(discordRpcProvider.notifier)
            .updateMediaPresence(_onlineMode!.media);
      } catch (_) {}
    }
    try {
      WakelockPlus.disable().catchError((_) {});
    } catch (_) {}
    super.dispose();
  }

  void _updateDiscordRpc(ReaderState state) {
    final online = _onlineMode;
    if (online == null) return;
    final ep = state.activeEpisode ?? online.episode;
    ref
        .read(discordRpcProvider.notifier)
        .updateMangaPresence(
          manga: online.media,
          chapterNumber: ep.number.toInt(),
          chapterTitle: ep.title,
          currentPage: state.currentPage + 1,
          totalPages: state.totalPages > 0 ? state.totalPages : null,
        );
  }

  void _enableImmersiveMode() {
    if (isDesktopWindow) return;
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
      overlays: [],
    );
  }

  void _disableImmersiveMode() {
    if (isDesktopWindow) return;
    applyAppImmersiveMode(_appImmersive);
  }

  void _tryEnableWakelock() {
    try {
      if (ref.read(readerPrefsProvider).keepScreenOn) {
        WakelockPlus.enable().catchError((_) {});
      }
    } catch (_) {}
  }

  void _toggleAutoScroll() {
    setState(() {
      _autoScrollEnabled = !_autoScrollEnabled;
      _autoScrollPaused = false;
    });
    _syncPagedAutoScrollTimer();
  }

  void _toggleAutoScrollPause() {
    setState(() => _autoScrollPaused = !_autoScrollPaused);
    _syncPagedAutoScrollTimer();
  }

  void _stopAutoScroll() {
    setState(() {
      _autoScrollEnabled = false;
      _autoScrollPaused = false;
    });
    _pagedAutoScrollTimer?.cancel();
    _pagedAutoScrollTimer = null;
  }

  void _syncPagedAutoScrollTimer() {
    _pagedAutoScrollTimer?.cancel();
    _pagedAutoScrollTimer = null;
    if (!_autoScrollEnabled || _autoScrollPaused) return;
    final prefs = ref.read(readerPrefsProvider);
    if (prefs.direction == ReaderDirection.webtoon) return;

    final intervalMs = (4000 / prefs.autoScrollSpeed).round().clamp(800, 16000);
    _pagedAutoScrollTimer = Timer.periodic(Duration(milliseconds: intervalMs), (
      _,
    ) {
      if (!mounted || !_autoScrollEnabled || _autoScrollPaused) return;
      _pageViewKey.currentState?.nextSpread();
    });
  }

  void _toggleOverlay() {
    final controller = ref.read(readerProvider(widget.mode).notifier);
    final currentShow = ref.read(readerProvider(widget.mode)).showOverlay;
    controller.setOverlay(!currentShow);
    !currentShow ? _disableImmersiveMode() : _enableImmersiveMode();
  }

  void _goToPage(int page, ReaderDirection direction) {
    final state = ref.read(readerProvider(widget.mode));
    if (page < 0 || page >= state.totalPages) return;

    if (direction == ReaderDirection.webtoon) {
      _webtoonKey.currentState?.jumpToPage(
        page,
        chapterIndex: state.activeChapterIndex,
      );
    } else {
      _pageViewKey.currentState?.jumpToPage(
        page,
        chapterIndex: state.activeChapterIndex,
      );
    }
    ref.read(readerProvider(widget.mode).notifier).setPage(page);
  }

  bool _onKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return false;
    final prefs = ref.read(readerPrefsProvider);
    final state = ref.read(readerProvider(widget.mode));
    final key = event.logicalKey;
    if (isDesktopWindow &&
        (key == LogicalKeyboardKey.f11 ||
            (key == LogicalKeyboardKey.escape &&
                desktopFullscreenController.value))) {
      return false;
    }

    if (prefs.direction == ReaderDirection.webtoon) {
      final vh = MediaQuery.sizeOf(context).height;
      if (key == LogicalKeyboardKey.arrowDown ||
          key == LogicalKeyboardKey.keyS) {
        _webtoonKey.currentState?.scrollBy(vh * 0.35);
        return true;
      }
      if (key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.keyW) {
        _webtoonKey.currentState?.scrollBy(-vh * 0.35);
        return true;
      }
      if (key == LogicalKeyboardKey.pageDown ||
          key == LogicalKeyboardKey.space) {
        _webtoonKey.currentState?.scrollBy(vh * 0.85);
        return true;
      }
      if (key == LogicalKeyboardKey.pageUp) {
        _webtoonKey.currentState?.scrollBy(-vh * 0.85);
        return true;
      }
    }

    final isRtl = prefs.direction == ReaderDirection.rtl;
    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      if (prefs.direction == ReaderDirection.webtoon) {
        _goToPage(state.currentPage - 1, prefs.direction);
      } else if (isRtl) {
        _pageViewKey.currentState?.nextSpread();
      } else {
        _pageViewKey.currentState?.prevSpread();
      }
      return true;
    }
    if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.keyD ||
        key == LogicalKeyboardKey.space) {
      if (prefs.direction == ReaderDirection.webtoon) {
        if (state.currentPage < state.totalPages - 1) {
          _goToPage(state.currentPage + 1, prefs.direction);
        } else {
          _skipToChapter(next: true);
        }
      } else if (isRtl) {
        _pageViewKey.currentState?.prevSpread();
      } else {
        _pageViewKey.currentState?.nextSpread();
      }
      return true;
    }
    if (key == LogicalKeyboardKey.escape && state.showOverlay) {
      _toggleOverlay();
      return true;
    }
    if (key == LogicalKeyboardKey.keyF || key == LogicalKeyboardKey.f11) {
      _toggleOverlay();
      return true;
    }
    if (key == LogicalKeyboardKey.keyN) {
      _skipToChapter(next: true);
      return true;
    }
    if (key == LogicalKeyboardKey.keyP) {
      _skipToChapter(next: false);
      return true;
    }
    return false;
  }

  UnifiedEpisode? _findAdjacentEpisode({
    required bool next,
    UnifiedEpisode? fromEpisode,
  }) {
    final online = _onlineMode;
    final matchArgs = _matchArgs;
    if (online == null || matchArgs == null) return null;
    final episodesState = ref.read(episodesListProvider(matchArgs)).value;
    if (episodesState == null) return null;

    final refEp =
        fromEpisode ??
        ref.read(readerProvider(widget.mode)).activeEpisode ??
        online.episode;
    final currentNum = refEp.number;
    final adjacentEps = episodesState.episodes
        .where((e) => next ? e.number > currentNum : e.number < currentNum)
        .toList();

    if (adjacentEps.isEmpty) return null;

    final targetNum = next ? adjacentEps.first.number : adjacentEps.last.number;
    final candidates = adjacentEps.where((e) => e.number == targetNum).toList();

    final prefScanlator = ref.read(preferredScanlatorProvider(online.media.id));
    return candidates.firstWhere(
      (e) => e.scanlator == prefScanlator,
      orElse: () => candidates.first,
    );
  }

  Future<void> _requestAdjacentChapter({required bool next}) async {
    final state = ref.read(readerProvider(widget.mode));
    if (state.chapters.isEmpty) return;
    final boundaryEp = next
        ? state.chapters.last.episode
        : state.chapters.first.episode;
    final target = _findAdjacentEpisode(next: next, fromEpisode: boundaryEp);
    if (target == null) return;

    await ref
        .read(readerProvider(widget.mode).notifier)
        .loadAdjacentChapter(next: next, targetEpisode: target);
  }

  void _skipToChapter({required bool next}) {
    final online = _onlineMode;
    final matchArgs = _matchArgs;
    if (online == null || matchArgs == null) return;
    final episodesState = ref.read(episodesListProvider(matchArgs)).value;
    if (episodesState == null) return;

    final target = _findAdjacentEpisode(next: next);
    if (target == null) return;

    _navigateToEpisode(target, episodesState.source);
  }

  bool _hasChapter({required bool next}) {
    return _findAdjacentEpisode(next: next) != null;
  }

  void _navigateToEpisode(UnifiedEpisode ep, SourceInfo sourceInfo) {
    final online = _onlineMode;
    if (online == null) return;
    _replacingWithReader = true;
    context.replace(
      '/reader',
      extra: ReaderModeOnline(
        media: online.media,
        episode: ep,
        sourceInfo: sourceInfo,
      ),
    );
  }

  void _showChaptersSheet() {
    final online = _onlineMode;
    final matchArgs = _matchArgs;
    if (online == null || matchArgs == null) return;
    final episodesState = ref.read(episodesListProvider(matchArgs)).value;
    if (episodesState == null) return;
    final currentEp =
        ref.read(readerProvider(widget.mode)).activeEpisode ?? online.episode;

    AppSheet.show(
      context: context,
      title: context.t.details.chapters,
      adaptiveFloating: true,
      child: ChaptersBottomSheet(
        matchArgs: matchArgs,
        currentEpisode: currentEp,
        mediaId: online.media.id,
        sourceInfo: episodesState.source,
        onEpisodeSelected: (ep) => _navigateToEpisode(ep, episodesState.source),
        onDownloadEpisode: (ep) {
          ref
              .read(downloadManagerProvider.notifier)
              .enqueueMangaChapter(
                media: online.media,
                chapter: ep,
                sourceInfo: episodesState.source,
              );
          AppSnackbar.info(context, 'Queued Chapter ${ep.number} for download');
        },
      ),
    );
  }

  ReaderThemeInfo _getThemeInfo(ReaderBackgroundColor bgColorPref) {
    switch (bgColorPref) {
      case ReaderBackgroundColor.white:
        return const ReaderThemeInfo(
          bgColor: Colors.white,
          appBarBg: Color(0xFFF4F4F5),
          textColor: Color(0xFF18181B),
        );
      case ReaderBackgroundColor.darkGrey:
        return const ReaderThemeInfo(
          bgColor: Color(0xFF18181B),
          appBarBg: Color(0xFF27272A),
          textColor: Color(0xFFFAFAFA),
        );
      case ReaderBackgroundColor.black:
        return const ReaderThemeInfo(
          bgColor: Colors.black,
          appBarBg: Color(0xFF141414),
          textColor: Color(0xFFF4F4F5),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(readerProvider(widget.mode));
    final prefs = ref.watch(readerPrefsProvider);
    final themeInfo = _getThemeInfo(prefs.backgroundColor);

    ref.listen(
      readerProvider(widget.mode).select((s) => (s.currentPage, s.totalPages)),
      (prev, next) {
        if (mounted) {
          _activity.observe();
          _updateDiscordRpc(ref.read(readerProvider(widget.mode)));
        }
      },
    );

    return Scaffold(
      backgroundColor: themeInfo.bgColor,
      extendBodyBehindAppBar: true,
      extendBody: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MediaQuery.removePadding(
            context: context,
            removeTop: true,
            removeBottom: true,
            removeLeft: true,
            removeRight: true,
            child: Listener(
              onPointerDown: (_) => _activity.touch(),
              onPointerSignal: (_) => _activity.touch(),
              child: KeyboardListener(
                focusNode: _focusNode,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTapUp: (details) =>
                      _handleTap(details.globalPosition, prefs, state),
                  child: state.pages.when(
                    data: (pages) =>
                        _buildReaderView(pages, prefs, themeInfo, state),
                    loading: () => const Center(
                      child: AppProgressIndicator(
                        type: AppProgressType.circular,
                      ),
                    ),
                    error: (err, _) => _buildError(err.toString(), themeInfo),
                  ),
                ),
              ),
            ),
          ),

          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            top: state.showOverlay ? 0 : -100,
            left: 0,
            right: 0,
            child: IgnorePointer(
              ignoring: !state.showOverlay,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 250),
                opacity: state.showOverlay ? 1.0 : 0.0,
                child: ReaderAppBar(
                  mediaTitle: switch (widget.mode) {
                    ReaderModeOnline(:final media) =>
                      media.title.getPreferedTitle,
                    ReaderModeOffline(:final title) => title ?? 'Offline Manga',
                  },
                  episodeNumber:
                      state.activeEpisode?.number ??
                      _onlineMode?.episode.number,
                  chapterLabel: switch (widget.mode) {
                    ReaderModeOnline() => null,
                    ReaderModeOffline(:final chapterTitle) => chapterTitle,
                  },
                  themeInfo: themeInfo,
                  uiRoundness: GlobalUI.uiRoundness,
                  autoScrollActive: _autoScrollEnabled,
                  onAutoScrollToggle: _toggleAutoScroll,
                  translationEnabled: prefs.mangaTranslationEnabled,
                  onTranslateTap: () => ReaderTranslationSheet.show(context),
                  onDownloadTap: _onlineMode == null
                      ? null
                      : () {
                          final online = _onlineMode!;
                          final ep = state.activeEpisode ?? online.episode;
                          ref
                              .read(downloadManagerProvider.notifier)
                              .enqueueMangaChapter(
                                media: online.media,
                                chapter: ep,
                                sourceInfo: online.sourceInfo,
                              );
                          AppSnackbar.info(
                            context,
                            'Queued Chapter ${ep.number} for download',
                          );
                        },
                ),
              ),
            ),
          ),

          if (state.totalPages > 0)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              bottom: state.showOverlay ? 0 : -160,
              left: 0,
              right: 0,
              child: IgnorePointer(
                ignoring: !state.showOverlay,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 250),
                  opacity: state.showOverlay ? 1.0 : 0.0,
                  child: ReaderBottomOverlay(
                    currentPage: state.currentPage,
                    totalPages: state.totalPages,
                    hasPrevChapter: _hasChapter(next: false),
                    hasNextChapter: _hasChapter(next: true),
                    appBarBg: themeInfo.appBarBg,
                    textColor: themeInfo.textColor,
                    uiRoundness: GlobalUI.uiRoundness,
                    onPrevChapter: () => _skipToChapter(next: false),
                    onNextChapter: () => _skipToChapter(next: true),
                    onChaptersTap: _showChaptersSheet,
                    onPageChanged: (page) => _goToPage(page, prefs.direction),
                  ),
                ),
              ),
            ),

          // ── Auto Scroll Pill ──
          if (_autoScrollEnabled && !state.showOverlay)
            Positioned(
              bottom: 16,
              left: 16,
              child: _AutoScrollPill(
                isPaused: _autoScrollPaused,
                speed: prefs.autoScrollSpeed,
                bgColor: themeInfo.appBarBg.withValues(alpha: 0.9),
                textColor: themeInfo.textColor,
                onTogglePause: _toggleAutoScrollPause,
                onDecrease: () {
                  ref
                      .read(readerPrefsProvider.notifier)
                      .updateAutoScrollSpeed(prefs.autoScrollSpeed - 0.25);
                  _syncPagedAutoScrollTimer();
                },
                onIncrease: () {
                  ref
                      .read(readerPrefsProvider.notifier)
                      .updateAutoScrollSpeed(prefs.autoScrollSpeed + 0.25);
                  _syncPagedAutoScrollTimer();
                },
                onClose: _stopAutoScroll,
              ),
            ),

          // ── Mini Status Pill ──
          if (!state.showOverlay &&
              prefs.showMiniStatus &&
              state.totalPages > 0)
            Positioned(
              bottom: 16,
              right: 16,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: themeInfo.appBarBg.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    state.activeEpisode != null
                        ? 'Ch. ${state.activeEpisode!.number.toString().endsWith('.0') ? state.activeEpisode!.number.toInt() : state.activeEpisode!.number} • ${state.currentPage + 1}/${state.totalPages}'
                        : '${state.currentPage + 1}/${state.totalPages}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: themeInfo.textColor.withValues(alpha: 0.9),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReaderView(
    List<ChapterPage> pages,
    ReaderPrefState prefs,
    ReaderThemeInfo themeInfo,
    ReaderState state,
  ) {
    final prevEp = state.chapters.isNotEmpty
        ? _findAdjacentEpisode(
            next: false,
            fromEpisode: state.chapters.first.episode,
          )
        : null;
    final nextEp = state.chapters.isNotEmpty
        ? _findAdjacentEpisode(
            next: true,
            fromEpisode: state.chapters.last.episode,
          )
        : null;

    final prevLabel = prevEp != null
        ? ReaderNotifier.formatChapterLabel(prevEp)
        : null;
    final nextLabel = nextEp != null
        ? ReaderNotifier.formatChapterLabel(nextEp)
        : null;
    final isLoadingPrev =
        state.chapters.isNotEmpty && state.chapters.first.isLoading;
    final isLoadingNext =
        state.chapters.isNotEmpty && state.chapters.last.isLoading;

    if (prefs.direction == ReaderDirection.webtoon) {
      return WebtoonReaderView(
        key: _webtoonKey,
        chapters: state.chapters,
        activeChapterIndex: state.activeChapterIndex,
        initialPage: state.currentPage,
        scaleType: prefs.scaleType,
        imageQuality: prefs.imageQuality,
        showLoadingProgress: prefs.showPageLoadingProgress,
        preloadPagesCount: prefs.preloadPagesCount,
        pageGap: prefs.webtoonPageGap,
        maxWidth: prefs.webtoonMaxWidth,
        seamlessTransition:
            prefs.seamlessChapterTransition && _onlineMode != null,
        autoScrollActive: _autoScrollEnabled && !_autoScrollPaused,
        autoScrollSpeed: prefs.autoScrollSpeed,
        translationEnabled: prefs.mangaTranslationEnabled,
        translationTargetLanguage: prefs.mangaTranslationTargetLanguage,
        textColor: themeInfo.textColor,
        surfaceColor: themeInfo.appBarBg,
        prevChapterLabel: prevLabel,
        prevChapterTitle: prevEp?.title,
        nextChapterLabel: nextLabel,
        nextChapterTitle: nextEp?.title,
        isLoadingPrev: isLoadingPrev,
        isLoadingNext: isLoadingNext,
        onRequestPrevChapter: prevEp != null
            ? () => _requestAdjacentChapter(next: false)
            : null,
        onRequestNextChapter: nextEp != null
            ? () => _requestAdjacentChapter(next: true)
            : null,
        onChapterPageChanged: (cIdx, pIdx) => ref
            .read(readerProvider(widget.mode).notifier)
            .setChapterAndPage(cIdx, pIdx),
      );
    }

    return PagedReaderView(
      key: _pageViewKey,
      chapters: state.chapters,
      activeChapterIndex: state.activeChapterIndex,
      currentPage: state.currentPage,
      direction: prefs.direction,
      scaleType: prefs.scaleType,
      pageLayout: prefs.pageLayout,
      transition: prefs.transition,
      doublePageShift: prefs.doublePageShift,
      doublePageGap: prefs.doublePageGap,
      imageQuality: prefs.imageQuality,
      showLoadingProgress: prefs.showPageLoadingProgress,
      preloadPagesCount: prefs.preloadPagesCount,
      translationEnabled: prefs.mangaTranslationEnabled,
      translationTargetLanguage: prefs.mangaTranslationTargetLanguage,
      seamlessTransition:
          prefs.seamlessChapterTransition && _onlineMode != null,
      textColor: themeInfo.textColor,
      surfaceColor: themeInfo.appBarBg,
      prevChapterLabel: prevLabel,
      prevChapterTitle: prevEp?.title,
      nextChapterLabel: nextLabel,
      nextChapterTitle: nextEp?.title,
      isLoadingPrev: isLoadingPrev,
      isLoadingNext: isLoadingNext,
      onRequestPrevChapter: prevEp != null
          ? () => _requestAdjacentChapter(next: false)
          : null,
      onRequestNextChapter: nextEp != null
          ? () => _requestAdjacentChapter(next: true)
          : null,
      onChapterPageChanged: (cIdx, pIdx) => ref
          .read(readerProvider(widget.mode).notifier)
          .setChapterAndPage(cIdx, pIdx),
    );
  }

  Widget _buildError(String error, ReaderThemeInfo themeInfo) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppEmptyState(
              icon: Icons.error_outline_rounded,
              title: context.t.reader.failedLoadPages,
              subtitle: error,
            ),
            const SizedBox(height: 16),
            AppButton(
              label: context.t.common.retry,
              icon: Icons.refresh_rounded,
              variant: AppButtonVariant.tonal,
              onPressed: () =>
                  ref.read(readerProvider(widget.mode).notifier).retry(),
            ),
          ],
        ),
      ),
    );
  }

  void _handleTap(Offset position, ReaderPrefState prefs, ReaderState state) {
    final width = MediaQuery.of(context).size.width;

    if (prefs.tapToTurnPage && !state.showOverlay) {
      if (position.dx < width * 0.3) {
        if (prefs.direction != ReaderDirection.webtoon) {
          if (prefs.direction == ReaderDirection.rtl) {
            _pageViewKey.currentState?.nextSpread();
          } else {
            _pageViewKey.currentState?.prevSpread();
          }
          return;
        }
        if (state.currentPage > 0) {
          _goToPage(state.currentPage - 1, prefs.direction);
        } else {
          _skipToChapter(next: false);
        }
      } else if (position.dx > width * 0.7) {
        if (prefs.direction != ReaderDirection.webtoon) {
          if (prefs.direction == ReaderDirection.rtl) {
            _pageViewKey.currentState?.prevSpread();
          } else {
            _pageViewKey.currentState?.nextSpread();
          }
          return;
        }
        if (state.currentPage < state.totalPages - 1) {
          _goToPage(state.currentPage + 1, prefs.direction);
        } else {
          _skipToChapter(next: true);
        }
      } else {
        _toggleOverlay();
      }
    } else {
      _toggleOverlay();
    }
  }
}

class _AutoScrollPill extends StatelessWidget {
  final bool isPaused;
  final double speed;
  final Color bgColor;
  final Color textColor;
  final VoidCallback onTogglePause;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final VoidCallback onClose;

  const _AutoScrollPill({
    required this.isPaused,
    required this.speed,
    required this.bgColor,
    required this.textColor,
    required this.onTogglePause,
    required this.onDecrease,
    required this.onIncrease,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final speedLabel = speed == speed.roundToDouble()
        ? '${speed.toStringAsFixed(1)}x'
        : '${speed.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '')}x';

    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIconButton(
            size: 28,
            radius: 14,
            foregroundColor: textColor,
            tooltip: isPaused ? 'Resume' : 'Pause',
            icon: Icon(
              isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              size: 16,
            ),
            onPressed: onTogglePause,
          ),
          AppIconButton(
            size: 28,
            radius: 14,
            foregroundColor: textColor,
            tooltip: context.t.reader.slower,
            icon: const Icon(Icons.remove_rounded, size: 15),
            onPressed: speed > 0.25 ? onDecrease : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              speedLabel,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ),
          AppIconButton(
            size: 28,
            radius: 14,
            foregroundColor: textColor,
            tooltip: context.t.reader.faster,
            icon: const Icon(Icons.add_rounded, size: 15),
            onPressed: speed < 4.0 ? onIncrease : null,
          ),
          AppIconButton(
            size: 28,
            radius: 14,
            foregroundColor: textColor.withValues(alpha: 0.7),
            tooltip: context.t.reader.stopAutoScroll,
            icon: const Icon(Icons.close_rounded, size: 15),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
