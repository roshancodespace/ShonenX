import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/shared/widgets/app_pill_nav.dart';

void main() {
  testWidgets('AppPillNavItem activates via keyboard Enter when focused', (
    tester,
  ) async {
    var activated = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppPillNavItem(
            icon: Icons.video_library_outlined,
            label: 'Library',
            active: false,
            onTap: () => activated = true,
          ),
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(activated, isTrue);
  });
}
