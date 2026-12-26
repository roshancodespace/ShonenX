# Local Setup & Build

## Prerequisites

- **Flutter:** `3.50.1` (pinned in `.fvmrc`, channel `stable`). Verify with `flutter doctor`.
- **Rust toolchain:** Required for `rhttp`. Install via `rustup` and ensure `cargo` and `rustc` are on `PATH`.
- **CMake & Ninja** (desktop builds):
  - **Windows:** Visual Studio "Desktop development with C++" workload.
  - **Linux:** `cmake`, `ninja-build`, GTK 3, `libmpv`, and `libwpewebkit` (needed by `flutter_inappwebview_linux` for OAuth logins):

::: code-group

```bash [Ubuntu / Debian]
sudo apt update && sudo apt install -y \
  build-essential cmake ninja-build libgtk-3-dev libmpv-dev libwpewebkit-1.0-dev
```

```bash [Arch Linux]
sudo pacman -Syu --needed \
  base-devel cmake ninja gtk3 mpv wpewebkit
```

```bash [Fedora]
sudo dnf install -y \
  cmake ninja-build gtk3-devel mpv-libs-devel wpewebkit-devel
```

:::

## Build Steps

```bash
# 1. Clone and initialize required package submodules
git clone https://github.com/roshancodespace/ShonenX.git
cd ShonenX
git submodule update --init --depth 1 --jobs 4 \
  packages/anymex_extension_bridge \
  packages/shonenx_extension_runtime \
  packages/flutter_web_auth \
  packages/commentum_client \
  packages/byte_me \
  packages/discord_social_rpc \
  packages/media_kit

# 2. Install Dart/Flutter dependencies
flutter pub get

# 3. Generate translations (Slang) and Isar/Riverpod code when needed
dart run slang
dart scripts/generate_translation_coverage.dart
dart run build_runner build -d

# 4. Run
flutter run -d linux    # or windows / android
```

## Linux Flatpak Bundle

```bash
./flatpak/build-flatpak.sh
```

Requires `flatpak` and `flatpak-builder`. Produces `ShonenX-linux-x86_64.flatpak`.

## Troubleshooting

- **`No pubspec.yaml found for package ...`:** Run the `git submodule update --init` command above.
- **`CMake Error: WPE WebKit not found`:** Install `libwpewebkit-1.0-dev` (Ubuntu) / `wpewebkit` (Arch) / `wpewebkit-devel` (Fedora), delete `build/`, and rebuild.
- **`librhttp.so` missing during `flutter test` on Linux:** Build once (`flutter build linux --debug`), then run:
  ```bash
  LD_LIBRARY_PATH=build/linux/x64/debug/bundle/lib flutter test
  ```
- **`IsarSchemaError` after pulling model changes:** Clear app data (`~/.local/share/shonenx` on Linux, `%APPDATA%\shonenx` on Windows, or App Storage on Android).
