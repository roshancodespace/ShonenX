import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shonenx/features/downloads/providers/download_prefs_provider.dart';
import 'package:shonenx/features/notifications/providers/notification_center_provider.dart';
import 'package:shonenx/features/settings/presentation/settings_catalogue.dart';
import 'package:shonenx/features/settings/presentation/settings_routes.dart';
import 'package:shonenx/features/settings/presentation/widgets/settings_ui_components.dart';
import 'package:shonenx/l10n/generated/app_localizations.dart';
import 'package:shonenx/l10n/generated/app_localizations_en.dart';
import 'package:shonenx/shared/providers/storage_provider.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/shared/widgets/app_sidebar.dart';

class _TestDownloadPrefs extends DownloadPrefsNotifier {
  @override
  Future<DownloadPrefs> build() async =>
      const DownloadPrefs(downloadPath: '/offline');
}

void main() {
  final l10n = AppLocalizationsEn();

  Future<GoRouter> showSettings(
    WidgetTester tester, {
    String location = '/settings',
  }) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    final router = GoRouter(
      initialLocation: location,
      routes: [settingsRoute()],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          unreadNotificationsCountProvider.overrideWith((_) => 0),
          downloadPrefsProvider.overrideWith(_TestDownloadPrefs.new),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets(
    'global search opens an exact settings control and keeps its query on back',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 740);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final router = await showSettings(tester);
      await tester.enterText(find.byType(EditableText), 'concurrent downloads');
      await tester.pumpAndSettle();
      expect(find.text(l10n.downloadMaxQueue), findsOneWidget);
      expect(find.text(l10n.settingsAppearance), findsNothing);

      await tester.tap(find.text(l10n.downloadMaxQueue));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/settings/downloads');
      expect(router.state.uri.queryParameters['find'], 'download-concurrency');
      expect(
        find.widgetWithText(SettingsSliderTile, l10n.downloadMaxQueue),
        findsOneWidget,
      );
      expect(find.text(l10n.settingsLocation), findsNothing);

      await tester.enterText(find.byType(EditableText), '');
      await tester.pumpAndSettle();
      expect(find.text(l10n.settingsLocation), findsOneWidget);
      expect(find.text(l10n.downloadMaxQueue), findsNothing);

      router.pop();
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'concurrent downloads',
      );
    },
  );

  testWidgets(
    'page search reveals advanced controls and filters out unrelated rows',
    (tester) async {
      await showSettings(tester);

      await tester.enterText(
        find.byType(EditableText),
        l10n.playerMediaKitTitle,
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(SettingsNavTile, l10n.playerMediaKitTitle),
      );
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(SettingsSelectionTile, l10n.playerMediaKitTitle),
        findsOneWidget,
      );
      expect(find.text(l10n.playerDefaultVideoQuality), findsNothing);

      await tester.enterText(find.byType(EditableText), 'no such setting');
      await tester.pumpAndSettle();
      expect(find.text('No matching settings'), findsOneWidget);
    },
  );

  testWidgets('advanced pages can be expanded or searched from the overview', (
    tester,
  ) async {
    await showSettings(tester);
    expect(find.text(l10n.settingsDebug), findsNothing);
    final advanced = find.widgetWithText(ExpansionTile, l10n.settingsAdvanced);
    final list = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(advanced, 400, scrollable: list);
    await tester.ensureVisible(advanced);
    await tester.pumpAndSettle();
    await tester.tap(advanced);
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(SettingsNavTile, l10n.settingsDebug),
      findsOneWidget,
    );

    await tester.enterText(
      find.byType(EditableText),
      'extension framework debug',
    );
    await tester.pumpAndSettle();
    expect(find.text('Extension Framework Debug'), findsOneWidget);
  });

  testWidgets('wide settings keeps navigation beside a deep-linked result', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final router = await showSettings(tester);
    expect(find.byType(AppSidebar), findsNothing);
    expect(
      find.widgetWithText(SettingsNavTile, l10n.settingsHome),
      findsOneWidget,
    );

    await tester.enterText(find.byType(EditableText), 'media title language');
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(SettingsNavTile, l10n.settingsTitleLanguage),
    );
    await tester.pumpAndSettle();

    expect(router.state.uri.path, '/settings/content');
    expect(router.state.uri.queryParameters['find'], 'media-title-language');
    expect(find.byType(AppSidebar), findsNothing);
    expect(
      find.widgetWithText(
        SettingsDropdownTile<TitlePreference>,
        l10n.settingsTitleLanguage,
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.settingsAdultContent), findsNothing);

    router.pop();
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'media title language',
    );
  });

  testWidgets('theme settings topic opens the Effects tab on a phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 740);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await showSettings(
      tester,
      location: '/settings/theme?tab=1&find=blend-level',
    );
    expect(find.byType(AppSidebar), findsNothing);
    expect(find.byTooltip('Theme preview'), findsNothing);
    expect(
      find.widgetWithText(SettingsSliderTile, l10n.themeEffectsBlendLevel),
      findsOneWidget,
    );
    expect(find.text(l10n.themeEffectsNoiseOverlay), findsNothing);
  });

  test(
    'settings index links platform-specific pages and the correct appearance tab',
    () {
      final android = settingsCatalogue(
        l10n,
        android: true,
      ).expand((section) => section.destinations);
      final desktop = settingsCatalogue(
        l10n,
        android: false,
      ).expand((section) => section.destinations);
      expect(android.any((page) => page.path == 'permissions'), isTrue);
      expect(desktop.any((page) => page.path == 'permissions'), isFalse);
      final theme = desktop.singleWhere((page) => page.path == 'theme');
      expect(theme.location(theme.topics.last), '/settings/theme?tab=2');
    },
  );
}
