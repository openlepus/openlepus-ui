# OpenLepus UI

[简体中文](README_zh_CN.md) · [Architecture](docs/architecture.md) · [Roadmap](docs/roadmap.md) · [Contributing](CONTRIBUTING.md)

OpenLepus UI is a planned MoonBit toolkit for real-time web dashboards. Its primary validation target is [OpenLepus](https://github.com/openlepus/openlepus). [Insight](https://github.com/openlepus/openlepus-insight) provides reference scenarios.

The goal is to generate static HTML and CSS at build time and update only affected regions in Wasm-GC. Product teams keep their data models, protocols and pages.

**Experimental** — The typed CSS package is available in source form. No stable API or package release yet. See the [CSS guide](docs/css.md).

The first shared example will show a metric and a status panel at two densities. Live updates and historical queries follow once static rendering works.

[Apache License 2.0](LICENSE)
