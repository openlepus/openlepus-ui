<img src="logo.svg" width="96" height="96" alt="OpenLepus UI">

# OpenLepus UI

<p>
  <a href="https://github.com/openlepus/openlepus-ui/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://github.com/openlepus/openlepus-ui/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI on main"></a>
  <a href="https://coveralls.io/github/openlepus/openlepus-ui?branch=main"><img src="https://coveralls.io/repos/github/openlepus/openlepus-ui/badge.svg?branch=main" alt="Line coverage on main"></a>
  <a href="https://github.com/openlepus/openlepus-ui/releases/latest"><img src="https://img.shields.io/github/v/release/openlepus/openlepus-ui" alt="Latest release"></a>
  <a href="https://mooncakes.io/docs/openlepus/ui"><img src="https://img.shields.io/badge/Mooncakes-openlepus%2Fui-6954ba" alt="Mooncakes package"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache_2.0-blue" alt="License: Apache 2.0"></a>
</p>

[简体中文](README_zh_CN.md) · [Architecture](docs/architecture.md) · [Roadmap](docs/roadmap.md) · [Contributing](CONTRIBUTING.md)

OpenLepus UI is a MoonBit toolkit for real-time web dashboards. Its primary validation target is [OpenLepus](https://github.com/openlepus/openlepus). [Insight](https://github.com/openlepus/openlepus-insight) provides reference scenarios.

The goal is to generate static HTML and CSS at build time and update only affected regions in JS or Wasm-GC. Product teams keep their data models, protocols and pages.

Install the latest published version with `moon add openlepus/ui`. The [native compiler and browser API](browser/README.md) require 0.1.0 or later. If you use 0.0.2, read the [migration guide](browser/README.md#migration-from-002) before upgrading.

APIs may change in 0.x. See the [CSS guide](docs/css.md). To verify the complete build from a repository checkout, install development dependencies and run `tools/test-bundle.sh`.

Run `moon run examples/showcase` to emit six standalone HTML documents (shared then per-component CSS), one per line (English, Simplified Chinese, Arabic in each group). Both density variants work without JavaScript. The controls are static examples.

[Apache License 2.0](LICENSE)

## Experiments

- [Live projections and queries](docs/live.md) use signals for selective updates and reject late replies.
- [Browser boundary](browser/README.md) pairs MoonBit JS and Wasm-GC entries with a small JavaScript host. Run `tools/test-browser.sh host` for the isolated EventSource and resource lifetime check.
- [Static showcase](examples/showcase/main.mbt) compares shared and per-component Luna CSS. Run `node tests/browser/showcase.cjs` to compare both in Chromium.

Use the [CI toolchain](.github/workflows/ci.yml) and `npm ci --ignore-scripts` for browser probes. Set CHROME to override the browser executable. The examples use synthetic data.
