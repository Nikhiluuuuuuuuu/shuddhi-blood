#!/usr/bin/env bash
# Build a Debian/Ubuntu .deb for Shuddhi from a Linux binary.
# Usage: packaging/linux/build-deb.sh <binary> <version> <arch: amd64|arm64> [out-dir]
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BIN="${1:?binary path required}"
VERSION="${2:?version required}"
ARCH="${3:?arch required (amd64|arm64)}"
OUT_DIR="${4:-$ROOT/dist}"

if [ ! -x "$BIN" ]; then
  echo "error: binary not found or not executable: $BIN" >&2
  exit 1
fi
case "$ARCH" in
  amd64|arm64) ;;
  *) echo "error: unsupported deb arch '$ARCH' (use amd64 or arm64)" >&2; exit 1 ;;
esac

PKG="$OUT_DIR/deb-root-${ARCH}"
rm -rf "$PKG"
mkdir -p "$PKG/DEBIAN" "$PKG/usr/bin" "$PKG/usr/share/bash-completion/completions" \
         "$PKG/usr/share/doc/shuddhi" "$PKG/usr/share/zsh/vendor-completions"

install -m755 "$BIN" "$PKG/usr/bin/shuddhi"
install -m644 "$ROOT/packaging/linux/shuddhi.bash" "$PKG/usr/share/bash-completion/completions/shuddhi"
cat > "$PKG/usr/share/zsh/vendor-completions/_shuddhi" <<'ZSH'
#compdef shuddhi
_shuddhi() {
  local -a cmds
  cmds=(clean explain scan batch bench rules stats allow deny undo doctor version help)
  if (( CURRENT == 2 )); then
    _describe 'command' cmds
    return
  fi
  case ${words[CURRENT-1]} in
    --preset) _values 'preset' conservative balanced strict share_ready ;;
  esac
}
_shuddhi "$@"
ZSH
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
Depends: libc6
Description: Zero-dependency URL tracker remover, redirect unwrapper and privacy engine
 Shuddhi strips tracking parameters, unwraps redirect / AMP / email-bounce
 wrappers, scrubs invisible Unicode watermarks and protects signed URLs and
 OAuth flows. Written in Blood, offline, no network calls.
Homepage: https://github.com/Nikhiluuuuuuuuu/shuddhi-blood
CONTROL

DEB="$OUT_DIR/shuddhi_${VERSION}_${ARCH}.deb"
dpkg-deb --build --root-owner-group "$PKG" "$DEB" >/dev/null
rm -rf "$PKG"
echo "Built $DEB"
