# Localization

ShonenX uses [Slang](https://pub.dev/packages/slang) with generated, typed translations. All ten interface languages are available in `lib/i18n/<locale>.i18n.json`. English is the source and fallback.

## Adding a translation

Add a key to the appropriate feature in `lib/i18n/en.i18n.json`:

```json
{
  "library": {
    "empty": "Your library is empty",
    "welcome": "Welcome, {name: String}"
  }
}
```

Add corresponding keys to other locale files, then regenerate:

```sh
dart run slang
dart scripts/generate_translation_coverage.dart
```

Commit the generated files in `lib/i18n/generated/` alongside your translation changes.

Use the generated translations in widgets:

```dart
import 'package:shonenx/i18n/generated/translations.g.dart';

final t = context.t;
Text(t.library.empty);
Text(t.library.welcome(name: username));
```

Use `context.t` (or a local variable obtained from it) instead of the global getter to respect the active widget locale.

## Plurals

```json
{
  "count(plural, param=count)": {
    "zero": "No episodes",
    "one": "1 episode",
    "other": "{count: int} episodes"
  }
}
```

Call it as `context.t.episodes.count(count: 5)`. Keep the locale-specific plural forms; Arabic also uses two, few and many. The app retains the existing Intl plural rules, including explicit zero forms for Japanese and Cantonese.

## Locale selection

Riverpod and SharedPreferences still own the user's locale preference. Flutter resolves system locales, and `AppTranslationScope` provides the corresponding Slang translations in the widget tree. Unsupported locales and missing translations fall back to English.

Flutter's Material, Cupertino and Widgets localization delegates remain active. The Cantonese bridge still maps framework widgets to zh-HK while application strings use yue. Existing font fallbacks and text direction are unchanged.

## Translation coverage

The language picker displays the number and percentage of registered interface messages available in each locale. Metadata and plural variants are not counted separately. Missing messages fall back to English. Identical translations can be valid (for example brand names), so coverage measures catalog availability, not linguistic quality or all hardcoded UI text. The generated coverage table is computed at build time, not when the language picker opens.

## Verification

```sh
dart run slang
dart scripts/generate_translation_coverage.dart
flutter test test/locale_fallback_test.dart
flutter analyze
```
