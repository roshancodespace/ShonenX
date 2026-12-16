import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/widgets/app_sheet.dart';
import 'package:shonenx/shared/widgets/static_noise_overlay.dart';

void main() {
  for (final (viewport, sidePanel, blurBackdrop) in [
    (const Size(390, 800), false, false),
    (const Size(600, 900), false, false),
    (const Size(640, 360), true, false),
    (const Size(1200, 800), true, false),
    (const Size(1200, 800), true, true),
  ]) {
    testWidgets(
      'selector at ${viewport.width.toInt()} × ${viewport.height.toInt()} px with blur $blurBackdrop',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = viewport;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        SharedPreferences.setMockInitialValues({});
        final preferences = await SharedPreferences.getInstance();
        const option = 'Dark';
        String? result;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(preferences),
            ],
            child: MaterialApp(
              home: Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () async {
                      result = await AppSheet.showSelector<String>(
                        context: context,
                        title: 'Appearance',
                        blurBackdrop: blurBackdrop,
                        items: const [option],
                        itemLabel: (item) => item,
                        onChanged: (_) {},
                      );
                    },
                    child: const Text('Open selector'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open selector'));
        if (sidePanel) {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 60));
          expect(
            tester.getTopRight(find.byType(AppSheet)).dx,
            greaterThan(viewport.width),
          );
        }
        await tester.pumpAndSettle();

        final bounds = tester.getRect(find.byType(AppSheet));
        if (!sidePanel) {
          expect(bounds.width, viewport.width);
          expect(bounds.bottom, viewport.height);
        } else {
          final expectedWidth = viewport.width >= 840 ? 504.0 : 396.8;
          expect(bounds.width, closeTo(expectedWidth, 0.01));
          final blurBands = find.byType(BackdropFilter);
          if (blurBackdrop) {
            expect(blurBands, findsWidgets);
            expect(tester.getRect(blurBands.first).left, greaterThan(0));
            expect(
              tester.getRect(blurBands.last).right,
              closeTo(bounds.left, 0.01),
            );
            expect(
              tester.widget<BackdropFilter>(blurBands.first).filter,
              isNot(tester.widget<BackdropFilter>(blurBands.last).filter),
            );
          } else {
            expect(blurBands, findsNothing);
          }
          expect(find.byType(StaticNoiseOverlay), findsOneWidget);
          expect(bounds.right, viewport.width);
          expect(bounds.top, 0);
          expect(bounds.bottom, viewport.height);
        }

        await tester.tap(find.text(option));
        await tester.pumpAndSettle();
        expect(result, option);
        expect(find.byType(AppSheet), findsNothing);
      },
    );
  }
}
