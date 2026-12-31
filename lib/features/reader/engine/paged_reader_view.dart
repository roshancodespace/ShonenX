import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/reader/domain/reader_document.dart';
import 'package:shonenx/features/reader/engine/reader_image_view.dart';
import 'package:shonenx/features/reader/engine/reader_zoom_controller.dart';
import 'package:shonenx/features/reader/presentation/widgets/chapter_transition_card.dart';
import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';
import 'package:shonenx/source_engine/models/chapter_page.dart';

sealed class _PagedEntry {
  const _PagedEntry();
}

class _SpreadEntry extends _PagedEntry {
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

class _TransitionEntry extends _PagedEntry {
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

class _LoadingChapterEntry extends _PagedEntry {
  final String label;
  const _LoadingChapterEntry(this.label);
}

/// Horizontal paged (LTR / RTL, single / double-page) reader with
/// container-level zoom on the reading surface.
class PagedReaderView extends StatefulWidget {
  final List<ChapterSegment> chapters;
  final int activeChapterIndex;
  final int currentPage;
  final ReaderDirection direction;
  final ReaderScaleType scaleType;
  final ReaderPageLayout pageLayout;
  final ReaderTransition transition;
  final bool doublePageShift;
  final double doublePageGap;
  final ReaderImageQuality imageQuality;
  final bool translationEnabled;
  final String translationTargetLanguage;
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

  const PagedReaderView({
    super.key,
    required this.chapters,
    required this.activeChapterIndex,
    required this.currentPage,
    required this.direction,
    required this.scaleType,
    required this.pageLayout,
    this.transition = ReaderTransition.slide,
    required this.doublePageShift,
    required this.doublePageGap,
    required this.imageQuality,
    this.translationEnabled = false,
    this.translationTargetLanguage = 'en',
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
  State<PagedReaderView> createState() => PagedReaderViewState();
}

class PagedReaderViewState extends State<PagedReaderView>
    with SingleTickerProviderStateMixin {
  final ReaderZoomController _zoom = ReaderZoomController();
  final ReaderPinchTracker _pinch = ReaderPinchTracker();
  late final PageController _pageController;
  late final AnimationController _zoomAnimController;

  List<_PagedEntry> _entries = const [];
  int _lastSpreadIndex = 0;
  bool _programmaticJump = false;
  bool _initialSynced = false;

  Size _viewportSize = Size.zero;
  double _edgeOverswipe = 0.0;
  bool _edgeTriggered = false;
  Offset? _pointerDownPos;

  double _animStartScale = 1.0;
  double _animTargetScale = 1.0;
  Offset _animStartPan = Offset.zero;
  Offset _animTargetPan = Offset.zero;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _zoomAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(_onZoomAnimTick);
  }

  @override
  void dispose() {
    _zoomAnimController.dispose();
    _zoom.dispose();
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

  List<_PagedEntry> _buildEntries(bool isDouble) {
    final list = <_PagedEntry>[];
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
    _zoom.reset();
    _prefetchFrom(cIdx, page);
  }

  void nextSpread() {
    if (!_pageController.hasClients) return;
    final current = _pageController.page?.round() ?? _lastSpreadIndex;
    if (current + 1 < _entries.length) {
      _pageController.animateToPage(
        current + 1,
        duration: const Duration(milliseconds: 220),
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
        duration: const Duration(milliseconds: 220),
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
    ReaderImageView.prefetchPages(
      context,
      widget.chapters[chapterIndex].pages,
      pageIndex,
      widget.preloadPagesCount,
      quality: widget.imageQuality,
    );
  }

  void _onPageChanged(int spreadIndex) {
    _lastSpreadIndex = spreadIndex;
    _zoom.reset();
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

  // ── Container-level Zoom ──

  void _onZoomAnimTick() {
    final t = Curves.easeOutCubic.transform(_zoomAnimController.value);
    final s = _animStartScale + (_animTargetScale - _animStartScale) * t;
    final p = Offset.lerp(_animStartPan, _animTargetPan, t) ?? Offset.zero;
    _zoom.setZoom(scale: s, pan: p);
  }

  void _animateZoomTo(double targetScale, Offset targetPan) {
    _animStartScale = _zoom.scale;
    _animTargetScale = targetScale.clamp(_zoom.minScale, _zoom.maxScale);
    _animStartPan = _zoom.pan;
    _animTargetPan = ReaderZoomController.clampPagedPan(
      pan: targetPan,
      scale: _animTargetScale,
      viewportSize: _viewportSize,
    );
    _zoomAnimController.forward(from: 0);
  }

  void _handleDoubleTap(Offset pos) {
    if (_zoom.isZoomed) {
      _animateZoomTo(1.0, Offset.zero);
    } else {
      final s = _zoom.doubleTapScale;
      _animateZoomTo(s, Offset(-pos.dx * (s - 1.0), -pos.dy * (s - 1.0)));
    }
  }

  void _applyZoom({
    required double targetScale,
    required Offset focalPoint,
    Offset? prevFocalPoint,
  }) {
    if (_viewportSize == Size.zero) return;
    final res = _zoom.computePagedZoom(
      targetScale: targetScale,
      focalPoint: focalPoint,
      prevFocalPoint: prevFocalPoint,
      viewportSize: _viewportSize,
    );
    _zoom.setZoom(scale: res.scale, pan: res.pan);
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final isCtrl =
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;
    if (!isCtrl) return;

    final factor = event.scrollDelta.dy < 0 ? 1.15 : 0.87;
    _applyZoom(
      targetScale: _zoom.scale * factor,
      focalPoint: event.localPosition,
    );
  }

  void _onPointerMove(PointerMoveEvent event, bool isRtl) {
    final pinchUpdate = _pinch.onPointerMove(
      event.pointer,
      event.localPosition,
      _zoom.scale,
    );
    if (pinchUpdate != null) {
      _applyZoom(
        targetScale: pinchUpdate.targetScale,
        focalPoint: pinchUpdate.focalPoint,
        prevFocalPoint: pinchUpdate.prevFocalPoint,
      );
      return;
    }

    if (_pinch.pointerCount != 1 || !_zoom.isZoomed) return;

    final delta = event.delta;
    final minX = -(_viewportSize.width * (_zoom.scale - 1.0));
    final minY = -(_viewportSize.height * (_zoom.scale - 1.0));
    final rawX = _zoom.pan.dx + delta.dx;
    final clampedX = rawX.clamp(minX, 0.0);
    final excessX = rawX - clampedX;

    if (excessX.abs() > 0 && !_edgeTriggered) {
      _edgeOverswipe += excessX;
      if (_edgeOverswipe > 56.0) {
        _edgeTriggered = true;
        _zoom.reset();
        isRtl ? nextSpread() : prevSpread();
        return;
      } else if (_edgeOverswipe < -56.0) {
        _edgeTriggered = true;
        _zoom.reset();
        isRtl ? prevSpread() : nextSpread();
        return;
      }
    } else if (excessX == 0) {
      _edgeOverswipe = 0.0;
    }

    final clampedY = (_zoom.pan.dy + delta.dy).clamp(minY, 0.0);
    _zoom.setPan(Offset(clampedX, clampedY));
  }

  void _onPinchEnd() {
    if (!_zoom.isZoomed && (_zoom.scale != 1.0 || _zoom.pan != Offset.zero)) {
      _animateZoomTo(1.0, Offset.zero);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDouble = _resolveDoublePage(context);
    final oldTarget = _findSpreadIndexFor(
      widget.activeChapterIndex,
      widget.currentPage,
    );
    _entries = _buildEntries(isDouble);
    final desiredSpread = _findSpreadIndexFor(
      widget.activeChapterIndex,
      widget.currentPage,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pageController.hasClients) return;
      final current = _pageController.page?.round();
      if (!_initialSynced) {
        _initialSynced = true;
        if (current != desiredSpread) {
          _programmaticJump = true;
          _pageController.jumpToPage(desiredSpread);
          _lastSpreadIndex = desiredSpread;
          _programmaticJump = false;
        }
        return;
      }
      final currentEntry =
          current != null && current >= 0 && current < _entries.length
          ? _entries[current]
          : null;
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

    return LayoutBuilder(
      builder: (context, constraints) {
        _viewportSize = constraints.biggest;
        return ListenableBuilder(
          listenable: _zoom,
          builder: (context, child) {
            final isZoomed = _zoom.isZoomed;
            final disablePageScroll = isZoomed || _pinch.isPinching;

            return Listener(
              onPointerDown: (event) {
                final pinchStarted = _pinch.onPointerDown(
                  event.pointer,
                  event.localPosition,
                  _zoom.scale,
                );
                _pointerDownPos = _pinch.pointerCount == 1
                    ? event.localPosition
                    : null;
                if (_pinch.pointerCount == 1) {
                  _edgeOverswipe = 0.0;
                  _edgeTriggered = false;
                }
                if (pinchStarted) {
                  _zoomAnimController.stop();
                  if (mounted) setState(() {});
                }
              },
              onPointerMove: (event) => _onPointerMove(event, isRtl),
              onPointerUp: (event) {
                final downPos = _pointerDownPos;
                final wasSingleTap =
                    _pinch.pointerCount == 1 &&
                    downPos != null &&
                    (event.localPosition - downPos).distance <= kTouchSlop;
                _pointerDownPos = null;
                final pinchEnded = _pinch.onPointerUpOrCancel(
                  event.pointer,
                  _zoom.scale,
                );
                if (pinchEnded) {
                  _onPinchEnd();
                  if (mounted) setState(() {});
                }
                if (wasSingleTap && _zoom.recordTapUp(event.localPosition)) {
                  _handleDoubleTap(event.localPosition);
                }
              },
              onPointerCancel: (event) {
                _pointerDownPos = null;
                final pinchEnded = _pinch.onPointerUpOrCancel(
                  event.pointer,
                  _zoom.scale,
                );
                if (pinchEnded) {
                  _onPinchEnd();
                  if (mounted) setState(() {});
                }
              },
              onPointerPanZoomStart: (event) {
                if (_pinch.onPanZoomStart(event.localPosition, _zoom.scale)) {
                  _zoomAnimController.stop();
                  if (mounted) setState(() {});
                }
              },
              onPointerPanZoomUpdate: (event) {
                final u = _pinch.onPanZoomUpdate(
                  event.scale,
                  event.localPosition,
                  event.panDelta,
                );
                _applyZoom(
                  targetScale: u.targetScale,
                  focalPoint: u.focalPoint,
                  prevFocalPoint: u.prevFocalPoint,
                );
              },
              onPointerPanZoomEnd: (_) {
                if (_pinch.onPanZoomEnd()) {
                  _onPinchEnd();
                  if (mounted) setState(() {});
                }
              },
              onPointerSignal: _onPointerSignal,
              child: ClipRect(
                child: Transform(
                  alignment: Alignment.topLeft,
                  transform: Matrix4.identity()
                    ..translateByDouble(_zoom.pan.dx, _zoom.pan.dy, 0, 1)
                    ..scaleByDouble(_zoom.scale, _zoom.scale, 1, 1),
                  child: NotificationListener<ScrollNotification>(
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
                        physics: disablePageScroll
                            ? const NeverScrollableScrollPhysics()
                            : const BouncingScrollPhysics(),
                        controller: _pageController,
                        reverse: isRtl,
                        allowImplicitScrolling: true,
                        itemCount: _entries.length,
                        onPageChanged: _onPageChanged,
                        itemBuilder: (context, index) =>
                            _buildEntryItem(_entries[index], isRtl),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEntryItem(_PagedEntry entry, bool isRtl) {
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
  }

  Widget _buildSpread(_SpreadEntry entry, bool isRtl) {
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;

    if (entry.pages.length == 1) {
      final page = entry.pages.first;
      return Center(
        child: ReaderImageView(
          key: ValueKey('${entry.chapterKeyId}_${page.url}'),
          url: page.url,
          headers: page.headers ?? const {},
          bytes: page.bytes,
          index: entry.startPageIndex,
          translationEnabled: widget.translationEnabled,
          translationTargetLanguage: widget.translationTargetLanguage,
          translationPageKey: '${entry.chapterKeyId}_${page.url}',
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
            child: ReaderImageView(
              key: ValueKey('${entry.chapterKeyId}_${leftPage.url}'),
              url: leftPage.url,
              headers: leftPage.headers ?? const {},
              bytes: leftPage.bytes,
              index: leftIdx,
              translationEnabled: widget.translationEnabled,
              translationTargetLanguage: widget.translationTargetLanguage,
              translationPageKey: '${entry.chapterKeyId}_${leftPage.url}',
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
            child: ReaderImageView(
              key: ValueKey('${entry.chapterKeyId}_${rightPage.url}'),
              url: rightPage.url,
              headers: rightPage.headers ?? const {},
              bytes: rightPage.bytes,
              index: rightIdx,
              translationEnabled: widget.translationEnabled,
              translationTargetLanguage: widget.translationTargetLanguage,
              translationPageKey: '${entry.chapterKeyId}_${rightPage.url}',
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
