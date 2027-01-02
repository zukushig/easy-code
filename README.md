# 玄猫格致 InkWeave（工程代号 CodeTree）

> **玄猫格致（InkWeave）**，工程代号 CodeTree，吉祥物为墨猫「墨迹（Inky）」：一款编程学习应用，以知识树组织内容，以词典、双语示例、终端和 AI 助手形成学习闭环。让初学者能够从一个概念出发，完成「理解概念 → 查询术语 → 阅读双语语法 → 运行示例 → 请求 AI 解释 → 记录掌握状态」的完整过程。

- 当前版本：**v3.11.2**（Flutter 跨端版 `flutter_app/`，`version: 3.11.2+31102`）
- 文档版本：v3.11.2
- 知识内容：离线知识包目录索引收录 **550 套知识包**（含内置种子包 `core.seed`），共 1,650 个主题、4,861 条术语、1,650 个双语示例、1,099 条关系、550 条学习路径（数据来自 `flutter_app/assets/data/catalog-index.json` 的 `totals`，该快照由根仓库 `python3 scripts/generate_catalog_index.py` 重新生成并与 `content/seed/core.seed/` 同步）
- 交付平台：Android 手机（APK）；Flutter 工程同时保留跨端扩展空间
- 首个里程碑：可离线使用的学习 MVP

## 仓库结构

本仓库同时维护两条实现线与一份共享内容资产：

| 路径 | 说明 |
| --- | --- |
| `flutter_app/` | Flutter 跨端重构版（v3.11.2）：学习 / 词典 / 终端 / AI / 我的 / 科技热点 / 知识包目录 7 个页面，经典 iOS 分组列表 + 底部悬浮半透明胶囊 Tab 栏（1.5px 墨线导航图标 + 朱砂选中圆点），纸上墨迹视觉（宣纸 `#F6F3EC` / 墨分五色 / 单点朱砂 / OLED 纯黑）与内置 `InkWeaveSerif` 衬线标题字体，宣纸浅色 / 玄墨深色两套水墨应用图标与「墨迹 Inky」陪伴卡片 |
| `app/`、`core/`、`feature/`、`settings.gradle.kts` 等 | 原生 Android 多模块工程（10 模块：`app`、`core:model`、`core:common`、`core:data`、`core:database`、`core:network`、`feature:learn`、`feature:packs`、`feature:ai`、`feature:ui`），构建规范见 `docs/13-AGENT-APK-BUILD-GUIDE.md` |
| `content/packs/` | 离线知识包源数据（每个包含 `manifest.json`、`live-feed.json` 与 `content/` 下的主题、术语、示例、关系、路径） |
| `content/schemas/` | 知识包数据结构定义（topic / term / syntax-example / topic-edge / learning-path / manifest / live-sync-feed 共 7 份 JSON Schema） |
| `content/catalog-index.json`、`content/seed/` | 知识包目录索引与种子内容 |
| `docs/` | 产品、技术、协作与发布文档（见下方文档导航） |
| `design/` | 视觉设计资产：设计令牌、图标与 PNG 预览 |
| `scripts/` | 文档合并、资产校验与 Android 工程组装脚本 |
| `.github/workflows/` | CI 工作流（含 Flutter 云端 APK 构建 `flutter-build.yml`） |
| `AGENTS.md` | Agent 协作强制约束摘要，专项规范以 `docs/` 为准 |

## Flutter 版功能概览

`flutter_app/` 是当前活跃开发线，主要组成：

- `lib/screens/` — 学习、词典、终端、AI、我的、科技热点、知识包目录 7 个页面
- `lib/data/pack_catalog_service.dart` — 远端 `catalog-index.json` 目录与单包内容下载解析（HTTP 状态校验、路径穿越防护、`manifest.json` SHA-256 / 字节数校验；目录与单包均按「自定义镜像 → GitHub Raw → jsDelivr GitHub CDN」多源回退，单源 12s 超时，SHA-256 校验失败立即中止不回退）
- `lib/data/github_easy_code_repo.dart` — 从本仓库拉取科技热点（ETag 规范化与 HTTPS 安全校验）
- `lib/data/bundled_assets.dart` — 内置种子知识包、550 套目录索引与热点数据的离线加载（`catalog-index.json` 与 `core.seed/` 与根仓库内容快照同步），断网首屏可交互；品牌图标随浅色 / 深色主题切换
- `lib/data/local_store.dart` — `SharedPreferences` 本地持久化（学习进度、已读热点等），API Key 使用系统安全存储，备份导入带 schema 校验与失败回滚
- `lib/data/ai_chat_service.dart` — OpenAI 兼容 AI 助手（SSE 流式输出、非流式 JSON 自动回退、连通性测试）
- `lib/data/code_workbench_engine.dart` — 代码工作台本地运行与规则判题、AI 诊断
- `lib/data/review_scheduler.dart` — FSRS 启发式间隔复习调度与四档间隔预览
- `lib/data/remote_sandbox_runner_backend.dart` — 终端可插拔 Runner 后端：强制 `https://`、共享单次 12s 总超时、禁用 HTTP 重定向、流式响应体上限（默认 128 KiB）、`apiKey` 脱敏，未配置或请求异常自动回退本地规则后端并标注原因
- `lib/data/app_update_service.dart` — 应用内更新检查：HTTPS-only、禁用重定向、响应体 2 MiB 上限，解析 GitHub Releases 最新版本与 ABI 分包（`arm64-v8a` 优先、`app-release.apk` 识别为通用包），24 小时冷却静默检查
- `lib/widgets/review_queue_sheet.dart` — 今日复习队列底部抽屉（聚合到期微课节点与术语词条，一键聚焦节点或直达微课 / 词典）
- `lib/widgets/code_symbol_bar.dart` — 终端编写区虚拟符号键盘（智能缩进、括号引号自动配对与选中包裹，48dp 触控高度）
- `lib/widgets/knowledge_cloud_view.dart` — 确定性 BFS 径向知识云图（`CustomPainter`，两环展示、`+N` 溢出与快捷操作条、贝塞尔墨线 / 墨点流动 / 420ms 笔触生长切换动效，并补齐节点语义播报）
- `lib/widgets/ink_line_icons.dart` — 定制 1.5px 墨线导航图标（`CustomPainter` 零依赖矢量线条，底栏 5 枚，选中 1.85px / 未选中 1.45px）
- `lib/widgets/ink_inline_text.dart` — 共享行内代码胶囊 `InkInlineText`（等宽字形 + 暖纸底 + `Semantics`），微课 / 词典释义 / 热点摘要统一复用
- `lib/widgets/ink_heatmap_card.dart` — 水墨学习热力图（近 91 天 13×7 宣纸→焦墨单色格）与跨包待复习汇总（今日待复习微课节点 / 术语词条与预计耗时）
- `assets/fonts/` — 内置衬线字体 `InkWeaveSerif`（`InkWeaveSerifSC-Bold.otf`，思源宋体同源子集 2.43 MB，SIL OFL 1.1 `LICENSE-OFL.txt`），仅用于 AppBar 与大标题层级
- `assets/tokens/tokens.json` — 设计令牌快照（纸墨色板、零负字距、`standardMs: 300`，与 `lib/theme/ink_weave_tokens.dart` 同步）
- `lib/theme/` — 纸上墨迹设计令牌与宣纸浅色（`#F6F3EC`）/ OLED 纯黑（`#000000`）主题（墨分五色 + 单点朱砂 + 内置衬线大标题）
- `assets/icons/` — 水墨应用图标：宣纸浅色主图标 `codetree-icon-{1024,512,192}.png`、玄墨深色伴生版 `codetree-icon-dark-*.png` 与透明底自适应前景 `codetree-icon-foreground(-dark).png`
- `test/` — 模型解析、知识包下载与校验、AI 流式对话、判题引擎、备份恢复、FSRS 调度、更新检查、换包及 v2.5–v3.11 特性与回归测试（共 126 项）

## 构建 APK

### 方式一：GitHub Actions 云端构建（推荐，免本地环境）

推送改动 `flutter_app/**` 或 `.github/workflows/flutter-build.yml` 到 `main` 会自动触发 **Flutter Cloud Build (Android APK)**；也可以在仓库 **Actions** 页选择该工作流，点击 **Run workflow** 手动触发。构建完成后，在运行记录的 **Artifacts** 区域下载 `inkweave-flutter-release-apk`，同时会自动发布到 **Releases** 页面，内含 4 个签名 APK：

| 产物 | 适用设备 |
| --- | --- |
| `app-arm64-v8a-release.apk` | 绝大多数现代 Android 手机（首选） |
| `app-armeabi-v7a-release.apk` | 较老的 32 位 ARM 设备 |
| `app-x86_64-release.apk` | 模拟器 / x86 设备 |
| `app-release.apk` | 通用包（体积较大，兼容全部 ABI） |

工作流固定 Flutter `3.50.4`（Dart 3.14）与 Temurin JDK 17，自动补齐 Android 脚手架，随后依次执行：

1. 从 `design/previews/` 复制 3 张主图标与 3 张状态插画；自适应前景 `codetree-icon-foreground.png` 已随仓库提供，仅在缺失时才回退运行 `tools/render_launcher_icons.py`
2. 写入应用名「玄猫格致」、`INTERNET` 权限、`android:allowBackup="false"` 与 release 签名配置
3. `flutter pub get`、`flutter analyze`、`flutter test`
4. `dart run flutter_launcher_icons` 生成启动图标
5. `flutter build apk --release` 与 `--split-per-abi` 构建 4 个 APK
6. 用 `aapt2` 校验收包名 `io.github.zukushig.inkweave_codetree` 与应用名「玄猫格致」，再用 `apksigner` 校验 4 个 APK 的签名证书 SHA-256 与 upload keystore 一致，通过后才上传 Artifact
7. 自动创建或更新对应版本 tag（当前为 `v3.11.2`）的 GitHub Release，并上传同一批 4 个 APK（说明取自 `flutter_app/CHANGELOG.md`）

正式签名（必需）：在仓库 **Settings → Secrets and variables → Actions** 配置 `KEYSTORE_BASE64`、`KEYSTORE_PASSWORD`、`KEY_ALIAS`、`KEY_PASSWORD` 四项。四项缺一不可——未配置或签名指纹不一致时，工作流会在签名校验步骤失败并拒绝上传调试签名包。**keystore 文件与密码绝不要提交到仓库，请离线备份。**

### 方式二：本地构建 Flutter 版

前置：Flutter 3.50.4 stable、JDK 17、Android SDK。

```bash
cd flutter_app
flutter create . --platforms=android --project-name inkweave_codetree --org io.github.zukushig   # 首次构建补齐 Android 脚手架
flutter pub get
flutter analyze
flutter test
dart run flutter_launcher_icons
flutter build apk --release
# 产物：build/app/outputs/flutter-apk/app-release.apk
```

本地正式签名：在 `flutter_app/android/` 下放置 `key.properties`（`storePassword` / `keyPassword` / `keyAlias` / `storeFile`）并将 keystore 放在 `storeFile` 指向的位置，再按 `.github/workflows/flutter-build.yml` 中「Patch Android label, permissions, backup and release signing」步骤给 `android/app/build.gradle.kts` 加上读取 `key.properties` 的 release 签名配置（云端构建会自动完成这一步）；`key.properties` 与 `*.jks` 已被 `.gitignore` 排除，不要提交。

> 说明：`flutter_app/assets/icons/` 已内置 v2.8.3 起的水墨主图标、深色伴生图标与透明底前景 PNG；`design/previews/icon-{1024,512,192}.png` 与主图标保持一致。云端工作流会在构建前从 `design/previews/` 复制这 3 张主图标和 3 张插画，因此修改主图标时请同步更新 `design/previews/`，避免 CI 把旧图标覆盖回产物。

### 方式三：原生 Android 工程

原生多模块工程的组装、预检与 Gradle 编译流程见 [docs/13-AGENT-APK-BUILD-GUIDE.md](docs/13-AGENT-APK-BUILD-GUIDE.md)（JDK 17、compileSdk/targetSdk 35、minSdk 26、Gradle 8.9）。

## 文档导航

| 文档 | 用途 |
| --- | --- |
| [00 执行摘要与优化说明](docs/00-EXECUTIVE-SUMMARY.md) | 单一评审入口、决策索引、交付包视图和文档同步规则 |
| [01 产品需求](docs/01-PRD.md) | 用户场景、功能需求、优先级、非目标和需求验收 |
| [02 技术架构](docs/02-ARCHITECTURE.md) | 模块边界、数据流、存储、接口和关键技术决策 |
| [03 AI Agent 协作规范](docs/03-AGENT-COLLABORATION.md) | 角色、认领、并行、交接、评审、阻塞和完成定义 |
| [04 工作分解结构 WBS](docs/04-WBS.md) | 阶段、任务、子任务、依赖、负责人和交付物 |
| [05 数据、内容与插件规范](docs/05-DATA-CONTENT-PLUGIN.md) | 知识图谱、词典、内容包、插件清单和版本兼容 |
| [06 测试与验收](docs/06-TESTING-ACCEPTANCE.md) | 测试分层、需求追踪、设备矩阵和发布门禁 |
| [07 安全、隐私与发布](docs/07-SECURITY-RELEASE.md) | 密钥、终端沙箱、插件安全、权限、发布和回滚 |
| [08 GitHub 工作流效率规范](docs/08-GITHUB-WORKFLOW.md) | 分层触发、缓存、并发取消、门禁与国内镜像边界 |
| [09 视觉与美术设计规范](docs/09-VISUAL-DESIGN.md) | 墨猫图标、黑灰渐变、设计令牌、云图扩散与视觉验收 |
| [10 每次更新条例](docs/10-UPDATE-POLICY.md) | 变更记录、版本命名规范、资产同步、验证证据与回退 |
| [11 行业对标与演进路线](docs/11-ROADMAP-AND-UPDATE-CHANNEL.md) | 同类产品借鉴、App 内更新渠道与演进路线 |
| [12 知识库编撰指南](docs/12-KNOWLEDGE-CURATION-GUIDE.md) | 类比四步法、趣味释义与课程基线参考 |
| [13 Agent APK 构建指南](docs/13-AGENT-APK-BUILD-GUIDE.md) | 外部 Agent 编译与打包 Android APK/AAB 执行规范 |
| [全量版本变更记录（CHANGELOG）](docs/CHANGELOG.md) | 全量版本演进、变更单合并归档与工程统计 |
| [Flutter 版说明](flutter_app/README.md) | Flutter 工程结构、本地预览与云端构建细节 |

模板类文档（Agent 派发、任务卡、交接、ADR、内容审查、PR 门禁、模块脚手架、知识库实时更新规格）位于 `docs/templates/`，架构决策记录位于 `docs/adr/`。

## 产品目标与范围

首版优先保证学习闭环、离线能力和安全性，不以完整 Linux、社区、账号体系或云同步作为前置条件。MVP 必须交付：应用外壳与首次启动引导、可缩放知识树与进度记录、中英词典与双向关联、中文解释与双语对照示例、安全终端外壳、OpenAI 兼容 AI 接口、声明式内容插件、知识包下载与完整性校验。后续版本再考虑受控运行时、签名可执行插件、社区内容市场、账号与云同步等。

## 协作约定

- 参与开发（包括 AI Agent）前先读 [AGENTS.md](AGENTS.md) 与任务相关专项文档；只认领状态为 Ready 的任务。
- 不读取、打印或提交真实 API 密钥与签名密钥；只使用环境变量、GitHub Secrets 或本地秘密文件。
- 文档合集 `CodeTree-项目文档合集.md` 由 `scripts/merge_docs.py` 生成，手工编辑会在下次生成时被覆盖；修改源文档后请按 `docs/10-UPDATE-POLICY.md` 同步更新。
