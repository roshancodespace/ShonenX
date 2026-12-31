---
layout: home

hero:
  name: "ShonenX"
  text: "Anime & Manga Client"
  image:
    src: /hero_mockup.jpg
  tagline: "Cross-platform Flutter app with multi-engine extensions, Stremio & Nuvio addons, multi-tracker sync, custom .sxtheme presets, encrypted DoH, and native mpv playback."
  actions:
    - theme: brand
      text: Install
      link: /guide/installation
    - theme: alt
      text: Extensions & Addons
      link: /guide/extensions
    - theme: alt
      text: Developer Docs
      link: /dev/setup

features:
  - title: Extensions & Addons
    details: Run Mangayomi, Cloudstream, Aniyomi, Kotatsu, Sora, LNReader, plus Stremio and Nuvio addons in one app.
    link: /guide/extensions
  - title: Themes & Presets
    details: Customize colors, wallpapers, card styles, and navigation shells—or share lossless .sxtheme bundles.
    link: /guide/features#themes-presets
  - title: Multi-Tracker Sync
    details: Sync progress across AniList, MyAnimeList, Kitsu, Simkl, Trakt, MangaBaka, and local lists.
    link: /guide/features#tracking
  - title: Native Playback & Networking
    details: Hardware-accelerated mpv playback, local HLS stream proxy, byte_me downloads, Rust rhttp, and DoH.
    link: /dev/systems
---

<style>
.VPHero .image-container {
  width: 100% !important;
  max-width: 200px !important;
  height: auto !important;
  max-height: none !important;
  position: relative !important;
  transform: none !important;
  margin: 0 auto;
}

.VPHero .image-bg {
  display: none !important;
}

.VPHero .VPImage {
  position: static !important;
  border-radius: 18px;
  border: 5px solid #1a1a1a;
  box-shadow: 0 20px 40px rgba(0,0,0,0.4), 0 0 0 1px #333;
  width: 100% !important;
  height: auto !important;
  max-height: none !important;
  transform: perspective(1000px) rotateY(-15deg) rotateX(5deg) !important;
  transition: transform 0.4s ease, box-shadow 0.4s ease !important;
  display: block;
}

.VPHero .VPImage:hover {
  transform: perspective(1000px) rotateY(-5deg) rotateX(2deg) !important;
  box-shadow: 0 30px 60px rgba(0,0,0,0.5), 0 0 0 1px #444;
}

@media (max-width: 959px) {
  .VPHero .image {
    margin: -24px auto 32px auto !important;
    order: 1 !important;
  }
  .VPHero .image-container {
    max-width: 140px !important;
    margin: 0 auto !important;
  }
  .VPHero .VPImage {
    transform: none !important;
    border-radius: 12px;
    border-width: 4px;
    margin: 0 auto;
  }
  .VPHero .VPImage:hover {
    transform: none !important;
  }
}

.dark .VPHero .VPImage {
  border-color: #000;
  box-shadow: 0 20px 40px rgba(0,0,0,0.8), 0 0 0 1px #222;
}

.dark .VPHero .VPImage:hover {
  box-shadow: 0 30px 60px rgba(0,0,0,0.9), 0 0 0 1px #333;
}
</style>

## Quick Links

- **Users:** [Installation](/guide/installation) · [Extensions & Addons](/guide/extensions) · [Features Overview](/guide/features)
- **Developers:** [Local Setup](/dev/setup) · [Architecture](/dev/architecture) · [Core Systems](/dev/systems) · [Contributing](/dev/contributing)
