import 'package:material_ui/material_ui.dart';

import 'package:shonenx/features/reader/providers/reader_prefs_provider.dart';
import 'package:shonenx/source_engine/models/chapter_page.dart';

import 'reader_image.dart';
import 'reader_zoom_container.dart';

class ReaderPageView extends StatelessWidget {
  final List<ChapterPage> pages;
  final PageController controller;
  final ReaderDirection direction;
  final ReaderScaleType scaleType;
  final Color textColor;
  final void Function(int) onPageChanged;

  const ReaderPageView({
    super.key,
    required this.pages,
    required this.controller,
    required this.direction,
    required this.scaleType,
    required this.textColor,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ReaderZoomContainer(
      builder: (context, isScrollLocked) => PageView.builder(
        physics: isScrollLocked
            ? const NeverScrollableScrollPhysics()
            : const BouncingScrollPhysics(),
        controller: controller,
        reverse: direction == ReaderDirection.rtl,
        allowImplicitScrolling: true,
        itemCount: pages.length,
        onPageChanged: onPageChanged,
        itemBuilder: (context, index) {
          final page = pages[index];
          return ReaderImage(
            key: ValueKey(page.url),
            url: page.url,
            headers: page.headers ?? const {},
            bytes: page.bytes,
            index: index,
            scaleType: scaleType,
            textColor: textColor,
          );
        },
      ),
    );
  }
}
