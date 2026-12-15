import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/reader/domain/reader_document.dart';
import 'package:shonenx/features/reader/engine/paged_reader_view.dart';
import 'package:shonenx/features/reader/engine/reader_image_view.dart';
import 'package:shonenx/features/reader/engine/webtoon_reader_view.dart';
import 'package:shonenx/features/reader/presentation/widgets/chapter_transition_card.dart';
import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/source_engine/models/chapter_page.dart';

// Valid 1x1 transparent PNG
final Uint8List _kPng1x1 = Uint8List.fromList(<int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
  0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);

List<ChapterPage> _makePages(String prefix, int count) {
  return List.generate(
    count,
    (i) => ChapterPage(
      url: 'mem://${prefix}_$i.png',
      bytes: _kPng1x1,
    ),
  );
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Widget wrapWithScope(Widget child) {
    return ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(home: Scaffold(body: child)),
    );
  }
  testWidgets('WebtoonReaderView handles 220 pages, jumps to 124, and virtualizes off-screen pages', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    int reportedChapter = 0;
    int reportedPage = 0;
    final key = GlobalKey<WebtoonReaderViewState>();

    await tester.pumpWidget(
      wrapWithScope(
        WebtoonReaderView(
          key: key,
          chapters: [
            ChapterSegment(
              label: 'Ch. 1',
              pages: _makePages('ch1', 220),
              isInitial: true,
            ),
          ],
          activeChapterIndex: 0,
          initialPage: 0,
          scaleType: ReaderScaleType.fitWidth,
          imageQuality: ReaderImageQuality.balanced,
          showLoadingProgress: false,
          preloadPagesCount: 0,
          pageGap: 4,
          seamlessTransition: true,
          nextChapterLabel: 'Ch. 2',
          textColor: Colors.white,
          surfaceColor: Colors.black,
          onChapterPageChanged: (c, p) {
            reportedChapter = c;
            reportedPage = p;
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Jump deep into the chapter to page 124
    key.currentState!.jumpToPage(124, chapterIndex: 0);
    await tester.pumpAndSettle();

    expect(reportedChapter, 0);
    expect(reportedPage, 124);

    // Page 0 must be unmounted (virtualized), while page 124 is mounted
    expect(find.byKey(const ValueKey('Ch. 1_mem://ch1_0.png')), findsNothing);
    expect(find.byKey(const ValueKey('Ch. 1_mem://ch1_124.png')), findsOneWidget);
  });

  testWidgets('Prepending Chapter 1 above Chapter 2 keeps Chapter 2 visible page stationary', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final ch2 = ChapterSegment(
      label: 'Ch. 2',
      pages: _makePages('ch2', 40),
      isInitial: true,
    );

    final chaptersNotifier = ValueNotifier<List<ChapterSegment>>([ch2]);
    final key = GlobalKey<WebtoonReaderViewState>();

    await tester.pumpWidget(
      wrapWithScope(
        ValueListenableBuilder<List<ChapterSegment>>(
          valueListenable: chaptersNotifier,
          builder: (context, chapters, _) => WebtoonReaderView(
            key: key,
            chapters: chapters,
            activeChapterIndex: chapters.length - 1,
            initialPage: 5,
            scaleType: ReaderScaleType.fitWidth,
            imageQuality: ReaderImageQuality.balanced,
            showLoadingProgress: false,
            preloadPagesCount: 0,
            pageGap: 0,
            seamlessTransition: true,
            prevChapterLabel: chapters.length == 1 ? 'Ch. 1' : null,
            nextChapterLabel: 'Ch. 3',
            textColor: Colors.white,
            surfaceColor: Colors.black,
            onChapterPageChanged: (_, _) {},
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final ch2Page5Finder = find.byKey(const ValueKey('Ch. 2_mem://ch2_5.png'));
    expect(ch2Page5Finder, findsOneWidget);
    final topBefore = tester.getTopLeft(ch2Page5Finder).dy;

    // Prepend Chapter 1 (50 pages) + divider above Chapter 2
    final ch1 = ChapterSegment(
      label: 'Ch. 1',
      pages: _makePages('ch1', 50),
    );
    chaptersNotifier.value = [ch1, ch2];
    await tester.pumpAndSettle();

    expect(ch2Page5Finder, findsOneWidget);
    final topAfter = tester.getTopLeft(ch2Page5Finder).dy;
    expect(topAfter, closeTo(topBefore, 1.0));
  });

  testWidgets('Container-level zoom scales pages and transition cards consistently on double tap', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final ch1 = ChapterSegment(
      label: 'Ch. 1',
      pages: _makePages('ch1', 3),
      isInitial: true,
    );
    final ch2 = ChapterSegment(
      label: 'Ch. 2',
      pages: _makePages('ch2', 3),
    );

    await tester.pumpWidget(
      wrapWithScope(
        WebtoonReaderView(
          chapters: [ch1, ch2],
          activeChapterIndex: 0,
          initialPage: 0,
          scaleType: ReaderScaleType.fitWidth,
          imageQuality: ReaderImageQuality.balanced,
          showLoadingProgress: false,
          preloadPagesCount: 0,
          pageGap: 0,
          seamlessTransition: true,
          nextChapterLabel: 'Ch. 3',
          textColor: Colors.white,
          surfaceColor: Colors.black,
          onChapterPageChanged: (_, _) {},
        ),
      ),
    );

    await tester.pumpAndSettle();

    final page0Finder = find.byKey(const ValueKey('Ch. 1_mem://ch1_0.png'));
    final page0Before = tester.getSize(page0Finder);
    expect(page0Before.width, closeTo(400.0, 0.1));

    // Double-tap to zoom in (2.25x)
    final center = const Offset(200, 400);
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 40));
    await tester.tapAt(center);
    await tester.pumpAndSettle();

    final page0Zoomed = tester.getSize(page0Finder);
    expect(page0Zoomed.width, closeTo(400.0 * 2.25, 1.0));

    // Verify ChapterTransitionCard is still in the document
    expect(find.byType(ChapterTransitionCard), findsWidgets);

    // Double-tap again to zoom back out to 1.0x
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 40));
    await tester.tapAt(center);
    await tester.pumpAndSettle();

    final page0Restored = tester.getSize(page0Finder);
    expect(page0Restored.width, closeTo(400.0, 0.5));
  });

  testWidgets('PagedReaderView renders spreads, transitions, and supports zoom', (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final key = GlobalKey<PagedReaderViewState>();
    int reportedPage = 0;

    await tester.pumpWidget(
      wrapWithScope(
        PagedReaderView(
          key: key,
          chapters: [
            ChapterSegment(
              label: 'Ch. 1',
              pages: _makePages('p', 5),
              isInitial: true,
            ),
          ],
          activeChapterIndex: 0,
          currentPage: 0,
          direction: ReaderDirection.ltr,
          scaleType: ReaderScaleType.fitWidth,
          pageLayout: ReaderPageLayout.doublePage,
          doublePageShift: true,
          doublePageGap: 4,
          imageQuality: ReaderImageQuality.balanced,
          showLoadingProgress: false,
          preloadPagesCount: 0,
          seamlessTransition: true,
          nextChapterLabel: 'Ch. 2',
          textColor: Colors.white,
          surfaceColor: Colors.black,
          onChapterPageChanged: (_, p) => reportedPage = p,
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.byType(ReaderImageView), findsOneWidget);

    // Advance to spread 2 (pages 1 & 2)
    key.currentState!.nextSpread();
    await tester.pumpAndSettle();
    expect(reportedPage, 1);
    expect(find.byType(ReaderImageView), findsNWidgets(2));
  });

  testWidgets('WebtoonReaderView supports multi-touch pinch-to-zoom', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      wrapWithScope(
        WebtoonReaderView(
          chapters: [
            ChapterSegment(
              label: 'Ch. 1',
              pages: _makePages('pinch', 3),
              isInitial: true,
            ),
          ],
          activeChapterIndex: 0,
          initialPage: 0,
          scaleType: ReaderScaleType.fitWidth,
          imageQuality: ReaderImageQuality.balanced,
          showLoadingProgress: false,
          preloadPagesCount: 0,
          pageGap: 0,
          seamlessTransition: false,
          textColor: Colors.white,
          surfaceColor: Colors.black,
          onChapterPageChanged: (_, _) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final page0Finder = find.byKey(const ValueKey('Ch. 1_mem://pinch_0.png'));
    expect(tester.getSize(page0Finder).width, closeTo(400.0, 0.1));

    // Two-finger pinch out from 100px apart to 200px apart (2.0x zoom)
    final g1 = await tester.startGesture(const Offset(200, 350));
    final g2 = await tester.startGesture(const Offset(200, 450));
    await tester.pump();

    await g1.moveTo(const Offset(200, 300));
    await g2.moveTo(const Offset(200, 500));
    await tester.pump();

    expect(tester.getSize(page0Finder).width, closeTo(800.0, 1.0));

    // Pinch back in to 100px apart (1.0x zoom)
    await g1.moveTo(const Offset(200, 350));
    await g2.moveTo(const Offset(200, 450));
    await tester.pump();

    expect(tester.getSize(page0Finder).width, closeTo(400.0, 1.0));

    await g1.up();
    await g2.up();
    await tester.pumpAndSettle();
  });

  testWidgets('PagedReaderView supports multi-touch pinch-to-zoom and pan', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      wrapWithScope(
        PagedReaderView(
          chapters: [
            ChapterSegment(
              label: 'Ch. 1',
              pages: _makePages('ppinch', 3),
              isInitial: true,
            ),
          ],
          activeChapterIndex: 0,
          currentPage: 0,
          direction: ReaderDirection.ltr,
          scaleType: ReaderScaleType.fitWidth,
          pageLayout: ReaderPageLayout.single,
          doublePageShift: false,
          doublePageGap: 0,
          imageQuality: ReaderImageQuality.balanced,
          showLoadingProgress: false,
          preloadPagesCount: 0,
          seamlessTransition: false,
          textColor: Colors.white,
          surfaceColor: Colors.black,
          onChapterPageChanged: (_, _) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final transformFinder = find.descendant(
      of: find.byType(PagedReaderView),
      matching: find.byType(Transform),
    ).first;

    double currentScale() =>
        tester.widget<Transform>(transformFinder).transform.getMaxScaleOnAxis();

    expect(currentScale(), closeTo(1.0, 0.01));

    // Two-finger pinch out from 100px apart to 200px apart (2.0x zoom)
    final g1 = await tester.startGesture(const Offset(200, 350));
    final g2 = await tester.startGesture(const Offset(200, 450));
    await tester.pump();

    await g1.moveTo(const Offset(200, 300));
    await g2.moveTo(const Offset(200, 500));
    await tester.pump();

    expect(currentScale(), closeTo(2.0, 0.05));

    await g1.up();
    await g2.up();
    await tester.pumpAndSettle();

    // Still zoomed at 2.0x after releasing
    expect(currentScale(), closeTo(2.0, 0.05));

    // Single-finger pan when zoomed
    final translationBefore =
        tester.widget<Transform>(transformFinder).transform.getTranslation();
    final panGesture = await tester.startGesture(const Offset(200, 400));
    await panGesture.moveBy(const Offset(20, 20));
    await tester.pump();
    final translationAfter =
        tester.widget<Transform>(transformFinder).transform.getTranslation();
    expect(translationAfter.x, closeTo(translationBefore.x + 20, 1.0));
    expect(translationAfter.y, closeTo(translationBefore.y + 20, 1.0));
    await panGesture.up();
    await tester.pumpAndSettle();
  });
}
