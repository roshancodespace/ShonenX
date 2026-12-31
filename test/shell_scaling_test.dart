import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/core/shell/shell_bar.dart';
import 'package:shonenx/core/shell/shell_island.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_modules.dart';
import 'package:shonenx/core/shell/shell_theme.dart';
import 'package:shonenx/shared/widgets/app_pill_nav.dart';

void main() {
  testWidgets('stacked switcher scales with the navigation bar', (tester) async {
    final theme = ShellTheme.resolve(
      ShellStyle.materialPill,
      ThemeData().colorScheme,
      layoutMode: ShellLayoutMode.floating,
      screenWidth: 400,
    );

    Future<Size> pumpBar(double thickness) async {
      final config = ShellBarConfig(
        edge: ShellEdge.bottom,
        thickness: thickness,
        containers: const [
          ShellContainer(items: [ShellItem.selectables]),
          ShellContainer(items: [ShellItem.navGroup], breakBefore: true),
        ],
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: ShellBar(
                config: config,
                effectiveEdge: ShellEdge.bottom,
                shellTheme: theme,
                layoutMode: ShellLayoutMode.floating,
                hugCurveRadius: 18,
                itemBuilder: (context, item, {required vertical}) => ShellPill(
                  shellTheme: theme.forBar(config),
                  icon: Icons.movie_outlined,
                  label: item == ShellItem.selectables ? 'Anime' : 'Home',
                  active: true,
                  vertical: vertical,
                  alwaysShowLabel: true,
                  compact: item == ShellItem.selectables,
                  onTap: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final switcher = tester.widget<AppPillNavItem>(
        find.byType(AppPillNavItem).first,
      );
      expect(switcher.iconSize, closeTo(18 * config.itemScale, 0.001));
      expect(switcher.horizontalVPadding, closeTo(6 * config.itemScale, 0.001));
      return tester.getRect(find.byType(ShellIsland).first).size;
    }

    final small = await pumpBar(42);
    final normal = await pumpBar(56);
    final large = await pumpBar(80);

    expect(normal.width, greaterThan(small.width));
    expect(normal.height, greaterThan(small.height));
    expect(large.width, greaterThan(normal.width));
    expect(large.height, greaterThan(normal.height));
  });
}
