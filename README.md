<div align="center">

   <img src="https://raw.githubusercontent.com/roshancodespace/shonenx/main/assets/images/app_icon.png" alt="ShonenX Logo" width="120"/>

# ShonenX

### Read. Watch. Track.

[![Flutter](https://img.shields.io/badge/Flutter-≥3.8.1-02569B?logo=flutter)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-≥3.8.1-0175C2?logo=dart)](https://dart.dev)
[![Version](https://img.shields.io/badge/Version-1.7.5-blue)](https://github.com/roshancodespace/ShonenX/releases)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
[![GitHub stars](https://img.shields.io/github/stars/roshancodespace/ShonenX?style=social)](https://github.com/roshancodespace/ShonenX/stargazers)
[![Discord](https://img.shields.io/discord/1348756894034165800?color=7289da&label=Discord&logo=discord&logoColor=white)](https://discord.gg/uJyXZYSmH4)
[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-FFDD00?logo=buy-me-a-coffee&logoColor=black)](https://www.buymeacoffee.com/roshan.codespace)

**[🌐 Visit the Official Website](https://shonenx.vercel.app)**

Created and maintained by [Roshan Kumar](https://github.com/roshancodespace) with the help of community contributors. ShonenX is an open-source, ad-free, and tracker-free anime and manga client. Tracks progress across AniList, MyAnimeList, and Kitsu.

[Features](#features) • [Screenshots](#screenshots) • [Installation](#installation) • [Privacy Policy](docs/privacy-policy.md) • [Contributing](#contributing) • [Contributors](#contributors)

</div>


> [!CAUTION]
> ### Legal & DMCA Disclaimer
> 
> **01. Service Nature:** ShonenX does not host, upload, or own any of the media you see in the app. It's simply a frontend client—a glorified web browser. We do not have servers hosting anime.
> 
> **02. APIs & Metadata:** The covers, synopses, and schedules are pulled directly from public APIs like AniList, MyAnimeList, and Kitsu. ShonenX merely displays the metadata they provide.
> 
> **03. User Extensions & Content:** Any "extensions" or third-party sources you decide to install are entirely on you. ShonenX doesn't distribute copyrighted material or endorse piracy. Ensure you follow your local laws; we are not your lawyers. If you're a copyright holder looking to DMCA someone, please contact the extension developers or the host of the video files.

> [!NOTE]
> ### Trakt API & Third-Party Attribution
>
> ShonenX integrates with the [Trakt](https://trakt.tv) API (as well as AniList, MyAnimeList, Kitsu, and Simkl) for optional user-authorized watch progress synchronization and list management. **This product uses the Trakt API but is not endorsed or certified by Trakt.**
>
> For details on how ShonenX handles OAuth tokens and user data, please read our [Privacy Policy](docs/privacy-policy.md).


## Supporters

<p align="center">
  <a href="https://www.buymeacoffee.com/roshan.codespace" target="_blank">
    <img src="https://img.shields.io/badge/Support%20Development-Buy%20Me%20a%20Coffee-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black" alt="Buy Me a Coffee"/>
  </a>
</p>

<br/>

<table>
  <tr>
    <td align="center">
        <img src="https://cdn.buymeacoffee.com/uploads/profile_pictures/default/v2/DEBBB9/IZ.png" width="80px;" />
        <br />
        <sub><b>Izan</b></sub>
    </td>
    <td align="center">
        <img src="https://cdn.buymeacoffee.com/uploads/profile_pictures/default/v2/E3CBF4/EK.png" width="80px;" />
        <br />
        <sub><b>EVEE KNOA</b></sub>
    </td>
  </tr>
</table>

---

## Features

- **Parallel Progress Tracking:** Sync watch and read progress across your linked trackers (AniList, MyAnimeList, and Kitsu).
- **Custom Reader & Player:** Low-latency media playback and reading with customizable flow controls and AMOLED dark mode support.
- **Offline Availability:** Volume and episode downloading for offline viewing and reading.
- **External Extensions:** Utilizes the AnymeX Extension Runtime Bridge for Aniyomi and Mangayomi extension support. The client ships bare-bones; all sources are user-managed.
- **Cross-Platform:** Native builds for Android, Windows, and Linux (with experimental macOS and iOS support).

---

## Technology Stack

**Framework**: Flutter ≥3.8.1 | **Language**: Dart ≥3.8.1

<details>
<summary><b>View Key Dependencies</b></summary>

```yaml
dependencies:
  flutter_riverpod: ^3.0.1
  go_router: ^14.7.1
  media_kit: ^1.2.6
  media_kit_video: ^2.0.1
  isar_community: ^3.3.0
  flex_color_scheme: ^8.4.0
```

</details>

---

## Screenshots

<details>
<summary><b>📱 Android Screenshots (Click to expand)</b></summary>

<br/>

<div align="center">
<table>
  <tr>
    <td align="center">
      <img src="screenshots/mobile/home.jpg" width="200" alt="Home"/>
      <br/><b>Home</b>
    </td>
    <td align="center">
      <img src="screenshots/mobile/details.jpg" width="200" alt="Details"/>
      <br/><b>Details</b>
    </td>
    <td align="center">
      <img src="screenshots/mobile/stream.jpg" width="200" alt="Player"/>
      <br/><b>Player</b>
    </td>
    <td align="center">
      <img src="screenshots/mobile/anilist.jpg" width="200" alt="AniList"/>
      <br/><b>AniList</b>
    </td>
  </tr>
</table>
</div>

</details>

<details>
<summary><b>🖥️ Desktop Views (Windows/Linux)</b></summary>

<br/>

<div align="center">
<table>
  <tr>
    <td align="center">
      <img src="screenshots/desktop/home.jpg" width="400" alt="Desktop Home"/>
      <br/><b>Home Screen</b>
    </td>
    <td align="center">
      <img src="screenshots/desktop/details.jpg" width="400" alt="Desktop Details"/>
      <br/><b>Anime Details</b>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="screenshots/desktop/stream.jpg" width="400" alt="Desktop Player"/>
      <br/><b>Video Player</b>
    </td>
    <td align="center">
      <img src="screenshots/desktop/anilist.jpg" width="400" alt="Desktop AniList"/>
      <br/><b>AniList Integration</b>
    </td>
  </tr>
</table>
</div>

</details>

---

## Installation

### 📱 Android
Download the latest `.apk` from the [GitHub Releases](https://github.com/roshancodespace/ShonenX/releases) page.

### 🪟 Windows
Download the `Windows-Portable.zip` or the `.exe` installer from the [Releases](https://github.com/roshancodespace/ShonenX/releases) page.

### 🐧 Linux

#### Option 1: Flatpak (Sandboxed)
Download the `ShonenX-linux-x86_64.flatpak` bundle from the [Releases](https://github.com/roshancodespace/ShonenX/releases) page and install:
```bash
flatpak install --user ShonenX-linux-x86_64.flatpak
```
Run with:
```bash
flatpak run com.roshancodespace.shonenx
```
Flatpak runs ShonenX in a sandbox and uses a shared runtime. The first install may need to download that runtime from Flathub.

#### Option 2: Universal Install Script
The interactive Linux installer downloads packages from GitHub Releases:
```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/roshancodespace/ShonenX/main/install.sh)"
```
**AppImage** is the recommended default. **Flatpak** installs for the current user and requires Flatpak on your system. **ZIP** is a smaller download that uses more of your system's libraries. If the ZIP fails to start, run the installer again and choose AppImage.

On immutable desktops such as Bazzite, Silverblue, and SteamOS, the installer recommends Flatpak when available and keeps AppImage as an alternative. To try the ZIP there, use `--prefer-zip` or `--dev`. NixOS keeps the regular package choices.

Run the installer again and choose the same package format to update. To remove a Flatpak installation, run `flatpak uninstall --user com.roshancodespace.shonenx`.

For custom installs, run `bash install.sh --dev` and choose **Custom Install**. You can use a GitHub release or a local AppImage, Flatpak, or ZIP. To install a local file directly:

```bash
bash install.sh --dev --local-file "/path/to/ShonenX-linux.zip"
```

#### Option 3: AppImage & Portable Zip
Download `ShonenX-linux-x86_64.AppImage` or `ShonenX-linux.zip` directly from [GitHub Releases](https://github.com/roshancodespace/ShonenX/releases).

### macOS & iOS (⚠️ Highly Experimental)
> [!WARNING]
> **macOS and iOS builds are HIGHLY EXPERIMENTAL.**  
> Builds for macOS and iOS might be present in releases or might not be available at all, even if a release is marked stable for other platforms. Expect potential bugs, quirks, and manual sideloading/signing requirements.

### 🛠️ Build from Source
**Prerequisites**: Flutter SDK ≥3.8.1, Git, Rust
- **Linux Dependencies**: Building on Linux requires GTK, `libmpv`, and `libwpewebkit` (Ubuntu/Debian: `sudo apt install libgtk-3-dev libmpv-dev libwpewebkit-1.0-dev`, Arch Linux: `sudo pacman -S gtk3 mpv wpewebkit`). See the [Local Setup Guide](docs/setup/index.md) for details.
```bash
git clone https://github.com/roshancodespace/ShonenX.git
cd ShonenX
flutter pub get
dart run build_runner build -d
flutter run # Select your device/platform
```

---

## Contributing

Contributions are welcome. Before opening a PR, please review the
[Contribution Guidelines](./docs/contributing/index.md).

For significant features, architectural changes, dependency changes, or
structural refactors, please open an issue for discussion before submitting
implementation work.

---

## Contributors

A huge thank you to everyone who has contributed to ShonenX!

<a href="https://github.com/roshancodespace/ShonenX/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=roshancodespace/ShonenX" />
</a>

---

## Author & Support

**Lead Developer & Maintainer**: Roshan Kumar Sharma  
**GitHub**: [@roshancodespace](https://github.com/roshancodespace)  
**Buy Me a Coffee**: [roshan.codespace](https://www.buymeacoffee.com/roshan.codespace)  
**Email**: roshan.codespace@gmail.com  
**Discord**: [Join Community](https://discord.gg/uJyXZYSmH4)  
**License**: GPL-3.0 (See [LICENSE](LICENSE) file)

---

<div align="center">

### ⭐ Star this repo if you find it useful!

**Crafted with ❤️ by [Roshan Kumar](https://github.com/roshancodespace) & [Contributors](https://github.com/roshancodespace/ShonenX/graphs/contributors)**

</div>
