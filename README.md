# OpenLepus UI

[简体中文](README_zh_CN.md) · [Architecture](docs/architecture.md) · [Roadmap](docs/roadmap.md) · [Contributing](CONTRIBUTING.md)

OpenLepus UI is a planned MoonBit toolkit for real-time web dashboards. Its primary validation target is [OpenLepus](https://github.com/openlepus/openlepus). [Insight](https://github.com/openlepus/openlepus-insight) provides reference scenarios.

The goal is to generate static HTML and CSS at build time and update only affected regions in Wasm-GC. Product teams keep their data models, protocols and pages.

**Experimental** — The typed CSS package is available in source form. No stable API or package release yet. See the [CSS guide](docs/css.md).

Run `moon run build/showcase` to emit six standalone HTML documents (optimized then readable), one per line (English, Simplified Chinese, Arabic in each group). Both density variants work without JavaScript. The controls are static examples.

[Apache License 2.0](LICENSE)

## Experiments

- [Live projections and queries](docs/live.md) use signals for selective updates and reject late replies.
- [Browser boundary](browser/README.md) pairs a Wasm-GC package with a small JavaScript host. Run `moon run tools/host.mbtx` for the isolated EventSource and resource lifetime check.
- [Static showcase](build/showcase/main.mbt) emits optimized and readable pages. Run `moon run tools/showcase.mbtx` to compare both in Chromium.

Use the [CI toolchain](.github/workflows/ci.yml) and `npm ci --ignore-scripts` for browser probes. Set CHROME to override the browser executable. The examples use synthetic data.
