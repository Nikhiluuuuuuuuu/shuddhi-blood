# Shuddhi in Blood

**A zero-dependency URL tracker remover, redirect unwrapper and privacy engine — rewritten from Rust to [Blood](https://blood-lang.org).**

Shuddhi is a link purifier: it strips tracking parameters, unwraps redirect / AMP / email-bounce wrappers, scrubs invisible Unicode watermarks, and protects anything that would break a link — signed URLs, OAuth handshakes, checkout flows, functional state.

This repository is a ground-up Blood port of the [Shuddhi](https://github.com/Nikhiluuuuuuuuu/Shuddhi) engine: the same five-layer intelligence, the same decisions, a smaller and faster binary. It ships as a **backend engine + command-line tool only** — no GUI, no dashboard, no network calls — matching the scope of the original backend before the platform shell was built around it.

---

## Results at a glance

| What | Measured |
| --- | --- |
| **Upstream URLBench (10,773 stratified URLs)** | **10,773 / 10,773 byte-exact matches** — 0 breakage, 0 missed, 0 mismatches |
| **Curated edge-case corpus (173 fixtures)** | **173 / 173** exact matches |
| **Presets verified against the Rust oracle** | `conservative` · `balanced` · `strict` · `share_ready` — all **100%** (43,784 differential comparisons) |
| **Latency (p50 / p99)** on the 10,773-URL suite, same machine | **25.4 µs / 39.1 µs** avg **25.6 µs** (~39k URLs/s) |
| **Rust reference** on the same suite, same machine | 29.4 µs / 50.8 µs |
| **CLI binary** | **~592 KiB / 607 KB** (`shuddhi`), zero runtime dependencies |
| **Test suite** | 37 tests (`blood test`) |
| **Source** | ~6,850 lines of Blood (6,022 engine incl. 37 tests · 829 CLI) |

> Numbers measured on the ARM64 Oracle VM used to build this repository, 5 iterations over the 10,773-URL suite (run-to-run variance ≈ ±10%). The parity result is deterministic.

---

## Install

Prebuilt binaries and installers are attached to every [release](https://github.com/Nikhiluuuuuuuuu/shuddhi-blood/releases/latest). Shuddhi is a command-line tool: on Windows the installer (or the portable `.exe`) provides a `shuddhi` command and a Start Menu shortcut; launching it with no arguments opens an **interactive prompt window** where you paste a link and press Enter.

### Windows (x64)

* **Installer (recommended):** download `Shuddhi-Setup-<version>.exe` from the [latest release](https://github.com/Nikhiluuuuuuuuu/shuddhi-blood/releases/latest). It installs per-user into `%LOCALAPPDATA%\Programs\Shuddhi`, adds `shuddhi` to your PATH, creates Start Menu and Desktop shortcuts, registers an uninstaller, and needs no admin rights. If SmartScreen warns about an unsigned app, pick **More info → Run anyway**.
* **PowerShell one-liner:**

  ```powershell
  irm https://raw.githubusercontent.com/Nikhiluuuuuuuuu/shuddhi-blood/main/scripts/install.ps1 | iex
  ```

* **Portable:** `shuddhi-windows-x64.zip` (or the bare `shuddhi-windows-x64.exe`). The binary links the MSVC runtime statically and imports only inbox Windows DLLs, so it starts on a clean Windows 10/11 without the VC++ redistributable.
* Open a **new** terminal afterwards and run `shuddhi help` — or just `shuddhi` for the interactive prompt.

### Linux

```sh
# Debian / Ubuntu (amd64 or arm64)
sudo dpkg -i shuddhi_<version>_amd64.deb        # or shuddhi_<version>_arm64.deb
shuddhi --version

# One-liner for any distro (Linux x64/arm64, macOS arm64) — installs to ~/.local/bin
curl -fsSL https://raw.githubusercontent.com/Nikhiluuuuuuuuu/shuddhi-blood/main/scripts/install.sh | sh

# Portable tarball
tar -xzf shuddhi-linux-x64.tar.gz && ./shuddhi-linux-x64/install.sh
```

### macOS (Apple Silicon)

* `Shuddhi-<version>.pkg` installs `/usr/local/bin/shuddhi`; or unzip `shuddhi-macos.zip` and run `./install.sh`.
* The binaries are unsigned; if Gatekeeper complains: `xattr -d com.apple.quarantine /usr/local/bin/shuddhi`.
* Intel Macs: build from source (`blood build --release shuddhi.main -o shuddhi`).

### First run

```sh
shuddhi "https://youtu.be/dQw4w9WgXcQ?si=ShareTok&t=42&utm_source=social"
# https://youtu.be/dQw4w9WgXcQ?t=42
shuddhi explain "https://…"
shuddhi          # interactive prompt: paste links, "preset strict", "explain <url>", "exit"
```

---

## Build from source

Requirements: [Blood 0.0.30](https://github.com/anomalyco/blood) and Clang 16+ (`blood --version`). The CLI needs no external packages, no UI libraries, no network.

```sh
git clone https://github.com/Nikhiluuuuuuuuu/shuddhi-blood.git
cd shuddhi-blood

blood check && blood test
blood build --release shuddhi.main -o dist/shuddhi
```

```sh
./dist/shuddhi clean "https://youtu.be/dQw4w9WgXcQ?si=ShareTok&t=42&utm_source=social"
# https://youtu.be/dQw4w9WgXcQ?t=42

./dist/shuddhi explain "https://l.facebook.com/l.php?u=https%3A%2F%2Fwww.youtube.com%2Fwatch%3Fv%3DdQw4w9WgXcQ%26si%3DShareTok123%26t%3D42s%26utm_source%3Dnewsletter%26feature%3Dshared%26fbclid%3DIwAR2abc&h=AT2xyz"
```

```
◆ Shuddhi  link purification report
  preset balanced  ·  102.6 µs  ·  140 bytes saved

  in   https://l.facebook.com/l.php?u=https%3A%2F%2Fwww.youtube.com%2Fwatch%3Fv%3DdQw4w9WgXcQ%26si%3DShareTok123%26t%3D42s%26utm_source%3Dnewsletter%26featur…
  out  https://www.youtube.com/watch?v=dQw4w9WgXcQ&t=42s

  pipeline
    ✓ layer 1  guardrails   security · workflow · functional checks
    ✓ layer 2  unwrapper    1 hop(s) unwrapped
    ✓ layer 3  classifier   5 removed · 2 kept
    ✓ layer 4  memory/prior www.youtube.com

  removed (5)
    − wrapper        unwrap(u) from l.facebook.com  layer2.unwrapper  0.99  unwrapped redirect/AMP tracking hop
    − si             ShareTok123                    layer4.prior      0.97  YouTube share-source ID (links sharer and recipient accounts)
    − utm_source     newsletter                     layer3.classifier 1.00  tracking key grammar (p=1.00)
    − feature        shared                         layer4.prior      0.97  YouTube feature or referral attribution parameter
    − fbclid         IwAR2abc                       layer3.classifier 1.00  tracking key grammar (p=1.00)

  kept (2)
    + v              dQw4w9WgXcQ                   layer1.guardrail  0.99  YouTube playback or playlist identifier
    + t              42s                            layer1.guardrail  0.99  YouTube playback or playlist identifier

  hops
    1. unwrap(u) from l.facebook.com

  privacy  1 identity-leaking token(s) removed — the sharer account is no longer linked.
```

---

## CLI reference

| Command | What it does |
| --- | --- |
| `clean [url\|-]` | Cleans one URL (or text/URLs from stdin) and prints the result |
| `explain [url\|-]` | Full audit: every removed and kept parameter with layer, confidence, entropy and reason |
| `scan [text\|-]` | Cleans every URL embedded in free text (clipboard, notes, mail) |
| `batch` | One URL per stdin line → one cleaned URL per stdout line (for scripts and parity tests) |
| `bench [--corpus FILE] [--iter N]` | Runs the built-in corpus or a JSON fixture corpus and reports exact-match + latency percentiles |
| `rules` | Prints the engine's knowledge base (layers, domains, presets) |
| `stats` | Lifetime counters from `~/.local/share/shuddhi` |
| `allow <host> <key>` / `deny <host> <key>` | Teach a persistent per-host exception (applied before the classifier) |
| `undo` | Restores the last cleaned URL and remembers the exception |
| `doctor` | Self-check: version, data dir, memory rules, engine smoke test, latency |
| `version`, `help` | — |

Options: `--preset conservative|balanced|strict|share_ready` · `--json` · `--color` · `--corpus <file>` · `--iter <n>` · `--max-depth <n>` (default 10).

Examples:

```sh
pbpaste | shuddhi clean -                      # clean everything on the clipboard
shuddhi explain --json "https://…" | jq .      # machine-readable audit
shuddhi batch --preset strict < urls.txt > clean.txt
shuddhi bench --corpus data/url_corpus.json --iter 20
shuddhi bench --corpus data/urlbench_10773.json --iter 5
```

`clean` writes only the cleaned URL to stdout, so it composes in pipelines (`shuddhi clean "$url" | xargs open`). `explain --json` exposes per-parameter `{key, value, location, label, confidence, entropy_bits, source, reason, impact}` records, hops, warnings, timing and byte savings.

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

Per-host `allow` / `deny` verdicts (`~/.local/share/shuddhi/memory.tsv`) override the classifier, and every clean is counted for `shuddhi stats`. `shuddhi undo` restores the previous URL and remembers the exception. Everything stays in local files; the engine never opens a socket.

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

* Latency is measured by `shuddhi bench` (per-URL `std.perf.now_ns()` around `sh_clean_url`, then percentiles). Reference numbers come from the upstream Rust `shuddhi-bench` binary on the same machine and suite: p50 29.4 µs, p99 50.8 µs. Blood: p50 25.4 µs, p99 39.1 µs, avg 25.6 µs (~39k URLs/s).

Reproduce everything:

```sh
make verify     # check, 37 tests, release build, both benches, CLI smoke checks
```

---

## Project layout

```
shuddhi-blood/
├── package.blood            # package `shuddhi` (engine + CLI) — pure std only
├── workspace.blood
├── main.blood               # CLI: clean/explain/scan/batch/bench/rules/stats/allow/deny/undo/doctor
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
│   ├── report.blood         # human explain renderer, JSON export, corpus type
│   └── *_tests.blood        # 37 unit/engine tests
├── data/
│   ├── url_corpus.json      # 173 curated fixture cases (from upstream Shuddhi, MIT)
│   └── urlbench_10773.json  # 10,773-case stratified URLBench suite (exported from upstream, MIT)
├── packaging/
│   ├── windows/shuddhi.nsi  # NSIS per-user installer (Start Menu, PATH, uninstaller)
│   ├── windows/win-clang.sh # x86_64 Windows cross build with static MSVC runtime
│   ├── linux/build-deb.sh   # .deb builder (amd64 / arm64) + bash/zsh completions
│   └── macos/build-pkg.sh   # .pkg installer + portable .zip
├── scripts/
│   ├── install.sh           # curl-able installer (Linux / macOS)
│   ├── install.ps1          # PowerShell installer (Windows)
│   ├── package-linux.sh     # binary + tar.gz + zip + .deb
│   ├── install-xwin.sh      # fetch xwin (MSVC CRT + Windows SDK) for cross builds
│   └── verify.sh            # end-to-end verification
├── Makefile
└── NOTICE.md / LICENSE
```

---

## Scope and known differences from the Rust Shuddhi

The original Rust project is a full platform product. This Blood edition deliberately ports the **purification engine and CLI** only:

* **In scope**: the complete 5-layer engine, text scanning, presets, learning-memory overrides, explain/JSON reporting, benchmarks, the `shuddhi` CLI and its interactive prompt.
* **Not in scope (not added)**: desktop dashboard/GUI (the app is a terminal program only), system-tray daemon, clipboard watcher, global hotkey, OS notifications, link broker, autostart, self-updater, signed rule packs (`rules.shuddhi`), Clean-Probe network verification / OHTTP relay, browser extension, WASM / UniFFI / Python / npm bindings, QR scanner, installers. The engine performs no network I/O.
* **Benchmarks** are single-machine measurements on an ARM64 Oracle Cloud VM; treat them as indicative rather than a universal ranking.
* **Parity** is verified against the upstream engine on the upstream URLBench suite and fixture corpus across all presets. URLs outside those distributions are handled by the same ported rules, which are a faithful (not line-identical) reimplementation of the Rust code.

---

## Credits & license

MIT — see [LICENSE](LICENSE) and [NOTICE.md](NOTICE.md).

* Engine design, guardrail/prior tables, classifier weights, redirect-wrapper catalogue, fixture corpus and URLBench suite are derived from **Shuddhi** by Nikhil (MIT).
* Built with **[Blood](https://github.com/anomalyco/blood)** (MIT).
