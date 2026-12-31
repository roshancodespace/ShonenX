# Core Systems

Compact technical reference for ShonenX's main subsystems.

## Source Engine & Addons

- Lives in `lib/source_engine/` backed by `packages/shonenx_extension_runtime`.
- Supports multi-ecosystem extensions (Mangayomi, Cloudstream, Aniyomi/Tachiyomi/Mihon, Kotatsu, Sora, LNReader) plus **Stremio** and **Nuvio** addons (`addon_service.dart`).
- `matchmaker/` normalizes titles and caches ID matches in Isar so tracker entries (English/Romaji) map cleanly to provider entries.
- Multi-source discovery/search bounds concurrent in-flight calls and isolates per-source failures so large repo lists stay responsive on mobile.
- Addons support hybrid routing, stream-only external ID resolution, capability-aware configuration sheets, and consent gating.

## Tracking & Sync

- Trackers live in `lib/features/tracking/engine/trackers/`: **AniList**, **MyAnimeList**, **Kitsu**, **Simkl**, **Trakt**, **MangaBaka**, and **Local**.
- `SyncEngine` (`lib/features/tracking/engine/sync_engine.dart`) updates remote trackers once playback passes the completion threshold, retries pending updates on app resume, and avoids overwriting newer remote progress with older local state.
- Supports tracking sessions and bulk completion controls.
- OAuth credentials are stored encrypted via `FlutterSecureStorage`.
- **Trakt & MangaBaka OAuth callback:** hosted directly from `docs/public/oauth/trakt/callback/index.html` (`https://roshancodespace.github.io/ShonenX/oauth/trakt/callback`). Do not delete or move that file.

## Video Player, Stream Proxy, HLS & Downloads

- **Playback:** `media_kit` (`mpv`) for hardware-accelerated decoding, styled `.ass` subtitles, subtitle translation, and in-app PiP.
- **Local Stream Proxy & HLS:** Injects required `Referer`, `Origin`, and `Cookie` headers on both `.m3u8` playlists and child segments, and handles AES-128 key requests that `mpv`'s network stack would otherwise drop.
- **Downloads:** Powered by `packages/byte_me` and persisted in Isar (`DownloadTaskSchema`).

## Networking & DNS over HTTPS (DoH)

- All app HTTP traffic goes through `httpClientProvider`, built on **Rust `rhttp`** so TLS fingerprints match modern browsers instead of Dart's default stack.
- `DohResolver` (`lib/core/network/doh/doh_resolver.dart`) resolves domains over encrypted DNS (Cloudflare / Google / system) to bypass ISP DNS hijacking and filtering.

## Presets & App Shell

- `AppThemePreset` (`lib/shared/models/app_theme_preset.dart`) serializes theme, wallpaper processing, card styles, and `ShellPrefs` (`lib/core/shell/shell_models.dart`).
- `SxThemeCodec` (`lib/shared/models/sxtheme_codec.dart`) packs presets into lossless `.sxtheme` binary bundles (`SXTH` v1 header + gzip JSON + raw embedded wallpaper bytes).
- `PresetRepoNotifier` fetches `index.json` catalogs from `roshancodespace/shonenx-presets` and custom user repositories.

## Manga Page Translation

- `MangaPageTranslationService` (`lib/features/reader/data/translation/`) reads text from a page image and translates it with the vision-capable providers already configured for subtitle translation (Google Gemini or an OpenAI-compatible LLM).
- Results are cached per page and target language under the app documents `manga_translations` directory. `ReaderImageView` overlays the normalized text regions over the page when translation is enabled in reader preferences.

## Comments & Discord RPC

- **Comments:** `lib/features/comments/` via `packages/commentum_client` (Commentum v3).
- **Discord RPC:** `lib/features/discord/` with client-agnostic RPC detection, configurable update policies, and optional Android `discord_social_rpc` + OAuth2 PKCE support.
