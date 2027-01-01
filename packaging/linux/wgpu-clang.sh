#!/bin/sh
# clang wrapper for the Linux GUI build: enables the wgpu-native backend.
# By default the rpath is the absolute wgpu-native lib dir (so dev builds and
# `blood test` run straight from dist/). Package builds set
#   WGPU_RPATH='$ORIGIN/../lib/shuddhi'
# so the binary finds the bundled libwgpu_native.so next to it.
PREFIX="${WGPU_NATIVE:-$HOME/.local/wgpu-native}"
# Blood requires external package headers under a system include prefix, so
# scripts/install-wgpu-linux.sh bind-mounts the headers at /usr/local/include/wgpu-native.
INC="${WGPU_INCLUDE:-/usr/local/include/wgpu-native}"
if [ ! -f "$INC/webgpu/webgpu.h" ]; then
  INC="$PREFIX/include"
fi
RPATH="${WGPU_RPATH:-$PREFIX/lib}"
exec clang -DUI_LINUX_HAS_WGPU=1 \
  -I"$INC" -L"$PREFIX/lib" \
  -Wl,-rpath,"$RPATH" "$@"
