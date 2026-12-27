# OpenLepus UI

[简体中文](README_zh_CN.md) · [Architecture](docs/architecture.md) · [Roadmap](docs/roadmap.md) · [Contributing](CONTRIBUTING.md)

OpenLepus UI is a planned MoonBit toolkit for real-time web dashboards. Its primary validation target is [OpenLepus](https://github.com/openlepus/openlepus). [Insight](https://github.com/openlepus/openlepus-insight) provides reference scenarios.

The goal is to generate static HTML and CSS at build time and update only affected regions in Wasm-GC. Product teams keep their data models, protocols and pages.

**Experimental** — The typed CSS package is available in source form. No stable API or package release yet. See the [CSS guide](docs/css.md).

Run `moon run build/showcase` to emit six standalone HTML documents (optimized then readable), one per line (English, Simplified Chinese, Arabic in each group). Both density variants work without JavaScript. The controls are static examples.

[Apache License 2.0](LICENSE)
