import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/reader/domain/manga_translation.dart';

/// Paints translated manga text over the page image.
///
/// Each region is positioned relative to the rendered page bounds using
/// normalized (0..1) coordinates.
class PageTranslationOverlay extends StatelessWidget {
  final List<TranslatedTextRegion> regions;

  const PageTranslationOverlay({super.key, required this.regions});

  @override
  Widget build(BuildContext context) {
    if (regions.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        if (!width.isFinite || !height.isFinite || width <= 0 || height <= 0) {
          return const SizedBox.shrink();
        }

        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            for (final region in regions)
              Positioned(
                left: region.x * width,
                top: region.y * height,
                width: region.width * width,
                height: region.height * height,
                child: _TranslatedRegionBox(region: region),
              ),
          ],
        );
      },
    );
  }
}

class _TranslatedRegionBox extends StatelessWidget {
  final TranslatedTextRegion region;

  const _TranslatedRegionBox({required this.region});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: region.text,
      child: Container(
        margin: const EdgeInsets.all(0.5),
        decoration: BoxDecoration(
          color: const Color(0xF2FFFFFF),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0x33000000)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final boxWidth = constraints.maxWidth;
            final boxHeight = constraints.maxHeight;
            final fontSize = (boxHeight * 0.28).clamp(7.0, 22.0);
            return FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: boxWidth),
                child: Text(
                  region.text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                    fontSize: fontSize,
                    height: 1.15,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
