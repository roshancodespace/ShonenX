# Features

A quick guide to the main features built into ShonenX.

## Themes & Presets {#themes-presets}

Open **Settings → Theme** to customize color schemes, AMOLED mode, dynamic colors, gradients, noise overlays, wallpapers (with blur/opacity/saturation), card styles, and navigation bar layout (**App Shell Customizer**).

- **Preset Repositories:** Browse curated presets under **Settings → Theme → Presets → Repos**. The official repo (`roshancodespace/shonenx-presets`) is pre-configured, and you can add any custom GitHub repo or raw `index.json` URL.
- **`.sxtheme` Bundles:** Lossless binary files that package theme settings, shell layout, and an optional embedded wallpaper. Export/import them directly or double-tap a `.sxtheme` file to preview it in-app.
- **Share a preset:** Submit community presets via the [shonenx-presets issue form](https://github.com/roshancodespace/shonenx-presets/issues/new?template=submit_preset.yml).

## Tracking {#tracking}

Open **Settings → Tracking** to connect one or more services:

- **AniList**, **MyAnimeList**, **Kitsu**, **Simkl**, **Trakt**, **MangaBaka**, and **Local**

ShonenX supports multi-tracker progress sync, tracking sessions, and bulk episode completion while guarding against overwriting newer cloud progress. OAuth tokens are stored encrypted via OS keychains (`FlutterSecureStorage`).

## Video Player, Manga Reader & Downloads

- **Player:** Native `mpv` playback via `media_kit` with hardware decoding, styled `.ass` subtitles, subtitle translation settings, gesture customization, and in-app PiP.
- **Reader:** Configurable manga reader modes and controls under **Settings → Reader**. Manga page translation overlays translated text on pages using the configured Gemini or OpenAI-compatible vision provider. Enable it from the reader's translate button or **Settings → Reader**, and configure API keys under **Settings → Player → Subtitle Translation**.
- **Downloads:** Managed by the `byte_me` download engine for offline episodes and chapters.

## Discord Rich Presence

Open **Settings → Discord** to enable optional RPC presence (including optional Android Discord Social SDK + OAuth2 PKCE support) with client-agnostic detection and configurable update policies.

## Comments

Community comments are integrated via `commentum_client` (Commentum v3) on media entries where supported.

## Other Built-In Tools

- **TV Mode:** Remote/D-pad friendly layout under `tv_mode`.
- **Calendar & Notifications:** Airing schedule and release alerts.
- **Backup & Restore:** Export/import local preferences and library data.
- **Security:** Optional app lock via **Settings → Security**.
- **Updates:** In-app release checks under **Settings → Updates**.
