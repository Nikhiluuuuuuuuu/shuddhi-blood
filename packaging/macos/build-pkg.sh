#!/usr/bin/env bash
# Build the Shuddhi.app bundle, .pkg installer, .dmg and portable .zip on macOS.
# Usage: packaging/macos/build-pkg.sh [version]   (needs dist/shuddhi-macos)
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
if [ "$(uname -s)" != "Darwin" ]; then
  echo "error: packaging/macos/build-pkg.sh must run on macOS" >&2
  exit 1
fi
VERSION="${1:-$(sed -n 's/.*version: "\(.*\)"/\1/p' package.blood | head -1)}"
BIN="dist/shuddhi-macos"
[ -x "$BIN" ] || { echo "error: build $BIN first (blood build --release shuddhi.app.main -o $BIN)" >&2; exit 1; }

APP="dist/Shuddhi.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/shuddhi"
chmod +x "$APP/Contents/MacOS/shuddhi"
sed "s/@VERSION@/${VERSION}/g" packaging/macos/Info.plist > "$APP/Contents/Info.plist"
printf 'APPL????' > "$APP/Contents/PkgInfo"

# Icon: compile the committed iconset into AppIcon.icns
if command -v iconutil >/dev/null 2>&1 && [ -d packaging/macos/AppIcon.iconset ]; then
  rm -f "$APP/Contents/Resources/AppIcon.icns"
  iconutil -c icns packaging/macos/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns" || \
    echo "warn: iconutil failed; continuing without .icns" >&2
fi

# Ad-hoc sign so the bundle launches locally.
codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || echo "warn: codesign unavailable; bundle is unsigned" >&2

# Portable zip
rm -f dist/shuddhi-macos.zip
ditto -c -k --keepParent "$APP" dist/shuddhi-macos.zip

# Installer package (installs /Applications/Shuddhi.app)
rm -f "dist/Shuddhi-${VERSION}.pkg"
pkgbuild --component "$APP" --install-location /Applications \
  --identifier dev.shuddhi.app --version "$VERSION" "dist/Shuddhi-${VERSION}.pkg"

# Disk image
if command -v hdiutil >/dev/null 2>&1; then
  STAGE="$(mktemp -d)"
  cp -R "$APP" "$STAGE/Shuddhi.app"
  ln -s /Applications "$STAGE/Applications"
  rm -f "dist/Shuddhi-${VERSION}.dmg"
  hdiutil create -volname "Shuddhi ${VERSION}" -srcfolder "$STAGE" -ov -format UDZO \
    "dist/Shuddhi-${VERSION}.dmg" >/dev/null 2>&1 || echo "warn: hdiutil failed; skipping .dmg" >&2
  rm -rf "$STAGE"
fi
echo "Built dist/Shuddhi.app, dist/shuddhi-macos.zip, dist/Shuddhi-${VERSION}.pkg"
