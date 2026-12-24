import 'package:cupertino_ui/cupertino_ui.dart' as cupertino_ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
    as flutter_material
    show MaterialLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_l10n
    show GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';

/// Provides Flutter framework MaterialLocalizations for Cantonese (`yue`).
///
/// Since Flutter's [GlobalMaterialLocalizations] delegates do not natively include
/// the 'yue' subtag in [kMaterialSupportedLanguages], this delegate bridges framework-level
/// widget localizations (such as DatePicker, TimePicker, Material Text Selection)
/// to Traditional Chinese (Hong Kong - `zh_HK`), while all application-level strings
/// are resolved from `lib/i18n/yue.i18n.json`.
class CantoneseMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const CantoneseMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'yue';

  @override
  Future<MaterialLocalizations> load(Locale locale) {
    return GlobalMaterialLocalizations.delegate.load(const Locale('zh', 'HK'));
  }

  @override
  bool shouldReload(CantoneseMaterialLocalizationsDelegate old) => false;
}

/// Provides Flutter framework CupertinoLocalizations for Cantonese (`yue`).
class CantoneseCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const CantoneseCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'yue';

  @override
  Future<CupertinoLocalizations> load(Locale locale) {
    return flutter_l10n.GlobalCupertinoLocalizations.delegate.load(
      const Locale('zh', 'HK'),
    );
  }

  @override
  bool shouldReload(CantoneseCupertinoLocalizationsDelegate old) => false;
}

class CantoneseFlutterMaterialLocalizationsDelegate
    extends LocalizationsDelegate<flutter_material.MaterialLocalizations> {
  const CantoneseFlutterMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'yue';

  @override
  Future<flutter_material.MaterialLocalizations> load(Locale locale) {
    return flutter_l10n.GlobalMaterialLocalizations.delegate.load(
      const Locale('zh', 'HK'),
    );
  }

  @override
  bool shouldReload(CantoneseFlutterMaterialLocalizationsDelegate old) => false;
}

class CantoneseCupertinoUiLocalizationsDelegate
    extends LocalizationsDelegate<cupertino_ui.CupertinoLocalizations> {
  const CantoneseCupertinoUiLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'yue';

  @override
  Future<cupertino_ui.CupertinoLocalizations> load(Locale locale) =>
      cupertino_ui.GlobalCupertinoLocalizations.delegate.load(
        const Locale('zh', 'HK'),
      );

  @override
  bool shouldReload(CantoneseCupertinoUiLocalizationsDelegate old) => false;
}

const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  CantoneseMaterialLocalizationsDelegate(),
  CantoneseFlutterMaterialLocalizationsDelegate(),
  CantoneseCupertinoLocalizationsDelegate(),
  CantoneseCupertinoUiLocalizationsDelegate(),
  ...GlobalMaterialLocalizations.delegates,
  flutter_l10n.GlobalMaterialLocalizations.delegate,
  flutter_l10n.GlobalCupertinoLocalizations.delegate,
];
