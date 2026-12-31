# Extensions & Addons

ShonenX does not ship built-in media sources. You install community repositories or addons from **Settings → Extensions** (or **Settings → Addons**), or by opening supported deep links.

## Supported Formats

| Type | Ecosystems |
| :--- | :--- |
| **Extensions** | Mangayomi, Cloudstream, Aniyomi / Tachiyomi / Mihon, Kotatsu, Sora, LNReader |
| **Addons** | Stremio, Nuvio |

## Add an Extension Repository

1. Go to **Settings → Extensions → Manage Repos (+)**.
2. Choose the target engine and media type (Anime, Manga, or Novel).
3. Paste the repository URL and save.
4. Browse and install the sources you want.

## Add a Stremio or Nuvio Addon

1. Go to **Settings → Addons**.
2. Paste the addon manifest URL (or tap a `stremio://` / `nuvio://` install link).
3. Review requested capabilities and configure optional settings if the addon exposes a configuration sheet.

> Stream-only addons resolve streams by external ID without providing a separate Home/Discover catalog.

## Supported Deep Links

ShonenX registers deep-link handlers across Android, iOS, macOS, Windows, and Linux for:

- **Extensions & Addons:** `shonenx://`, `aniyomi://`, `tachiyomi://`, `mihon://`, `mangayomi://`, `kotatsu://`, `sora://`, `cloudstream://`, `cloudstreamrepo://`, `lnreader://`, `stremio://`, `nuvio://`
- **Trackers:** `anilist.co`, `myanimelist.net`, `kitsu.io`, `kitsu.app`
- **Theme Bundles:** opening `.sxtheme` files directly imports them into the preset gallery

## Troubleshooting

- **Missing search results:** Try both the English and Romaji title, or search the base title without season labels.
- **Broken or stale source:** Open **Settings → Extensions**, select the repo, and check for updates.
- **Slow or blocked hosts:** Enable **DNS over HTTPS (DoH)** under network/troubleshoot settings.
