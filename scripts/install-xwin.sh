#!/bin/sh
# Install xwin (MSVC CRT + Windows SDK) for cross-compiling the Windows app from
# Linux. Also bind-mounts the tree at /usr/local/include/xwin when sudo is
# available (Blood's external-package header guard only accepts system include
# roots). Needs: clang, lld (lld-link), curl, tar, zip, unzip. ~650 MB extracted.
set -eu
XWIN_VERSION=0.10.0
DEST="${XWIN_DIR:-$HOME/.local/xwin}"
MOUNT=/usr/local/include/xwin
case "$(uname -sm)" in
  "Linux aarch64") TRIPLE=aarch64-unknown-linux-musl ;;
  "Linux x86_64")  TRIPLE=x86_64-unknown-linux-musl ;;
  *) echo "error: install-xwin.sh supports Linux hosts only (use native Windows otherwise)" >&2; exit 1 ;;
esac
if [ ! -d "$DEST/crt/lib/x86_64" ] || [ ! -d "$DEST/sdk/lib/ucrt" ]; then
  BIN_DIR="$HOME/.local/xwin-bin"
  mkdir -p "$BIN_DIR"
  XWIN="$BIN_DIR/xwin-$XWIN_VERSION-$TRIPLE/xwin"
  if [ ! -x "$XWIN" ]; then
    echo "Downloading xwin $XWIN_VERSION ($TRIPLE)..."
    curl -fsSL -o "$BIN_DIR/xwin.tar.gz" "https://github.com/Jake-Shadle/xwin/releases/download/$XWIN_VERSION/xwin-$XWIN_VERSION-$TRIPLE.tar.gz"
    tar xzf "$BIN_DIR/xwin.tar.gz" -C "$BIN_DIR"
  fi
  echo "Downloading MSVC CRT + Windows SDK into $DEST (this takes a minute)..."
  "$XWIN" --accept-license --cache-dir "$HOME/.local/xwin-cache" splat --output "$DEST"
fi
# Bind-mount under a system include prefix for Blood's header guard.
if [ ! -d "$MOUNT/crt/lib/x86_64" ]; then
  if sudo -n true 2>/dev/null; then
    sudo mkdir -p "$MOUNT"
    sudo mount --bind "$DEST" "$MOUNT" || true
  fi
fi
if [ -d "$MOUNT/crt/lib/x86_64" ] && [ ! -e "$MOUNT/static-shim" ]; then
  sudo -n mkdir -p "$MOUNT/static-shim" 2>/dev/null || mkdir -p "$MOUNT/static-shim" 2>/dev/null || true
fi
echo "xwin ready at $DEST (mounted at $MOUNT)"
