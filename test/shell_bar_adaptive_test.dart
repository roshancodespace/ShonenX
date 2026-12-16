import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/core/shell/shell_bar.dart';
import 'package:shonenx/core/shell/shell_island.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_theme.dart';

void main() {
  ShellBarConfig makeConfig() => const ShellBarConfig(
    edge: ShellEdge.top,
    alignment: ShellBarAlignment.spaceBetween,
    containers: [
      ShellContainer(items: [ShellItem.profile, ShellItem.greeting]),
      ShellContainer(items: [ShellItem.selectables]),
      ShellContainer(items: [ShellItem.actions]),
    ],
  );

  Widget buildHarness({
    required double width,
    required bool showSelectables,
    double selectablesHeight = 32,
    ShellLayoutMode layoutMode = ShellLayoutMode.hug,
  }) {
    final cs = ColorScheme.fromSeed(seedColor: Colors.green);
    final theme = ShellTheme.resolve(
      ShellStyle.material,
      cs,
      layoutMode: layoutMode,
      screenWidth: width,
    );

    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: width,
          child: ShellBar(
            config: makeConfig(),
            effectiveEdge: ShellEdge.top,
            shellTheme: theme,
            layoutMode: layoutMode,
            hugCurveRadius: 18,
            itemBuilder: (context, item, {required vertical}) {
              switch (item) {
                case ShellItem.profile:
                  return GestureDetector(
                    key: const ValueKey('profile'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () {},
                    child: const SizedBox(width: 32, height: 32),
                  );
                case ShellItem.greeting:
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 80) {
                        return const SizedBox.shrink();
                      }
                      return GestureDetector(
                        key: const ValueKey('greeting'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () {},
                        child: const SizedBox(width: 90, height: 32),
                      );
                    },
                  );
                case ShellItem.selectables:
                  if (!showSelectables) return null;
                  return GestureDetector(
                    key: const ValueKey('selectables'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () {},
                    child: SizedBox(width: 160, height: selectablesHeight),
                  );
                case ShellItem.actions:
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      const itemW = 32.0;
                      const menuW = 34.0;
                      final maxW = constraints.maxWidth;
                      var inline = 0;
                      if (!maxW.isFinite || 4 * itemW <= maxW) {
                        inline = 4;
                      } else {
                        for (var k = 3; k >= 1; k--) {
                          if (k * itemW + menuW <= maxW) {
                            inline = k;
                            break;
                          }
                        }
                      }
                      final hasMenu = inline < 4;
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < inline; i++)
                            GestureDetector(
                              key: ValueKey('action_$i'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () {},
                              child: const SizedBox(width: itemW, height: 32),
                            ),
                          if (hasMenu)
                            GestureDetector(
                              key: const ValueKey('actions_menu'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () {},
                              child: const SizedBox(width: menuW, height: 32),
                            ),
                        ],
                      );
                    },
                  );
                default:
                  return null;
              }
            },
          ),
        ),
      ),
    );
  }

  testWidgets('floating containers match the media switcher height', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildHarness(
        width: 760,
        showSelectables: true,
        selectablesHeight: 48,
        layoutMode: ShellLayoutMode.floating,
      ),
    );
    await tester.pumpAndSettle();

    final islands = find.byType(ShellIsland);
    expect(islands, findsNWidgets(3));
    final switcher = tester.getRect(islands.at(1));
    expect(switcher.height, 60);
    for (final index in [0, 2]) {
      final island = tester.getRect(islands.at(index));
      expect(island.top, switcher.top);
      expect(island.bottom, switcher.bottom);
    }
  });

  testWidgets(
    'shows greeting and all inline actions on 400px when selectables is absent',
    (tester) async {
      await tester.pumpWidget(buildHarness(width: 400, showSelectables: false));

      expect(
        find.byKey(const ValueKey('greeting')).hitTestable(),
        findsOneWidget,
      );
      for (var i = 0; i < 4; i++) {
        expect(find.byKey(ValueKey('action_$i')).hitTestable(), findsOneWidget);
      }
      expect(
        find.byKey(const ValueKey('actions_menu')).hitTestable(),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'keeps shell items reachable by scrolling at 400px',
    (tester) async {
      await tester.pumpWidget(buildHarness(width: 400, showSelectables: true));

      expect(
        find.byKey(const ValueKey('selectables')).hitTestable(),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('greeting')), findsOneWidget);
      final lastAction = find.byKey(const ValueKey('action_3'));
      await tester.ensureVisible(lastAction);
      await tester.pumpAndSettle();
      expect(lastAction.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'handles live window resizing cleanly without layout/animation assertions',
    (tester) async {
      for (final w in [800.0, 520.0, 400.0, 280.0, 460.0, 900.0]) {
        await tester.pumpWidget(buildHarness(width: w, showSelectables: true));
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.takeException(), isNull);
      }
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('greeting')).hitTestable(),
        findsOneWidget,
      );
      for (var i = 0; i < 4; i++) {
        expect(find.byKey(ValueKey('action_$i')).hitTestable(), findsOneWidget);
      }
    },
  );
}
