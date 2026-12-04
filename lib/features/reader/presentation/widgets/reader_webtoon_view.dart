import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import 'package:shonenx/core/utils/responsive.dart';
import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';
import 'package:shonenx/source_engine/models/chapter_page.dart';

import 'reader_image.dart';
import 'reader_zoom_container.dart';

class ReaderWebtoonView extends StatefulWidget {
  final List<ChapterPage> pages;
  final int initialPage;
  final ReaderScaleType scaleType;
  final Color textColor;
  final void Function(int) onPageChanged;

  const ReaderWebtoonView({
    super.key,
    required this.pages,
    required this.initialPage,
    required this.scaleType,
    required this.textColor,
    required this.onPageChanged,
  });

  @override
  State<ReaderWebtoonView> createState() => ReaderWebtoonViewState();
}

class ReaderWebtoonViewState extends State<ReaderWebtoonView> {
  final ItemScrollController _scrollController = ItemScrollController();
  final ItemPositionsListener _positionsListener =
      ItemPositionsListener.create();

  int _lastReportedPage = -1;
  late bool _isInitialScrollDone;

  @override
  void initState() {
    super.initState();
    _lastReportedPage = widget.initialPage;
    _isInitialScrollDone = widget.initialPage == 0;
    _positionsListener.itemPositions.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant ReaderWebtoonView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialPage != widget.initialPage) {
      _lastReportedPage = widget.initialPage;
      _isInitialScrollDone = widget.initialPage == 0;
    }
  }

  @override
  void dispose() {
    _positionsListener.itemPositions.removeListener(_onScroll);
    super.dispose();
  }

  void jumpToPage(int page) {
    if (page < 0 || page >= widget.pages.length) return;
    _lastReportedPage = page;
    _isInitialScrollDone = true;
    if (_scrollController.isAttached) {
      _scrollController.jumpTo(index: page);
    }
  }

  void _onScroll() {
    final positions = _positionsListener.itemPositions.value;
    if (positions.isEmpty) return;

    if (!_isInitialScrollDone) {
      final hasReachedInitial = positions.any(
        (p) => p.index == widget.initialPage,
      );
      if (hasReachedInitial) {
        _isInitialScrollDone = true;
      } else {
        return;
      }
    }

    final visible = positions.where(
      (p) => p.itemLeadingEdge <= 0.5 && p.itemTrailingEdge > 0.0,
    );
    if (visible.isEmpty) return;

    final currentIndex = visible.fold<int>(
      0,
      (max, p) => p.index > max ? p.index : max,
    );

    if (currentIndex != _lastReportedPage) {
      _lastReportedPage = currentIndex;
      widget.onPageChanged(currentIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveData.from(context);
    final isConstrained = responsive.isDesktop || responsive.isTablet;

    return ReaderZoomContainer(
      builder: (context, isScrollLocked) => ScrollablePositionedList.builder(
        physics: isScrollLocked
            ? const NeverScrollableScrollPhysics()
            : const BouncingScrollPhysics(),
        itemScrollController: _scrollController,
        itemPositionsListener: _positionsListener,
        initialScrollIndex: widget.initialPage,
        itemCount: widget.pages.length,
        itemBuilder: (context, index) {
          final page = widget.pages[index];

          Widget imageWidget = ReaderImage(
            key: ValueKey(page.url),
            url: page.url,
            headers: page.headers ?? const {},
            bytes: page.bytes,
            index: index,
            scaleType: widget.scaleType,
            textColor: widget.textColor,
          );

          if (isConstrained) {
            imageWidget = Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: imageWidget,
              ),
            );
          }

          return imageWidget;
        },
      ),
    );
  }
}
