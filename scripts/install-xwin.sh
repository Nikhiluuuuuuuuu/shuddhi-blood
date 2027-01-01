#!/bin/sh
# Install xwin (MSVC CRT + Windows SDK) for cross-compiling the Windows binary
# from Linux. Needs: clang, lld (lld-link), curl, tar. ~650 MB extracted.
set -eu
XWIN_VERSION=0.10.0
DEST="${XWIN_DIR:-$HOME/.local/xwin}"
case "$(uname -sm)" in
  "Linux aarch64") TRIPLE=aarch64-unknown-linux-musl ;;
  "Linux x86_64")  TRIPLE=x86_64-unknown-linux-musl ;;
  *) echo "error: install-xwin.sh supports Linux hosts only (use native Windows otherwise)" >&2; exit 1 ;;
esac
if [ -d "$DEST/crt/lib/x86_64" ] && [ -d "$DEST/sdk/lib/ucrt" ]; then
  echo "xwin already present at $DEST"
  exit 0
fi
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
echo "xwin ready at $DEST"
