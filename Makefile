# Shuddhi in Blood — build, test, package and release helpers (Blood v0.0.30).
# The product is the native desktop app (`shuddhi.app.main`); the engine lives
# in core/ (namespace `shuddhi`, zero dependencies).

BLOOD ?= blood
VERSION := $(shell sed -n 's/.*version: "\(.*\)"/\1/p' package.blood | head -1)
DEB_ARCH := $(shell dpkg --print-architecture 2>/dev/null || echo amd64)
WGPU_CC ?= packaging/linux/wgpu-clang.sh

.PHONY: icons check test build run-headless verify install clean package-linux windows-cli package-windows package-macos

icons:
	python3 scripts/gen_icons.py

check:
	BLOOD_CC="$(WGPU_CC)" $(BLOOD) check

test:
	BLOOD_CC="$(WGPU_CC)" $(BLOOD) test

build:
	mkdir -p dist
	BLOOD_CC="$(WGPU_CC)" $(BLOOD) build --release shuddhi.app.main -o dist/shuddhi

# Render a headless screenshot of the live app (needs a Vulkan adapter; lavapipe works).
run-headless: build
	./dist/shuddhi --demo --headless-render docs/screenshots/purify.png --frames 6

verify:
	scripts/verify.sh

# Debian/Ubuntu + tarball/zip: dist/shuddhi-linux-<cpu>{,.tar.gz,.zip} + .deb
# Built with an $ORIGIN-relative rpath so the bundled libwgpu_native.so is found.
package-linux:
	mkdir -p dist
	BLOOD_CC="$(WGPU_CC)" WGPU_RPATH='$$ORIGIN/../lib/shuddhi' $(BLOOD) build --release shuddhi.app.main -o dist/shuddhi
	./scripts/package-linux.sh dist/shuddhi "$(VERSION)" "$(DEB_ARCH)"

# Windows portable GUI exe via xwin cross toolchain (static MSVC runtime, GUI subsystem)
windows-cli:
	mkdir -p dist
	./scripts/install-xwin.sh
	BLOOD_CC="$(CURDIR)/packaging/windows/win-clang.sh" $(BLOOD) build --release shuddhi.app.main \
		--target x86_64-pc-windows-msvc -o dist/shuddhi-windows-x64.exe

# Windows NSIS setup.exe + portable zip (needs dist/shuddhi-windows-x64.exe + makensis)
package-windows:
	./packaging/windows/build-installer.sh "$(VERSION)"

# macOS Shuddhi.app + .pkg + .dmg + .zip (must run on macOS with dist/shuddhi-macos)
package-macos:
	./packaging/macos/build-pkg.sh "$(VERSION)"

install: build
	install -Dm755 dist/shuddhi "$(HOME)/.local/bin/shuddhi"
	mkdir -p "$(HOME)/.local/lib/shuddhi"
	install -m755 "$${WGPU_NATIVE:-$$HOME/.local/wgpu-native}/lib/libwgpu_native.so" "$(HOME)/.local/lib/shuddhi/libwgpu_native.so"
	install -Dm644 assets/icon-256.png "$(HOME)/.local/share/icons/hicolor/256x256/apps/shuddhi.png"
	install -Dm644 assets/icon-512.png "$(HOME)/.local/share/icons/hicolor/512x512/apps/shuddhi.png"
	mkdir -p "$(HOME)/.local/share/applications"
	install -m644 packaging/linux/shuddhi.desktop "$(HOME)/.local/share/applications/shuddhi.desktop"

clean:
	rm -rf dist
