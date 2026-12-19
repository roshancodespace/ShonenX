import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/features/player/presentation/widgets/in_app_pip_host.dart';

void main() {
  testWidgets('mini-player stays clear of the shell and snaps along its side', (
    tester,
  ) async {
    final manager = InAppPipManager.instance;
    addTearDown(manager.hide);
    const insets = EdgeInsets.fromLTRB(80, 64, 72, 76);
    const panelKey = ValueKey('mini-player');

    var taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: InAppPipHost(
          child: InAppPipBounds(
            active: true,
            insets: insets,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    manager.show(
      const ColoredBox(
        key: panelKey,
        color: Colors.black,
        child: Texture(textureId: 17),
      ),
    );
    await tester.pumpAndSettle();

    final panel = find.byKey(panelKey);
    final texture = tester.element(find.byType(Texture));
    final startingRect = tester.getRect(panel);
    expect(startingRect.right, lessThan(800 - insets.right));
    expect(startingRect.bottom, lessThan(600 - insets.bottom));

    await tester.tapAt(const Offset(30, 300));
    expect(taps, 1);

    final gesture = await tester.startGesture(startingRect.center);
    await gesture.moveBy(const Offset(0, -160));
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(tester.element(find.byType(Texture)), same(texture));
    final movedRect = tester.getRect(panel);
    expect(movedRect.right, closeTo(startingRect.right, 1));
    expect(movedRect.top, greaterThan(insets.top + 20));
    expect(movedRect.bottom, lessThan(startingRect.bottom - 80));

    manager.hide();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
