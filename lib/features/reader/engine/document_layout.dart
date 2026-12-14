import 'dart:typed_data';

import 'package:shonenx/features/reader/domain/reader_document.dart';

/// Deterministic layout engine for continuous vertical (Webtoon) reading.
///
/// Maintains a persistent aspect-ratio cache independent of widget mount
/// lifecycles and computes exact cumulative offsets for every [DocumentItem]
/// (pages, chapter transitions, loading placeholders).
class WebtoonLayoutEngine {
  static const double defaultPageAspectRatio = 0.7;
  static const double boundaryTransitionBaseHeight = 380.0;
  static const double loadedTransitionBaseHeight = 96.0;
  static const double loadingChapterBaseHeight = 160.0;

  final Map<String, double> _aspectRatios = {};
  List<DocumentItem> _items = const [];
  Float64List _offsets = Float64List(1);
  final Map<(int, int), int> _pageToItemIndex = {};
  final Map<String, int> _stableIdToIndex = {};

  double _baseWidth = 400.0;
  double _pageGap = 0.0;
  double _scale = 1.0;

  List<DocumentItem> get items => _items;
  int get itemCount => _items.length;
  double get baseWidth => _baseWidth;
  double get pageGap => _pageGap;
  double get scale => _scale;
  double get totalHeight =>
      _offsets.isEmpty ? 0.0 : _offsets[_items.length];

  double? aspectRatioFor(String cacheKey) => _aspectRatios[cacheKey];

  /// Rebuilds the flat document item list from [chapters] and transition metadata.
  void rebuildDocument({
    required List<ChapterSegment> chapters,
    required bool seamlessTransition,
    String? prevChapterLabel,
    String? prevChapterTitle,
    String? nextChapterLabel,
    String? nextChapterTitle,
    bool isLoadingPrev = false,
    bool isLoadingNext = false,
    required double baseWidth,
    required double pageGap,
    required double scale,
  }) {
    _baseWidth = baseWidth > 0 ? baseWidth : 400.0;
    _pageGap = pageGap;
    _scale = scale;

    final list = <DocumentItem>[];
    _pageToItemIndex.clear();
    _stableIdToIndex.clear();

    if (chapters.isNotEmpty) {
      if (seamlessTransition) {
        list.add(
          TransitionDocumentItem(
            isPrevious: true,
            isBoundary: true,
            currentLabel: chapters.first.label,
            targetLabel: prevChapterLabel,
            targetTitle: prevChapterTitle,
            isLoading: isLoadingPrev,
          ),
        );
      }

      for (int c = 0; c < chapters.length; c++) {
        if (c > 0) {
          list.add(
            TransitionDocumentItem(
              isPrevious: false,
              isBoundary: false,
              currentLabel: chapters[c - 1].label,
              targetLabel: chapters[c].label,
              isLoaded: true,
            ),
          );
        }

        final seg = chapters[c];
        if (seg.isLoading) {
          list.add(
            LoadingDocumentItem(
              chapterIndex: c,
              chapterKeyId: seg.keyId,
              label: seg.label,
            ),
          );
          continue;
        }

        for (int p = 0; p < seg.pages.length; p++) {
          final itemIdx = list.length;
          _pageToItemIndex[(c, p)] = itemIdx;
          list.add(
            PageDocumentItem(
              chapterIndex: c,
              chapterKeyId: seg.keyId,
              pageIndex: p,
              page: seg.pages[p],
              hasTrailingGap: p < seg.pages.length - 1 || c < chapters.length - 1,
            ),
          );
        }
      }

      if (seamlessTransition) {
        list.add(
          TransitionDocumentItem(
            isPrevious: false,
            isBoundary: true,
            currentLabel: chapters.last.label,
            targetLabel: nextChapterLabel,
            targetTitle: nextChapterTitle,
            isLoading: isLoadingNext,
          ),
        );
      }
    }

    _items = list;
    for (int i = 0; i < _items.length; i++) {
      _stableIdToIndex[_items[i].stableId] = i;
    }
    _recomputeOffsets();
  }

  /// Updates layout geometry (width, gap, or zoom scale) and recomputes offsets.
  /// Returns true if any geometry parameter changed.
  bool updateGeometry({
    required double baseWidth,
    required double pageGap,
    required double scale,
  }) {
    final safeWidth = baseWidth > 0 ? baseWidth : 400.0;
    if ((safeWidth - _baseWidth).abs() < 0.01 &&
        (pageGap - _pageGap).abs() < 0.01 &&
        (scale - _scale).abs() < 0.0001) {
      return false;
    }
    _baseWidth = safeWidth;
    _pageGap = pageGap;
    _scale = scale;
    _recomputeOffsets();
    return true;
  }

  /// Records the resolved intrinsic aspect ratio (width / height) for a page.
  /// Returns true if the stored ratio changed and offsets were recomputed.
  bool setAspectRatio(String cacheKey, double aspectRatio) {
    if (!aspectRatio.isFinite || aspectRatio <= 0 || !(_baseWidth / aspectRatio).isFinite) {
      return false;
    }
    final prev = _aspectRatios[cacheKey];
    if (prev != null && (prev - aspectRatio).abs() / prev < 0.002) {
      return false;
    }
    _aspectRatios[cacheKey] = aspectRatio;
    _recomputeOffsets();
    return true;
  }

  /// Unscaled height of [item] at `scale == 1.0`.
  double baseExtentForItem(DocumentItem item) {
    switch (item) {
      case PageDocumentItem():
        final ratio = _aspectRatios[item.cacheKey] ?? defaultPageAspectRatio;
        final imgHeight = _baseWidth / ratio;
        return imgHeight + (item.hasTrailingGap && _pageGap > 0 ? _pageGap : 0.0);
      case TransitionDocumentItem():
        return item.isLoaded
            ? loadedTransitionBaseHeight
            : boundaryTransitionBaseHeight;
      case LoadingDocumentItem():
        return loadingChapterBaseHeight;
    }
  }

  /// Unscaled image height (excluding trailing gap) for a [PageDocumentItem].
  double baseImageHeightFor(PageDocumentItem item) {
    final ratio = _aspectRatios[item.cacheKey] ?? defaultPageAspectRatio;
    return _baseWidth / ratio;
  }

  /// Scaled layout extent of item at [index] in logical scroll pixels.
  double extentAt(int index) {
    if (index < 0 || index >= _items.length) return 0.0;
    return _offsets[index + 1] - _offsets[index];
  }

  /// Cumulative scroll offset of item at [index].
  double offsetOf(int index) {
    if (index <= 0) return 0.0;
    if (index >= _items.length) return totalHeight;
    return _offsets[index];
  }

  int? itemIndexForPage(int chapterIndex, int pageIndex) =>
      _pageToItemIndex[(chapterIndex, pageIndex)];

  int? itemIndexForStableId(String stableId) => _stableIdToIndex[stableId];

  /// Finds the item index covering [scrollOffset] in O(log N) time.
  int indexAtOffset(double scrollOffset) {
    if (_items.isEmpty) return 0;
    if (scrollOffset <= 0) return 0;
    if (scrollOffset >= totalHeight) return _items.length - 1;

    int low = 0;
    int high = _items.length - 1;
    while (low <= high) {
      final mid = (low + high) >> 1;
      final start = _offsets[mid];
      final end = _offsets[mid + 1];
      if (scrollOffset < start) {
        high = mid - 1;
      } else if (scrollOffset >= end) {
        low = mid + 1;
      } else {
        return mid;
      }
    }
    return low.clamp(0, _items.length - 1);
  }

  /// Finds the nearest [PageDocumentItem] at or around [scrollOffset].
  PageDocumentItem? pageAtOffset(double scrollOffset) {
    if (_items.isEmpty) return null;
    final idx = indexAtOffset(scrollOffset);
    final item = _items[idx];
    if (item is PageDocumentItem) return item;

    // If the probe lands on a transition or loading card, pick the nearest page.
    for (int delta = 1; delta < _items.length; delta++) {
      if (idx + delta < _items.length &&
          _items[idx + delta] is PageDocumentItem) {
        return _items[idx + delta] as PageDocumentItem;
      }
      if (idx - delta >= 0 && _items[idx - delta] is PageDocumentItem) {
        return _items[idx - delta] as PageDocumentItem;
      }
    }
    return null;
  }

  void _recomputeOffsets() {
    final len = _items.length;
    if (_offsets.length != len + 1) {
      _offsets = Float64List(len + 1);
    }
    double acc = 0.0;
    _offsets[0] = 0.0;
    for (int i = 0; i < len; i++) {
      acc += baseExtentForItem(_items[i]) * _scale;
      _offsets[i + 1] = acc;
    }
  }
}
