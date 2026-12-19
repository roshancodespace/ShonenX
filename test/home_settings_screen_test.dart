import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/discovery/domain/models/home_section.dart';
import 'package:shonenx/features/discovery/providers/home_layout_provider.dart';
import 'package:shonenx/features/settings/presentation/home_settings_screen.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/l10n/generated/app_localizations.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/providers/ui_prefs_provider.dart';
import 'package:shonenx/shared/widgets/app_button.dart';
import 'package:shonenx/shared/widgets/confirmation_bottom_sheet.dart';

void main() {
  const initial = HomeSection(
    id: 'continue',
    title: 'Continue Watching',
    type: HomeSectionType.continueMedia,
    targetMediaType: MediaType.ANIME,
  );

  for (final (width, style) in [
    (360.0, SettingsStyle.expressive),
    (1100.0, SettingsStyle.classic),
  ]) {
    testWidgets('Home Settings edits and confirms changes in ${style.name}', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      SharedPreferences.setMockInitialValues({
        'discovery_mode': 'source',
        'home_layout_source': [initial.toJson()],
        'ui_preferences': jsonEncode(
          UiPrefState(settingsStyle: style).toJson(),
        ),
      });
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer.test(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const HomeSettingsScreen()),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final initialRow = find.ancestor(
        of: find.text(initial.title),
        matching: find.byType(SettingsSwitchTile),
      );
      await tester.tap(
        find.descendant(of: initialRow, matching: find.byType(Switch)),
      );
      await tester.pumpAndSettle();
      expect(container.read(userHomeLayoutProvider).single.disabled, isTrue);

      await tester.tap(find.widgetWithText(AppButton, 'Add Section'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Weekend Anime');
      await tester.tap(find.widgetWithText(AppButton, 'Add Section').last);
      await tester.pumpAndSettle();
      expect(container.read(userHomeLayoutProvider).map((item) => item.title), [
        initial.title,
        'Weekend Anime',
      ]);

      final addedRow = find.ancestor(
        of: find.text('Weekend Anime'),
        matching: find.byType(SettingsSwitchTile),
      );
      final dragHandle = find.descendant(
        of: initialRow,
        matching: find.byIcon(Icons.drag_indicator_rounded),
      );
      final gesture = await tester.startGesture(tester.getCenter(dragHandle));
      await gesture.moveBy(const Offset(0, 24));
      await tester.pump(const Duration(milliseconds: 200));
      final step = (tester.getSize(addedRow).height + 20) / 8;
      for (var index = 0; index < 8; index++) {
        await gesture.moveBy(Offset(0, step));
        await tester.pump(const Duration(milliseconds: 20));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(container.read(userHomeLayoutProvider).last.id, initial.id);
      await tester.tap(
        find.descendant(
          of: addedRow,
          matching: find.byTooltip('Section Options'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Saturday Anime');
      await tester.tap(find.widgetWithText(AppButton, 'Save'));
      await tester.pumpAndSettle();
      expect(
        container.read(userHomeLayoutProvider).first.title,
        'Saturday Anime',
      );

      final editedRow = find.ancestor(
        of: find.text('Saturday Anime'),
        matching: find.byType(SettingsSwitchTile),
      );
      await tester.tap(
        find.descendant(
          of: editedRow,
          matching: find.byTooltip('Section Options'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(container.read(userHomeLayoutProvider), hasLength(2));
      await tester.tap(
        find.descendant(
          of: find.byType(ConfirmationBottomSheet),
          matching: find.text('Delete'),
        ),
      );
      await tester.pumpAndSettle();
      expect(container.read(userHomeLayoutProvider).single.id, initial.id);

      await tester.tap(find.byIcon(Icons.restore_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(container.read(userHomeLayoutProvider).single.disabled, isTrue);
    });
  }

  test('an empty Home stays empty and can reset to defaults', () async {
    SharedPreferences.setMockInitialValues({
      'discovery_mode': 'source',
      'home_layout_source': <String>[],
    });
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer.test(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );

    expect(container.read(userHomeLayoutProvider), isEmpty);
    container.read(userHomeLayoutProvider.notifier).reset();
    expect(container.read(userHomeLayoutProvider), isNotEmpty);
  });
}
