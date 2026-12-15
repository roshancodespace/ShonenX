import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/widgets/smart_image.dart';

void main() {
  testWidgets('hero covers share a cache key across different layout sizes', (
    tester,
  ) async {
    const cover = '/cover.png';

    await tester.pumpWidget(
      const MaterialApp(
        home: Row(
          children: [
            SmartImage(
              heroTag: 'card',
              imageUrl: cover,
              width: 80,
              height: 120,
              memCacheWidth: 80,
            ),
            SmartImage(
              heroTag: 'details',
              imageUrl: cover,
              width: 152,
              height: 228,
            ),
          ],
        ),
      ),
    );

    final images = tester.widgetList<Image>(find.byType(Image)).toList();
    expect(images, hasLength(2));
    expect(images.first.image, images.last.image);
  });
}
