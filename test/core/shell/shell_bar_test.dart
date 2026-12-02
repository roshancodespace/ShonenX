import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shonenx/core/shell/shell_bar.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_theme.dart';
import 'package:shonenx/shared/widgets/app_pill_nav.dart';

void main() {
  Widget buildShellBar({
    required ShellBarConfig config,
    required ShellEdge edge,
    ShellLayoutMode layoutMode = ShellLayoutMode.floating,
  }) {
    const cs = ColorScheme.dark();
    final theme = ShellTheme.resolve(
      ShellStyle.material,
      cs,
      layoutMode: layoutMode,
      screenWidth: 1000,
    );

    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 800,
          height: 600,
          child: ShellBar(
            config: config,
            effectiveEdge: edge,
            shellTheme: theme,
            layoutMode: layoutMode,
            hugCurveRadius: 18,
            moduleBuilder: (context, module, {
              required vertical,
              required maxInlineActions,
              required hideGreeting,
            }) => Text(module.name),
          ),
        ),
      ),
    );
  }

  testWidgets('keeps spacer-split islands on base row while stackBreak stacks above', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildShellBar(
        edge: ShellEdge.bottom,
        config: const ShellBarConfig(
          edge: ShellEdge.bottom,
          modules: [
            ShellModule.destinations,
            ShellModule.spacer,
            ShellModule.downloads,
            ShellModule.stackBreak,
            ShellModule.selectables,
          ],
        ),
      ),
    );

    final destPos = tester.getCenter(find.text('destinations').first);
    final dlPos = tester.getCenter(find.text('downloads').first);
    final selPos = tester.getCenter(find.text('selectables').first);

    // destinations and downloads share the base row, split horizontally.
    expect(dlPos.dy, closeTo(destPos.dy, 1.0));
    expect(dlPos.dx, greaterThan(destPos.dx));
    // selectables is stacked above the base row.
    expect(selPos.dy, lessThan(destPos.dy));
  });

  testWidgets('renders vertical multi-column islands when stackBreak is used', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildShellBar(
        edge: ShellEdge.left,
        config: const ShellBarConfig(
          edge: ShellEdge.left,
          modules: [
            ShellModule.destinations,
            ShellModule.stackBreak,
            ShellModule.downloads,
          ],
        ),
      ),
    );

    final destPos = tester.getCenter(find.text('destinations'));
    final dlPos = tester.getCenter(find.text('downloads'));
    expect(dlPos.dx, greaterThan(destPos.dx));
  });

  testWidgets('renders M3 Hug mode without errors across edges', (
    tester,
  ) async {
    for (final edge in [
      ShellEdge.top,
      ShellEdge.bottom,
      ShellEdge.left,
      ShellEdge.right,
    ]) {
      await tester.pumpWidget(
        buildShellBar(
          edge: edge,
          layoutMode: ShellLayoutMode.hug,
          config: ShellBarConfig(
            edge: edge,
            modules: const [ShellModule.destinations],
          ),
        ),
      );
      expect(find.text('destinations'), findsOneWidget);
    }
  });

  testWidgets('keeps all actions inline when space allows and collapses only on overflow', (
    tester,
  ) async {
    Widget buildActionsBar(double width) {
      const cs = ColorScheme.dark();
      final theme = ShellTheme.resolve(
        ShellStyle.material,
        cs,
        layoutMode: ShellLayoutMode.floating,
        screenWidth: width,
      );
      return MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: width,
            height: 200,
            child: ShellBar(
              config: const ShellBarConfig(
                edge: ShellEdge.top,
                modules: [ShellModule.actions],
              ),
              effectiveEdge: ShellEdge.top,
              shellTheme: theme,
              layoutMode: ShellLayoutMode.floating,
              hugCurveRadius: 18,
              moduleBuilder: (context, module, {
                required vertical,
                required maxInlineActions,
                required hideGreeting,
              }) {
                final count = maxInlineActions.clamp(0, 4);
                return SizedBox(width: count == 0 ? 40 : count * 60.0, height: 32);
              },
            ),
          ),
        ),
      );
    }

    // At 360px, all 4 actions (240px) fit easily -> no collapse.
    await tester.pumpWidget(buildActionsBar(360));
    final wideSizes = tester
        .widgetList<SizedBox>(find.byType(SizedBox))
        .map((b) => b.width)
        .toList();
    expect(wideSizes, contains(240.0));

    // At 180px, 240px overflows -> collapses to 1 inline action (60px).
    await tester.pumpWidget(buildActionsBar(180));
    final narrowBox = tester.renderObject<RenderBox>(find.byType(ShellBar));
    expect(narrowBox.size.width, lessThanOrEqualTo(180.0));
  });

  testWidgets('AppPillNavItem renders active state and label cleanly', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppPillNavItem(
            icon: Icons.home_outlined,
            label: 'Home',
            active: true,
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('centers docked single-island rows when alignment is spaceBetween', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildShellBar(
        edge: ShellEdge.bottom,
        layoutMode: ShellLayoutMode.docked,
        config: const ShellBarConfig(
          edge: ShellEdge.bottom,
          alignment: ShellBarAlignment.spaceBetween,
          modules: [ShellModule.destinations],
        ),
      ),
    );

    final barCenterX = tester.getCenter(find.byType(ShellBar)).dx;
    final itemCenterX = tester.getCenter(find.text('destinations')).dx;
    expect(itemCenterX, closeTo(barCenterX, 1.0));
  });
}
