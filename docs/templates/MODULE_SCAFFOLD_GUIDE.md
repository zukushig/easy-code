# Android 模块脚手架与依赖边界指南

> 本模板供 M1～M5 编码 Agent（智能体）在初始化 Gradle 多模块工程时直接对照使用，防止模块循环依赖与职责越界。

## 1. 推荐模块拓扑与单向依赖

```text
app
 ├── feature:learn        (知识脉络、云图画布、节点详情)
 ├── feature:dict         (中英词典、别名模糊检索)
 ├── feature:terminal     (受控终端外壳、沙箱执行)
 ├── feature:ai           (OpenAI 兼容流式助手、显式上下文)
 └── feature:packs        (知识包下载、校验、声明式插件)
       ↓ 仅允许向下依赖 core:*，禁止 feature 间直接互调
 ├── core:designsystem    (玄猫格致 tokens.json 映射、InkWeave 主题与组件)
 ├── core:database        (Room 实体、DAO、FTS 全文检索、迁移)
 ├── core:model           (Topic、TopicEdge、Term、LearningPath 领域模型)
 └── core:common          (SHA-256 校验、结果封装、协程调度器注入)
```

## 2. 包名与资源约定

- **品牌应用名**：`玄猫格致` / `InkWeave`（吉祥物：墨猫「墨迹 Inky」）。
- **建议包名前缀**：`ink.inkweave.codetree`（保留 `codetree` 技术代号以兼容已有文档与插件命名空间）。
- **资源前缀**：`core:designsystem` 内统一导出 `InkWeaveTheme`、`InkCatIcon` 与语义令牌，业务模块禁止硬编码 `#Hex` 色值或私有圆角。

## 3. 上手前核对

- [ ] 已查阅 [02 技术架构](../02-ARCHITECTURE.md) 与对应 ADR（`ADR-2026-001`～`007`）。
- [ ] 已对照 [PR 评审门禁清单](PR_REVIEW_CHECKLIST.md) 确认允许修改目录与测试命令。
