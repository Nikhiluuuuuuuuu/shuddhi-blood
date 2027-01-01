# Shuddhi in Blood — build, test and benchmark helpers (Blood toolchain v0.0.30).
# The CLI is pure Blood std: no external packages, no UI libraries, no network.

BLOOD ?= blood

.PHONY: check test build bench verify install clean

check:
	$(BLOOD) check

test:
	$(BLOOD) test

build:
	mkdir -p dist
	$(BLOOD) build --release shuddhi.main -o dist/shuddhi

bench: build
	./dist/shuddhi bench --corpus data/urlbench_10773.json --iter 5
	./dist/shuddhi bench --corpus data/url_corpus.json --iter 20

verify:
	scripts/verify.sh

install: build
	install -Dm755 dist/shuddhi "$(HOME)/.local/bin/shuddhi"

clean:
	rm -rf dist
