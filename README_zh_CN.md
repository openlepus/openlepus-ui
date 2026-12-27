# OpenLepus UI

[English](README.md) · [架构](docs/architecture.md) · [开发计划](docs/roadmap.md) · [参与贡献](CONTRIBUTING.md)

OpenLepus UI 是面向实时 Web 面板的 MoonBit 工具集，主要验证对象为 [OpenLepus](https://github.com/openlepus/openlepus)。[Insight](https://github.com/openlepus/openlepus-insight) 仅提供参考场景。

目标是在构建期生成静态 HTML 和 CSS，运行时通过 Wasm-GC 只更新受影响的区域。数据模型、协议和业务页面继续由各产品维护。

**实验阶段**，类型化 CSS 已提供源码，尚未发布软件包或稳定 API。参阅 [CSS 指南](docs/css.md)。

首个共享示例将展示两种信息密度下的指标和状态面板。静态渲染通过验证后，再接入实时更新和历史查询。

[Apache License 2.0](LICENSE)
