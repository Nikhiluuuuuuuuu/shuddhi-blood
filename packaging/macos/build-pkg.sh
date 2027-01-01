#!/usr/bin/env bash
# Build the macOS .pkg installer and portable .zip from dist/shuddhi-macos.
# Must run on macOS (pkgbuild + ditto). Usage: packaging/macos/build-pkg.sh [version]
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
if [ "$(uname -s)" != "Darwin" ]; then
  echo "error: packaging/macos/build-pkg.sh must run on macOS" >&2
  exit 1
fi
VERSION="${1:-$(sed -n 's/.*version: "\(.*\)"/\1/p' package.blood | head -1)}"
BIN="dist/shuddhi-macos"
if [ ! -x "$BIN" ]; then
  echo "error: build $BIN first (blood build --release shuddhi.main -o dist/shuddhi-macos)" >&2
  exit 1
fi

# Portable zip (binary + docs)
STAGE="$(mktemp -d)"
mkdir -p "$STAGE/shuddhi-macos"
cp "$BIN" "$STAGE/shuddhi-macos/shuddhi"
cp README.md LICENSE NOTICE.md "$STAGE/shuddhi-macos/"
cp packaging/linux/shuddhi.bash "$STAGE/shuddhi-macos/"
rm -f dist/shuddhi-macos.zip
(cd "$STAGE" && zip -qr "$ROOT/dist/shuddhi-macos.zip" shuddhi-macos)
rm -rf "$STAGE"

# Installer package: /usr/local/bin/shuddhi
PKGROOT="$(mktemp -d)"
mkdir -p "$PKGROOT/usr/local/bin"
cp "$BIN" "$PKGROOT/usr/local/bin/shuddhi"
chmod 755 "$PKGROOT/usr/local/bin/shuddhi"
rm -f "dist/Shuddhi-${VERSION}.pkg"
pkgbuild --root "$PKGROOT" --identifier dev.shuddhi.cli --version "$VERSION" \
  --install-location / "dist/Shuddhi-${VERSION}.pkg"
rm -rf "$PKGROOT"
echo "Built dist/Shuddhi-${VERSION}.pkg and dist/shuddhi-macos.zip"
