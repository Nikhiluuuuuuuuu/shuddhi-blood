#!/bin/sh
# Install the Shuddhi desktop app from an extracted tarball (Linux).
# Usage: ./install.sh            → ~/.local (no sudo)
#        sudo ./install.sh       → /usr/local (system-wide)
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
[ -x "$HERE/bin/shuddhi" ] || { echo "error: $HERE/bin/shuddhi not found" >&2; exit 1; }

if [ "$(id -u)" = "0" ]; then
  PREFIX="/usr/local"
  APPDIR="/usr/share/applications"
  ICONDIR="/usr/share/icons/hicolor"
else
  PREFIX="$HOME/.local"
  APPDIR="$HOME/.local/share/applications"
  ICONDIR="$HOME/.local/share/icons/hicolor"
fi
BINDIR="$PREFIX/bin"
LIBDIR="$PREFIX/lib/shuddhi"

mkdir -p "$BINDIR" "$LIBDIR" "$APPDIR" "$ICONDIR/256x256/apps" "$ICONDIR/512x512/apps"
install -m755 "$HERE/bin/shuddhi" "$BINDIR/shuddhi"
install -m755 "$HERE/lib/shuddhi/libwgpu_native.so" "$LIBDIR/libwgpu_native.so"
install -m644 "$HERE/share/applications/shuddhi.desktop" "$APPDIR/shuddhi.desktop"
install -m644 "$HERE/share/icons/hicolor/256x256/apps/shuddhi.png" "$ICONDIR/256x256/apps/shuddhi.png"
install -m644 "$HERE/share/icons/hicolor/512x512/apps/shuddhi.png" "$ICONDIR/512x512/apps/shuddhi.png"
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database -q "$APPDIR" || true
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -q -t "$ICONDIR" || true
echo "Installed Shuddhi to $BINDIR/shuddhi"
echo "Launch it from your app menu (Shuddhi) or run: shuddhi"
case ":$PATH:" in
  *":$BINDIR:"*) ;;
  *) echo "note: add $BINDIR to your PATH:  export PATH=\"$BINDIR:\$PATH\"" ;;
esac
