import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';
import 'package:shonenx/features/reader/providers/reader_provider.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/source_engine/models/chapter_page.dart';

import 'chapter_transition_card.dart';
import 'reader_image.dart';
import 'reader_zoom_container.dart';

sealed class _PageEntry {
  const _PageEntry();
}

class _SpreadEntry extends _PageEntry {
  final int chapterIndex;
  final String chapterKeyId;
  final int startPageIndex;
  final List<ChapterPage> pages;

  const _SpreadEntry({
    required this.chapterIndex,
    required this.chapterKeyId,
    required this.startPageIndex,
    required this.pages,
  });
}

class _TransitionEntry extends _PageEntry {
  final bool isPrevious;
  final String currentLabel;
  final String? targetLabel;
  final String? targetTitle;
  final bool isLoading;
  final bool isLoaded;

  const _TransitionEntry({
    required this.isPrevious,
    required this.currentLabel,
    this.targetLabel,
    this.targetTitle,
    this.isLoading = false,
    this.isLoaded = false,
  });
}

class _LoadingChapterEntry extends _PageEntry {
  final String label;
  const _LoadingChapterEntry(this.label);
}

class ReaderPageView extends StatefulWidget {
  final List<ChapterSegment> chapters;
  final int activeChapterIndex;
  final int currentPage;
  final ReaderDirection direction;
  final ReaderScaleType scaleType;
  final ReaderPageLayout pageLayout;
  final bool doublePageShift;
  final double doublePageGap;
  final ReaderImageQuality imageQuality;
  final bool showLoadingProgress;
  final int preloadPagesCount;
  final bool seamlessTransition;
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

  const ReaderPageView({
    super.key,
    required this.chapters,
    required this.activeChapterIndex,
    required this.currentPage,
    required this.direction,
    required this.scaleType,
    required this.pageLayout,
    required this.doublePageShift,
    required this.doublePageGap,
    required this.imageQuality,
    required this.showLoadingProgress,
    required this.preloadPagesCount,
    required this.seamlessTransition,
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
  State<ReaderPageView> createState() => ReaderPageViewState();
}

class ReaderPageViewState extends State<ReaderPageView> {
  final GlobalKey<ReaderZoomContainerState> _zoomKey = GlobalKey();
  late PageController _pageController;
  List<_PageEntry> _entries = const [];
  int _lastSpreadIndex = 0;
  bool _programmaticJump = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool _resolveDoublePage(BuildContext context) {
    switch (widget.pageLayout) {
      case ReaderPageLayout.single:
        return false;
      case ReaderPageLayout.doublePage:
        return true;
      case ReaderPageLayout.auto:
        final size = MediaQuery.sizeOf(context);
        return size.width >= 600 && size.width > size.height;
    }
  }

  List<_PageEntry> _buildEntries(bool isDouble) {
    final list = <_PageEntry>[];
    if (widget.chapters.isEmpty) return list;

    if (widget.seamlessTransition) {
      list.add(
        _TransitionEntry(
          isPrevious: true,
          currentLabel: widget.chapters.first.label,
          targetLabel: widget.prevChapterLabel,
          targetTitle: widget.prevChapterTitle,
          isLoading: widget.isLoadingPrev,
        ),
      );
    }

    for (int c = 0; c < widget.chapters.length; c++) {
      if (c > 0) {
        list.add(
          _TransitionEntry(
            isPrevious: false,
            currentLabel: widget.chapters[c - 1].label,
            targetLabel: widget.chapters[c].label,
            isLoaded: true,
          ),
        );
      }

      final seg = widget.chapters[c];
      if (seg.isLoading) {
        list.add(_LoadingChapterEntry(seg.label));
        continue;
      }

      if (!isDouble) {
        for (int p = 0; p < seg.pages.length; p++) {
          list.add(
            _SpreadEntry(
              chapterIndex: c,
              chapterKeyId: seg.keyId,
              startPageIndex: p,
              pages: [seg.pages[p]],
            ),
          );
        }
      } else {
        int p = 0;
        if (widget.doublePageShift && seg.pages.isNotEmpty) {
          list.add(
            _SpreadEntry(
              chapterIndex: c,
              chapterKeyId: seg.keyId,
              startPageIndex: 0,
              pages: [seg.pages[0]],
            ),
          );
          p = 1;
        }
        while (p < seg.pages.length) {
          if (p + 1 < seg.pages.length) {
            list.add(
              _SpreadEntry(
                chapterIndex: c,
                chapterKeyId: seg.keyId,
                startPageIndex: p,
                pages: [seg.pages[p], seg.pages[p + 1]],
              ),
            );
            p += 2;
          } else {
            list.add(
              _SpreadEntry(
                chapterIndex: c,
                chapterKeyId: seg.keyId,
                startPageIndex: p,
                pages: [seg.pages[p]],
              ),
            );
            p += 1;
          }
        }
      }
    }

    if (widget.seamlessTransition) {
      list.add(
        _TransitionEntry(
          isPrevious: false,
          currentLabel: widget.chapters.last.label,
          targetLabel: widget.nextChapterLabel,
          targetTitle: widget.nextChapterTitle,
          isLoading: widget.isLoadingNext,
        ),
      );
    }

    return list;
  }

  int _findSpreadIndexFor(int chapterIndex, int pageIndex) {
    for (int i = 0; i < _entries.length; i++) {
      final entry = _entries[i];
      if (entry is _SpreadEntry && entry.chapterIndex == chapterIndex) {
        final end = entry.startPageIndex + entry.pages.length - 1;
        if (pageIndex >= entry.startPageIndex && pageIndex <= end) {
          return i;
        }
      }
    }
    return widget.seamlessTransition ? 1 : 0;
  }

  void jumpToPage(int page, {int? chapterIndex}) {
    final cIdx = chapterIndex ?? widget.activeChapterIndex;
    final targetSpread = _findSpreadIndexFor(cIdx, page);
    if (_pageController.hasClients &&
        _pageController.page?.round() != targetSpread) {
      _programmaticJump = true;
      _pageController.jumpToPage(targetSpread);
      _lastSpreadIndex = targetSpread;
      _programmaticJump = false;
    }
    _zoomKey.currentState?.resetZoom(animate: false);
    _prefetchFrom(cIdx, page);
  }

  void nextSpread() {
    if (!_pageController.hasClients) return;
    final current = _pageController.page?.round() ?? _lastSpreadIndex;
    if (current + 1 < _entries.length) {
      _pageController.animateToPage(
        current + 1,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onRequestNextChapter?.call();
    }
  }

  void prevSpread() {
    if (!_pageController.hasClients) return;
    final current = _pageController.page?.round() ?? _lastSpreadIndex;
    if (current - 1 >= 0) {
      _pageController.animateToPage(
        current - 1,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onRequestPrevChapter?.call();
    }
  }

  void _prefetchFrom(int chapterIndex, int pageIndex) {
    if (!mounted ||
        chapterIndex < 0 ||
        chapterIndex >= widget.chapters.length) {
      return;
    }
    ReaderImage.prefetchPages(
      context,
      widget.chapters[chapterIndex].pages,
      pageIndex,
      widget.preloadPagesCount,
      quality: widget.imageQuality,
    );
  }

  void _onPageChanged(int spreadIndex) {
    _lastSpreadIndex = spreadIndex;
    _zoomKey.currentState?.resetZoom(animate: false);
    if (_programmaticJump) return;
    if (spreadIndex < 0 || spreadIndex >= _entries.length) return;

    final entry = _entries[spreadIndex];
    if (entry is _SpreadEntry) {
      widget.onChapterPageChanged(entry.chapterIndex, entry.startPageIndex);
      _prefetchFrom(entry.chapterIndex, entry.startPageIndex);
    }
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (!widget.seamlessTransition || !_pageController.hasClients) {
      return false;
    }
    if (notification is OverscrollNotification) {
      final idx = _pageController.page?.round() ?? _lastSpreadIndex;
      if (idx == 0 &&
          widget.prevChapterLabel != null &&
          !widget.isLoadingPrev &&
          notification.overscroll < -16) {
        widget.onRequestPrevChapter?.call();
      } else if (idx == _entries.length - 1 &&
          widget.nextChapterLabel != null &&
          !widget.isLoadingNext &&
          notification.overscroll > 16) {
        widget.onRequestNextChapter?.call();
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final isDouble = _resolveDoublePage(context);
    final newEntries = _buildEntries(isDouble);
    final oldTarget = _findSpreadIndexFor(
      widget.activeChapterIndex,
      widget.currentPage,
    );

    _entries = newEntries;

    final desiredSpread = _findSpreadIndexFor(
      widget.activeChapterIndex,
      widget.currentPage,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pageController.hasClients) return;
      final current = _pageController.page?.round();
      final currentEntry =
          current != null && current >= 0 && current < _entries.length
              ? _entries[current]
              : null;
      // Only sync controller if we're not sitting on a transition card
      if (currentEntry is! _TransitionEntry &&
          current != desiredSpread &&
          oldTarget == desiredSpread) {
        _programmaticJump = true;
        _pageController.jumpToPage(desiredSpread);
        _lastSpreadIndex = desiredSpread;
        _programmaticJump = false;
      }
    });

    final isRtl = widget.direction == ReaderDirection.rtl;

    return ReaderZoomContainer(
      key: _zoomKey,
      onSwipeLeftEdge: isRtl ? nextSpread : prevSpread,
      onSwipeRightEdge: isRtl ? prevSpread : nextSpread,
      builder: (context, isZoomed) => NotificationListener<ScrollNotification>(
        onNotification: _onScrollNotification,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            dragDevices: {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
            },
          ),
          child: PageView.builder(
            physics: isZoomed
                ? const NeverScrollableScrollPhysics()
                : const BouncingScrollPhysics(),
            controller: _pageController,
            reverse: isRtl,
            allowImplicitScrolling: true,
            itemCount: _entries.length,
            onPageChanged: _onPageChanged,
            itemBuilder: (context, index) {
              final entry = _entries[index];
              return switch (entry) {
                _SpreadEntry() => _buildSpread(entry, isRtl),
                _TransitionEntry() => ChapterTransitionCard(
                  isPrevious: entry.isPrevious,
                  isHorizontal: true,
                  isRtl: isRtl,
                  currentLabel: entry.currentLabel,
                  targetLabel: entry.targetLabel,
                  targetTitle: entry.targetTitle,
                  isLoading: entry.isLoading,
                  isLoaded: entry.isLoaded,
                  textColor: widget.textColor,
                  surfaceColor: widget.surfaceColor,
                  onTrigger: entry.isPrevious
                      ? widget.onRequestPrevChapter
                      : widget.onRequestNextChapter,
                ),
                _LoadingChapterEntry() => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppProgressIndicator(type: AppProgressType.circular),
                      const SizedBox(height: 12),
                      Text(
                        'Loading ${entry.label}...',
                        style: TextStyle(
                          color: widget.textColor.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              };
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSpread(_SpreadEntry entry, bool isRtl) {
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;

    if (entry.pages.length == 1) {
      final page = entry.pages.first;
      return Center(
        child: ReaderImage(
          key: ValueKey('${entry.chapterKeyId}_${page.url}'),
          url: page.url,
          headers: page.headers ?? const {},
          bytes: page.bytes,
          index: entry.startPageIndex,
          scaleType: widget.scaleType,
          overrideFit:
              isLandscape && widget.scaleType == ReaderScaleType.fitWidth
              ? BoxFit.contain
              : null,
          imageQuality: widget.imageQuality,
          showLoadingProgress: widget.showLoadingProgress,
          textColor: widget.textColor,
        ),
      );
    }

    final leftPage = isRtl ? entry.pages[1] : entry.pages[0];
    final rightPage = isRtl ? entry.pages[0] : entry.pages[1];
    final leftIdx = isRtl ? entry.startPageIndex + 1 : entry.startPageIndex;
    final rightIdx = isRtl ? entry.startPageIndex : entry.startPageIndex + 1;

    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: ReaderImage(
              key: ValueKey('${entry.chapterKeyId}_${leftPage.url}'),
              url: leftPage.url,
              headers: leftPage.headers ?? const {},
              bytes: leftPage.bytes,
              index: leftIdx,
              scaleType: ReaderScaleType.original,
              overrideFit: BoxFit.contain,
              imageQuality: widget.imageQuality,
              showLoadingProgress: widget.showLoadingProgress,
              textColor: widget.textColor,
            ),
          ),
        ),
        if (widget.doublePageGap > 0) SizedBox(width: widget.doublePageGap),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: ReaderImage(
              key: ValueKey('${entry.chapterKeyId}_${rightPage.url}'),
              url: rightPage.url,
              headers: rightPage.headers ?? const {},
              bytes: rightPage.bytes,
              index: rightIdx,
              scaleType: ReaderScaleType.original,
              overrideFit: BoxFit.contain,
              imageQuality: widget.imageQuality,
              showLoadingProgress: widget.showLoadingProgress,
              textColor: widget.textColor,
            ),
          ),
        ),
      ],
    );
  }
}
