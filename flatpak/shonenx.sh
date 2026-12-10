#!/bin/sh
set -e

# Workaround for WebKitGTK DMA-BUF issue with NVIDIA and Wayland
export WEBKIT_DISABLE_DMABUF_RENDERER="${WEBKIT_DISABLE_DMABUF_RENDERER:-1}"

# Prioritize bundled libraries
export LD_LIBRARY_PATH="/app/lib/shonenx/lib:/app/lib:${LD_LIBRARY_PATH}"

if [ -z "${__EGL_VENDOR_LIBRARY_FILENAMES:-}" ] && \
   [ -z "${__GLX_VENDOR_LIBRARY_NAME:-}" ] && \
   [ -z "${DRI_PRIME:-}" ]; then
  DEFAULT_DRIVER="$(basename "$(readlink -f /sys/class/drm/renderD128/device/driver 2>/dev/null)" 2>/dev/null)"
  MESA_EGL=/usr/share/glvnd/egl_vendor.d/50_mesa.json
  NV_EGL=/usr/share/glvnd/egl_vendor.d/10_nvidia.json
  if [ -n "$DEFAULT_DRIVER" ]; then
    if [ "$DEFAULT_DRIVER" != "nvidia" ] && [ -f "$MESA_EGL" ]; then
      export __EGL_VENDOR_LIBRARY_FILENAMES="$MESA_EGL"
    elif [ "$DEFAULT_DRIVER" = "nvidia" ] && [ -f "$NV_EGL" ]; then
      export __EGL_VENDOR_LIBRARY_FILENAMES="$NV_EGL"
    fi
  fi
fi

exec /app/lib/shonenx/shonenx "$@"
