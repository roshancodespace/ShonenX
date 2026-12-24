import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_l10n;
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';
import 'package:shonenx/core/localization/app_translation_scope.dart';
import 'package:shonenx/core/localization/cantonese_localizations_delegate.dart';
import 'package:shonenx/shared/providers/locale_prefs_provider.dart';

void main() {
  final supported = AppLocaleUtils.supportedLocales;

  test('English is the fallback for missing or unsupported locales', () {
    expect(supported.first, const Locale('en'));
    expect(basicLocaleListResolution(null, supported), const Locale('en'));
    expect(basicLocaleListResolution([], supported), const Locale('en'));
    expect(
      basicLocaleListResolution([const Locale('und')], supported),
      const Locale('en'),
    );
    expect(
      basicLocaleListResolution([const Locale('ru', 'RU')], supported),
      const Locale('en'),
    );
  });

  test('Supported system languages still resolve normally', () {
    expect(
      basicLocaleListResolution([const Locale('ar', 'SA')], supported),
      const Locale('ar'),
    );
    expect(
      basicLocaleListResolution([const Locale('en', 'US')], supported),
      const Locale('en'),
    );
    expect(
      basicLocaleListResolution([
        const Locale('ru'),
        const Locale('ja', 'JP'),
      ], supported),
      const Locale('ja'),
    );
  });

  test('Generated locales match the language picker', () {
    expect(
      supported.map((locale) => locale.languageCode).toSet(),
      kSupportedAppLanguages.map((language) => language.code).toSet(),
    );
    expect(supported.length, 10);
  });

  test('Slang preserves placeholders, fallback and plural forms', () {
    final en = translationsFor(AppLocale.en);
    final ar = translationsFor(AppLocale.ar);
    final ja = translationsFor(AppLocale.ja);
    final yue = translationsFor(AppLocale.yue);
    expect(en.reader.pageNumber(current: 2, total: 8), 'Page 2 of 8');
    expect(en.episodes.count(count: 0), 'No episodes');
    expect(ar.episodes.count(count: 2), 'حلقتان');
    expect(ar.episodes.count(count: 3), '3 حلقات');
    expect(ja.episodes.count(count: 0), 'エピソードなし');
    expect(yue.episodes.count(count: 0), '冇任何集數');
    for (final locale in AppLocale.values) {
      expect(
        translationsFor(locale).discovery.filtersSearch,
        en.discovery.filtersSearch,
      );
    }
  });

  testWidgets('Translations follow explicit and system locale changes', (
    tester,
  ) async {
    final selected = ValueNotifier<Locale?>(const Locale('en'));
    addTearDown(selected.dispose);
    tester.binding.platformDispatcher.localesTestValue = [
      const Locale('ja', 'JP'),
    ];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(
      ValueListenableBuilder<Locale?>(
        valueListenable: selected,
        builder: (context, locale, _) => MaterialApp(
          locale: locale,
          supportedLocales: supported,
          localizationsDelegates: const [
            CantoneseMaterialLocalizationsDelegate(),
            CantoneseFlutterMaterialLocalizationsDelegate(),
            CantoneseCupertinoLocalizationsDelegate(),
            ...GlobalMaterialLocalizations.delegates,
            flutter_l10n.GlobalMaterialLocalizations.delegate,
            flutter_l10n.GlobalWidgetsLocalizations.delegate,
            flutter_l10n.GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => AppTranslationScope(child: child!),
          home: Builder(
            builder: (context) => Scaffold(
              body: Text(
                '${context.t.nav.library} · ${Directionality.of(context).name}',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Library · ltr'), findsOneWidget);
    selected.value = const Locale('ar');
    await tester.pumpAndSettle();
    expect(find.text('المكتبة · rtl'), findsOneWidget);
    selected.value = const Locale('yue');
    await tester.pumpAndSettle();
    expect(
      find.text('${translationsFor(AppLocale.yue).nav.library} · ltr'),
      findsOneWidget,
    );
    selected.value = null;
    await tester.pumpAndSettle();
    expect(
      find.text('${translationsFor(AppLocale.ja).nav.library} · ltr'),
      findsOneWidget,
    );
    tester.binding.platformDispatcher.localesTestValue = [const Locale('ru')];
    await tester.pumpAndSettle();
    expect(find.text('Library · ltr'), findsOneWidget);
  });
}
