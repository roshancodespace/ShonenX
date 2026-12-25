#!/usr/bin/env bash
set -euo pipefail

APP_ID="com.roshancodespace.shonenx"
TARGET="${1:-${APPIMAGE:-}}"

if [[ -z "$TARGET" ]]; then
  echo "Usage: $0 /path/to/ShonenX-x86_64.AppImage (or shonenx binary)" >&2
  exit 1
fi

if [[ ! -f "$TARGET" ]]; then
  echo "File not found: $TARGET" >&2
  exit 1
fi

TARGET="$(readlink -f "$TARGET")"
XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
APPS_DIR="$XDG_DATA_HOME/applications"
DESKTOP_FILE="$APPS_DIR/$APP_ID.desktop"

SCHEMES=(
  shonenx
  aniyomi
  tachiyomi
  mihon
  mangayomi
  kotatsu
  sora
  cloudstream
  cloudstreamrepo
  lnreader
  stremio
  nuvio
)

MIME_LIST=""
for s in "${SCHEMES[@]}"; do
  MIME_LIST+="x-scheme-handler/$s;"
done

mkdir -p "$APPS_DIR"
cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Version=1.0
Name=ShonenX
Exec="$TARGET" %U
Icon=shonenx
Type=Application
Terminal=false
Categories=AudioVideo;Video;
StartupWMClass=$APP_ID
MimeType=$MIME_LIST
EOF

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$APPS_DIR" || true
fi

if command -v xdg-mime >/dev/null 2>&1; then
  for s in "${SCHEMES[@]}"; do
    xdg-mime default "$APP_ID.desktop" "x-scheme-handler/$s" || true
  done
fi

echo "Registered ShonenX deep links in $DESKTOP_FILE"
