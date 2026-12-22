import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/core/shell/shell_bar.dart';
import 'package:shonenx/core/shell/shell_island.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_theme.dart';
import 'package:shonenx/core/shell/shell_modules.dart';
import 'package:shonenx/shared/providers/navbar_action_provider.dart';

class _TestNavBarNotifier extends NavBarNotifier {
  @override
  NavBarState build() => NavBarState(
    globalSelectables: NavBarSelectables(
      items: [
        for (final label in ['Anime', 'Manga', 'Novel', 'TV', 'Movie'])
          NavBarSelectableItem(
            id: label,
            label: label,
            icon: Icons.book_outlined,
            badgeCount: label == 'Manga' ? 7 : 0,
          ),
      ],
      selectedId: 'Anime',
      onSelected: (id) => setSelectables(
        NavBarSelectables(
          items: state.globalSelectables!.items,
          selectedId: id,
          onSelected: state.globalSelectables!.onSelected,
        ),
      ),
    ),
  );
}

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

  testWidgets('stacked lanes shrink in layout on every edge', (tester) async {
    for (final edge in [ShellEdge.top, ShellEdge.bottom, ShellEdge.left, ShellEdge.right]) {
      final vertical = edge.isVertical;
      final theme = ShellTheme.resolve(
        ShellStyle.material,
        ColorScheme.fromSeed(seedColor: Colors.green),
        layoutMode: ShellLayoutMode.floating,
      );
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            height: 360,
            child: Align(
              alignment: Alignment.center,
              child: ShellBar(
                config: ShellBarConfig(
                  edge: edge,
                  containers: const [
                    ShellContainer(items: [ShellItem.profile]),
                    ShellContainer(items: [ShellItem.actions], breakBefore: true),
                  ],
                ),
                effectiveEdge: edge,
                shellTheme: theme,
                layoutMode: ShellLayoutMode.floating,
                hugCurveRadius: 18,
                itemBuilder: (context, item, {required vertical}) => SizedBox(
                  key: ValueKey(item),
                  width: 32,
                  height: 32,
                ),
              ),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      final islands = find.byType(ShellIsland);
      final first = tester.getRect(islands.at(0));
      final second = tester.getRect(islands.at(1));
      final reverse = edge == ShellEdge.bottom || edge == ShellEdge.right;
      final primary = reverse ? second : first;
      final secondary = reverse ? first : second;
      final primaryDepth = vertical ? primary.width : primary.height;
      final secondaryDepth = vertical ? secondary.width : secondary.height;
      expect(secondaryDepth, closeTo(primaryDepth * 0.925, 0.1));
      final gap = vertical ? second.left - first.right : second.top - first.bottom;
      expect(gap, closeTo(6, 0.1));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('stacked media selector keeps all labels and badges at phone width', (tester) async {
    final theme = ShellTheme.resolve(
      ShellStyle.materialPill,
      ColorScheme.fromSeed(seedColor: Colors.green),
      layoutMode: ShellLayoutMode.floating,
      screenWidth: 360,
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [navBarProvider.overrideWith(_TestNavBarNotifier.new)],
      child: MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: ShellBar(
              config: const ShellBarConfig(
                edge: ShellEdge.bottom,
                containers: [
                  ShellContainer(items: [ShellItem.selectables]),
                  ShellContainer(items: [ShellItem.navGroup], breakBefore: true),
                ],
              ),
              effectiveEdge: ShellEdge.bottom,
              shellTheme: theme,
              layoutMode: ShellLayoutMode.floating,
              hugCurveRadius: 18,
              itemBuilder: (context, item, {required vertical}) =>
                  item == ShellItem.selectables
                  ? ShellSelectablesModule(
                      shellTheme: theme, activeIndex: 0, vertical: vertical,
                    )
                  : const SizedBox(width: 180, height: 40),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    for (final label in ['Anime', 'Manga', 'Novel', 'TV', 'Movie']) {
      final item = find.text(label);
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      expect(item.hitTestable(), findsOneWidget);
    }
    expect(find.text('7'), findsOneWidget);
    await tester.ensureVisible(find.text('Manga'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manga'));
    await tester.pumpAndSettle();
    final scope = ProviderScope.containerOf(
      tester.element(find.byType(ShellSelectablesModule)),
    );
    expect(scope.read(navBarProvider).globalSelectables!.selectedId, 'Manga');
    expect(tester.takeException(), isNull);
  });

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
