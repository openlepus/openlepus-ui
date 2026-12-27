# OpenLepus UI

[English](README.md) · [架构](docs/architecture.md) · [开发计划](docs/roadmap.md) · [参与贡献](CONTRIBUTING.md)

OpenLepus UI 是面向实时 Web 面板的 MoonBit 工具集，首批使用项目为 [OpenLepus](https://github.com/openlepus/openlepus) 和 [Insight](https://github.com/openlepus/openlepus-insight)。

目标是在构建期生成静态 HTML 和 CSS，运行时通过 Wasm-GC 只更新受影响的区域。数据模型、协议和业务页面继续由各产品维护。

**当前处于规划阶段**，尚未发布软件包或稳定 API。首个里程碑将现有类型化 CSS 实现迁移到 `openlepus/ui/css`，确保 CSS 包可以脱离浏览器运行时独立使用。

首个共享示例将展示两种信息密度下的指标和状态面板。静态渲染通过验证后，再接入实时更新和历史查询。

[Apache License 2.0](LICENSE)
