import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/shared/widgets/app_focus_hover.dart';

void main() {
  testWidgets('mouse hover preserves keyboard focus and remote activation', (
    tester,
  ) async {
    final manager = FocusManager.instance;
    final originalStrategy = manager.highlightStrategy;
    manager.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() => manager.highlightStrategy = originalStrategy);

    final node = FocusNode();
    addTearDown(node.dispose);
    final focusChanges = <bool>[];
    final hoverChanges = <bool>[];
    var activations = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: AppFocusHover(
            focusNode: node,
            onFocusChange: focusChanges.add,
            onHoverChange: hoverChanges.add,
            onTap: () => activations++,
            child: const SizedBox(width: 100, height: 50),
          ),
        ),
      ),
    );

    node.requestFocus();
    await tester.pump();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byType(AppFocusHover)));
    await tester.pump();

    expect(node.hasPrimaryFocus, isTrue);
    expect(focusChanges, [true]);
    expect(hoverChanges, [true]);

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(activations, 2);

    await mouse.removePointer();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
