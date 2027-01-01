#!/usr/bin/env bash
# Package a Linux build into a named binary, relocatable tarball, zip and .deb.
# Usage: scripts/package-linux.sh [binary] [version] [deb-arch]
#   Writes: dist/shuddhi-linux-<cpu>, dist/shuddhi-linux-<cpu>.tar.gz,
#           dist/shuddhi-linux-<cpu>.zip, dist/shuddhi_<version>_<arch>.deb
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
BIN="${1:-dist/shuddhi}"
VERSION="${2:-$(sed -n 's/.*version: "\(.*\)"/\1/p' package.blood | head -1)}"
ARCH="${3:-$(dpkg --print-architecture)}"
case "$ARCH" in
  amd64) CPU="x64" ;;
  arm64) CPU="arm64" ;;
  *) CPU="$ARCH" ;;
esac
if [ ! -x "$BIN" ]; then
  echo "error: build $BIN first (blood build --release shuddhi.main -o $BIN)" >&2
  exit 1
fi

NAME="shuddhi-linux-${CPU}"
install -m755 "$BIN" "dist/${NAME}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/${NAME}"
cp "dist/${NAME}" "$TMP/${NAME}/shuddhi"
cp packaging/linux/install.sh "$TMP/${NAME}/install.sh"
cp packaging/linux/shuddhi.bash "$TMP/${NAME}/shuddhi.bash"
cp README.md LICENSE NOTICE.md "$TMP/${NAME}/"
chmod +x "$TMP/${NAME}/install.sh" "$TMP/${NAME}/shuddhi"
tar -C "$TMP" -czf "dist/${NAME}.tar.gz" "$NAME"
rm -f "dist/${NAME}.zip"
(cd "$TMP" && zip -qr "$ROOT/dist/${NAME}.zip" "$NAME")

packaging/linux/build-deb.sh "dist/${NAME}" "$VERSION" "$ARCH" "$ROOT/dist"
echo "Packaged: dist/${NAME}, dist/${NAME}.tar.gz, dist/${NAME}.zip, dist/shuddhi_${VERSION}_${ARCH}.deb"
