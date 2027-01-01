#!/bin/sh
# Install Shuddhi from an extracted tarball (Linux / macOS).
# Usage: ./install.sh            → ~/.local/bin (no sudo)
#        sudo ./install.sh       → /usr/local/bin (system-wide)
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
BIN="$HERE/shuddhi"
[ -x "$BIN" ] || { echo "error: $BIN not found" >&2; exit 1; }

if [ "$(id -u)" = "0" ]; then
  PREFIX="/usr/local"
else
  PREFIX="$HOME/.local"
fi
BINDIR="$PREFIX/bin"
mkdir -p "$BINDIR"
install -m755 "$BIN" "$BINDIR/shuddhi"
echo "Installed $BINDIR/shuddhi"

if [ -f "$HERE/shuddhi.bash" ]; then
  if [ -d "$PREFIX/share/bash-completion/completions" ] || mkdir -p "$PREFIX/share/bash-completion/completions" 2>/dev/null; then
    install -m644 "$HERE/shuddhi.bash" "$PREFIX/share/bash-completion/completions/shuddhi" 2>/dev/null || true
  fi
fi

case ":$PATH:" in
  *":$BINDIR:"*) ;;
  *) echo "note: add $BINDIR to your PATH:  export PATH=\"$BINDIR:\$PATH\"" ;;
esac
echo "Run: shuddhi help  (or just: shuddhi  for the interactive prompt)"
