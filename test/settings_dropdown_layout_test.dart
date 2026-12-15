import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/widgets/app_dropdown.dart';

void main() {
  testWidgets('settings dropdown follows the tile width inside a group', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    const title = 'Decoder Mode';
    const value = 'HW+ Decoder (Performance)';

    Widget harness(double width, {int columns = 1}) => ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      child: MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: SettingsGroup(
                crossAxisCount: columns,
                children: [
                  const SettingsDropdownTile<String>(
                    icon: Icons.memory,
                    title: title,
                    value: value,
                    items: [DropdownMenuItem(value: value, child: Text(value))],
                  ),
                  if (columns > 1)
                    const SettingsActionTile(title: 'Other setting'),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final label = find.text(title);
    final dropdown = find.byType(AppDropdown<String>);

    await tester.pumpWidget(harness(376));
    final narrowLabel = tester.getRect(label);
    expect(tester.getRect(dropdown).top, greaterThan(narrowLabel.bottom));

    await tester.pumpWidget(harness(680));
    await tester.pumpAndSettle();
    expect(tester.getRect(label).height, closeTo(narrowLabel.height, 0.01));
    expect(
      tester.getRect(dropdown).center.dy,
      closeTo(tester.getRect(label).center.dy, 0.01),
    );

    await tester.pumpWidget(harness(680, columns: 2));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(dropdown).top,
      greaterThan(tester.getRect(label).bottom),
    );
    expect(tester.takeException(), isNull);
  });
}
