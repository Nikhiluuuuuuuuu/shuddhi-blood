#!/bin/sh
# Cross clang for x86_64-pc-windows-msvc with a STATIC MSVC runtime.
#
# The resulting .exe imports only inbox Windows DLLs (KERNEL32, USER32, d3d12,
# dwrite, ...) — no VCRUNTIME140.dll and no api-ms-win-crt-* needed.
#
# Needs an xwin tree (scripts/install-xwin.sh). Blood's external-package header
# guard requires xwin under a system include prefix (/usr/local/include/xwin
# bind mount); falls back to ~/.local/xwin otherwise. Blood links with
# -lmsvcrt -lucrt -lvcruntime, so a shim directory holding libcmt /
# libvcruntime / libucrt under those names is put first on the library path,
# and -fms-runtime-lib=static (inserted before any `--` separator) switches
# the preprocessed headers to non-dllimport declarations.
X_DEFAULT=""
if [ -n "${XWIN_DIR:-}" ]; then
  X_DEFAULT="$XWIN_DIR"
elif [ -d /usr/local/include/xwin/sdk/lib/ucrt ]; then
  X_DEFAULT="/usr/local/include/xwin"
else
  X_DEFAULT="$HOME/.local/xwin"
fi
if [ ! -d "$X_DEFAULT/crt/lib/x86_64" ]; then
  echo "win-clang: xwin tree not found at $X_DEFAULT (run scripts/install-xwin.sh)" >&2
  exit 1
fi
exec python3 - "$X_DEFAULT" "$@" <<'PY'
import glob
import os
import shutil
import subprocess
import sys

x = sys.argv[1]
args = sys.argv[2:]
if not any(("windows" in a) or ("msvc" in a) for a in args):
    sys.exit(subprocess.call(["clang"] + args))

# Flags that take a separate value argument (so the value is not mistaken for an input).
VALUE_FLAGS = {"-o", "-x", "-isystem", "-I", "-L", "-MF", "-MT", "-MQ", "-include", "-imacros"}
NON_LINK = {"-c", "-S", "-E", "-M", "-MM", "-MMD", "-MD", "-fsyntax-only", "--version",
            "-v", "-###", "-dumpmachine", "-dumpversion"}
PRE_FLAGS = {"-E", "-M", "-MM", "-MMD", "-MD"}

link = True
pre = False
skip = False
for a in args:
    if skip:
        skip = False
        continue
    if a == "--":
        break
    if a in VALUE_FLAGS:
        skip = True
        continue
    if a in NON_LINK or a.startswith("-print-"):
        link = False
        if a in PRE_FLAGS:
            pre = True

ucrt_inc = sorted(glob.glob(os.path.join(x, "sdk", "include", "*", "ucrt")))
sdk_root = os.path.dirname(ucrt_inc[-1]) if ucrt_inc else os.path.join(x, "sdk", "include")
shim = os.environ.get("XWIN_SHIM") or os.path.expanduser("~/.local/xwin-shim")
need_shim = not all(os.path.isfile(os.path.join(shim, n)) for n in ("msvcrt.lib", "vcruntime.lib", "ucrt.lib"))
if need_shim:
    os.makedirs(shim, exist_ok=True)
    shutil.copyfile(os.path.join(x, "crt", "lib", "x86_64", "libcmt.lib"), os.path.join(shim, "msvcrt.lib"))
    shutil.copyfile(os.path.join(x, "crt", "lib", "x86_64", "libvcruntime.lib"), os.path.join(shim, "vcruntime.lib"))
    libucrt = sorted(glob.glob(os.path.join(x, "sdk", "lib", "ucrt", "*", "libucrt.lib")))
    if not libucrt:
        sys.stderr.write("win-clang: libucrt.lib not found under sdk/lib/ucrt\n")
        sys.exit(1)
    shutil.copyfile(libucrt[-1], os.path.join(shim, "ucrt.lib"))

common = [
    "--target=x86_64-pc-windows-msvc",
    "-D_MT", "-Wno-unused-command-line-argument",
    "-isystem", os.path.join(x, "crt", "include"),
    "-isystem", os.path.join(sdk_root, "ucrt"),
    "-isystem", os.path.join(sdk_root, "shared"),
    "-isystem", os.path.join(sdk_root, "um"),
]
if link:
    common += [
        "-fuse-ld=lld",
        "-L" + shim,
        "-L" + os.path.join(x, "crt", "lib", "x86_64"),
        "-L" + os.path.join(x, "sdk", "lib", "ucrt", "x86_64"),
        "-L" + os.path.join(x, "sdk", "lib", "um", "x86_64"),
    ]

# Drop Blood's dynamic-runtime flag; re-add the static one before `--` (or at the end).
clean = [a for a in args if not a.startswith("-fms-runtime-lib=")]
if link or pre:
    if "--" in clean:
        idx = clean.index("--")
        clean = clean[:idx] + ["-fms-runtime-lib=static"] + clean[idx:]
    else:
        clean = clean + ["-fms-runtime-lib=static"]

sys.exit(subprocess.call(["clang"] + common + clean))
PY
