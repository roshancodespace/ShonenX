import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button_group.dart';
import 'package:shonenx/shared/widgets/app_card_group.dart';
import 'package:shonenx/shared/widgets/app_chip.dart';
import 'package:shonenx/shared/widgets/app_group.dart';

void main() {
  testWidgets(
    'groups follow the Expressive setting without resetting selection',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer.test(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      const firstCard = Key('first-card');
      const filterGroup = Key('filter-group');
      const filterChip = Key('filter-chip');
      Set<int> selected = {0};
      var filterSelected = false;
      var actions = 0;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) => Column(
                  children: [
                    const AppGroup.cards(
                      direction: Axis.horizontal,
                      children: [
                        AppCardSurface(
                          key: firstCard,
                          child: Text('First card'),
                        ),
                        AppCardSurface(child: Text('Second card')),
                      ],
                    ),
                    AppGroup.chips(
                      key: filterGroup,
                      grouped: true,
                      children: [
                        AppChip(
                          key: filterChip,
                          label: 'Video filter',
                          selected: filterSelected,
                          onSelected: (next) =>
                              setState(() => filterSelected = next),
                        ),
                        const AppChip(label: 'Local'),
                      ],
                    ),
                    AppButtonGroup<int>(
                      segments: const [
                        ButtonSegment(value: 0, label: Text('First segment')),
                        ButtonSegment(value: 1, label: Text('Second segment')),
                      ],
                      selected: selected,
                      onSelectionChanged: (next) =>
                          setState(() => selected = next),
                    ),
                    AppActionButtonGroup(
                      items: [
                        AppActionItem(
                          icon: Icons.refresh_rounded,
                          label: 'Refresh',
                          onTap: () => actions++,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      BoxDecoration decorationUnder(Key key) =>
          tester
                  .widget<AnimatedContainer>(
                    find
                        .descendant(
                          of: find.byKey(key),
                          matching: find.byType(AnimatedContainer),
                        )
                        .first,
                  )
                  .decoration!
              as BoxDecoration;

      expect(
        decorationUnder(firstCard).borderRadius,
        const BorderRadius.horizontal(
          left: Radius.circular(24),
          right: Radius.circular(8),
        ),
      );
      await tester.tap(find.text('Video filter'));
      await tester.tap(find.text('Second segment'));
      await tester.tap(find.text('Refresh'));
      await tester.pumpAndSettle();
      expect(filterSelected, isTrue);
      expect(selected, {1});
      expect(actions, 1);

      container.read(uiPrefsProvider.notifier).setExpressiveStyle(false);
      await tester.pumpAndSettle();
      expect(
        decorationUnder(firstCard).borderRadius,
        BorderRadius.circular(10),
      );
      expect(
        decorationUnder(filterChip).borderRadius,
        BorderRadius.circular(8),
      );
      expect(
        tester
            .widget<SegmentedButton<int>>(find.byType(SegmentedButton<int>))
            .selected,
        {1},
      );
      expect(filterSelected, isTrue);
      await tester.tap(find.text('Refresh'));
      expect(actions, 2);

      container.read(uiPrefsProvider.notifier).setExpressiveStyle(true);
      await tester.pumpAndSettle();
      expect(
        decorationUnder(filterChip).borderRadius,
        BorderRadius.circular(10),
      );
      expect(find.byType(SegmentedButton<int>), findsNothing);
      expect(selected, {1});
      await tester.pump(const Duration(milliseconds: 300));
    },
  );
}
