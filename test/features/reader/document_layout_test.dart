import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/features/reader/domain/reader_document.dart';
import 'package:shonenx/features/reader/engine/document_layout.dart';
import 'package:shonenx/features/reader/engine/reader_zoom_controller.dart';
import 'package:shonenx/source_engine/models/chapter_page.dart';

List<ChapterPage> _makePages(String prefix, int count) {
  return List.generate(
    count,
    (i) => ChapterPage(
      url: 'https://example.com/${prefix}_$i.png',
      bytes: Uint8List(0),
    ),
  );
}

void main() {
  group('WebtoonLayoutEngine', () {
    test('accepts very tall pages and updates their scroll extents', () {
      final engine = WebtoonLayoutEngine();
      engine.rebuildDocument(
        chapters: [
          ChapterSegment(label: 'Ch. 1', pages: _makePages('long', 2)),
        ],
        seamlessTransition: false,
        baseWidth: 400,
        pageGap: 0,
        scale: 1.0,
      );
      final page = engine.items.first as PageDocumentItem;
      expect(engine.setAspectRatio(page.cacheKey, 0.025), isTrue);
      expect(engine.extentAt(0), closeTo(16000, 0.01));
      expect(engine.offsetOf(1), closeTo(16000, 0.01));
      expect(engine.setAspectRatio(page.cacheKey, 0.024), isTrue);
      expect(engine.extentAt(0), closeTo(400 / 0.024, 0.01));
      expect(engine.setAspectRatio(page.cacheKey, 0), isFalse);
      expect(engine.setAspectRatio(page.cacheKey, double.nan), isFalse);
    });

    test('handles 250+ pages with deterministic O(1) offsets and O(log N) lookup', () {
      final engine = WebtoonLayoutEngine();
      final chapters = [
        ChapterSegment(
          label: 'Ch. 1',
          pages: _makePages('ch1', 250),
          isInitial: true,
        ),
      ];

      engine.rebuildDocument(
        chapters: chapters,
        seamlessTransition: true,
        prevChapterLabel: null,
        nextChapterLabel: 'Ch. 2',
        baseWidth: 400,
        pageGap: 8,
        scale: 1.0,
      );

      // top boundary + 250 pages + bottom boundary = 252 items
      expect(engine.itemCount, 252);

      final page124Idx = engine.itemIndexForPage(0, 124)!;
      final page124Offset = engine.offsetOf(page124Idx);
      final probed = engine.pageAtOffset(page124Offset + 10);
      expect(probed, isNotNull);
      expect(probed!.chapterIndex, 0);
      expect(probed.pageIndex, 124);
    });

    test('preserves aspect ratios across document rebuilds and zoom changes', () {
      final engine = WebtoonLayoutEngine();
      final ch2 = ChapterSegment(
        label: 'Ch. 2',
        pages: _makePages('ch2', 200),
        isInitial: true,
      );

      engine.rebuildDocument(
        chapters: [ch2],
        seamlessTransition: true,
        prevChapterLabel: 'Ch. 1',
        nextChapterLabel: 'Ch. 3',
        baseWidth: 400,
        pageGap: 0,
        scale: 1.0,
      );

      final item0 = engine.items[engine.itemIndexForPage(0, 0)!] as PageDocumentItem;
      expect(engine.setAspectRatio(item0.cacheKey, 0.5), isTrue);
      // 400 / 0.5 = 800
      expect(engine.extentAt(engine.itemIndexForPage(0, 0)!), closeTo(800.0, 0.01));

      // Zoom to 2.5x: extent scales proportionally
      engine.updateGeometry(baseWidth: 400, pageGap: 0, scale: 2.5);
      expect(engine.extentAt(engine.itemIndexForPage(0, 0)!), closeTo(2000.0, 0.01));

      // Prepend Ch. 1 above Ch. 2: Ch. 2 page 0 keeps its cached aspect ratio
      final ch1 = ChapterSegment(
        label: 'Ch. 1',
        pages: _makePages('ch1', 50),
      );
      engine.rebuildDocument(
        chapters: [ch1, ch2],
        seamlessTransition: true,
        nextChapterLabel: 'Ch. 3',
        baseWidth: 400,
        pageGap: 0,
        scale: 2.5,
      );

      final ch2Page0Idx = engine.itemIndexForPage(1, 0)!;
      expect(engine.extentAt(ch2Page0Idx), closeTo(2000.0, 0.01));
    });
  });

  group('ReaderZoomController', () {
    test('preserves focal point in Webtoon mode', () {
      final zoom = ReaderZoomController();
      const viewport = Size(400, 800);
      const baseWidth = 400.0;
      const unscaledTotal = 50000.0;
      const currentScrollY = 12000.0;
      const focal = Offset(200, 400);

      final res = zoom.computeWebtoonZoom(
        targetScale: 2.0,
        focalPoint: focal,
        currentScrollY: currentScrollY,
        baseWidth: baseWidth,
        unscaledTotalHeight: unscaledTotal,
        viewportSize: viewport,
      );

      expect(res.scale, 2.0);
      // Document Y under focal was (12000 + 400) / 1.0 = 12400.
      // At 2.0x, 12400 * 2.0 - 400 = 24400.
      expect(res.scrollY, closeTo(24400.0, 0.01));
      // Document X under focal was 200. At 2.0x, 200 - 200 * 2.0 = -200.
      expect(res.panX, closeTo(-200.0, 0.01));
    });
  });
}
