#!/bin/sh
# Shuddhi installer for Linux and macOS (downloads the latest release).
#   curl -fsSL https://raw.githubusercontent.com/Nikhiluuuuuuuuu/shuddhi-blood/main/scripts/install.sh | sh
# Linux: installs the app (binary + libwgpu_native.so + desktop entry + icon)
#   into ~/.local (or /usr/local when run as root).
# macOS (Apple Silicon): installs Shuddhi.app into /Applications (or ~/Applications).
set -eu
REPO="Nikhiluuuuuuuuu/shuddhi-blood"
OS="$(uname -s)"
ARCH="$(uname -m)"
VERSION="${SHUDDHI_VERSION:-latest}"

if [ "$VERSION" = "latest" ] || [ -z "$VERSION" ]; then
  BASE="https://github.com/${REPO}/releases/latest/download"
else
  BASE="https://github.com/${REPO}/releases/download/${VERSION}"
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fetch() {
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$1" -o "$2"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$2" "$1"
  else
    echo "error: curl or wget is required" >&2; exit 1
  fi
}

case "$OS" in
  Linux)
    case "$ARCH" in
      x86_64|amd64) CPU="x64" ;;
      aarch64|arm64) CPU="arm64" ;;
      *) echo "error: unsupported Linux architecture: $ARCH" >&2; exit 1 ;;
    esac
    echo "Downloading Shuddhi for Linux ($CPU)..."
    fetch "$BASE/shuddhi-linux-${CPU}.tar.gz" "$TMP/shuddhi.tar.gz"
    tar -xzf "$TMP/shuddhi.tar.gz" -C "$TMP"
    "$TMP/shuddhi-linux-${CPU}/install.sh"
    ;;
  Darwin)
    if [ "$ARCH" != "arm64" ]; then
      echo "error: prebuilt macOS binaries are Apple Silicon only; build from source for $ARCH" >&2
      exit 1
    fi
    echo "Downloading Shuddhi for macOS..."
    fetch "$BASE/shuddhi-macos.zip" "$TMP/shuddhi-macos.zip"
    if [ -w /Applications ]; then
      DEST="/Applications"
    else
      DEST="$HOME/Applications"
      mkdir -p "$DEST"
    fi
    rm -rf "$DEST/Shuddhi.app"
    ditto -x -k "$TMP/shuddhi-macos.zip" "$TMP/out"
    cp -R "$TMP/out/Shuddhi.app" "$DEST/Shuddhi.app"
    xattr -dr com.apple.quarantine "$DEST/Shuddhi.app" 2>/dev/null || true
    echo "Installed $DEST/Shuddhi.app — open it from Launchpad or Applications."
    ;;
  *)
    echo "error: unsupported OS: $OS (on Windows use scripts/install.ps1 or Shuddhi-Setup.exe)" >&2
    exit 1
    ;;
esac
