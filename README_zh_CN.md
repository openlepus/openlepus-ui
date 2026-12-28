<img src="logo.svg" width="96" height="96" alt="OpenLepus UI">

# OpenLepus UI

<p>
  <a href="https://github.com/openlepus/openlepus-ui/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://github.com/openlepus/openlepus-ui/actions/workflows/ci.yml/badge.svg?branch=main" alt="主分支持续集成"></a>
  <a href="https://coveralls.io/github/openlepus/openlepus-ui?branch=main"><img src="https://coveralls.io/repos/github/openlepus/openlepus-ui/badge.svg?branch=main" alt="main 分支的代码行覆盖率"></a>
  <a href="https://github.com/openlepus/openlepus-ui/releases/latest"><img src="https://img.shields.io/github/v/release/openlepus/openlepus-ui" alt="最新版本"></a>
  <a href="https://mooncakes.io/docs/openlepus/ui"><img src="https://img.shields.io/badge/Mooncakes-openlepus%2Fui-6954ba" alt="Mooncakes 软件包"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache_2.0-blue" alt="License: Apache 2.0"></a>
</p>

[English](README.md) · [架构](docs/architecture.md) · [开发计划](docs/roadmap.md) · [参与贡献](CONTRIBUTING.md)

OpenLepus UI 是面向实时 Web 面板的 MoonBit 工具集，主要验证对象为 [OpenLepus](https://github.com/openlepus/openlepus)。[Insight](https://github.com/openlepus/openlepus-insight) 提供历史查询和图表验证场景。

目标是在构建期生成静态 HTML 和 CSS，运行时通过 JS 或 Wasm-GC 只更新受影响的区域。数据模型、协议和业务页面继续由各产品维护。

使用 `moon add openlepus/ui` 安装最新已发布版本。[原生编译器与浏览器接口](browser/README.md)需要 0.1.0 或更高版本。使用 0.0.2 的项目升级前请先阅读[迁移指南](browser/README.md#migration-from-002)。

0.x 期间 API 可能变更。参阅 [CSS 指南](docs/css.md)。在仓库安装开发依赖后，可执行 `tools/test-bundle.sh` 验证完整构建。

运行 `moon run examples/showcase` 可逐行生成英文、简体中文和阿拉伯文两组独立 HTML，每组三份，先输出优化版，再输出可读版。两种密度均可在禁用 JavaScript 时展示，控件仅作静态示例。

[Apache License 2.0](LICENSE)

## 实验功能

- [实时投影和查询](docs/live.md) 通过信号按需更新，拒绝迟到的响应。
- [浏览器互操作](browser/README.md) 包含JS、Wasm-GC 接口和 JavaScript 适配层。运行 `tools/test-browser.sh host` 可独立验证 EventSource 和资源生命周期。
- [静态示例](examples/showcase/main.mbt) 输出共享样式表和逐组件生成样式表两种版本。运行 `node tests/browser/showcase.cjs` 可在 Chromium 中对比两者。

浏览器测试使用 [CI 工具链](.github/workflows/ci.yml) 和 `npm ci --ignore-scripts`。可以通过 CHROME 指定浏览器可执行文件。示例使用模拟数据。
