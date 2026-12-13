#!/usr/bin/env bash
set -euo pipefail

DEFAULT_REPO="${SHONENX_REPO:-roshancodespace/ShonenX}"
EXE_NAME="shonenx"
FLATPAK_APP_ID="com.roshancodespace.shonenx"
DEFAULT_ICON_URL="https://raw.githubusercontent.com/roshancodespace/shonenx/main/assets/images/app_icon.png"

# Temporary directory handling with safe cleanup
TMP_DIR=""
cleanup() {
    [ -n "$TMP_DIR" ] && [ -d "$TMP_DIR" ] && rm -rf "$TMP_DIR"
    tput cnorm 2>/dev/null || true
}
trap cleanup EXIT
trap 'cleanup; echo -e "\n\033[31m[!] Operation aborted.\033[0m"; exit 130' INT TERM

IS_TERMUX=false
IS_IMMUTABLE=false
IS_NIXOS=false
SUDO="sudo"

if [ -n "${TERMUX_VERSION:-}" ]; then
    IS_TERMUX=true
    SUDO=""
    BIN_DIR="$PREFIX/bin"
    DESKTOP_DIR=""
    ICON_DIR=""
    DEFAULT_INSTALL_DIR="$HOME/.local/share/ShonenX"
    CACHE_DIR="$HOME/.config/ShonenX"
    DOCS_DIR="$HOME/storage/shared/Documents"
    [ ! -d "$DOCS_DIR" ] && DOCS_DIR="$HOME/Documents"
else
    command -v sudo >/dev/null 2>&1 || SUDO=""
    BIN_DIR="${XDG_BIN_HOME:-$HOME/.local/bin}"
    DESKTOP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
    ICON_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor/512x512/apps"

    # Prioritize existing directories to maintain case compatibility (ShonenX vs shonenx)
    if [ -d "${XDG_DATA_HOME:-$HOME/.local/share}/ShonenX" ]; then
        DEFAULT_INSTALL_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/ShonenX"
    elif [ -d "${XDG_DATA_HOME:-$HOME/.local/share}/shonenx" ]; then
        DEFAULT_INSTALL_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/shonenx"
    else
        DEFAULT_INSTALL_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/ShonenX"
    fi

    if [ -d "${XDG_CONFIG_HOME:-$HOME/.config}/ShonenX" ]; then
        CACHE_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/ShonenX"
    elif [ -d "${XDG_CONFIG_HOME:-$HOME/.config}/shonenx" ]; then
        CACHE_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/shonenx"
    else
        CACHE_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/ShonenX"
    fi

    DOCS_DIR="$(command -v xdg-user-dir >/dev/null 2>&1 && xdg-user-dir DOCUMENTS 2>/dev/null || echo "$HOME/Documents")"
fi

detect_immutable_os() {
    # 1. OSTree-based systems (Fedora Silverblue, Kinoite, Bazzite, Bluefin, Aurora, CoreOS)
    if [ -f /run/ostree-booted ] || [ -d /sysroot/ostree ] || command -v rpm-ostree >/dev/null 2>&1; then
        return 0
    fi

    # 2. SteamOS (Steam Deck)
    if [ -f /etc/steamos-release ] || command -v steamos-readonly >/dev/null 2>&1; then
        return 0
    fi

    # 3. Known immutable/atomic OS identifiers in /etc/os-release
    if [ -f /etc/os-release ]; then
        if grep -qiE "^(ID|ID_LIKE|VARIANT_ID)=.*(bazzite|silverblue|kinoite|sericea|onyx|steamos|microos|vanilla|blendos|chimeraos|carbon)" /etc/os-release 2>/dev/null; then
            return 0
        fi
    fi

    # 4. Kernel mount options check: is /usr or / truly mounted read-only (ro)?
    # (Do NOT check '[ ! -w /usr ]' because non-root users never have write access to /usr)
    if [ -f /proc/mounts ]; then
        local usr_opts
        usr_opts="$(awk '$2 == "/usr" {print $4}' /proc/mounts 2>/dev/null | tail -n 1)"
        if [ -z "$usr_opts" ]; then
            usr_opts="$(awk '$2 == "/" {print $4}' /proc/mounts 2>/dev/null | tail -n 1)"
        fi
        if [[ ",$usr_opts," == *",ro,"* ]]; then
            return 0
        fi
    fi

    return 1
}

if detect_immutable_os; then
    IS_IMMUTABLE=true
fi
if grep -qiE "^ID=['\"]?nixos['\"]?$" /etc/os-release 2>/dev/null; then
    IS_NIXOS=true
fi

# Locate existing cache file across potential case variations and locations
CACHE_FILE="$CACHE_DIR/installer.cache"
if [ ! -f "$CACHE_FILE" ]; then
    local_candidates=(
        "${XDG_CONFIG_HOME:-$HOME/.config}/ShonenX/installer.cache"
        "${XDG_CONFIG_HOME:-$HOME/.config}/shonenx/installer.cache"
        "$DEFAULT_INSTALL_DIR/installer.cache"
        "$DEFAULT_INSTALL_DIR/.installer.cache"
        "${XDG_DATA_HOME:-$HOME/.local/share}/ShonenX/installer.cache"
        "${XDG_DATA_HOME:-$HOME/.local/share}/shonenx/installer.cache"
    )
    if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
        sudo_home="$(getent passwd "$SUDO_USER" 2>/dev/null | cut -d: -f6 || true)"
        [ -z "$sudo_home" ] && sudo_home="/home/$SUDO_USER"
        local_candidates+=(
            "$sudo_home/.config/ShonenX/installer.cache"
            "$sudo_home/.config/shonenx/installer.cache"
            "$sudo_home/.local/share/ShonenX/installer.cache"
            "$sudo_home/.local/share/shonenx/installer.cache"
        )
    fi
    for candidate in "${local_candidates[@]}"; do
        if [ -f "$candidate" ]; then
            CACHE_FILE="$candidate"
            break
        fi
    done
fi

REPO="$DEFAULT_REPO"
ICON_INPUT="$DEFAULT_ICON_URL"
INSTALL_DIR="$DEFAULT_INSTALL_DIR"
SELECTED_TAG="latest"
CLI_MODE=false
ACTION=""
DRY_RUN=false
UNINSTALL_MODE="purge"
SKIP_DEPS=false

# Source cached values if available
if [ -f "$CACHE_FILE" ]; then
    # shellcheck disable=SC1090
    source "$CACHE_FILE" 2>/dev/null || true
fi

# These options apply to the current invocation only.
PREFERRED_FORMAT=""
DEV_MODE=false
LOCAL_FILE=""
CUSTOM_OPTIONS=false

# Explicit environment override takes precedence over cache
[ -n "${SHONENX_REPO:-}" ] && REPO="$SHONENX_REPO"

log()  { echo -e "\033[36m[*]\033[0m $1"; }
ok()   { echo -e "\033[32m[+]\033[0m $1"; }
err()  { echo -e "\033[31m[!]\033[0m $1"; }
warn() { echo -e "\033[33m[!]\033[0m $1"; }

detect_system_arch() {
    local raw_arch
    raw_arch="$(uname -m 2>/dev/null || echo "unknown")"
    case "$raw_arch" in
        x86_64|amd64)
            SYSTEM_ARCH="x86_64"
            ALT_ARCH="amd64"
            ;;
        aarch64|arm64)
            SYSTEM_ARCH="aarch64"
            ALT_ARCH="arm64"
            ;;
        armv7l|armv7|armhf)
            SYSTEM_ARCH="armv7"
            ALT_ARCH="armhf"
            ;;
        *)
            SYSTEM_ARCH="$raw_arch"
            ALT_ARCH=""
            ;;
    esac
}

save_cache() {
    mkdir -p "$CACHE_DIR" 2>/dev/null || true
    {
        printf 'REPO=%q\n' "$REPO"
        printf 'ICON_INPUT=%q\n' "$ICON_INPUT"
        printf 'INSTALL_DIR=%q\n' "$INSTALL_DIR"
    } > "$CACHE_FILE" 2>/dev/null || true
    # Sync with both casing directories if they exist
    if [ -d "${XDG_CONFIG_HOME:-$HOME/.config}/ShonenX" ] && [ "$CACHE_FILE" != "${XDG_CONFIG_HOME:-$HOME/.config}/ShonenX/installer.cache" ]; then
        cp "$CACHE_FILE" "${XDG_CONFIG_HOME:-$HOME/.config}/ShonenX/installer.cache" 2>/dev/null || true
    fi
    if [ -d "${XDG_CONFIG_HOME:-$HOME/.config}/shonenx" ] && [ "$CACHE_FILE" != "${XDG_CONFIG_HOME:-$HOME/.config}/shonenx/installer.cache" ]; then
        cp "$CACHE_FILE" "${XDG_CONFIG_HOME:-$HOME/.config}/shonenx/installer.cache" 2>/dev/null || true
    fi
    if [ -d "$INSTALL_DIR" ]; then
        cp "$CACHE_FILE" "$INSTALL_DIR/installer.cache" 2>/dev/null || true
    fi
    if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
        local sudo_home
        sudo_home="$(getent passwd "$SUDO_USER" 2>/dev/null | cut -d: -f6 || true)"
        [ -z "$sudo_home" ] && sudo_home="/home/$SUDO_USER"
        if [ -d "$sudo_home/.config/ShonenX" ]; then
            cp "$CACHE_FILE" "$sudo_home/.config/ShonenX/installer.cache" 2>/dev/null || true
        fi
        if [ -d "$sudo_home/.config/shonenx" ]; then
            cp "$CACHE_FILE" "$sudo_home/.config/shonenx/installer.cache" 2>/dev/null || true
        fi
    fi
    return 0
}

has_library() {
    local lib_pattern="$1"
    
    # 1. Check ldconfig using standard and sbin paths
    local ldc=""
    for bin in "ldconfig" "/sbin/ldconfig" "/usr/sbin/ldconfig" "/usr/bin/ldconfig"; do
        if command -v "$bin" >/dev/null 2>&1; then
            ldc="$bin"
            break
        elif [ -x "$bin" ]; then
            ldc="$bin"
            break
        fi
    done
    if [ -n "$ldc" ]; then
        # Do NOT use grep -q here: under set -o pipefail, grep -q closing its pipe early
        # causes ldconfig to receive SIGPIPE (code 141), failing the pipeline.
        if "$ldc" -p 2>/dev/null | grep -iE "$lib_pattern" >/dev/null 2>&1; then
            return 0
        fi
    fi

    # 2. Check standard dynamic library paths
    for dir in /usr/lib /usr/lib64 /usr/local/lib /lib /lib64 /usr/lib/*-linux-gnu /usr/lib64/*-linux-gnu; do
        [ -d "$dir" ] || continue
        IFS='|' read -ra patterns <<< "$lib_pattern"
        for pat in "${patterns[@]}"; do
            if compgen -G "$dir/*$pat*" >/dev/null 2>&1; then
                return 0
            fi
        done
    done

    # 3. Check pkg-config
    if command -v pkg-config >/dev/null 2>&1; then
        IFS='|' read -ra patterns <<< "$lib_pattern"
        for pat in "${patterns[@]}"; do
            if pkg-config --exists "$pat" 2>/dev/null; then
                return 0
            fi
        done
    fi

    return 1
}

declare -A PROCESSED_PATHS=()

remove_path() {
    local target="$1"
    local desc="${2:-}"
    [ -z "$target" ] && return 0
    [ -n "${PROCESSED_PATHS["$target"]:-}" ] && return 0
    PROCESSED_PATHS["$target"]=1

    if [ -e "$target" ] || [ -L "$target" ]; then
        if [ "$DRY_RUN" = true ]; then
            log "[dry-run] would remove: $target ${desc:+($desc)}"
        else
            rm -rf "$target"
            ok "removed: $target ${desc:+($desc)}"
        fi
    fi
}

remove_glob() {
    local pattern="$1"
    local desc="${2:-}"
    # shellcheck disable=SC2086
    for item in $pattern; do
        if [ -e "$item" ] || [ -L "$item" ]; then
            if [ "$DRY_RUN" = true ]; then
                log "[dry-run] would remove: $item ${desc:+($desc)}"
            else
                rm -rf "$item"
                ok "removed: $item ${desc:+($desc)}"
            fi
        fi
    done
}

fetch_and_select_tag() {
    clear
    log "fetching recent versions from GitHub..."
    local api_url="https://api.github.com/repos/$REPO/releases?per_page=10"
    
    local tags
    tags=$(curl -s "$api_url" | grep '"tag_name":' | sed -E 's/.*"([^"]+)".*/\1/' || true)
    
    if [ -z "$tags" ]; then
        warn "could not fetch versions (network or API limit). defaulting to latest."
        SELECTED_TAG="latest"
        sleep 2
        return
    fi

    echo -e "\n\033[35m--- Select Version ---\033[0m\n"
    
    local tag_array=("latest")
    while read -r line; do
        [ -n "$line" ] && tag_array+=("$line")
    done <<< "$tags"

    for i in "${!tag_array[@]}"; do
        if [ "$i" -eq 0 ]; then
            echo "  [$i] ${tag_array[$i]} (auto-detect newest)"
        else
            echo "  [$i] ${tag_array[$i]}"
        fi
    done
    echo ""
    
    tput cnorm 2>/dev/null || true
    read -rp "  Select a number [0]: " v_idx
    tput civis 2>/dev/null || true

    if [[ "$v_idx" =~ ^[0-9]+$ ]] && [ "$v_idx" -lt "${#tag_array[@]}" ]; then
        SELECTED_TAG="${tag_array[$v_idx]}"
    else
        SELECTED_TAG="latest"
    fi
    
    ok "selected version: $SELECTED_TAG\n"
    sleep 1
}

check_dependencies() {
    if [ "$SKIP_DEPS" = true ]; then
        return 0
    fi

    log "checking system dependencies..."
    
    local missing_mpv=0
    local missing_secret=0
    local missing_webkit=0
    local missing_ffmpeg=0

    if ! $IS_TERMUX; then
        if ! has_library "libmpv" && ! command -v mpv >/dev/null 2>&1; then
            missing_mpv=1
        fi
        if ! has_library "libsecret"; then
            missing_secret=1
        fi
        if ! has_library "webkit2gtk|webkitgtk"; then
            missing_webkit=1
        fi
    else
        command -v mpv >/dev/null 2>&1 || missing_mpv=1
    fi

    command -v ffmpeg >/dev/null 2>&1 || missing_ffmpeg=1

    local total_missing=$((missing_mpv + missing_secret + missing_webkit + missing_ffmpeg))

    if [ "$total_missing" -eq 0 ]; then
        ok "all recommended system dependencies found."
        return 0
    fi

    # On immutable / atomic systems, NEVER attempt to invoke package managers modifying the host OS.
    if [ "$IS_IMMUTABLE" = true ]; then
        log "detected immutable/atomic OS (OSTree/Bazzite/SteamOS/Silverblue)."
        log "skipping host package-manager modifications. System libraries are managed by the OS image."
        if [ "$missing_mpv" -eq 1 ]; then
            warn "Note: libmpv not found in ldconfig. If media playback has issues, ensure mpv is in your base image."
        fi
        if [ "$missing_ffmpeg" -eq 1 ]; then
            warn "Note: ffmpeg not found. ShonenX will use raw segment stitching for TS downloads."
        fi
        return 0
    fi

    # Non-interactive environment without sudo credentials: skip
    if ! $IS_TERMUX && [ ! -t 0 ]; then
        if [ -n "$SUDO" ] && ! sudo -n true 2>/dev/null; then
            log "non-interactive environment: skipping sudo dependency checks."
            return 0
        fi
    fi

    warn "missing some recommended dependencies (mpv/libsecret/webkit/ffmpeg)."
    if [ "$missing_ffmpeg" -eq 1 ]; then
        log "Note: ShonenX defaults to FFmpeg for safely remuxing downloaded TS segments."
        log "If skipped, it will fallback to a raw, unsafe stitching method."
    fi
    
    tput cnorm 2>/dev/null || true 
    echo ""

    local failed=0
    if $IS_TERMUX && command -v pkg >/dev/null 2>&1; then
        pkg install -y mpv ffmpeg || failed=1
    elif command -v apt-get >/dev/null 2>&1; then
        $SUDO apt-get update -qq || true
        $SUDO apt-get install -y libmpv-dev mpv libsecret-1-0 libwebkit2gtk-4.1-0 ffmpeg || failed=1
    elif command -v pacman >/dev/null 2>&1; then
        $SUDO pacman -S --needed --noconfirm mpv libsecret webkit2gtk-4.1 ffmpeg || failed=1
    elif command -v dnf >/dev/null 2>&1; then
        $SUDO dnf install -y mpv-libs mpv libsecret webkit2gtk4.1 ffmpeg || failed=1
    elif command -v zypper >/dev/null 2>&1; then
        $SUDO zypper install -y libmpv1 mpv libsecret-1-0 libwebkit2gtk-4_1-0 ffmpeg || failed=1
    else
        failed=1
    fi

    echo ""
    tput civis 2>/dev/null || true 

    if [ "$failed" -eq 1 ]; then
        warn "Package manager installation was skipped or encountered an issue."
        warn "Continuing user-space installation. ShonenX may still run fine."
        sleep 1
    else
        ok "dependencies installed."
    fi
    
    return 0
}

setup_path() {
    $IS_TERMUX && return 0
    if [[ ":$PATH:" == *":$BIN_DIR:"* ]]; then
        ok "$BIN_DIR is already in your PATH."
        return 0
    fi

    warn "$BIN_DIR is NOT currently in your PATH."
    log "adding $BIN_DIR to shell configuration files..."

    local added=false
    if [ -f "$HOME/.bashrc" ] && ! grep -qF "$BIN_DIR" "$HOME/.bashrc"; then
        echo -e "\nexport PATH=\"\$PATH:$BIN_DIR\"" >> "$HOME/.bashrc" && added=true || true
    fi
    if [ -f "$HOME/.zshrc" ] && ! grep -qF "$BIN_DIR" "$HOME/.zshrc"; then
        echo -e "\nexport PATH=\"\$PATH:$BIN_DIR\"" >> "$HOME/.zshrc" && added=true || true
    fi
    if [ -d "$HOME/.config/fish" ]; then
        touch "$HOME/.config/fish/config.fish" 2>/dev/null || true
        if ! grep -qF "$BIN_DIR" "$HOME/.config/fish/config.fish"; then
            echo -e "\nfish_add_path $BIN_DIR" >> "$HOME/.config/fish/config.fish" && added=true || true
        fi
    fi

    echo ""
    log "To run '$EXE_NAME' from your current terminal immediately, run:"
    echo -e "    \033[32mexport PATH=\"\$PATH:$BIN_DIR\"\033[0m"
    if [ "$added" = true ]; then
        log "Or restart your terminal session for PATH changes to take effect."
    fi
    echo ""
    return 0
}

find_release_assets() {
    local json="$1"
    APPIMAGE_URL=""
    ZIP_URL=""
    FLATPAK_URL=""

    local all_urls
    all_urls=$(echo "$json" | grep -o '"browser_download_url": "[^"]*' | sed 's/"browser_download_url": "//' || true)

    # 1. Search for AppImage matching arch
    while read -r url; do
        [ -z "$url" ] && continue
        local fname="${url##*/}"
        if [[ "$fname" =~ \.[Aa][Pp][Pp][Ii][Mm][Aa][Gg][Ee]$ ]]; then
            if [[ "$fname" == *"$SYSTEM_ARCH"* ]] || ([ -n "$ALT_ARCH" ] && [[ "$fname" == *"$ALT_ARCH"* ]]); then
                APPIMAGE_URL="$url"
                break
            elif [[ "$SYSTEM_ARCH" == "x86_64" ]] && [[ "$fname" =~ [Ll]inux.*\.AppImage$ ]] && ! [[ "$fname" =~ (arm|aarch|x86_32|i686) ]]; then
                APPIMAGE_URL="$url"
                break
            fi
        fi
    done <<< "$all_urls"

    # 2. Search for Linux ZIP matching arch
    while read -r url; do
        [ -z "$url" ] && continue
        local fname="${url##*/}"
        if [[ "$fname" =~ \.[Zz][Ii][Pp]$ ]] && [[ "$fname" =~ [Ll]inux|[Ll]INUX ]]; then
            if [[ "$fname" == *"$SYSTEM_ARCH"* ]] || ([ -n "$ALT_ARCH" ] && [[ "$fname" == *"$ALT_ARCH"* ]]); then
                ZIP_URL="$url"
                break
            elif [[ "$SYSTEM_ARCH" == "x86_64" ]] && ! [[ "$fname" =~ (arm|aarch|x86_32|i686) ]]; then
                ZIP_URL="$url"
                break
            fi
        fi
    done <<< "$all_urls"

    # 3. Search for a Flatpak bundle matching the host architecture
    while read -r url; do
        local bundle_name="${url##*/}"
        bundle_name="${bundle_name,,}"
        if [[ "$bundle_name" == *.flatpak ]] &&
            [[ "$bundle_name" == *"$SYSTEM_ARCH"* || ( -n "$ALT_ARCH" && "$bundle_name" == *"$ALT_ARCH"* ) ]]; then
            FLATPAK_URL="$url"
            break
        fi
    done <<< "$all_urls"
}

check_fuse_capability() {
    local appimage="$1"

    # Attempt to query the AppImage version / help
    local output
    output=$("$appimage" --appimage-version 2>&1 || true)
    
    if echo "$output" | grep -qiE "libfuse\.so\.2|require FUSE|cannot mount"; then
        return 1
    fi

    # Also test /dev/fuse accessibility if present
    if [ ! -r /dev/fuse ] || [ ! -w /dev/fuse ]; then
        return 1
    fi

    return 0
}

choose_release_format() {
    local choice prompt_fd=0 default_choice="" result=1 i
    local formats=(appimage flatpak zip)
    local labels=("AppImage · Recommended" "Flatpak · Sandboxed" "ZIP · Smaller download")
    local notes=(
        "Best compatibility across distributions."
        "Uses a shared runtime. The first install may download it."
        "Uses system libraries. If it fails to start, try AppImage."
    )
    local unavailable=("" "" "")
    local preference_order=(0 1 2)
    [ -n "$APPIMAGE_URL" ] || unavailable[0]="no AppImage for this release"
    if [ -z "$FLATPAK_URL" ]; then
        unavailable[1]="no Flatpak for this release"
    elif ! command -v flatpak >/dev/null 2>&1; then
        unavailable[1]="Flatpak is not installed"
    fi
    [ -n "$ZIP_URL" ] || unavailable[2]="no ZIP for this release"

    if [ "$IS_IMMUTABLE" = true ] && [ "$IS_NIXOS" = false ]; then
        if [ -z "${unavailable[1]}" ]; then
            preference_order=(1 0 2)
            labels[0]="AppImage · Standalone"
            labels[1]="Flatpak · Recommended"
        fi
        if [ -z "${unavailable[2]}" ] && [ "$DEV_MODE" = false ] && [ "$PREFERRED_FORMAT" != zip ]; then
            unavailable[2]="system libraries may be missing; opt in with --prefer-zip or --dev"
        fi
    fi

    for i in "${preference_order[@]}"; do
        if [ -z "${unavailable[$i]}" ]; then
            if [ -z "$default_choice" ]; then
                default_choice=$((i + 1))
                CHOSEN_FORMAT="${formats[$i]}"
            fi
            if [ "$PREFERRED_FORMAT" = "${formats[$i]}" ]; then
                CHOSEN_FORMAT="${formats[$i]}"
                return 0
            fi
        fi
    done
    if [ "$PREFERRED_FORMAT" = flatpak ]; then
        err "Flatpak unavailable: ${unavailable[1]}."
        return 1
    fi
    if [ -z "$default_choice" ]; then
        err "no usable Linux package for $SYSTEM_ARCH."
        printf '  AppImage: %s\n  Flatpak: %s\n  ZIP: %s\n' "${unavailable[@]}"
        return 1
    fi
    [ -z "$PREFERRED_FORMAT" ] || return 0

    if [ ! -t 0 ] && ! { exec {prompt_fd}</dev/tty; } 2>/dev/null; then
        return 0
    fi

    printf '\n\033[35m\033[1m  Choose a ShonenX package\033[0m\n\n'
    for i in "${!formats[@]}"; do
        if [ -n "${unavailable[$i]}" ]; then
            printf '  \033[90m[%s] %s — %s\033[0m\n\n' "$((i + 1))" "${labels[$i]}" "${unavailable[$i]}"
        else
            printf '  \033[1m[%s] %s\033[0m\n      %s\n\n' "$((i + 1))" "${labels[$i]}" "${notes[$i]}"
        fi
    done
    while read -ru "$prompt_fd" -p "  Package [$default_choice]: " choice; do
        choice="${choice:-$default_choice}"
        if [[ "$choice" =~ ^[1-3]$ ]] && [ -z "${unavailable[choice - 1]}" ]; then
            CHOSEN_FORMAT="${formats[choice - 1]}"
            result=0
            break
        fi
        warn "Choose an available package."
    done
    [ "$prompt_fd" -eq 0 ] || exec {prompt_fd}<&-
    return "$result"
}

install_flatpak_bundle() {
    local artifact="$1"
    if [ -z "$LOCAL_FILE" ]; then
        log "setting up Flathub for Flatpak runtimes..."
        flatpak remote-add --user --if-not-exists flathub \
            https://dl.flathub.org/repo/flathub.flatpakrepo || return 1
    fi
    if ! flatpak install --user --bundle --or-update --assumeyes "$artifact"; then
        err "Flatpak installation failed. If a runtime is missing, enable Flathub for your user and retry."
        return 1
    fi
    ok "Flatpak installed. Run 'flatpak run $FLATPAK_APP_ID' to start ShonenX."
}

core_install() {
    $CLI_MODE || clear
    detect_system_arch

    case "$SYSTEM_ARCH" in
        x86_64|aarch64) ;;
        *)
            err "unsupported architecture: $SYSTEM_ARCH. ShonenX Linux builds support x86_64 and aarch64."
            return 1
            ;;
    esac

    local version="local build" source_url="" artifact bundle_dir entry
    local CHOSEN_FORMAT
    if [ -n "$LOCAL_FILE" ]; then
        LOCAL_FILE="${LOCAL_FILE/#\~/$HOME}"
        if [ ! -f "$LOCAL_FILE" ] || [ ! -r "$LOCAL_FILE" ]; then
            err "cannot read local file: $LOCAL_FILE"
            return 1
        fi
        case "${LOCAL_FILE,,}" in
            *.appimage) CHOSEN_FORMAT="appimage" ;;
            *.flatpak) CHOSEN_FORMAT="flatpak" ;;
            *.zip) CHOSEN_FORMAT="zip" ;;
            *) err "choose a local .AppImage, .flatpak, or .zip file."; return 1 ;;
        esac
    else
        log "fetching release info for $REPO ($SYSTEM_ARCH)..."
        local release_json=""
        if [ "$SELECTED_TAG" != "latest" ]; then
            release_json=$(curl -sL "https://api.github.com/repos/$REPO/releases/tags/$SELECTED_TAG")
        else
            release_json=$(curl -sL "https://api.github.com/repos/$REPO/releases/latest")
            if echo "$release_json" | grep -q '"message": "Not Found"'; then
                local fallback_json
                fallback_json=$(curl -sL "https://api.github.com/repos/$REPO/releases?per_page=1")
                if echo "$fallback_json" | grep -q '"tag_name":'; then
                    release_json="$fallback_json"
                fi
            fi
        fi

        if echo "$release_json" | grep -q '"message": "Not Found"'; then
            err "repo or release not found: $REPO ($SELECTED_TAG)"
            return 1
        fi

        version=$(echo "$release_json" | grep -o '"tag_name": "[^"]*' | sed 's/"tag_name": "//' | head -n 1)

        find_release_assets "$release_json"

        if [ -z "$APPIMAGE_URL" ] && [ -z "$ZIP_URL" ] && [ -z "$FLATPAK_URL" ]; then
            err "no compatible Linux artifact found for architecture '$SYSTEM_ARCH' in release $version."
            return 1
        fi
        choose_release_format || return 1
        case "$CHOSEN_FORMAT" in
            appimage) source_url="$APPIMAGE_URL" ;;
            flatpak) source_url="$FLATPAK_URL" ;;
            zip) source_url="$ZIP_URL" ;;
        esac
        [ "$CHOSEN_FORMAT" = flatpak ] || check_dependencies || return 1
    fi
    if [ "$CHOSEN_FORMAT" = flatpak ] && ! command -v flatpak >/dev/null 2>&1; then
        err "install Flatpak first or choose AppImage or ZIP."
        return 1
    fi

    TMP_DIR="$(mktemp -d -t shonenx-install.XXXXXX)" || return 1
    artifact="$TMP_DIR/shonenx.$CHOSEN_FORMAT"
    if [ -n "$LOCAL_FILE" ]; then
        cp -- "$LOCAL_FILE" "$artifact" || return 1
        log "installing from $LOCAL_FILE"
    else
        log "downloading $CHOSEN_FORMAT ($version, $SYSTEM_ARCH)..."
        curl -f#L "$source_url" -o "$artifact" || return 1
    fi
    if [ ! -s "$artifact" ]; then
        err "the installation file is empty."
        return 1
    fi

    if [ "$CHOSEN_FORMAT" = flatpak ]; then
        install_flatpak_bundle "$artifact"
        return $?
    elif [ "$CHOSEN_FORMAT" = appimage ]; then
        bundle_dir="$TMP_DIR/bundle"
        entry="shonenx.AppImage"
        mkdir "$bundle_dir" || return 1
        mv -- "$artifact" "$bundle_dir/$entry" || return 1
        chmod +x "$bundle_dir/$entry" || return 1
        if ! check_fuse_capability "$bundle_dir/$entry"; then
            log "FUSE is unavailable. Extracting the AppImage so it can run without FUSE..."
            if ! (cd "$TMP_DIR" && "$bundle_dir/$entry" --appimage-extract >/dev/null); then
                err "could not extract the AppImage. Install FUSE or try the ZIP."
                return 1
            fi
            bundle_dir="$TMP_DIR/squashfs-root"
            entry="AppRun"
        fi
    else
        if ! command -v unzip >/dev/null 2>&1; then
            err "unzip is required to install a ZIP. Install unzip or choose the AppImage."
            return 1
        fi
        local extract_dir="$TMP_DIR/extracted" exe_candidate
        if ! unzip -q "$artifact" -d "$extract_dir"; then
            err "could not extract the ZIP archive."
            return 1
        fi
        exe_candidate=$(find "$extract_dir" -maxdepth 3 -type f \
            \( -name "$EXE_NAME" -o -name "ShonenX" \) -print -quit)
        if [ -z "$exe_candidate" ]; then
            err "could not locate '$EXE_NAME' inside the ZIP archive."
            return 1
        fi
        bundle_dir="$(dirname "$exe_candidate")"
        entry="$(basename "$exe_candidate")"
        warn "If the ZIP fails to start, rerun the installer and choose the AppImage."
    fi

    if [ ! -f "$bundle_dir/$entry" ] || ! chmod +x "$bundle_dir/$entry"; then
        err "the bundle did not contain a usable $entry."
        return 1
    fi

    INSTALL_DIR="${INSTALL_DIR/#\~/$HOME}"
    if [ -z "$INSTALL_DIR" ]; then
        err "the installation directory cannot be empty."
        return 1
    fi
    mkdir -p -- "$INSTALL_DIR" || return 1
    INSTALL_DIR="$(cd -- "$INSTALL_DIR" && pwd -P)" || return 1
    if [ -n "$(find "$INSTALL_DIR" -mindepth 1 -maxdepth 1 -print -quit)" ] &&
        [ ! -f "$INSTALL_DIR/.shonenx-install" ] &&
        [ ! -f "$INSTALL_DIR/installer.cache" ] &&
        [ ! -f "$INSTALL_DIR/.installer.cache" ]; then
        err "choose an empty installation directory or an existing ShonenX installer directory: $INSTALL_DIR"
        return 1
    fi
    rm -rf -- "$INSTALL_DIR"/* || return 1
    cp -a -- "$bundle_dir/." "$INSTALL_DIR/" || return 1
    touch "$INSTALL_DIR/.shonenx-install" || return 1
    local installed_target_bin="$INSTALL_DIR/$entry"

    # Create launcher script in ~/.local/bin
    mkdir -p "$BIN_DIR" || return 1
    local launcher_target
    printf -v launcher_target '%q' "$installed_target_bin"
    cat > "$BIN_DIR/$EXE_NAME" <<EOF || return 1
#!/usr/bin/env bash
# ShonenX launcher
# Workaround for WebKitGTK DMA-BUF issue with NVIDIA/Wayland
export WEBKIT_DISABLE_DMABUF_RENDERER="\${WEBKIT_DISABLE_DMABUF_RENDERER:-1}"
exec $launcher_target "\$@"
EOF
    chmod +x "$BIN_DIR/$EXE_NAME" || return 1
    ok "configured launcher at $BIN_DIR/$EXE_NAME"

    # Desktop shortcut & icon integration
    if [ -n "$DESKTOP_DIR" ]; then
        log "setting up desktop launcher and icon..."
        mkdir -p "$ICON_DIR" "$DESKTOP_DIR"

        # Attempt to locate icon from the installed files first
        local local_icon
        local_icon=$(find "$INSTALL_DIR" -type f \( -name "shonenx.png" -o -name "app_icon.png" -o -name "application_icon.png" \) 2>/dev/null | head -n 1)

        if [ -n "$local_icon" ] && [ -f "$local_icon" ]; then
            cp -f "$local_icon" "$ICON_DIR/shonenx.png"
        elif [[ "$ICON_INPUT" =~ ^https?:// ]]; then
            if [ -z "$LOCAL_FILE" ]; then
                curl -sL "$ICON_INPUT" -o "$ICON_DIR/shonenx.png" 2>/dev/null || true
            fi
        else
            cp -f "${ICON_INPUT/#\~/$HOME}" "$ICON_DIR/shonenx.png" 2>/dev/null || true
        fi

        cat > "$DESKTOP_DIR/shonenx.desktop" <<EOF
[Desktop Entry]
Version=1.0
Name=ShonenX
Comment=Minimal yet feature-rich Anime/Manga Client
Exec="$BIN_DIR/$EXE_NAME" %u
Icon=$ICON_DIR/shonenx.png
Terminal=false
Type=Application
Categories=Network;AudioVideo;Player;Entertainment;
MimeType=x-scheme-handler/aniyomi;x-scheme-handler/tachiyomi;x-scheme-handler/mangayomi;x-scheme-handler/cloudstream;x-scheme-handler/cloudstreamrepo;x-scheme-handler/kotatsu;x-scheme-handler/sora;x-scheme-handler/shonenx;x-scheme-handler/mihon;
StartupWMClass=shonenx
EOF
        chmod 644 "$DESKTOP_DIR/shonenx.desktop"

        if command -v update-desktop-database >/dev/null 2>&1; then
            update-desktop-database "$DESKTOP_DIR" 2>/dev/null || true
        fi

        if command -v xdg-mime >/dev/null 2>&1; then
            for scheme in aniyomi tachiyomi mangayomi cloudstream cloudstreamrepo kotatsu sora shonenx mihon; do
                xdg-mime default shonenx.desktop "x-scheme-handler/$scheme" 2>/dev/null || true
            done
        fi
        ok "created desktop entry at $DESKTOP_DIR/shonenx.desktop"
    fi

    setup_path
    save_cache
    ok "installation complete! run '$EXE_NAME' to start ShonenX."
}

core_uninstall() {
    $CLI_MODE || clear
    
    if [ "$DRY_RUN" = true ]; then
        warn "=== DRY RUN MODE: No files will be deleted ==="
    fi

    log "stopping any running ShonenX processes..."
    if pgrep -x "$EXE_NAME" >/dev/null 2>&1; then
        if [ "$DRY_RUN" = true ]; then
            log "[dry-run] would terminate running ShonenX processes"
        else
            pkill -x "$EXE_NAME" 2>/dev/null || true
            sleep 1
            ok "terminated running ShonenX processes."
        fi
    fi

    log "uninstall mode: $UNINSTALL_MODE"
    log "removing ShonenX binaries and shortcuts..."

    remove_path "$INSTALL_DIR" "installation directory"
    remove_path "${XDG_DATA_HOME:-$HOME/.local/share}/ShonenX" "legacy installation directory"
    remove_path "$BIN_DIR/$EXE_NAME" "binary launcher"
    remove_path "$BIN_DIR/shonenx-manager" "manager symlink"
    remove_path "$HOME/.local/bin/$EXE_NAME" "local binary launcher"
    remove_path "$HOME/.local/bin/shonenx-manager" "local manager symlink"

    if [ -n "$DESKTOP_DIR" ]; then
        remove_path "$DESKTOP_DIR/shonenx.desktop" "desktop launcher"
        remove_path "${XDG_DATA_HOME:-$HOME/.local/share}/applications/shonenx.desktop" "desktop launcher"
        remove_path "$ICON_DIR/shonenx.png" "application icon"
        remove_glob "${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor/*/apps/shonenx.png" "icon theme"
        remove_path "${XDG_DATA_HOME:-$HOME/.local/share}/pixmaps/shonenx.png" "pixmap icon"
        if [ "$DRY_RUN" = false ]; then
            command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$DESKTOP_DIR" 2>/dev/null || true
            command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -f -t "${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor" 2>/dev/null || true
        fi
    fi

    remove_path "/tmp/shonenx.zip" "temporary download zip"
    remove_path "/tmp/shonenx_install_latest.sh" "temporary installer script"
    remove_glob "/tmp/shonenx*" "temporary runtime files"

    if [ "$UNINSTALL_MODE" = "keep-data" ]; then
        ok "uninstalled ShonenX binaries and shortcuts. user data preserved."
        return 0
    fi

    log "cleaning user caches and configs..."
    remove_path "$CACHE_DIR" "installer cache & configs"
    remove_path "${XDG_CONFIG_HOME:-$HOME/.config}/ShonenX" "config directory"
    remove_path "${XDG_CONFIG_HOME:-$HOME/.config}/shonenx" "lowercase config directory"
    remove_path "${XDG_CONFIG_HOME:-$HOME/.config}/com.roshancodespace.shonenx" "app config directory"

    remove_path "${XDG_CACHE_HOME:-$HOME/.cache}/com.roshancodespace.shonenx" "WebKit and app cache"
    remove_path "${XDG_CACHE_HOME:-$HOME/.cache}/com.shonenx.anime" "legacy app cache"
    remove_path "${XDG_CACHE_HOME:-$HOME/.cache}/com.example.shonenx" "legacy app cache"
    remove_path "${XDG_CACHE_HOME:-$HOME/.cache}/ShonenX" "cache directory"
    remove_path "${XDG_CACHE_HOME:-$HOME/.cache}/shonenx" "lowercase cache directory"
    remove_path "${XDG_CACHE_HOME:-$HOME/.cache}/flutter_inappwebview/com.roshancodespace.shonenx" "webview cache"
    remove_path "${XDG_CACHE_HOME:-$HOME/.cache}/flutter_inappwebview/com.shonenx.anime" "legacy webview cache"
    remove_path "${XDG_CACHE_HOME:-$HOME/.cache}/flutter_inappwebview/com.example.shonenx" "legacy webview cache"
    if [ "$DRY_RUN" = false ]; then
        rmdir "${XDG_CACHE_HOME:-$HOME/.cache}/flutter_inappwebview" 2>/dev/null || true
    fi

    remove_path "${XDG_DATA_HOME:-$HOME/.local/share}/com.roshancodespace.shonenx" "application data & storage"
    remove_path "${XDG_DATA_HOME:-$HOME/.local/share}/com.shonenx.anime" "legacy application data"
    remove_path "${XDG_DATA_HOME:-$HOME/.local/share}/com.example.shonenx" "legacy application data"
    remove_path "${XDG_DATA_HOME:-$HOME/.local/share}/ShonenX" "share directory"
    remove_path "${XDG_DATA_HOME:-$HOME/.local/share}/shonenx" "lowercase share directory"
    remove_path "${XDG_DATA_HOME:-$HOME/.local/share}/flutter_inappwebview/com.roshancodespace.shonenx" "webview data"
    remove_path "${XDG_DATA_HOME:-$HOME/.local/share}/flutter_inappwebview/com.shonenx.anime" "legacy webview data"
    remove_path "${XDG_DATA_HOME:-$HOME/.local/share}/flutter_inappwebview/com.example.shonenx" "legacy webview data"
    remove_path "${XDG_DATA_HOME:-$HOME/.local/share}/flutter_inappwebview/ShonenX" "webview data"
    remove_path "${XDG_DATA_HOME:-$HOME/.local/share}/flutter_inappwebview/shonenx" "webview data"
    if [ "$DRY_RUN" = false ]; then
        rmdir "${XDG_DATA_HOME:-$HOME/.local/share}/flutter_inappwebview" 2>/dev/null || true
    fi

    local target_docs="$DOCS_DIR/ShonenX"
    if [ -d "$target_docs" ]; then
        if [ "$UNINSTALL_MODE" = "keep-downloads" ]; then
            log "cleaning $target_docs while preserving Downloads/..."
            remove_path "$target_docs/databases" "Isar databases"
            remove_path "$target_docs/Theme" "theme & wallpaper data"
            remove_path "$target_docs/app_logs.txt" "application logs"
            remove_path "$target_docs/dsl_providers" "DSL providers"
            remove_path "$target_docs/Extensions" "downloaded extensions"
            remove_path "$target_docs/Runtime" "runtime bridge data"
            ok "preserved downloaded files in $target_docs/Downloads"
        else
            remove_path "$target_docs" "user documents (databases, theme, logs, extensions, downloads)"
        fi
    fi

    if [ "$DRY_RUN" = true ]; then
        ok "dry-run complete. no files were modified."
    else
        ok "ShonenX uninstalled completely! All residual data wiped."
    fi
}

core_status() {
    $CLI_MODE || clear
    detect_system_arch
    echo -e "\033[35m\033[1m--- System Status ---\033[0m\n"
    if [ -f "$BIN_DIR/$EXE_NAME" ] || [ -d "$INSTALL_DIR" ]; then
        echo -e "App Status   : \033[32mInstalled\033[0m"
        [ -f "$BIN_DIR/$EXE_NAME" ] && echo -e "Launcher     : $BIN_DIR/$EXE_NAME"
    else
        echo -e "App Status   : \033[31mNot Installed\033[0m"
    fi
    echo -e "Architecture : $SYSTEM_ARCH"
    echo -e "System Type  : $([ "$IS_IMMUTABLE" = true ] && echo -e "\033[33mImmutable / Atomic OS (OSTree/Bazzite/Silverblue)\033[0m" || echo "Traditional Linux")"
    echo -e "Target Repo  : $REPO"
    echo -e "Install Dir  : $INSTALL_DIR"
    echo -e "Bin Dir      : $BIN_DIR $([[ ":$PATH:" == *":$BIN_DIR:"* ]] && echo -e "\033[32m(in PATH)\033[0m" || echo -e "\033[33m(NOT in PATH)\033[0m")"
    echo -e "Desktop Dir  : $DESKTOP_DIR $([ -f "$DESKTOP_DIR/shonenx.desktop" ] && echo -e "\033[32m(desktop entry exists)\033[0m" || echo -e "\033[90m(none)\033[0m")"
    echo -e "Config Dir   : $CACHE_DIR $([ -d "$CACHE_DIR" ] && echo -e "\033[32m(exists)\033[0m" || echo -e "\033[90m(none)\033[0m")"
    echo -e "Docs Dir     : $DOCS_DIR/ShonenX $([ -d "$DOCS_DIR/ShonenX" ] && echo -e "\033[32m(exists)\033[0m" || echo -e "\033[90m(none)\033[0m")"
    echo -e "Cache Dir    : ${XDG_CACHE_HOME:-$HOME/.cache}/com.roshancodespace.shonenx $([ -d "${XDG_CACHE_HOME:-$HOME/.cache}/com.roshancodespace.shonenx" ] && echo -e "\033[32m(exists)\033[0m" || echo -e "\033[90m(none)\033[0m")\n"
}

draw_menu() {
    local sel=$1
    clear
    echo -e "\033[35m\033[1m  +---------------------------------------+"
    echo -e "  |        ShonenX Installer GUI          |"
    echo -e "  +---------------------------------------+\033[0m"
    echo -e "  \033[90mRepo: \033[36m$REPO\033[0m \033[90m| Path: \033[36m$INSTALL_DIR\033[0m\n"

    for i in "${!opts[@]}"; do
        if [ "$i" -eq "$sel" ]; then
            echo -e "    \033[45m\033[37m\033[1m > ${opts[$i]} \033[0m"
        else
            echo -e "       ${opts[$i]}"
        fi
    done
    
    echo -e "\n  \033[90mUse Up/Down arrows to navigate, Enter to select. Press Ctrl+C to exit.\033[0m"
}

custom_install() {
    local LOCAL_FILE="" REPO="$REPO" INSTALL_DIR="$INSTALL_DIR" ICON_INPUT="$ICON_INPUT" SELECTED_TAG="$SELECTED_TAG"
    local input
    clear
    echo -e "\033[35m--- Custom Install ---\033[0m\n"
    read -rp "Local AppImage, Flatpak, or ZIP path (Enter for GitHub): " LOCAL_FILE || return 1
    if [ -z "$LOCAL_FILE" ]; then
        read -rp "Repo [$REPO]: " input || return 1
        REPO="${input:-$REPO}"
        fetch_and_select_tag
    fi
    read -rp "Install Path [$INSTALL_DIR]: " input || return 1
    INSTALL_DIR="${input:-$INSTALL_DIR}"
    read -rp "Icon URL/Path [$ICON_INPUT]: " input || return 1
    ICON_INPUT="${input:-$ICON_INPUT}"
    core_install
}

run_tui() {
    local selected=0
    local opts=("Quick Install (Latest)" "Rollback / Select Version" "System Status" "Uninstall")
    if [ "$DEV_MODE" = true ]; then
        opts+=("Custom Install (GitHub / Local File)")
    fi
    opts+=("Exit")
    local opt_count="${#opts[@]}"

    tput civis 2>/dev/null || true

    while true; do
        draw_menu "$selected"
        
        read -rsn1 key || return 0
        
        if [[ $key == $'\x1b' ]]; then
            read -rsn2 -t 0.1 seq || true
            case "$seq" in
                "[A"|"OA") 
                    [ "$selected" -gt 0 ] && ((selected--)) || true 
                    ;;
                "[B"|"OB") 
                    [ "$selected" -lt $((opt_count - 1)) ] && ((selected++)) || true 
                    ;;
            esac
        elif [[ $key == "" ]]; then
            tput cnorm 2>/dev/null || true 
            
            case "${opts[$selected]}" in
                "Quick Install (Latest)")
                   SELECTED_TAG="latest"
                   core_install || true
                   ;;
                "Rollback / Select Version")
                   fetch_and_select_tag
                   core_install || true
                   ;;
                "Custom Install (GitHub / Local File)") custom_install || true ;;
                "System Status") core_status ;;
                "Uninstall")
                   clear
                   echo -e "\033[35m\033[1m--- Uninstall ShonenX ---\033[0m\n"
                   echo "Choose uninstallation mode:"
                   echo "  [1] Complete Purge (wipes app, databases, configs, caches, & all Documents/ShonenX)"
                   echo "  [2] Clean Uninstall (wipes app, databases, configs, caches, but KEEPS Downloads)"
                   echo "  [3] App Only (removes binary and shortcut only, keeps all user data)"
                   echo "  [0] Cancel"
                   echo ""
                   read -rp "Select an option [0]: " u_mode
                   case "$u_mode" in
                       1)
                           read -rp "Type YES to confirm COMPLETE PURGE: " confirm
                           if [ "$confirm" = "YES" ]; then
                               UNINSTALL_MODE="purge"
                               core_uninstall
                           else
                               warn "uninstall aborted."
                           fi
                           ;;
                       2)
                           read -rp "Type YES to confirm uninstall (keeping downloads): " confirm
                           if [ "$confirm" = "YES" ]; then
                               UNINSTALL_MODE="keep-downloads"
                               core_uninstall
                           else
                               warn "uninstall aborted."
                           fi
                           ;;
                       3)
                           read -rp "Type YES to confirm removing application only: " confirm
                           if [ "$confirm" = "YES" ]; then
                               UNINSTALL_MODE="keep-data"
                               core_uninstall
                           else
                               warn "uninstall aborted."
                           fi
                           ;;
                       *)
                           log "uninstall cancelled."
                           ;;
                   esac
                   ;;
                "Exit") clear; exit 0 ;;
            esac
            
            cleanup
            TMP_DIR=""
            echo -e "\n\033[90mPress any key to return to menu...\033[0m"
            read -rsn1 || true
            tput civis 2>/dev/null || true
        fi
    done
}

# Normalize arguments if passed directly via `bash -c "$script" --flag ...` where bash assigns the first flag to $0
if [[ "${0:-}" == "--" ]]; then
    :
elif [[ "${0:-}" == -* ]]; then
    set -- "$0" "$@"
fi

while [[ $# -gt 0 ]]; do
    if [ "$1" = "--dev" ]; then
        DEV_MODE=true
        shift
        continue
    fi
    CLI_MODE=true
    case "$1" in
        --)                 shift; continue ;;
        --install)          ACTION="install" ;;
        --skip-deps|--no-deps) SKIP_DEPS=true ;;
        --prefer-zip)       PREFERRED_FORMAT="zip" ;;
        --prefer-appimage)  PREFERRED_FORMAT="appimage" ;;
        --prefer-flatpak)   PREFERRED_FORMAT="flatpak" ;;
        --uninstall)        ACTION="uninstall" ;;
        --purge)            ACTION="uninstall"; UNINSTALL_MODE="purge" ;;
        --keep-downloads)   UNINSTALL_MODE="keep-downloads" ;;
        --keep-data)        UNINSTALL_MODE="keep-data" ;;
        --dry-run)          DRY_RUN=true ;;
        --status)           ACTION="status" ;;
        -r|--repo)          REPO="$2"; shift ;;
        --repo=*)           REPO="${1#*=}" ;;
        -t|--tag)           SELECTED_TAG="$2"; shift ;;
        --tag=*)            SELECTED_TAG="${1#*=}" ;;
        -d|--dir)           INSTALL_DIR="$2"; CUSTOM_OPTIONS=true; shift ;;
        --dir=*)            INSTALL_DIR="${1#*=}"; CUSTOM_OPTIONS=true ;;
        -i|--icon)          ICON_INPUT="$2"; CUSTOM_OPTIONS=true; shift ;;
        --icon=*)           ICON_INPUT="${1#*=}"; CUSTOM_OPTIONS=true ;;
        --local-file)
            if [ "$#" -lt 2 ] || [ -z "$2" ]; then
                err "--local-file requires an AppImage, Flatpak, or ZIP path."
                exit 1
            fi
            LOCAL_FILE="$2"; CUSTOM_OPTIONS=true; shift ;;
        --clear-cache) 
            rm -f "${XDG_CONFIG_HOME:-$HOME/.config}/ShonenX/installer.cache" \
                  "${XDG_CONFIG_HOME:-$HOME/.config}/shonenx/installer.cache" \
                  "$INSTALL_DIR/installer.cache" \
                  "$CACHE_FILE" 2>/dev/null || true
            if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
                sudo_home="$(getent passwd "$SUDO_USER" 2>/dev/null | cut -d: -f6 || true)"
                [ -z "$sudo_home" ] && sudo_home="/home/$SUDO_USER"
                rm -f "$sudo_home/.config/ShonenX/installer.cache" "$sudo_home/.config/shonenx/installer.cache" 2>/dev/null || true
            fi
            ok "installer cache cleared."
            exit 0
            ;;
        -h|--help)
            echo "Usage: $0 [options]"
            echo ""
            echo "Install Options:"
            echo "  --install           Run installation (default)"
            echo "  --prefer-zip        Prefer ZIP and enable it on immutable desktops"
            echo "  --prefer-appimage   Prefer AppImage package over ZIP package"
            echo "  --skip-deps         Skip dependency checking and installation"
            echo "  --repo <user/repo>  Specify custom GitHub repository (current: $REPO)"
            echo "  --tag <tag>         Specify release tag (default: latest)"
            echo "  --prefer-flatpak    Install the Flatpak bundle for the current user"
            echo "  --dev               Enable Custom Install and developer options"
            echo "  --local-file <path> Install a local AppImage, Flatpak, or ZIP (requires --dev)"
            echo "  --dir <path>        Specify custom installation directory (requires --dev)"
            echo "  --icon <path|url>   Specify custom icon for desktop entry (requires --dev)"
            echo ""
            echo "Uninstall & Cleanup Options:"
            echo "  --uninstall         Remove application, residual data, caches, and Documents/ShonenX"
            echo "  --purge             Full wipe of everything including downloads (default for uninstall)"
            echo "  --keep-downloads    Wipe application, databases, and caches, but keep downloaded media"
            echo "  --keep-data         Remove application binary and desktop entry only (preserve user data)"
            echo "  --dry-run           Preview files and directories that would be removed without deleting"
            echo "  --clear-cache       Reset saved custom repo/dir configurations"
            echo ""
            echo "General:"
            echo "  --status            Check current installation and data directories status"
            echo "  -h, --help          Show this help message"
            exit 0
            ;;
        *) err "unknown flag: $1. use --help for options."; exit 1 ;;
    esac
    shift
done

if [ "$CUSTOM_OPTIONS" = true ] && [ "$DEV_MODE" = false ]; then
    err "--local-file, --dir, and --icon require --dev."
    exit 1
fi

if [ "$CLI_MODE" = true ] || [ ! -t 0 ]; then
    [ -z "$ACTION" ] && ACTION="install"
    case "$ACTION" in
        install) core_install ;;
        uninstall) core_uninstall ;;
        status) core_status ;;
    esac
else
    run_tui
fi
