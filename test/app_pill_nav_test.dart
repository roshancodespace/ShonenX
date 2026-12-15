import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/shared/widgets/app_pill_nav.dart';

void main() {
  testWidgets('AppPillNavItem triggers onTap and shows label when active', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppPillNavItem(
            icon: Icons.home_outlined,
            label: 'Home',
            active: true,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    await tester.tap(find.byType(AppPillNavItem));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  testWidgets('AppPillNavItem wraps icon-only mode in Tooltip', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppPillNavItem(
            icon: Icons.explore_outlined,
            label: 'Discover',
            active: false,
            hideLabel: true,
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.byTooltip('Discover'), findsOneWidget);
    expect(find.text('Discover'), findsNothing);
  });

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
