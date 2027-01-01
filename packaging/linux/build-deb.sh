#!/usr/bin/env bash
# Build a Debian/Ubuntu .deb for the Shuddhi desktop app.
# Usage: packaging/linux/build-deb.sh <binary> <version> <arch: amd64|arm64> [out-dir] [wgpu-lib-dir]
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BIN="${1:?binary path required}"
VERSION="${2:?version required}"
ARCH="${3:?arch required (amd64|arm64)}"
OUT_DIR="${4:-$ROOT/dist}"
WGPU_DIR="${5:-${WGPU_NATIVE:-$HOME/.local/wgpu-native}}"

if [ ! -x "$BIN" ]; then
  echo "error: binary not found or not executable: $BIN" >&2
  exit 1
fi
case "$ARCH" in
  amd64|arm64) ;;
  *) echo "error: unsupported deb arch '$ARCH' (use amd64 or arm64)" >&2; exit 1 ;;
esac
if [ ! -f "$WGPU_DIR/lib/libwgpu_native.so" ]; then
  echo "error: libwgpu_native.so not found in $WGPU_DIR/lib" >&2
  exit 1
fi

PKG="$OUT_DIR/deb-root-${ARCH}"
rm -rf "$PKG"
mkdir -p "$PKG/DEBIAN" "$PKG/usr/bin" "$PKG/usr/lib/shuddhi" \
         "$PKG/usr/share/applications" "$PKG/usr/share/icons/hicolor/256x256/apps" \
         "$PKG/usr/share/icons/hicolor/512x512/apps" "$PKG/usr/share/doc/shuddhi"

install -m755 "$BIN" "$PKG/usr/bin/shuddhi"
install -m755 "$WGPU_DIR/lib/libwgpu_native.so" "$PKG/usr/lib/shuddhi/libwgpu_native.so"
install -m644 "$ROOT/packaging/linux/shuddhi.desktop" "$PKG/usr/share/applications/shuddhi.desktop"
install -m644 "$ROOT/assets/icon-256.png" "$PKG/usr/share/icons/hicolor/256x256/apps/shuddhi.png"
install -m644 "$ROOT/assets/icon-512.png" "$PKG/usr/share/icons/hicolor/512x512/apps/shuddhi.png"
install -m644 "$ROOT/README.md" "$PKG/usr/share/doc/shuddhi/README.md"
install -m644 "$ROOT/LICENSE" "$PKG/usr/share/doc/shuddhi/copyright"
install -m644 "$ROOT/NOTICE.md" "$PKG/usr/share/doc/shuddhi/NOTICE.md"

cat > "$PKG/DEBIAN/control" <<CONTROL
Package: shuddhi
Version: $VERSION
Section: utils
Priority: optional
Architecture: $ARCH
Maintainer: Shuddhi contributors <noreply@users.noreply.github.com>
Installed-Size: $(du -sk "$PKG" | cut -f1)
Depends: libc6, libwayland-client0, libxkbcommon0, libxcb1, libxcb-randr0, libfontconfig1, libfreetype6, libharfbuzz0b, libglib2.0-0t64 | libglib2.0-0, libvulkan1
Recommends: mesa-vulkan-drivers | vulkan-icd
Description: Private link purifier — strip trackers and unwrap redirects
 Shuddhi is a native desktop app that removes tracking parameters, unwraps
 redirect / AMP / email wrappers, scrubs invisible Unicode watermarks and
 protects signed URLs and OAuth flows. Written in Blood; every byte is
 processed on-device with no network calls.
Homepage: https://github.com/Nikhiluuuuuuuuu/shuddhi-blood
CONTROL

cat > "$PKG/DEBIAN/postinst" <<'POST'
#!/bin/sh
set -e
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database -q /usr/share/applications || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -q -t /usr/share/icons/hicolor || true
fi
exit 0
POST
cat > "$PKG/DEBIAN/postrm" <<'POST'
#!/bin/sh
set -e
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database -q /usr/share/applications || true
fi
exit 0
POST
chmod 755 "$PKG/DEBIAN/postinst" "$PKG/DEBIAN/postrm"

DEB="$OUT_DIR/shuddhi_${VERSION}_${ARCH}.deb"
dpkg-deb --build --root-owner-group "$PKG" "$DEB" >/dev/null
rm -rf "$PKG"
echo "Built $DEB"
