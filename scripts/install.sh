#!/bin/sh
# Shuddhi installer for Linux and macOS (downloads the latest release).
#   curl -fsSL https://raw.githubusercontent.com/Nikhiluuuuuuuuu/shuddhi-blood/main/scripts/install.sh | sh
# Environment: SHUDDHI_PREFIX (default $HOME/.local or /usr/local when root),
#              SHUDDHI_VERSION (default: latest release tag)
set -eu
REPO="Nikhiluuuuuuuuu/shuddhi-blood"
OS="$(uname -s)"
ARCH="$(uname -m)"
ASSET=""
case "$OS" in
  Linux)
    case "$ARCH" in
      x86_64|amd64) ASSET="shuddhi-linux-x64" ;;
      aarch64|arm64) ASSET="shuddhi-linux-arm64" ;;
      *) echo "error: unsupported Linux architecture: $ARCH" >&2; exit 1 ;;
    esac ;;
  Darwin)
    case "$ARCH" in
      arm64) ASSET="shuddhi-macos" ;;
      *) echo "error: prebuilt macOS binaries are Apple Silicon only; build from source for $ARCH" >&2; exit 1 ;;
    esac ;;
  *) echo "error: unsupported OS: $OS (on Windows use scripts/install.ps1 or Shuddhi-Setup.exe)" >&2; exit 1 ;;
esac

VERSION="${SHUDDHI_VERSION:-latest}"
if [ "$VERSION" = "latest" ] || [ -z "$VERSION" ]; then
  URL="https://github.com/${REPO}/releases/latest/download/${ASSET}"
else
  URL="https://github.com/${REPO}/releases/download/${VERSION}/${ASSET}"
fi

if [ "$(id -u)" = "0" ]; then
  PREFIX="${SHUDDHI_PREFIX:-/usr/local}"
else
  PREFIX="${SHUDDHI_PREFIX:-$HOME/.local}"
fi
BINDIR="$PREFIX/bin"
mkdir -p "$BINDIR"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT
echo "Downloading $ASSET ..."
if command -v curl >/dev/null 2>&1; then
  curl -fsSL "$URL" -o "$TMP"
elif command -v wget >/dev/null 2>&1; then
  wget -qO "$TMP" "$URL"
else
  echo "error: curl or wget is required" >&2; exit 1
fi
chmod +x "$TMP"
install -m755 "$TMP" "$BINDIR/shuddhi"
echo "Installed $BINDIR/shuddhi"

case ":$PATH:" in
  *":$BINDIR:"*) ;;
  *) echo "note: add $BINDIR to your PATH:  export PATH=\"$BINDIR:\$PATH\"" ;;
esac
"$BINDIR/shuddhi" --version || true
echo "Run 'shuddhi help' or just 'shuddhi' for the interactive prompt."
