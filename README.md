# Shuddhi — a private link purifier for the desktop

**Strip tracking parameters, unwrap redirects and clean links — in a native desktop app written from scratch in [Blood](https://blood-lang.org).**

Shuddhi is a link purifier. Paste any URL and it removes tracking parameters, unwraps redirect / AMP / email-bounce wrappers, scrubs invisible Unicode watermarks, and protects anything that would break a link — signed URLs, OAuth handshakes, checkout flows, functional state. Everything runs on your device: no network calls, no telemetry, no account.

This repository is the **desktop app** (Purify · History · Knowledge · Insights) built on a ground-up Blood port of the [Shuddhi](https://github.com/Nikhiluuuuuuuuu/Shuddhi) purification engine. The engine is the same five-layer intelligence as the Rust original — verified byte-for-byte against it — and there is **no command-line tool**: Shuddhi is the app.

![Shuddhi desktop app — Purify view](docs/screenshots/purify.png)

| OAuth handshake preserved | History | Knowledge | Insights |
| --- | --- | --- | --- |
| ![Preserved](docs/screenshots/preserved.png) | ![History](docs/screenshots/history.png) | ![Knowledge](docs/screenshots/knowledge.png) | ![Insights](docs/screenshots/insights.png) |

| Empty-state welcome | Share-ready preset |
| --- | --- |
| ![Welcome](docs/screenshots/welcome.png) | ![Share ready](docs/screenshots/share_ready.png) |

---

## Results at a glance

| What | Measured |
| --- | --- |
| **Upstream URLBench (10,773 stratified URLs)** | **10,773 / 10,773 byte-exact matches** — 0 breakage, 0 missed, 0 mismatches |
| **Curated edge-case corpus (173 fixtures)** | **173 / 173** exact matches |
| **Presets verified against the Rust oracle** | `conservative` · `balanced` · `strict` · `share_ready` — all **100%** (43,784 differential comparisons) |
| **Engine latency (p50 / p99)** on the 10,773-URL suite, same machine | **25.4 µs / 39.1 µs** avg **25.6 µs** (~39k URLs/s) |
| **Rust reference** on the same suite, same machine | 29.4 µs / 50.8 µs |
| **App footprint** | Linux **1.8 MB**, Windows **2.2 MB** — native window, zero runtime dependencies |
| **Test suite** | 41 tests (`blood test`) |
| **Source** | ~7,250 lines of Blood (6,022 engine incl. 37 tests · 1,220 desktop app incl. 4 tests) |

> Numbers measured on the ARM64 Oracle VM used to build this repository, 5 iterations over the 10,773-URL suite (run-to-run variance ≈ ±10%). The parity result is deterministic.

---

## Install

Prebuilt installers are attached to every [release](https://github.com/Nikhiluuuuuuuuu/shuddhi-blood/releases/latest).

### Windows (x64)

* **Installer (recommended):** download `Shuddhi-Setup-<version>.exe` from the [latest release](https://github.com/Nikhiluuuuuuuuu/shuddhi-blood/releases/latest). It installs the desktop app per-user into `%LOCALAPPDATA%\Programs\Shuddhi`, adds Start Menu and Desktop shortcuts, registers an uninstaller, and needs no admin rights. If SmartScreen warns about an unsigned app, pick **More info → Run anyway**.
* **PowerShell one-liner** (portable install + shortcuts):

  ```powershell
  irm https://raw.githubusercontent.com/Nikhiluuuuuuuuu/shuddhi-blood/main/scripts/install.ps1 | iex
  ```

* **Portable:** `shuddhi-windows-x64.zip` (or the bare `shuddhi-windows-x64.exe`). The app links the MSVC runtime statically and imports only inbox Windows DLLs (D3D12, DirectWrite, Win32, …), so it starts on a clean Windows 10/11 without the VC++ redistributable. It is a GUI-subsystem app: no console window flashes when you launch it.

### Linux (x64 / arm64)

```sh
# Debian / Ubuntu
sudo dpkg -i shuddhi_<version>_amd64.deb        # or shuddhi_<version>_arm64.deb
# or the one-liner (any distro; installs to ~/.local with desktop entry + icon):
curl -fsSL https://raw.githubusercontent.com/Nikhiluuuuuuuuu/shuddhi-blood/main/scripts/install.sh | sh
# or portable tarball:
tar -xzf shuddhi-linux-x64.tar.gz && ./shuddhi-linux-x64/install.sh
```

Launch **Shuddhi** from your application menu (or run `shuddhi`). The package bundles `libwgpu_native.so` next to the binary and finds it through an `$ORIGIN`-relative rpath, so no extra setup is needed beyond your existing Vulkan driver (Mesa/Intel/AMD/NVIDIA).

### macOS (Apple Silicon)

* `Shuddhi-<version>.pkg` installs **Shuddhi.app** into `/Applications`; or open `Shuddhi-<version>.dmg` and drag it over; or unzip `shuddhi-macos.zip`.
* The app is unsigned; if Gatekeeper blocks it, right-click → **Open**, or run `xattr -dr com.apple.quarantine /Applications/Shuddhi.app`.
* Intel Macs: build from source (below).

### First run

Paste a link (or pick one of the samples: YouTube share, Amazon product, Figma file, Reddit thread) and the result appears instantly — re-analysed on every keystroke. Switch presets in the top bar, click **Use clean link** to copy the purified URL back into the field, and open **History**, **Knowledge** and **Insights** from the sidebar.

---

## What the app does

**Purify** — the live workspace:

* big URL field with instant re-purification (no button to press), sample links, and a clean/raw selector;
* status badges: `PURIFIED`, `ALREADY CLEAN`, `SIGNED · PRESERVED`, `UNWRAPPED ×N`, identity-leak counts and bytes saved;
* **Parameter audit**: every stripped and preserved parameter with its key, value, layer (`GUARDRAIL`, `UNWRAP`, `MODEL`, `PRIOR`, `HYGIENE`, `STRUCT`), confidence score and human-readable reason;
* **Intelligence panel**: a confidence ring, pipeline breakdown (guardrails → unwrapper → classifier → domain priors → memory → Unicode hygiene), signature / identity / host-reputation facts;
* four presets: **Paranoid**, **Balanced**, **Strict**, **Share-ready** — each maps to the engine's calibrated thresholds (share-ready also shortens Amazon product paths to `/dp/<ASIN>` and strips text-highlight fragments).

**History** — every link purified this session with host, clean URL, removed count, preset tag, one-click **Load** back into Purify, and session totals.

**Knowledge** — what the engine knows: the four presets with their thresholds and the five layers explained, with concrete key/host examples.

**Insights** — measured parity (100% on 10,773 URLBench cases and 173 fixtures), latency (p50 25.4 µs vs the Rust reference's 29.4 µs on the same machine), footprint, and a knowledge-inventory chart (63 click IDs, 37 prefix families, 58 redirect hosts, 98 functional keys, 37 auth keys, 30 carrier keys, 38 domain priors, 17 interaction terms).

Everything is computed locally by the same pure engine the tests cover; the window draws through Blood's official `ui` stack (wgpu/Vulkan on Linux, D3D12 + DirectWrite on Windows, Metal on macOS) with custom canvas artwork (logo, navigation glyphs, confidence ring, charts) and an obsidian-jade theme.

---

## How the intelligence works

The engine is a pure Blood library (`core/`, namespace `shuddhi`) with no capabilities and no dependencies. Every URL goes through five layers, then is rebuilt losslessly — kept parameters keep their exact original encoding and order.

### Layer 1 — Guardrails (protect first)

* **Signed URLs**: AWS SigV4 (`X-Amz-*`), GCS (`X-Goog-*`), Azure SAS (`sig` + `sv`/`se`/`sp`…), CloudFront (`Signature` + `Key-Pair-Id`), Imgix (`s=<hex>` with image params), Cloudinary path segments (`/s--…--/`), Stripe (`t` + `v1`), BunnyCDN tokens, Discord CDN (`ex`+`is`+`hm`), Meta/Facebook CDN (`oh`+`oe`), DocuSign. A signed URL is returned byte-for-byte untouched.
* **Auth & workflow**: OAuth/OIDC/SAML handshake keys, PKCE, capability tokens (`token`, `jwt`, `ticket`, `secret`, `*_token`), `next`/`continue`/`return_to`, action verbs (`?action=unsubscribe`), email opt-out centres, checkout/account forms, `form[field]` arrays.
* **Functional state**: `q`, `page`, `sort`, `filter`, `id`, `lang`, `view`, variants (`variant`, `sku_id`, `th`, `psc`), video/timestamp (`v`, `t=1m30s`), git `ref`, search `s` — plus context-sensitive protection (`v` only as video ID/version, `t` only as media timestamp, keyword params off item pages).

### Layer 2 — Structural unwrapping

Peels nested redirect wrappers hop by hop (up to 10): Facebook / Messenger / Instagram / Threads link shims, Google `/url` and AMP caches (`/amp/s/`, `cdn.ampproject.org/c/s/`), Outlook SafeLinks, Proofpoint v1 / v2 (`-XX` + `_` escapes) / v3 (substitution table + run-length), Bing `a1` base64, Yahoo `RU=` path segments, DuckDuckGo `uddg`, Slack redirects, vk `away.php`, Steam `linkfilter`, ESP click domains (SendGrid, HubSpot, Mailchimp, Mandrill, Klaviyo, Customer.io…). Carrier values are decoded through percent layers, quoted-printable, HTML entities, base64/base64url, hex, protocol-relative targets and JWTs with embedded URLs. Tool hosts (Wayback Machine, validators, translators) and all auth flows are never unwrapped.

### Layer 3 — 18-feature calibrated classifier

A logistic model (bias −1.65, 18 weights) scores every remaining parameter from:

* **Key morphology**: marketing/tracking/functional token weights, glued-morpheme decomposition (`trkparms`, `campid`, `mktoid`), strong-grammar prefixes and 63 exact click IDs.
* **Entropy**: Shannon entropy, normalized entropy, total bits, class transition rate, digit/upper/symbol ratios.
* **Value signatures**: click-ID envelopes (`IwAR…`, `Cj0K…`, `eyJ…` not JWT, `urn:li:`…), UUID, long hex, dense opaque blobs, compact mixed IDs, long numeric IDs, Unix timestamps, telemetry tuples, emails, flags, clean short words.
* **Context**: terminal-ID paths, tracking siblings, shared-prefix cohorts, active tracking stems.
* **17 interaction terms** that separate overloaded keys (`t`, `s`, `si`, `ref`, `tag`, `_r`…) without breaking content pages.

A **second pass** re-scores borderline parameters after sibling tracking context is known (factor-graph propagation), so one confirmed tracker can tip a cryptic neighbour.

Presets map to calibrated bands: `conservative` strip ≥ 0.90 / uncertain ≥ 0.50 · `balanced` ≥ 0.62 / ≥ 0.36 · `strict` and `share_ready` ≥ 0.55 / ≥ 0.30 (+ text-highlight fragment stripping).

### Layer 4 — Domain priors

Strictly parsed host priors (no `@` userinfo, no path confusion) for 38 services: Amazon (all regional TLDs), Flipkart, Temu, Medium, Google Docs / Drive / Play / Maps / Search, Zoom, Booking.com, Steam, Pinterest, Airbnb, Etsy, Threads, Instagram, Bilibili, Apple Music / Podcasts, YouTube, X / Twitter, LinkedIn, Spotify, TikTok, eBay, AliExpress, Substack, Netflix, Notion, WhatsApp, Zomato, NYT, Reddit, Facebook, Figma, Best Buy, Target.

### Layer 5 — On-device memory

The engine ships a per-host learning cache (serialise/parse, `core/memory.blood`) used for learned allow/deny verdicts, and the desktop app keeps the session's purification history in memory for the History view. Everything stays local; the engine never opens a socket.

### Hygiene and lossless rebuild

* Zero-width / bidi watermarks (U+200B–200F, U+202A–202E, U+2060–2064, U+2066–2069, U+FEFF, U+00AD, U+034F, U+061C, …) are stripped and reported.
* Mixed-script and punycode hosts raise homograph warnings; IDN hosts are punycode-encoded on output.
* Path segments (`/ref=…`, `;jsessionid=…`, Stack Exchange sharer IDs), fragments (`#utm_*`, `#fbclid`, optional `#:~:text=`) and dangling `?`/`#` are cleaned; E2EE fragment keys and anchors survive.
* Raw bytes are normalised the way browsers do (stray `%` → `%25`, spaces/angle brackets/quotes encoded), legacy `;`-delimited CGI queries are preserved as `;`, `&amp;` leaks and double-`?` tails are recovered, and `share_ready` shortens Amazon product paths to `/dp/<ASIN>`.

---

## Parity & performance methodology

* The **URLBench suite** (`data/urlbench_10773.json`, 10,773 cases) is exported from the Rust project's own `shuddhi_bench::build_stratified_suite()` (Shuddhi v0.5.0). The **fixture corpus** (`data/url_corpus.json`, 173 curated edge cases) is the upstream `tests/fixtures/url_corpus.json`.
* An oracle CLI was compiled from the upstream Rust `shuddhi-core` crate (`RuntimeConfig::apply_preset` + `clean_url_with_cache`) on the same machine. For every preset, both engines were run over every corpus URL and outputs compared byte-for-byte:

| Preset | Fixtures (173) | URLBench (10,773) |
| --- | ---: | ---: |
| conservative | 173 / 173 | 10,773 / 10,773 |
| balanced | 173 / 173 | 10,773 / 10,773 |
| strict | 173 / 173 | 10,773 / 10,773 |
| share_ready | 173 / 173 | 10,773 / 10,773 |

* Latency is measured per URL around `sh_clean_url` (percentile stats over the 10,773-URL suite). Reference numbers come from the upstream Rust `shuddhi-bench` binary on the same machine and suite: p50 29.4 µs, p99 50.8 µs. Blood: p50 25.4 µs, p99 39.1 µs, avg 25.6 µs (~39k URLs/s). The parity and latency runs used the same engine code that ships in the app; the corpus files are included in `data/` for reference.

Reproduce the build and checks:

```sh
make verify     # blood check, 41 tests, release GUI build, headless renders of every view
```

---

## Build from source

Requirements: [Blood 0.0.30](https://github.com/anomalyco/blood) and Clang 16+.

```sh
git clone https://github.com/Nikhiluuuuuuuuu/shuddhi-blood.git
cd shuddhi-blood

blood check && blood test
blood build --release shuddhi.app.main -o dist/shuddhi
./dist/shuddhi --demo               # open with the loaded YouTube demo link
./dist/shuddhi                      # welcome screen
```

* **Linux** GUI builds need the wgpu-native v29 backend: `./scripts/install-wgpu-linux.sh` fetches it and bind-mounts its headers at `/usr/local/include/wgpu-native` (Blood's header guard needs a system include prefix), then build with `BLOOD_CC=$PWD/packaging/linux/wgpu-clang.sh` (the `Makefile` does this for you). System libs: `libwayland-dev libxkbcommon-dev libxkbcommon-x11-dev libxcb1-dev libxcb-randr0-dev libharfbuzz-dev libfontconfig-dev libfreetype-dev libdbus-1-dev libvulkan-dev`.
* **Windows** builds natively on Windows (`blood build --release shuddhi.app.main -o dist/shuddhi-windows-x64.exe`), or cross-compiles from Linux with `make windows-cli` (xwin + static MSVC runtime wrapper; no VCRUNTIME140.dll dependency).
* **macOS** builds natively on macOS (`blood build --release shuddhi.app.main -o dist/shuddhi-macos`); `packaging/macos/build-pkg.sh` wraps it into `Shuddhi.app`, `.pkg`, `.dmg` and `.zip`.
* Optional app flags for screenshots and demos: `--demo` (preloaded link + seeded History), `--blank` (welcome state), `--tab 0..3`, `--preset conservative|balanced|strict|share_ready`, `--url <url>`, `--headless-render out.png --frames N`.

Packaging targets: `make package-linux`, `make windows-cli package-windows`, `make package-macos`, `make icons`.

---

## Project layout

```
shuddhi-blood/
├── package.blood            # engine package `shuddhi` (pure std, no entry point)
├── workspace.blood          # members: ".", "app"
├── core/                    # pure engine (namespace `shuddhi`)
│   ├── url.blood            # tolerant URL parser, lossless query segments, punycode, raw normalisation
│   ├── unicode.blood        # invisible-watermark scrubber, homograph detector, URL scanner
│   ├── context.blood        # path / flow heuristics, URL context builder
│   ├── guard.blood          # signed-URL detection, auth/workflow/functional guardrails
│   ├── priors.blood         # domain priors
│   ├── features.blood       # entropy, value signatures, key morphology, 18-feature model, interactions
│   ├── unwrap.blood         # multi-hop redirect/AMP/Proofpoint/SafeLinks/ESP unwrapping
│   ├── pathfrag.blood       # path + fragment sanitizers, share canonicalisation
│   ├── memory.blood         # per-host learning cache (serialise / parse)
│   ├── engine.blood         # 5-layer pipeline, two-pass propagation, text cleaning
│   ├── model.blood          # shared types, presets, preview helpers
│   ├── report.blood         # explain renderer, JSON export, formatting helpers
│   └── *_tests.blood        # 37 engine/unit tests
├── app/                     # desktop app package `shuddhi.app` (the product)
│   ├── ui.blood             # state, messages, four views (Purify, History, Knowledge, Insights)
│   ├── theme.blood          # obsidian + jade palette and type scale
│   ├── art.blood            # canvas logo, nav glyphs, confidence ring, knowledge chart
│   ├── ui_tests.blood       # 4 app-state tests
│   ├── assets/shuddhi.ico   # Windows icon resource (embedded in the .exe)
│   └── package.blood        # deps: shuddhi (path), ui, ui.app, ui.tokens; Windows GUI subsystem
├── assets/                  # icon-256/512/1024.png, shuddhi.ico, macOS AppIcon.iconset
├── data/                    # url_corpus.json (173), urlbench_10773.json (10,773) — MIT, from upstream
├── docs/screenshots/        # real renders of the running app
├── packaging/
│   ├── windows/             # NSIS installer (shuddhi.nsi), static-CRT cross wrapper, build script
│   ├── linux/               # .deb builder, .desktop entry, tarball install.sh, wgpu-clang wrapper
│   └── macos/               # Info.plist, AppIcon.iconset, build-pkg.sh (app, pkg, dmg, zip)
├── scripts/                 # install.sh, install.ps1, package-linux.sh, install-wgpu-linux.sh,
│                            # install-xwin.sh, gen_icons.py, verify.sh
├── Makefile
└── NOTICE.md / LICENSE
```

---

## Scope and known differences from the Rust Shuddhi

The original Rust project is a full platform product. This Blood edition is the **native desktop app over the same purification engine**:

* **In scope**: the complete 5-layer engine, the desktop app (Purify, History, Knowledge, Insights), presets, explain audit, installers for Windows, Linux (x64/arm64) and macOS (arm64).
* **Not in scope (not added)**: command-line tool, desktop dashboard widgets/tray, system-tray daemon, clipboard watcher, global hotkey, OS notifications, link broker, autostart, self-updater, signed rule packs (`rules.shuddhi`), Clean-Probe network verification / OHTTP relay, browser extension, WASM / UniFFI / Python / npm bindings, QR scanner. The engine performs no network I/O.
* **Copying the clean link**: the result field is selectable and **Use clean link** puts the purified URL back into the input field for copying — there is no OS clipboard hook in the app.
* **Benchmarks** are single-machine measurements on an ARM64 Oracle Cloud VM; treat them as indicative rather than a universal ranking.
* **Parity** is verified against the upstream engine on the upstream URLBench suite and fixture corpus across all presets. URLs outside those distributions are handled by the same ported rules, which are a faithful (not line-identical) reimplementation of the Rust code.

---

## Credits & license

MIT — see [LICENSE](LICENSE) and [NOTICE.md](NOTICE.md).

* Engine design, guardrail/prior tables, classifier weights, redirect-wrapper catalogue, fixture corpus and URLBench suite are derived from **Shuddhi** by Nikhil (MIT).
* Built with **[Blood](https://github.com/anomalyco/blood)** (MIT), using its standard library and official `ui`, `ui.app` and `ui.tokens` packages.
