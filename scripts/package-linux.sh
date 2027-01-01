#!/usr/bin/env bash
# Package the Linux GUI build: named binary, relocatable tar.gz/zip (binary +
# libwgpu_native.so + desktop entry + icons + install.sh) and a .deb.
# Usage: scripts/package-linux.sh [binary] [version] [deb-arch]
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
BIN="${1:-dist/shuddhi}"
VERSION="${2:-$(sed -n 's/.*version: "\(.*\)"/\1/p' package.blood | head -1)}"
ARCH="${3:-$(dpkg --print-architecture)}"
WGPU_DIR="${WGPU_NATIVE:-$HOME/.local/wgpu-native}"
case "$ARCH" in
  amd64) CPU="x64" ;;
  arm64) CPU="arm64" ;;
  *) CPU="$ARCH" ;;
esac
[ -x "$BIN" ] || { echo "error: build $BIN first (blood build --release shuddhi.app.main -o $BIN)" >&2; exit 1; }
[ -f "$WGPU_DIR/lib/libwgpu_native.so" ] || { echo "error: $WGPU_DIR/lib/libwgpu_native.so missing" >&2; exit 1; }

NAME="shuddhi-linux-${CPU}"
install -m755 "$BIN" "dist/${NAME}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/${NAME}/bin" "$TMP/${NAME}/lib/shuddhi" \
         "$TMP/${NAME}/share/applications" \
         "$TMP/${NAME}/share/icons/hicolor/256x256/apps" \
         "$TMP/${NAME}/share/icons/hicolor/512x512/apps"
cp "dist/${NAME}" "$TMP/${NAME}/bin/shuddhi"
cp "$WGPU_DIR/lib/libwgpu_native.so" "$TMP/${NAME}/lib/shuddhi/libwgpu_native.so"
cp packaging/linux/install.sh "$TMP/${NAME}/install.sh"
cp packaging/linux/shuddhi.desktop "$TMP/${NAME}/share/applications/shuddhi.desktop"
cp assets/icon-256.png "$TMP/${NAME}/share/icons/hicolor/256x256/apps/shuddhi.png"
cp assets/icon-512.png "$TMP/${NAME}/share/icons/hicolor/512x512/apps/shuddhi.png"
cp README.md LICENSE NOTICE.md "$TMP/${NAME}/"
chmod +x "$TMP/${NAME}/install.sh" "$TMP/${NAME}/bin/shuddhi"
tar -C "$TMP" -czf "dist/${NAME}.tar.gz" "$NAME"
rm -f "dist/${NAME}.zip"
(cd "$TMP" && zip -qr "$ROOT/dist/${NAME}.zip" "$NAME")

packaging/linux/build-deb.sh "dist/${NAME}" "$VERSION" "$ARCH" "$ROOT/dist" "$WGPU_DIR"
echo "Packaged: dist/${NAME}, dist/${NAME}.tar.gz, dist/${NAME}.zip, dist/shuddhi_${VERSION}_${ARCH}.deb"
