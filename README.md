# 玄猫格致 InkWeave（工程代号 CodeTree）

> **玄猫格致（InkWeave）**，工程代号 CodeTree，吉祥物为墨猫「墨迹（Inky）」：一款编程学习应用，以知识树组织内容，以词典、双语示例、终端和 AI 助手形成学习闭环。让初学者能够从一个概念出发，完成「理解概念 → 查询术语 → 阅读双语语法 → 运行示例 → 请求 AI 解释 → 记录掌握状态」的完整过程。

- 当前版本：**v2.3.39**（Flutter 跨端版 `flutter_app/`，`version: 2.3.39+20339`）
- 文档版本：v2.3.39
- 知识内容：离线知识包目录索引收录 **563 个知识包**（含种子包 `core.seed`），共 3,391 个主题、3,393 条术语、6,782 个双语示例、598 条学习路径（数据来自 `flutter_app/assets/data/catalog-index.json` 的 `totals`）
- 交付平台：Android 手机（APK）；Flutter 工程同时保留跨端扩展空间
- 首个里程碑：可离线使用的学习 MVP

## 仓库结构

本仓库同时维护两条实现线与一份共享内容资产：

| 路径 | 说明 |
| --- | --- |
| `flutter_app/` | Flutter 跨端重构版（v2.3.39）：学习 / 词典 / 终端 / AI / 我的 / 科技热点 / 知识包目录 7 个页面，经典 iOS 分组列表 + 底部悬浮半透明胶囊 Tab 栏，玄猫黑白主色与「墨迹 Inky」陪伴卡片 |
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
- `lib/data/pack_catalog_service.dart` — 远端 `catalog-index.json` 目录与单包内容下载解析（含路径穿越防护）
- `lib/data/github_easy_code_repo.dart` — 从本仓库拉取科技热点（ETag 规范化与 HTTPS 安全校验）
- `lib/data/bundled_assets.dart` — 内置种子知识包、目录索引与热点数据的离线加载，断网首屏可交互
- `lib/data/local_store.dart` — `SharedPreferences` 本地持久化（学习进度等）
- `lib/data/ai_chat_service.dart` — AI 助手对话服务
- `lib/widgets/knowledge_cloud_view.dart` — 确定性 BFS 径向知识云图（`CustomPainter`）
- `lib/theme/` — 浅色（`#F2F2F7`）与 OLED 深色（`#000000`）主题及设计令牌
- `test/codetree_core_test.dart` — 模型解析、知识包下载、安全校验与换包 Widget 测试

## 构建 APK

### 方式一：GitHub Actions 云端构建（推荐，免本地环境）

推送改动 `flutter_app/**` 或 `.github/workflows/flutter-build.yml` 到 `main` 会自动触发 **Flutter Cloud Build (Android APK)**；也可以在仓库 **Actions** 页选择该工作流，点击 **Run workflow** 手动触发。构建完成后，在运行记录的 **Artifacts** 区域下载 `inkweave-flutter-release-apk`（内含 `app-release.apk`）。

工作流使用 Flutter stable 与 Temurin JDK 17，自动补齐 Android 脚手架，并依次执行 `flutter pub get`、`flutter analyze`、`flutter test`、`flutter build apk --release`。

正式签名（可选）：在仓库 **Settings → Secrets and variables → Actions** 配置 `KEYSTORE_BASE64`、`KEYSTORE_PASSWORD`、`KEY_ALIAS`、`KEY_PASSWORD` 四项后，工作流会用该 upload keystore 签名；未配置时使用 debug 签名，APK 仍可直接安装体验，但不能用于应用商店上架或与正式签名包互相覆盖更新。**keystore 文件与密码绝不要提交到仓库，请离线备份。**

### 方式二：本地构建 Flutter 版

前置：Flutter stable、JDK 17、Android SDK。

```bash
cd flutter_app
flutter create . --platforms=android   # 首次构建补齐 Android 脚手架
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release
# 产物：build/app/outputs/flutter-apk/app-release.apk
```

本地正式签名：在 `flutter_app/android/` 下放置 `key.properties`（`storePassword` / `keyPassword` / `keyAlias` / `storeFile`）并将 keystore 放在 `storeFile` 指向的位置，再按 `.github/workflows/flutter-build.yml` 中「Patch Android label and release signing」步骤给 `android/app/build.gradle.kts` 加上读取 `key.properties` 的 release 签名配置（云端构建会自动完成这一步）；`key.properties` 与 `*.jks` 已被 `.gitignore` 排除，不要提交。

> 说明：仓库中 `flutter_app/assets/icons/` 与 `assets/illustrations/` 的 PNG 与 `design/previews/` 下同名预览图内容一致；本地构建前请确保这 6 张 PNG 位于对应 assets 目录（云端工作流会自动从 `design/previews/` 复制补齐）。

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
