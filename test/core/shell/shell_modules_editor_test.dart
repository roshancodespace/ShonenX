import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/core/shell/shell_models.dart';
import 'package:shonenx/core/shell/shell_modules_editor.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';

void main() {
  testWidgets('displays blocks, opens Add sheet, and invokes reorder/remove', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    ShellModule? added;
    int? removedIndex;
    (int, int)? reordered;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ShellModulesEditor(
                modules: const [
                  ShellModule.destinations,
                  ShellModule.spacer,
                  ShellModule.downloads,
                  ShellModule.stackBreak,
                  ShellModule.selectables,
                ],
                onAddModule: (m) => added = m,
                onRemoveAt: (i) => removedIndex = i,
                onReorder: (oldIndex, newIndex) =>
                    reordered = (oldIndex, newIndex),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Blocks'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Splits into separate islands'), findsOneWidget);
    expect(find.text('Starts a new stacked row/column'), findsOneWidget);

    await tester.tap(find.byTooltip('Move Downloads up'));
    expect(reordered, (2, 1));

    await tester.tap(find.byTooltip('Move Downloads down'));
    expect(reordered, (2, 4));

    await tester.tap(find.byTooltip('Remove Spacer'));
    expect(removedIndex, 1);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Add Block'), findsOneWidget);
    await tester.tap(find.text(ShellModule.actions.label));
    await tester.pumpAndSettle();
    expect(added, ShellModule.actions);
  });
}
