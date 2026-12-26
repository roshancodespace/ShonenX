# Architecture

ShonenX follows a **layered, feature-first** structure with Riverpod for state, GoRouter for navigation, Isar (`isar_community`) for local persistence, and `rhttp` (Rust) for networking.

## Directory Map

| Path | Responsibility |
| :--- | :--- |
| `lib/core/` | Infrastructure: `rhttp` client, DoH resolver, caching, GoRouter & deep links, shell customizer, theme tokens, localization delegates. |
| `lib/features/` | Isolated feature slices: `calendar`, `comments`, `discord`, `discovery`, `downloads`, `episode_metadata`, `extensions`, `history`, `library`, `notifications`, `onboarding`, `player`, `reader`, `security`, `settings`, `splash`, `tracking`, `tv_mode`, `updates`. |
| `lib/shared/` | Cross-feature models (`UnifiedMedia`, `AppThemePreset`, `PresetRepo`), providers, and reusable UI widgets. |
| `lib/source_engine/` | Registry, matchmaker, addon service, adapters, and runtime integration bridging extensions and addons. |
| `lib/i18n/` | Slang JSON translations (`*.i18n.json`) and generated Dart output (`lib/i18n/generated/`). |
| `packages/` | Local git submodule packages (see table below). |

### Submodule Packages (`packages/`)

| Package | Role |
| :--- | :--- |
| `shonenx_extension_runtime` | Orchestration, consent, and runtime layer for extensions and addons. |
| `anymex_extension_bridge` | Cross-ecosystem extension bridge (Mangayomi, Cloudstream, Aniyomi, etc.). |
| `byte_me` | Download engine for offline episodes and chapters. |
| `commentum_client` | Dart client for Commentum v3 comments. |
| `discord_social_rpc` | Optional Android Discord Social SDK RPC bindings. |
| `flutter_web_auth` | OAuth callback handling across platforms. |
| `media_kit` | Forked/pinned native `mpv` media playback engine. |

## Layer Rules

```mermaid
flowchart LR
    UI["Presentation (Widgets)"] --> P["Riverpod Providers"]
    P --> E["Engines / Repositories"]
    E --> I["Infrastructure (Isar / rhttp + DoH)"]
```

- **Widgets** read/watch Riverpod providers and call notifier methods—never open DBs or call raw HTTP clients directly.
- **Features stay decoupled:** code inside one feature should not import internal widgets/helpers from another. Move shared models and UI to `lib/shared/`.
- **Networking:** always use `httpClientProvider` (`rhttp` + DoH) instead of `dart:io` or `package:http`.
- **Navigation:** use GoRouter and helpers in `lib/core/router/`. Deep links are handled by `NavDeepLinkHandling` (`nav_deep_links.dart`) and `extension_deep_link.dart`.

## Startup Sequence (`lib/main.dart` & `lib/app_init.dart`)

1. Ensure Flutter bindings, detect launch URI / `.sxtheme` file, and enforce `FlutterSingleInstance` on desktop.
2. Run `SharedPreferences.getInstance()` in parallel with `AppInit().init(...)`:
   - `Rhttp.init()` (native Rust HTTP engine)
   - `_initWindowManager()` (desktop only)
   - `_initDatabase()` (`isar_community` DB `shonenx_db` + one-time legacy migrations)
   - Schedules background `LegacyCleanupService.run()` and notification initialization
3. Initialize `DohResolver.instance.init(prefs)` and `SessionManager().initWithPrefs(prefs)`.
4. Mount `ProviderScope` with startup URI, Isar, and `SharedPreferences` overrides.
5. Register desktop deep-link handlers on Linux/Windows (`registerDesktopDeepLinks()`).
