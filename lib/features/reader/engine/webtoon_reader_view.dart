import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/reader/domain/reader_document.dart';
import 'package:shonenx/features/reader/engine/document_layout.dart';
import 'package:shonenx/features/reader/engine/reader_image_view.dart';
import 'package:shonenx/features/reader/engine/reader_zoom_controller.dart';
import 'package:shonenx/features/reader/presentation/widgets/chapter_transition_card.dart';
import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_progress_indicator.dart';

/// Continuous vertical (Webtoon) manga reader with deterministic layout,
/// container-level zoom, scroll-compensated aspect-ratio resolution, and
/// stable chapter transitions.
class WebtoonReaderView extends StatefulWidget {
  final List<ChapterSegment> chapters;
  final int activeChapterIndex;
  final int initialPage;
  final ReaderScaleType scaleType;
  final ReaderImageQuality imageQuality;
  final bool translationEnabled;
  final String translationTargetLanguage;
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

  const WebtoonReaderView({
    super.key,
    required this.chapters,
    required this.activeChapterIndex,
    required this.initialPage,
    required this.scaleType,
    required this.imageQuality,
    this.translationEnabled = false,
    this.translationTargetLanguage = 'en',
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
  State<WebtoonReaderView> createState() => WebtoonReaderViewState();
}

class WebtoonReaderViewState extends State<WebtoonReaderView>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final WebtoonLayoutEngine _layout = WebtoonLayoutEngine();
  final ReaderZoomController _zoom = ReaderZoomController();
  final ReaderPinchTracker _pinch = ReaderPinchTracker();

  late final Ticker _autoScrollTicker;
  late final AnimationController _zoomAnimController;

  Duration _lastTickElapsed = Duration.zero;
  bool _userTouching = false;

  Size _viewportSize = Size.zero;
  double _zoomAnimStartScale = 1.0;
  double _zoomAnimTargetScale = 1.0;
  Offset _zoomAnimFocal = Offset.zero;
  Offset? _pointerDownPos;

  int _lastReportedChapter = -1;
  int _lastReportedPage = -1;
  bool _initialJumpDone = false;
  bool _isJumping = false;

  final ValueNotifier<bool> _pullPrevReady = ValueNotifier(false);
  final ValueNotifier<bool> _pullNextReady = ValueNotifier(false);

  double get _baseWidth {
    if (_viewportSize.width <= 0) return 400.0;
    return (_viewportSize.width >= 600 && widget.maxWidth > 0)
        ? math.min(_viewportSize.width, widget.maxWidth)
        : _viewportSize.width;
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

    _zoomAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(_onZoomAnimTick);

    _rebuildLayout(preserveAnchor: false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.initialPage > 0) {
        _jumpToInitial();
      } else {
        _initialJumpDone = true;
        _prefetchCurrent();
      }
    });
  }

  @override
  void didUpdateWidget(covariant WebtoonReaderView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.autoScrollActive != oldWidget.autoScrollActive) {
      _lastTickElapsed = Duration.zero;
      if (widget.autoScrollActive) {
        if (!_autoScrollTicker.isActive) _autoScrollTicker.start();
      } else {
        _autoScrollTicker.stop();
      }
    }

    final chaptersChanged =
        widget.chapters != oldWidget.chapters ||
        widget.seamlessTransition != oldWidget.seamlessTransition ||
        widget.prevChapterLabel != oldWidget.prevChapterLabel ||
        widget.nextChapterLabel != oldWidget.nextChapterLabel ||
        widget.isLoadingPrev != oldWidget.isLoadingPrev ||
        widget.isLoadingNext != oldWidget.isLoadingNext;

    if (chaptersChanged) {
      _rebuildLayout(preserveAnchor: _initialJumpDone);
    } else if (widget.pageGap != oldWidget.pageGap ||
        widget.maxWidth != oldWidget.maxWidth) {
      _layout.updateGeometry(
        baseWidth: _baseWidth,
        pageGap: widget.pageGap,
        scale: _zoom.scale,
      );
    }
  }

  @override
  void dispose() {
    _autoScrollTicker.dispose();
    _zoomAnimController.dispose();
    _zoom.dispose();
    _pullPrevReady.dispose();
    _pullNextReady.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _rebuildLayout({required bool preserveAnchor}) {
    String? anchorId;
    double anchorSubOffset = 0.0;

    if (preserveAnchor &&
        _scrollController.hasClients &&
        _layout.itemCount > 0) {
      final pixels = _scrollController.position.pixels;
      final anchorIdx = _layout.indexAtOffset(pixels);
      anchorId = _layout.items[anchorIdx].stableId;
      anchorSubOffset = pixels - _layout.offsetOf(anchorIdx);
    }

    _layout.rebuildDocument(
      chapters: widget.chapters,
      seamlessTransition: widget.seamlessTransition,
      prevChapterLabel: widget.prevChapterLabel,
      prevChapterTitle: widget.prevChapterTitle,
      nextChapterLabel: widget.nextChapterLabel,
      nextChapterTitle: widget.nextChapterTitle,
      isLoadingPrev: widget.isLoadingPrev,
      isLoadingNext: widget.isLoadingNext,
      baseWidth: _baseWidth,
      pageGap: widget.pageGap,
      scale: _zoom.scale,
    );

    if (anchorId != null && _scrollController.hasClients) {
      final newIdx = _layout.itemIndexForStableId(anchorId);
      if (newIdx != null) {
        final targetPixels = _layout.offsetOf(newIdx) + anchorSubOffset;
        if ((targetPixels - _scrollController.position.pixels).abs() > 0.5) {
          _scrollController.position.correctPixels(targetPixels);
        }
      }
    }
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
    final itemIdx = _layout.itemIndexForPage(cIdx, page);
    if (itemIdx == null) return;

    final changed = _lastReportedChapter != cIdx || _lastReportedPage != page;
    _lastReportedChapter = cIdx;
    _lastReportedPage = page;

    if (_scrollController.hasClients) {
      _isJumping = true;
      final pos = _scrollController.position;
      final target = _layout
          .offsetOf(itemIdx)
          .clamp(pos.minScrollExtent, pos.maxScrollExtent);
      _scrollController.jumpTo(target);
      _isJumping = false;
    }
    if (changed) {
      widget.onChapterPageChanged(cIdx, page);
    }
    _prefetchCurrent();
  }

  void _prefetchCurrent() {
    if (!mounted || widget.chapters.isEmpty) return;
    final cIdx = _lastReportedChapter.clamp(0, widget.chapters.length - 1);
    final seg = widget.chapters[cIdx];
    ReaderImageView.prefetchPages(
      context,
      seg.pages,
      _lastReportedPage,
      widget.preloadPagesCount,
      quality: widget.imageQuality,
    );
  }

  void _onScroll() {
    if (!mounted || !_scrollController.hasClients || _isJumping) return;
    final probeY =
        _scrollController.position.pixels + _viewportSize.height * 0.4;
    final pageItem = _layout.pageAtOffset(probeY);
    if (pageItem == null) return;

    if (pageItem.chapterIndex != _lastReportedChapter ||
        pageItem.pageIndex != _lastReportedPage) {
      _lastReportedChapter = pageItem.chapterIndex;
      _lastReportedPage = pageItem.pageIndex;
      widget.onChapterPageChanged(pageItem.chapterIndex, pageItem.pageIndex);
      _prefetchCurrent();
    }
  }

  void _onAspectRatioResolved(PageDocumentItem item, double ratio) {
    if (!mounted) return;
    final idx = _layout.itemIndexForPage(item.chapterIndex, item.pageIndex);
    final oldExtent = idx != null ? _layout.extentAt(idx) : 0.0;
    final oldOffset = idx != null ? _layout.offsetOf(idx) : 0.0;

    final changed = _layout.setAspectRatio(item.cacheKey, ratio);
    if (!changed) return;

    if (idx != null && _scrollController.hasClients) {
      final newExtent = _layout.extentAt(idx);
      final delta = newExtent - oldExtent;
      final currentPixels = _scrollController.position.pixels;
      // If this page is above the top of the viewport, compensate scroll offset
      // so visible content never shifts.
      if (oldOffset + oldExtent <= currentPixels + 1.0 && delta.abs() > 0.5) {
        _scrollController.position.correctPixels(currentPixels + delta);
      }
    }

    setState(() {});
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
    final delta = 90.0 * widget.autoScrollSpeed * _zoom.scale * dt;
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

  // ── Container-level Zoom & Horizontal Pan ──

  void _applyZoom({
    required double targetScale,
    required Offset focalPoint,
    Offset? prevFocalPoint,
  }) {
    if (_viewportSize == Size.zero) return;
    final currentScrollY = _scrollController.hasClients
        ? _scrollController.position.pixels
        : 0.0;
    final unscaledTotal = _layout.scale > 0
        ? _layout.totalHeight / _layout.scale
        : 0.0;

    final res = _zoom.computeWebtoonZoom(
      targetScale: targetScale,
      focalPoint: focalPoint,
      prevFocalPoint: prevFocalPoint,
      currentScrollY: currentScrollY,
      baseWidth: _baseWidth,
      unscaledTotalHeight: unscaledTotal,
      viewportSize: _viewportSize,
    );

    _layout.updateGeometry(
      baseWidth: _baseWidth,
      pageGap: widget.pageGap,
      scale: res.scale,
    );
    _zoom.setZoom(scale: res.scale, pan: Offset(res.panX, 0));

    if (_scrollController.hasClients) {
      _scrollController.position.correctPixels(res.scrollY);
    }
    setState(() {});
  }

  void _onZoomAnimTick() {
    final t = Curves.easeOutCubic.transform(_zoomAnimController.value);
    final nextScale =
        _zoomAnimStartScale + (_zoomAnimTargetScale - _zoomAnimStartScale) * t;
    _applyZoom(targetScale: nextScale, focalPoint: _zoomAnimFocal);
  }

  void _handleDoubleTap(Offset focal) {
    _zoomAnimStartScale = _zoom.scale;
    _zoomAnimTargetScale = _zoom.isZoomed ? 1.0 : _zoom.doubleTapScale;
    _zoomAnimFocal = focal;
    _zoomAnimController.forward(from: 0);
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

  void _onPointerMove(PointerMoveEvent event) {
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

    if (_pinch.pointerCount != 1) return;
    final docWidth = _baseWidth * _zoom.scale;
    if (docWidth <= _viewportSize.width || event.delta.dx == 0) return;

    final nextPanX = ReaderZoomController.clampPanX(
      panX: _zoom.pan.dx + event.delta.dx,
      docWidth: docWidth,
      viewportWidth: _viewportSize.width,
    );
    if (nextPanX != _zoom.pan.dx) {
      _zoom.setPan(Offset(nextPanX, 0));
      setState(() {});
    }
  }

  // ── Item Builders ──

  Widget _buildDocumentItem(
    BuildContext context,
    int index,
    double docWidth,
    double scale,
  ) {
    final item = _layout.items[index];
    final extent = _layout.extentAt(index);

    switch (item) {
      case PageDocumentItem():
        final imgHeight = _layout.baseImageHeightFor(item) * scale;
        Widget imageWidget = ReaderImageView(
          key: ValueKey(item.cacheKey),
          url: item.page.url,
          headers: item.page.headers ?? const {},
          bytes: item.page.bytes,
          index: item.pageIndex,
          translationEnabled: widget.translationEnabled,
          translationTargetLanguage: widget.translationTargetLanguage,
          translationPageKey: item.cacheKey,
          width: docWidth,
          height: imgHeight,
          scaleType: widget.scaleType,
          overrideFit: BoxFit.contain,
          imageQuality: widget.imageQuality,
          showLoadingProgress: widget.showLoadingProgress,
          textColor: widget.textColor,
          onAspectRatioResolved: (ratio) => _onAspectRatioResolved(item, ratio),
        );

        if (widget.pageGap <= 0) {
          // Slightly overdraw vertically to seal subpixel seams between stacked slices.
          imageWidget = Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(1.0, 1.002, 1.0),
            child: imageWidget,
          );
        }

        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: docWidth,
            height: extent,
            child: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: docWidth,
                height: imgHeight,
                child: imageWidget,
              ),
            ),
          ),
        );

      case TransitionDocumentItem():
        final baseHeight = _layout.baseExtentForItem(item);
        final card = _buildTransitionCard(item);
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: docWidth,
            height: extent,
            child: Center(
              child: Transform.scale(
                scale: scale,
                child: SizedBox(
                  width: _baseWidth,
                  height: baseHeight,
                  child: card,
                ),
              ),
            ),
          ),
        );

      case LoadingDocumentItem():
        return SizedBox(
          width: docWidth,
          height: extent,
          child: const Center(
            child: AppProgressIndicator(type: AppProgressType.circular),
          ),
        );
    }
  }

  Widget _buildTransitionCard(TransitionDocumentItem item) {
    if (item.isLoaded) {
      return ChapterTransitionCard(
        isPrevious: item.isPrevious,
        currentLabel: item.currentLabel,
        targetLabel: item.targetLabel,
        isLoaded: true,
        textColor: widget.textColor,
        surfaceColor: widget.surfaceColor,
      );
    }

    final notifier = item.isPrevious ? _pullPrevReady : _pullNextReady;
    return ValueListenableBuilder<bool>(
      valueListenable: notifier,
      builder: (context, pullReady, _) => ChapterTransitionCard(
        isPrevious: item.isPrevious,
        currentLabel: item.currentLabel,
        targetLabel: item.targetLabel,
        targetTitle: item.targetTitle,
        isLoading: item.isLoading,
        isPullReady: pullReady,
        textColor: widget.textColor,
        surfaceColor: widget.surfaceColor,
        onTrigger: item.isPrevious
            ? widget.onRequestPrevChapter
            : widget.onRequestNextChapter,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final nextSize = constraints.biggest;
        if (nextSize != _viewportSize) {
          _viewportSize = nextSize;
          _layout.updateGeometry(
            baseWidth: _baseWidth,
            pageGap: widget.pageGap,
            scale: _zoom.scale,
          );
        }

        final scale = _zoom.scale;
        final docWidth = _baseWidth * scale;
        final surfaceWidth = math.max(_viewportSize.width, docWidth);
        // When docWidth <= viewportWidth, scrollView spans the full viewportWidth and
        // _buildDocumentItem centers each item via Align(topCenter), so panX must be 0.
        final panX = docWidth <= _viewportSize.width
            ? 0.0
            : ReaderZoomController.clampPanX(
                panX: _zoom.pan.dx,
                docWidth: docWidth,
                viewportWidth: _viewportSize.width,
              );

        final scrollView = NotificationListener<ScrollNotification>(
          onNotification: _onScrollNotification,
          child: CustomScrollView(
            controller: _scrollController,
            physics: _pinch.isPinching
                ? const NeverScrollableScrollPhysics()
                : const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
            slivers: [
              SliverVariedExtentList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) =>
                      _buildDocumentItem(context, index, docWidth, scale),
                  childCount: _layout.itemCount,
                ),
                itemExtentBuilder: (index, _) => _layout.extentAt(index),
              ),
            ],
          ),
        );

        return Listener(
          onPointerDown: (event) {
            _userTouching = true;
            final pinchStarted = _pinch.onPointerDown(
              event.pointer,
              event.localPosition,
              _zoom.scale,
            );
            _pointerDownPos = _pinch.pointerCount == 1
                ? event.localPosition
                : null;
            if (pinchStarted) {
              _zoomAnimController.stop();
              if (mounted) setState(() {});
            }
          },
          onPointerMove: _onPointerMove,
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
            _userTouching = _pinch.pointerCount > 0;
            if (pinchEnded && mounted) setState(() {});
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
            _userTouching = _pinch.pointerCount > 0;
            if (pinchEnded && mounted) setState(() {});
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
            if (_pinch.onPanZoomEnd() && mounted) setState(() {});
          },
          onPointerSignal: _onPointerSignal,
          child: ClipRect(
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: _viewportSize.width,
              maxWidth: surfaceWidth,
              minHeight: _viewportSize.height,
              maxHeight: _viewportSize.height,
              child: Transform.translate(
                offset: Offset(panX, 0),
                child: SizedBox(
                  width: surfaceWidth,
                  height: _viewportSize.height,
                  child: scrollView,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
