# Shuddhi in Blood — build, test, package and release helpers (Blood v0.0.30).
# The CLI is pure Blood std: no external packages, no UI libraries, no network.

BLOOD ?= blood
VERSION := $(shell sed -n 's/.*version: "\(.*\)"/\1/p' package.blood | head -1)
DEB_ARCH := $(shell dpkg --print-architecture 2>/dev/null || echo amd64)

.PHONY: check test build bench verify install clean package-linux package-windows windows-cli package-macos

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

# Debian/Ubuntu: builds dist/shuddhi-linux-<cpu> (+ .tar.gz, .zip, .deb)
package-linux: build
	./scripts/package-linux.sh dist/shuddhi "$(VERSION)" "$(DEB_ARCH)"

# Windows portable exe via xwin cross toolchain (static MSVC runtime)
windows-cli:
	mkdir -p dist
	./scripts/install-xwin.sh
	BLOOD_CC="$(CURDIR)/packaging/windows/win-clang.sh" $(BLOOD) build --release shuddhi.main \
		--target x86_64-pc-windows-msvc -o dist/shuddhi-windows-x64.exe

# Windows NSIS setup.exe + portable zip (needs dist/shuddhi-windows-x64.exe + makensis)
package-windows:
	./packaging/windows/build-installer.sh "$(VERSION)"

# macOS .pkg + .zip (must run on macOS with dist/shuddhi-macos built)
package-macos:
	./packaging/macos/build-pkg.sh "$(VERSION)"

install: build
	install -Dm755 dist/shuddhi "$(HOME)/.local/bin/shuddhi"
	install -Dm644 packaging/linux/shuddhi.bash "$(HOME)/.local/share/bash-completion/completions/shuddhi"

clean:
	rm -rf dist
