# 11 行业对标、App 内更新渠道与演进路线

> 本文件归纳 CodeTree 对同类学习与图谱产品的结构化借鉴，定义 App 内更新渠道的契约与安全边界，并给出从 MVP 到后续版本的清晰演进路线。

## 1. 同类产品对标与设计借鉴

| 参考产品 | 可借鉴机制 | CodeTree 适配决策 |
| --- | --- | --- |
| [Brilliant](https://brilliant.org/faq/) | 「做中学」交互练习与分步提示，避免直接给出完整答案 | 每个节点绑定 `purpose=exercise` 实操任务，先预测输出再运行验证 |
| [Mimo](https://play.google.com/store/apps/details?id=com.getmimo) | 移动端短课时、即时代码反馈与轻量连续学习激励 | 保持 10～20 分钟单节点粒度，并加入克制的墨猫路径通关徽章 |
| [Obsidian Graph View](https://obsidian.md/help/plugins/graph) | 局部图谱（Local Graph）与深度滑块，防止全图过载 | 云图采用有界 BFS（首屏预算 19 节点）+ 第一/二环分层 + `+N` 聚合 |
| [Android In-App Updates](https://developer.android.com/guide/playcore/in-app-updates) | 区分 Flexible（后台下载提示）与 Immediate（阻断修复）更新流 | 应用内提供 Stable/Beta/离线归档渠道，默认不强制静默升级 |

## 2. App 内更新渠道设计

CodeTree 同时面向 Google Play 分发与离线直装包（APK/知识包）分发场景，应用内更新遵循「用户知情、全链路校验、失败可回滚」三项原则：

### 2.1 三档发布渠道

| 渠道 | 目标人群 | 触发方式 | 适用变更类型 |
| --- | --- | --- | --- |
| `Stable` | 全部学习者（默认） | 手动检查或 Wi-Fi 空闲轻量拉取 | 经完整验收的 `MAJOR` / `MINOR` / `PATCH` |
| `Beta` | 抢先体验新动效与知识包 | 用户在设置中主动切换 | `-beta.N` / `-rc.N` 候选版本 |
| `Offline Archive` | 无网络或受限网络环境 | 通过 SAF 导入本地签名包 | 离线归档包与增量知识包 |

### 2.2 更新清单契约与回滚保护

- 应用只请求轻量的 `release-manifest.json`，包含：`channel`、`versionName`、`versionCode`、`changeType`（`patch`/`minor`/`major`）、`minSupportedSchema`、`sha256`、`sizeBytes`、`releaseNotes` 与 `rollbackAllowed`。
- Google Play 渠道优先调用官方 [In-App Updates](https://developer.android.com/guide/playcore/in-app-updates) API；直装或知识包增量更新必须先完成 SHA-256 校验与签名验证，再原子替换本地目录。
- 更新失败或校验异常时，自动保留上一已验证版本快照并向用户展示具体原因与重试入口，不破坏当前学习进度。

## 3. 发展方向规划

| 阶段 | 时间跨度 | 核心目标 | 关键交付与退出条件 |
| --- | --- | --- | --- |
| **M0～M1** | 规划与骨架 | 契约冻结、视觉系统、Android 工程骨架 | ADR 评审通过；五入口导航与空/离线状态可测 |
| **M2～M3** | MVP 离线闭环 | 知识云图、词典、安全终端、可控 AI 助手 | 飞行模式完成「概念→术语→示例→终端→AI→进度」闭环 |
| **M4～M5** | 生态与发布 | 知识包断点续传、声明式插件、App 内更新渠道、P0 门禁 | 恶意包拦截、Play/直装双轨更新与真机 TalkBack 通过 |
| **P1 增强** | MVP 后首轮 | 多语言路径扩充（Python/Kotlin/JS）、墨猫成就微交互 | 知识库人工审查率 100%，示例全部 `executed` |
| **P2 远期** | 中长期演进 | 受控 Python/JS 运行时、可选 Termux 联动、本地端侧小模型摘要 | 完成独立威胁模型评审与零敏感数据外泄验证 |

## 4. 知识库实时更新（Live Sync）机制

- **订阅清单**：每个知识包在发布时通过 `scripts/build_live_feed.py` 生成 `live-feed.json`（符合 `content/schemas/live-sync-feed.schema.json`）。
- **低功耗与低流量**：客户端通过 `WorkManager` 按 `pollIntervalSeconds`（默认 3600 秒）附带 `If-None-Match: <etag>` 检查更新，命中 `304` 零下载。
- **增量与回滚**：仅拉取 SHA-256 变化的 JSON 文件到临时目录，校验通过后在单一 Room 事务内原子切换，并保留上一可用快照以供一键回退（详见 [知识库实时更新落地规格](templates/LIVE_SYNC_SPEC.md)）。
