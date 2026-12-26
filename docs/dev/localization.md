# Localization

ShonenX uses [Slang](https://pub.dev/packages/slang) with generated, typed translations. All ten interface languages live in `lib/i18n/<locale>.i18n.json`. English is the source and fallback.

## Adding a Translation

Add a key to `lib/i18n/en.i18n.json`:

```json
{
  "library": {
    "empty": "Your library is empty",
    "welcome": "Welcome, {name: String}"
  }
}
```

Add matching keys to other locale files, then regenerate and commit `lib/i18n/generated/`:

```sh
dart run slang
dart scripts/generate_translation_coverage.dart
```

Use `context.t` inside widgets (not the global getter) so the active widget locale is respected:

```dart
import 'package:shonenx/i18n/generated/translations.g.dart';

final t = context.t;
Text(t.library.empty);
Text(t.library.welcome(name: username));
```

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

Call with `context.t.episodes.count(count: 5)`. Keep locale-specific plural forms (Arabic also uses `two`, `few`, and `many`; Japanese and Cantonese keep explicit `zero` forms).

## Locale Selection & Coverage

- Riverpod and `SharedPreferences` store the user's locale preference; `AppTranslationScope` wires Slang into the widget tree with English fallback.
- Flutter Material/Cupertino/Widgets delegates remain active; Cantonese maps framework widgets to `zh-HK` while app strings use `yue`.
- `generate_translation_coverage.dart` computes the catalog coverage shown in the language picker at build time.

## Verification

```sh
dart run slang
dart scripts/generate_translation_coverage.dart
flutter test test/locale_fallback_test.dart
flutter analyze
```
