#!/usr/bin/env bash
# Build the Windows setup.exe (NSIS) from dist/shuddhi-windows-x64.exe on any
# host with `makensis` installed (Linux: apt-get install nsis).
# Usage: packaging/windows/build-installer.sh [version]
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
VERSION="${1:-$(sed -n 's/.*version: "\(.*\)"/\1/p' package.blood | head -1)}"
if [ ! -f dist/shuddhi-windows-x64.exe ]; then
  echo "error: dist/shuddhi-windows-x64.exe not found (build the Windows binary first)" >&2
  exit 1
fi
if ! command -v makensis >/dev/null 2>&1; then
  echo "error: makensis not installed (apt-get install nsis)" >&2
  exit 1
fi
(cd packaging/windows && makensis -V2 -DVERSION="$VERSION" shuddhi.nsi)
echo "Built dist/Shuddhi-Setup-${VERSION}.exe"

# Portable zip (shuddhi.exe + docs)
if command -v zip >/dev/null 2>&1; then
  rm -rf dist/win-portable
  mkdir -p dist/win-portable
  cp dist/shuddhi-windows-x64.exe dist/win-portable/shuddhi.exe
  cp README.md LICENSE NOTICE.md dist/win-portable/
  rm -f dist/shuddhi-windows-x64.zip
  (cd dist/win-portable && zip -qr ../shuddhi-windows-x64.zip .)
  rm -rf dist/win-portable
  echo "Built dist/shuddhi-windows-x64.zip"
fi
