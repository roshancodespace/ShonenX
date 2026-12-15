import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';

class _FilterScrollController extends ScrollController {
  _FilterScrollController() : super(initialScrollOffset: 96);

  int revealRequests = 0;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _FilterScrollPosition(
    physics: physics,
    context: context,
    oldPosition: oldPosition,
    controller: this,
  );
}

class _FilterScrollPosition extends ScrollPositionWithSingleContext {
  _FilterScrollPosition({
    required super.physics,
    required super.context,
    super.oldPosition,
    required this.controller,
  }) : super(initialPixels: controller.initialScrollOffset);

  final _FilterScrollController controller;

  @override
  Future<void> ensureVisible(
    RenderObject object, {
    double alignment = 0,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
    ScrollPositionAlignmentPolicy alignmentPolicy =
        ScrollPositionAlignmentPolicy.explicit,
    RenderObject? targetRenderObject,
  }) async {
    controller.revealRequests++;
    await super.ensureVisible(
      object,
      alignment: alignment,
      duration: duration,
      curve: curve,
      alignmentPolicy: alignmentPolicy,
      targetRenderObject: targetRenderObject,
    );
  }
}

void main() {
  testWidgets('a short menu fills an expanded dropdown trigger', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final dropdown = GlobalKey<AppDropdownState<int>>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: MaterialApp(
          theme: ThemeData(visualDensity: VisualDensity.compact),
          home: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: AppDropdown<int>(
                key: dropdown,
                isExpanded: true,
                value: 1,
                items: const [DropdownMenuItem(value: 1, child: Text('Short'))],
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    final triggerWidth = tester.getSize(find.byKey(dropdown)).width;
    await tester.tap(find.text('Short'));
    await tester.pumpAndSettle();

    final menu = find.ancestor(
      of: find.byType(MenuItemButton),
      matching: find.byWidgetPredicate(
        (widget) => widget is Material && widget.elevation == 3,
      ),
    );
    expect(menu, findsOneWidget);
    expect(tester.getSize(menu).width, greaterThanOrEqualTo(triggerWidth));
  });

  testWidgets('opening a season menu scrolls only the menu', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final filters = _FilterScrollController();
    addTearDown(filters.dispose);
    final dropdown = GlobalKey<AppDropdownState<int>>();
    int? selectedSeason = 20;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: MaterialApp(
          theme: ThemeData(fontFamily: "App Test Font"),
          home: DefaultTabController(
            initialIndex: 1,
            length: 2,
            child: Scaffold(
              body: TabBarView(
                children: [
                  const Center(child: Text('About')),
                  Align(
                    alignment: Alignment.topLeft,
                    child: SingleChildScrollView(
                      controller: filters,
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          const SizedBox(width: 140),
                          AppDropdown<int>(
                            key: dropdown,
                            value: selectedSeason,
                            compact: true,
                            leadingIcon: Icons.layers_rounded,
                            highlighted: true,
                            items: [
                              for (var season = 1; season <= 20; season++)
                                DropdownMenuItem(
                                  value: season,
                                  child: Text('Season $season'),
                                ),
                              const DropdownMenuItem(child: Text('Specials')),
                            ],
                            onChanged: (season) => selectedSeason = season,
                          ),
                          const SizedBox(width: 900),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final tabPager = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(TabBarView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    final tabOffset = tabPager.position.pixels;
    final filterOffset = filters.offset;
    final tabOffsets = <double>[];
    final filterOffsets = <double>[];
    tabPager.position.addListener(
      () => tabOffsets.add(tabPager.position.pixels),
    );
    filters.addListener(() => filterOffsets.add(filters.offset));

    expect(find.text('Season 20'), findsOneWidget);
    final closedSize = tester.getSize(find.byKey(dropdown));
    await tester.tap(find.byIcon(Icons.layers_rounded));
    await tester.pumpAndSettle();

    expect(tabOffsets, everyElement(tabOffset));
    expect(filterOffsets, everyElement(filterOffset));
    expect(filters.revealRequests, 0);
    expect(dropdown.currentState!.isOpen, isTrue);
    final selectedItem = find.widgetWithText(MenuItemButton, 'Season 20');
    expect(selectedItem.hitTestable(), findsOneWidget);
    expect(tester.getSize(find.byKey(dropdown)), closedSize);
    final optionText = find.descendant(
      of: selectedItem,
      matching: find.text('Season 20'),
    );
    expect(
      DefaultTextStyle.of(tester.element(optionText)).style.fontFamily,
      'App Test Font',
    );
    await tester.tap(find.text('Specials').hitTestable());
    await tester.pumpAndSettle();
    expect(selectedSeason, isNull);
    expect(dropdown.currentState!.isOpen, isFalse);
  });
}
