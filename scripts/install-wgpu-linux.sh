#!/bin/sh
# Install wgpu-native v29 for Linux GUI builds and bind-mount its headers at
# /usr/local/include/wgpu-native (Blood's external-package header guard only
# accepts system include prefixes). Needs: curl, unzip, sudo (for the mount).
set -eu
WGPU_TAG=v29.0.1.1
DEST="${WGPU_NATIVE:-$HOME/.local/wgpu-native}"
MOUNT=/usr/local/include/wgpu-native
case "$(uname -m)" in
  x86_64|amd64) ARCH=x86_64 ;;
  aarch64|arm64) ARCH=aarch64 ;;
  *) echo "error: unsupported architecture $(uname -m)" >&2; exit 1 ;;
esac
if [ ! -f "$DEST/lib/libwgpu_native.so" ] || [ ! -f "$DEST/include/webgpu/wgpu.h" ]; then
  mkdir -p "$DEST/dl"
  curl -fsSL -o "$DEST/dl/wgpu.zip" \
    "https://github.com/gfx-rs/wgpu-native/releases/download/$WGPU_TAG/wgpu-linux-${ARCH}-release.zip"
  rm -rf "$DEST/unpack"
  mkdir -p "$DEST/unpack"
  unzip -q "$DEST/dl/wgpu.zip" -d "$DEST/unpack"
  mkdir -p "$DEST/include" "$DEST/lib"
  cp -r "$DEST/unpack/include/." "$DEST/include/"
  cp -r "$DEST/unpack/lib/." "$DEST/lib/"
  rm -rf "$DEST/unpack"
fi
if [ ! -f "$MOUNT/webgpu/webgpu.h" ]; then
  if sudo -n true 2>/dev/null; then
    sudo mkdir -p "$MOUNT"
    sudo mount --bind "$DEST/include" "$MOUNT" || true
  fi
fi
echo "wgpu-native ready at $DEST (headers: $MOUNT)"
