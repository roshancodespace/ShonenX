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

  testWidgets('drag target highlights, cancels safely and uses close callback', (
    tester,
  ) async {
    final manager = InAppPipManager.instance;
    addTearDown(manager.hide);
    const panelKey = ValueKey('dismissable-player');
    const targetKey = ValueKey('pip-dismiss-target');
    const insets = EdgeInsets.fromLTRB(32, 40, 32, 100);
    var dismissCount = 0;

    await tester.pumpWidget(
      const MaterialApp(
        home: InAppPipHost(
          child: InAppPipBounds(
            active: true,
            insets: insets,
            child: SizedBox.expand(),
          ),
        ),
      ),
    );
    manager.show(
      const ColoredBox(key: panelKey, color: Colors.black),
      onDismiss: () async {
        dismissCount++;
        manager.hide();
      },
    );
    await tester.pumpAndSettle();

    final panel = find.byKey(panelKey);
    final target = find.byKey(targetKey);
    expect(target, findsNothing);

    Future<TestGesture> dragIntoTarget() async {
      final gesture = await tester.startGesture(tester.getCenter(panel));
      await gesture.moveBy(const Offset(-24, 0));
      await tester.pump();
      expect(target, findsOneWidget);
      final targetRect = tester.getRect(target);
      expect(targetRect.bottom, lessThan(600 - insets.bottom));
      await gesture.moveBy(Offset(
        targetRect.center.dx - tester.getCenter(panel).dx,
        0,
      ));
      await tester.pumpAndSettle();
      final decoration =
          tester.widget<AnimatedContainer>(target).decoration as BoxDecoration;
      final colors = Theme.of(tester.element(target)).colorScheme;
      expect(decoration.color, colors.error);
      return gesture;
    }

    final canceled = await dragIntoTarget();
    await canceled.cancel();
    await tester.pumpAndSettle();
    expect(dismissCount, 0);
    expect(manager.isVisible, true);
    expect(target, findsNothing);

    final released = await dragIntoTarget();
    await released.up();
    await tester.pumpAndSettle();
    expect(dismissCount, 1);
    expect(manager.isVisible, false);
    expect(target, findsNothing);
    expect(panel, findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

}
