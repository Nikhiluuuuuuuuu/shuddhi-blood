#!/bin/sh
# Cross clang for x86_64-pc-windows-msvc with a STATIC MSVC runtime:
# the resulting .exe imports only inbox Windows DLLs (KERNEL32, WS2_32,
# bcrypt, api-ms-win-core-synch) — no VCRUNTIME140.dll / api-ms-win-crt-*.
#
# Needs an xwin tree at $XWIN_DIR (default ~/.local/xwin, see scripts/install-xwin.sh).
# Blood link line passes -lmsvcrt -lucrt -lvcruntime; a shim directory containing
# libcmt/libvcruntime/libucrt under those names is placed first on the library path.
X="${XWIN_DIR:-$HOME/.local/xwin}"
if [ ! -d "$X/crt/lib/x86_64" ]; then
  echo "win-clang: xwin tree not found at $X (run scripts/install-xwin.sh)" >&2
  exit 1
fi
WANT=0
LINK=1
for a in "$@"; do
  case "$a" in
    *windows*|*msvc*) WANT=1 ;;
    -c|-S|-E|-fsyntax-only|--version|-v|-###|-print-*|-dumpmachine|-dumpversion) LINK=0 ;;
  esac
done
[ "$WANT" = "1" ] || exec clang "$@"

SDK_INC=$(ls -d "$X"/sdk/include/*/ucrt 2>/dev/null | head -1)
SDK_ROOT=""
if [ -n "$SDK_INC" ]; then
  SDK_ROOT="${SDK_INC%/ucrt}"
fi

if [ "$LINK" = "1" ]; then
  SHIM="$X/static-shim"
  if [ ! -f "$SHIM/msvcrt.lib" ] || [ ! -f "$SHIM/vcruntime.lib" ] || [ ! -f "$SHIM/ucrt.lib" ]; then
    mkdir -p "$SHIM"
    cp "$X/crt/lib/x86_64/libcmt.lib" "$SHIM/msvcrt.lib"
    cp "$X/crt/lib/x86_64/libvcruntime.lib" "$SHIM/vcruntime.lib"
    UCRT=$(ls "$X"/sdk/lib/ucrt/x86_64/libucrt.lib 2>/dev/null | head -1)
    [ -n "$UCRT" ] || { echo "win-clang: libucrt.lib not found under $X/sdk/lib/ucrt/x86_64" >&2; exit 1; }
    cp "$UCRT" "$SHIM/ucrt.lib"
  fi
  exec clang --target=x86_64-pc-windows-msvc -fuse-ld=lld \
    -L"$SHIM" \
    -isystem "$X/crt/include" \
    -isystem "$SDK_ROOT/ucrt" \
    -isystem "$SDK_ROOT/shared" \
    -isystem "$SDK_ROOT/um" \
    -L"$X/crt/lib/x86_64" \
    -L"$X/sdk/lib/ucrt/x86_64" \
    -L"$X/sdk/lib/um/x86_64" \
    -D_MT -Wno-unused-command-line-argument "$@"
fi
exec clang --target=x86_64-pc-windows-msvc \
  -isystem "$X/crt/include" \
  -isystem "$SDK_ROOT/ucrt" \
  -isystem "$SDK_ROOT/shared" \
  -isystem "$SDK_ROOT/um" \
  -D_MT -Wno-unused-command-line-argument "$@"
