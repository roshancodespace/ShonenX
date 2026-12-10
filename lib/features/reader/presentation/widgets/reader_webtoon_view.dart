import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';
import 'package:shonenx/features/reader/providers/reader_provider.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

import 'chapter_transition_card.dart';
import 'reader_image.dart';
import 'reader_zoom_container.dart';

class ReaderWebtoonView extends StatefulWidget {
  final List<ChapterSegment> chapters;
  final int activeChapterIndex;
  final int initialPage;
  final ReaderScaleType scaleType;
  final ReaderImageQuality imageQuality;
  final bool showLoadingProgress;
  final int preloadPagesCount;
  final double pageGap;
  final double maxWidth;
  final bool seamlessTransition;
  final bool autoScrollActive;
  final double autoScrollSpeed;
  final Color textColor;
  final Color surfaceColor;
  final String? prevChapterLabel;
  final String? prevChapterTitle;
  final String? nextChapterLabel;
  final String? nextChapterTitle;
  final bool isLoadingPrev;
  final bool isLoadingNext;
  final VoidCallback? onRequestPrevChapter;
  final VoidCallback? onRequestNextChapter;
  final void Function(int chapterIndex, int pageIndex) onChapterPageChanged;

  const ReaderWebtoonView({
    super.key,
    required this.chapters,
    required this.activeChapterIndex,
    required this.initialPage,
    required this.scaleType,
    required this.imageQuality,
    required this.showLoadingProgress,
    required this.preloadPagesCount,
    required this.pageGap,
    this.maxWidth = 820.0,
    required this.seamlessTransition,
    this.autoScrollActive = false,
    this.autoScrollSpeed = 1.0,
    required this.textColor,
    required this.surfaceColor,
    this.prevChapterLabel,
    this.prevChapterTitle,
    this.nextChapterLabel,
    this.nextChapterTitle,
    this.isLoadingPrev = false,
    this.isLoadingNext = false,
    this.onRequestPrevChapter,
    this.onRequestNextChapter,
    required this.onChapterPageChanged,
  });

  @override
  State<ReaderWebtoonView> createState() => ReaderWebtoonViewState();
}

class ReaderWebtoonViewState extends State<ReaderWebtoonView>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final Key _centerKey = const ValueKey('webtoon_center_chapter');
  final Map<String, GlobalKey> _itemKeys = {};

  late final Ticker _autoScrollTicker;
  Duration _lastTickElapsed = Duration.zero;
  bool _userTouching = false;

  int _lastReportedChapter = -1;
  int _lastReportedPage = -1;
  bool _initialJumpDone = false;
  bool _isJumping = false;
  final ValueNotifier<bool> _pullPrevReady = ValueNotifier(false);
  final ValueNotifier<bool> _pullNextReady = ValueNotifier(false);

  GlobalKey _keyFor(String chapterId, int pageIndex) {
    final k = '${chapterId}_$pageIndex';
    return _itemKeys.putIfAbsent(k, () => GlobalKey());
  }

  @override
  void initState() {
    super.initState();
    _lastReportedChapter = widget.activeChapterIndex;
    _lastReportedPage = widget.initialPage;
    _scrollController.addListener(_onScroll);
    _autoScrollTicker = createTicker(_onAutoScrollTick);
    if (widget.autoScrollActive) {
      _autoScrollTicker.start();
    }
    if (widget.initialPage > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToInitial());
    } else {
      _initialJumpDone = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _prefetchCurrent());
    }
  }

  @override
  void didUpdateWidget(covariant ReaderWebtoonView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.autoScrollActive != oldWidget.autoScrollActive) {
      _lastTickElapsed = Duration.zero;
      if (widget.autoScrollActive) {
        if (!_autoScrollTicker.isActive) _autoScrollTicker.start();
      } else {
        _autoScrollTicker.stop();
      }
    }
  }

  void _onAutoScrollTick(Duration elapsed) {
    if (!mounted || !_scrollController.hasClients || _userTouching) {
      _lastTickElapsed = elapsed;
      return;
    }
    if (_lastTickElapsed == Duration.zero) {
      _lastTickElapsed = elapsed;
      return;
    }
    final dt = (elapsed - _lastTickElapsed).inMicroseconds / 1000000.0;
    _lastTickElapsed = elapsed;
    if (dt <= 0 || dt > 0.1) return;

    final pos = _scrollController.position;
    final delta = 90.0 * widget.autoScrollSpeed * dt;
    final next = pos.pixels + delta;

    if (next >= pos.maxScrollExtent) {
      _scrollController.jumpTo(pos.maxScrollExtent);
      if (widget.seamlessTransition &&
          widget.nextChapterLabel != null &&
          !widget.isLoadingNext) {
        widget.onRequestNextChapter?.call();
      }
    } else {
      _scrollController.jumpTo(next);
    }
  }

  @override
  void dispose() {
    _autoScrollTicker.dispose();
    _pullPrevReady.dispose();
    _pullNextReady.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _jumpToInitial() {
    if (!mounted || _initialJumpDone) return;
    _initialJumpDone = true;
    jumpToPage(widget.initialPage, chapterIndex: widget.activeChapterIndex);
  }

  void scrollBy(double delta) {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final target = (pos.pixels + delta).clamp(
      pos.minScrollExtent,
      pos.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  void jumpToPage(int page, {int? chapterIndex}) {
    final cIdx = chapterIndex ?? widget.activeChapterIndex;
    if (cIdx < 0 || cIdx >= widget.chapters.length) return;
    final seg = widget.chapters[cIdx];
    if (page < 0 || page >= seg.pages.length) return;

    _lastReportedChapter = cIdx;
    _lastReportedPage = page;
    _isJumping = true;

    final ctx = _keyFor(seg.keyId, page).currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, alignment: 0.0, duration: Duration.zero);
      _isJumping = false;
      _prefetchCurrent();
      return;
    }

    _stepTowardPage(seg, page, attemptsLeft: 6);
  }

  void _stepTowardPage(
    ChapterSegment seg,
    int targetPage, {
    required int attemptsLeft,
  }) {
    if (!mounted || !_scrollController.hasClients) {
      _isJumping = false;
      return;
    }

    final ctx = _keyFor(seg.keyId, targetPage).currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx, alignment: 0.0, duration: Duration.zero);
      _isJumping = false;
      _prefetchCurrent();
      return;
    }

    if (attemptsLeft <= 0) {
      _isJumping = false;
      _prefetchCurrent();
      return;
    }

    int? nearestPage;
    double? nearestTop;
    double totalHeight = 0;
    int measuredCount = 0;

    for (int p = 0; p < seg.pages.length; p++) {
      final pCtx = _keyFor(seg.keyId, p).currentContext;
      if (pCtx == null) continue;
      final ro = pCtx.findRenderObject();
      if (ro is! RenderBox || !ro.hasSize) continue;
      totalHeight += ro.size.height;
      measuredCount++;
      if (nearestPage == null ||
          (p - targetPage).abs() < (nearestPage - targetPage).abs()) {
        nearestPage = p;
        nearestTop = ro.localToGlobal(Offset.zero).dy;
      }
    }

    final avgHeight = measuredCount > 0 ? (totalHeight / measuredCount) : 900.0;
    final pos = _scrollController.position;

    double targetOffset;
    if (nearestPage != null && nearestTop != null) {
      targetOffset =
          pos.pixels + nearestTop + (targetPage - nearestPage) * avgHeight;
    } else {
      final ratio = seg.pages.length > 1
          ? targetPage / (seg.pages.length - 1)
          : 0.0;
      targetOffset =
          pos.minScrollExtent +
          (pos.maxScrollExtent - pos.minScrollExtent) * ratio;
    }

    _scrollController.jumpTo(
      targetOffset.clamp(pos.minScrollExtent, pos.maxScrollExtent),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _stepTowardPage(seg, targetPage, attemptsLeft: attemptsLeft - 1);
    });
  }

  void _prefetchCurrent() {
    if (!mounted) return;
    final cIdx = _lastReportedChapter.clamp(0, widget.chapters.length - 1);
    final seg = widget.chapters[cIdx];
    ReaderImage.prefetchPages(
      context,
      seg.pages,
      _lastReportedPage,
      widget.preloadPagesCount,
      quality: widget.imageQuality,
    );
  }

  void _onScroll() {
    if (!mounted || !_scrollController.hasClients || _isJumping) return;
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final targetY = viewportHeight * 0.4;

    int? bestChapter;
    int? bestPage;
    double bestDist = double.infinity;

    for (int c = 0; c < widget.chapters.length; c++) {
      final seg = widget.chapters[c];
      for (int p = 0; p < seg.pages.length; p++) {
        final ctx = _keyFor(seg.keyId, p).currentContext;
        if (ctx == null) continue;
        final ro = ctx.findRenderObject();
        if (ro is! RenderBox || !ro.hasSize) continue;
        final top = ro.localToGlobal(Offset.zero).dy;
        final bottom = top + ro.size.height;
        if (bottom < 0 || top > viewportHeight) continue;

        final dist = (top <= targetY && bottom >= targetY)
            ? 0.0
            : (top - targetY).abs();
        if (dist < bestDist) {
          bestDist = dist;
          bestChapter = c;
          bestPage = p;
        }
      }
    }

    if (bestChapter != null &&
        bestPage != null &&
        (bestChapter != _lastReportedChapter ||
            bestPage != _lastReportedPage)) {
      _lastReportedChapter = bestChapter;
      _lastReportedPage = bestPage;
      widget.onChapterPageChanged(bestChapter, bestPage);
      _prefetchCurrent();
    }
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (!widget.seamlessTransition ||
        !_scrollController.hasClients ||
        _isJumping) {
      return false;
    }
    if (notification is! ScrollUpdateNotification &&
        notification is! OverscrollNotification &&
        notification is! ScrollEndNotification) {
      return false;
    }

    final metrics = notification.metrics;
    final atTopOverscroll = metrics.pixels < metrics.minScrollExtent - 56;
    final atBottomOverscroll = metrics.pixels > metrics.maxScrollExtent + 56;

    if (widget.prevChapterLabel != null && !widget.isLoadingPrev) {
      if (atTopOverscroll != _pullPrevReady.value) {
        _pullPrevReady.value = atTopOverscroll;
      }
      if (notification is ScrollEndNotification && _pullPrevReady.value) {
        _pullPrevReady.value = false;
        widget.onRequestPrevChapter?.call();
      } else if (metrics.pixels < metrics.minScrollExtent - 88) {
        _pullPrevReady.value = false;
        widget.onRequestPrevChapter?.call();
      }
    }

    if (widget.nextChapterLabel != null && !widget.isLoadingNext) {
      if (atBottomOverscroll != _pullNextReady.value) {
        _pullNextReady.value = atBottomOverscroll;
      }
      if (notification is ScrollEndNotification && _pullNextReady.value) {
        _pullNextReady.value = false;
        widget.onRequestNextChapter?.call();
      } else if (metrics.pixels > metrics.maxScrollExtent + 88) {
        _pullNextReady.value = false;
        widget.onRequestNextChapter?.call();
      }
    }

    return false;
  }

  Widget _buildPageItem(ChapterSegment seg, int pageIndex, double targetWidth) {
    final page = seg.pages[pageIndex];
    Widget imageWidget = ReaderImage(
      key: ValueKey('${seg.keyId}_${page.url}'),
      url: page.url,
      headers: page.headers ?? const {},
      bytes: page.bytes,
      index: pageIndex,
      width: targetWidth,
      scaleType: widget.scaleType,
      overrideFit: BoxFit.fitWidth,
      imageQuality: widget.imageQuality,
      showLoadingProgress: widget.showLoadingProgress,
      textColor: widget.textColor,
    );

    if (widget.pageGap > 0) {
      imageWidget = Padding(
        padding: EdgeInsets.only(bottom: widget.pageGap),
        child: imageWidget,
      );
    } else {
      // Slightly overdraw vertically by ~0.2% to seal subpixel seams between stacked slices
      imageWidget = Transform(
        alignment: Alignment.center,
        transform: Matrix4.diagonal3Values(1.0, 1.002, 1.0),
        child: imageWidget,
      );
    }

    return Center(
      key: _keyFor(seg.keyId, pageIndex),
      child: SizedBox(width: targetWidth, child: imageWidget),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final targetWidth = (screenWidth >= 600 && widget.maxWidth > 0)
        ? math.min(screenWidth, widget.maxWidth)
        : screenWidth;

    final initialIdx = widget.chapters.indexWhere((c) => c.isInitial);
    final centerIdx = initialIdx == -1 ? 0 : initialIdx;

    return Listener(
      onPointerDown: (_) => _userTouching = true,
      onPointerUp: (_) => _userTouching = false,
      onPointerCancel: (_) => _userTouching = false,
      child: ReaderZoomContainer(
        verticalScrollController: _scrollController,
        builder: (context, isZoomed) => NotificationListener<ScrollNotification>(
          onNotification: _onScrollNotification,
          child: CustomScrollView(
            controller: _scrollController,
            center: _centerKey,
            physics: isZoomed
                ? const NeverScrollableScrollPhysics()
                : const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
            slivers: [
              // Top transition card above the earliest loaded chapter
              if (widget.seamlessTransition && widget.chapters.isNotEmpty)
                SliverToBoxAdapter(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _pullPrevReady,
                    builder: (context, pullReady, _) => ChapterTransitionCard(
                      isPrevious: true,
                      currentLabel: widget.chapters.first.label,
                      targetLabel: widget.prevChapterLabel,
                      targetTitle: widget.prevChapterTitle,
                      isLoading: widget.isLoadingPrev,
                      isPullReady: pullReady,
                      textColor: widget.textColor,
                      surfaceColor: widget.surfaceColor,
                      onTrigger: widget.onRequestPrevChapter,
                    ),
                  ),
                ),

              // Chapters BEFORE the initial chapter (farthest-from-center to closest-to-center)
              for (int c = 0; c < centerIdx; c++) ...[
                if (widget.chapters[c].isLoading)
                  const SliverToBoxAdapter(
                    child: SizedBox(
                      height: 160,
                      child: Center(
                        child: AppProgressIndicator(
                          type: AppProgressType.circular,
                        ),
                      ),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate((context, revIdx) {
                      final pIdx = widget.chapters[c].pages.length - 1 - revIdx;
                      return _buildPageItem(
                        widget.chapters[c],
                        pIdx,
                        targetWidth,
                      );
                    }, childCount: widget.chapters[c].pages.length),
                  ),
                // Divider between chapter c and chapter c+1
                SliverToBoxAdapter(
                  child: ChapterTransitionCard(
                    isPrevious: true,
                    currentLabel: widget.chapters[c + 1].label,
                    targetLabel: widget.chapters[c].label,
                    isLoaded: true,
                    textColor: widget.textColor,
                    surfaceColor: widget.surfaceColor,
                  ),
                ),
              ],

              // Initial (center) chapter
              if (widget.chapters.isNotEmpty)
                SliverList(
                  key: _centerKey,
                  delegate: SliverChildBuilderDelegate(
                    (context, pIdx) => _buildPageItem(
                      widget.chapters[centerIdx],
                      pIdx,
                      targetWidth,
                    ),
                    childCount: widget.chapters[centerIdx].pages.length,
                  ),
                )
              else
                SliverToBoxAdapter(
                  key: _centerKey,
                  child: const SizedBox.shrink(),
                ),

              // Chapters AFTER the initial chapter
              for (int c = centerIdx + 1; c < widget.chapters.length; c++) ...[
                SliverToBoxAdapter(
                  child: ChapterTransitionCard(
                    isPrevious: false,
                    currentLabel: widget.chapters[c - 1].label,
                    targetLabel: widget.chapters[c].label,
                    isLoaded: true,
                    textColor: widget.textColor,
                    surfaceColor: widget.surfaceColor,
                  ),
                ),
                if (widget.chapters[c].isLoading)
                  const SliverToBoxAdapter(
                    child: SizedBox(
                      height: 160,
                      child: Center(
                        child: AppProgressIndicator(
                          type: AppProgressType.circular,
                        ),
                      ),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, pIdx) =>
                          _buildPageItem(widget.chapters[c], pIdx, targetWidth),
                      childCount: widget.chapters[c].pages.length,
                    ),
                  ),
              ],

              // Bottom transition card below the latest loaded chapter
              if (widget.seamlessTransition && widget.chapters.isNotEmpty)
                SliverToBoxAdapter(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _pullNextReady,
                    builder: (context, pullReady, _) => ChapterTransitionCard(
                      isPrevious: false,
                      currentLabel: widget.chapters.last.label,
                      targetLabel: widget.nextChapterLabel,
                      targetTitle: widget.nextChapterTitle,
                      isLoading: widget.isLoadingNext,
                      isPullReady: pullReady,
                      textColor: widget.textColor,
                      surfaceColor: widget.surfaceColor,
                      onTrigger: widget.onRequestNextChapter,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
