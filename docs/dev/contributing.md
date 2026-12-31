# Contributing

Thanks for contributing to ShonenX! Follow the [Local Setup](/dev/setup) guide to get building, then keep PRs focused and small.

## Pull Request Checks

CI (`.github/workflows/pr-validation.yml`) runs on every PR to `main`:

1. Initializes all 7 `packages/` git submodules.
2. Runs `dart run slang` and `dart scripts/generate_translation_coverage.dart` and verifies `lib/i18n/generated/` has no uncommitted diff.
3. Runs `flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings lib test`.
4. Runs `flutter test --no-pub`.

Use conventional commit prefixes (`feat:`, `fix:`, `refactor:`, `chore:`, `docs:`).

## Common Recipes

### Add a Feature Slice

Create a folder under `lib/features/<name>/`:

```text
lib/features/<name>/
├── domain/        # Models & interfaces
├── engine/        # Repositories / heavy logic
├── providers/     # Riverpod providers
└── presentation/  # Screens & widgets
```

Keep cross-feature models or widgets in `lib/shared/` and register new routes in `lib/core/router/`.

### Add a Tracker

1. Create `lib/features/tracking/engine/trackers/<name>/` with the authenticator and tracker implementation.
2. Export it from `lib/features/tracking/engine/trackers/index.dart`.
3. Register its type and capabilities in the tracking providers.
4. Store tokens with `FlutterSecureStorage`.

### Update UI Strings

Edit `lib/i18n/*.i18n.json`, regenerate with `dart run slang` and `dart scripts/generate_translation_coverage.dart`, and commit `lib/i18n/generated/`. See [Localization](/dev/localization).

### Submit a Theme Preset

Community presets live in [`roshancodespace/shonenx-presets`](https://github.com/roshancodespace/shonenx-presets) — use the mobile-friendly [Submit Preset issue form](https://github.com/roshancodespace/shonenx-presets/issues/new?template=submit_preset.yml).
