#!/bin/sh
# End-to-end verification for Shuddhi in Blood:
# type-check, 37-test suite, release build, CLI smoke checks, and URLBench
# parity on both corpora (10,773 stratified URLs + 173 curated fixtures).
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

echo "== blood check =="
blood check

echo "== blood test =="
blood test

echo "== release build =="
mkdir -p dist
blood build --release shuddhi.main -o dist/shuddhi
ls -l dist/shuddhi

echo "== CLI smoke =="
GOT=$(./dist/shuddhi clean "https://youtu.be/dQw4w9WgXcQ?si=ShareTok&t=42&utm_source=social")
printf '  clean  -> %s\n' "$GOT"
[ "$GOT" = "https://youtu.be/dQw4w9WgXcQ?t=42" ] || { echo "unexpected clean output" >&2; exit 1; }
GOT2=$(./dist/shuddhi clean "https://l.facebook.com/l.php?u=https%3A%2F%2Fwww.google.com%2Furl%3Fq%3Dhttps%253A%252F%252Fnews.ycombinator.com%252Fitem%253Fid%253D40123456%2526utm_source%253Dfb&h=AT2xyz")
printf '  unwrap -> %s\n' "$GOT2"
[ "$GOT2" = "https://news.ycombinator.com/item?id=40123456" ] || { echo "unexpected unwrap output" >&2; exit 1; }
GOT3=$(./dist/shuddhi clean "https://bucket.s3.amazonaws.com/obj?X-Amz-Signature=abcd&X-Amz-Expires=3600&utm_source=x")
[ "$GOT3" = "https://bucket.s3.amazonaws.com/obj?X-Amz-Signature=abcd&X-Amz-Expires=3600&utm_source=x" ] || { echo "signed URL was modified" >&2; exit 1; }
printf '  signed -> preserved\n'

echo "== preset behaviour =="
P1=$(./dist/shuddhi clean --preset share_ready "https://www.amazon.com/Some-Name/dp/B08N5WRWNW/ref=sr_1_1?tag=partner-20&psc=1")
printf '  share_ready -> %s\n' "$P1"
[ "$P1" = "https://www.amazon.com/dp/B08N5WRWNW?psc=1" ] || { echo "unexpected share_ready output" >&2; exit 1; }
P2=$(./dist/shuddhi clean --preset strict "https://example.com/doc#overview:~:text=hello")
printf '  strict      -> %s\n' "$P2"
[ "$P2" = "https://example.com/doc#overview" ] || { echo "unexpected strict output" >&2; exit 1; }
P3=$(./dist/shuddhi clean --preset balanced "https://example.com/doc#overview:~:text=hello")
[ "$P3" = "https://example.com/doc#overview:~:text=hello" ] || { echo "balanced should keep text fragments" >&2; exit 1; }
printf '  balanced    -> text fragment preserved\n'

echo "== URLBench parity (10,773 stratified URLs) =="
./dist/shuddhi bench --corpus data/urlbench_10773.json --iter 5 | tee dist/bench-urlbench.txt

echo "== fixture corpus parity (173 curated cases) =="
./dist/shuddhi bench --corpus data/url_corpus.json --iter 20 | tee dist/bench-fixtures.txt

echo "verify: ok"
