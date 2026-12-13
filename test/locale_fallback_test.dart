import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/l10n/generated/app_localizations.dart';

void main() {
  const supported = AppLocalizations.supportedLocales;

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
      basicLocaleListResolution(
        [const Locale('ru'), const Locale('ja', 'JP')],
        supported,
      ),
      const Locale('ja'),
    );
  });
}
