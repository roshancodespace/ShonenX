import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:shonenx/i18n/generated/translations.g.dart';

final _translations = <AppLocale, Translations>{};

Translations translationsFor(AppLocale locale) => _translations.putIfAbsent(
  locale,
  () => locale.buildSync(
    cardinalResolver: (count, {zero, one, two, few, many, other}) =>
        Intl.pluralLogic(
          count,
          locale: locale.languageCode,
          zero: zero,
          one: one,
          two: two,
          few: few,
          many: many,
          other: other!,
        ),
  ),
);

class AppTranslationScope extends StatelessWidget {
  const AppTranslationScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleUtils.parse(
      Localizations.localeOf(context).toLanguageTag(),
    );
    return InheritedLocaleData<AppLocale, Translations>(
      translations: translationsFor(locale),
      child: child,
    );
  }
}
