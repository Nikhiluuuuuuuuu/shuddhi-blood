# NOTICE

Shuddhi — Blood Edition is distributed under the MIT License (see `LICENSE`).

## Derivation from Shuddhi (Rust)

This project is a Blood reimplementation of the purification engine from
**Shuddhi** <https://github.com/Nikhiluuuuuuuuu/Shuddhi> (MIT, Copyright (c) 2026 Nikhil).

Derived, ported or reproduced from the upstream project, under the MIT License:

- the five-layer engine design (signed-URL/auth/workflow/functional guardrails,
  structural redirect unwrapping, calibrated feature classifier, domain priors,
  learning memory, path/fragment sanitizers);
- guardrail key tables, 63 exact click-ID keys and 37 tracking prefixes, scoring
  token weights, 18 classifier weights and bias, 17 interaction terms, signed-URL
  detection rules (AWS/GCS/Azure SAS/CloudFront/Imgix/Cloudinary/Stripe/BunnyCDN/
  Discord/Meta/DocuSign);
- redirect/ESP bounce host catalogue, carrier-key scoping rules, Proofpoint v1–v3
  decoding rules, AMP/Yahoo/Bing/SafeLinks handling;
- domain-prior vocabularies for the services listed in the README;
- `data/url_corpus.json` — the upstream `tests/fixtures/url_corpus.json` fixture
  corpus (173 curated cases);
- `data/urlbench_10773.json` — the 10,773-case stratified URLBench suite exported
  from the upstream `shuddhi-bench` crate (`build_stratified_suite()`).

The Blood implementation (`core/`, `app/`) is original code written
for this repository; it reproduces the upstream decisions and is verified against
the upstream engine across all presets (see README).

## Blood toolchain

Built with **Blood** <https://github.com/anomalyco/blood> (MIT, the Blood language
and toolchain, v0.0.30). The engine depends only on Blood's standard library;
the desktop app uses Blood's official `ui`, `ui.app` and `ui.tokens` packages
(MIT, same repository), locked in `package.lock`.

The Linux build bundles `libwgpu_native.so` from **wgpu-native** v29
<https://github.com/gfx-rs/wgpu-native> (Apache-2.0 OR MIT), used through
Blood's `ui` renderer.
