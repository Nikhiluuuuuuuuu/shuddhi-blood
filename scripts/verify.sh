#!/bin/sh
# End-to-end verification for Shuddhi in Blood:
# type-check, 41-test suite (37 engine + 4 app-state), Linux release build,
# live headless render of all four views, and optional package builds.
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
if [ -z "${BLOOD_CC:-}" ]; then
  BLOOD_CC="$ROOT/packaging/linux/wgpu-clang.sh"
  export BLOOD_CC
fi

echo "== blood check =="
blood check

echo "== blood test =="
blood test

echo "== release build (Linux GUI) =="
mkdir -p dist docs/screenshots
blood build --release shuddhi.app.main -o dist/shuddhi
ls -l dist/shuddhi

echo "== headless screenshots (live app render) =="
./dist/shuddhi --demo --headless-render docs/screenshots/purify.png --frames 6 >/dev/null 2>&1
./dist/shuddhi --demo --tab 1 --headless-render docs/screenshots/history.png --frames 6 >/dev/null 2>&1
./dist/shuddhi --demo --tab 2 --headless-render docs/screenshots/knowledge.png --frames 6 >/dev/null 2>&1
./dist/shuddhi --demo --tab 3 --headless-render docs/screenshots/insights.png --frames 6 >/dev/null 2>&1
./dist/shuddhi --blank --headless-render docs/screenshots/welcome.png --frames 6 >/dev/null 2>&1
ls -l docs/screenshots/*.png

echo "verify: ok"
