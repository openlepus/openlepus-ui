# OpenLepus UI

[简体中文](README_zh_CN.md) · [Architecture](docs/architecture.md) · [Roadmap](docs/roadmap.md) · [Contributing](CONTRIBUTING.md)

OpenLepus UI is a planned MoonBit toolkit for real-time web dashboards. Its first consumers will be [OpenLepus](https://github.com/openlepus/openlepus) and [Insight](https://github.com/openlepus/openlepus-insight).

The goal is to generate static HTML and CSS at build time and update only affected regions in Wasm-GC. Product teams keep their data models, protocols and pages.

**Status** — Planning. No package or stable API is available. The first milestone migrates the existing typed CSS implementation into `openlepus/ui/css`. The CSS package must remain usable independently of the browser runtime.

The first shared example will show a metric and a status panel at two densities. Live updates and historical queries follow once static rendering works.

[Apache License 2.0](LICENSE)
