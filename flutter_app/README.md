# 玄猫格致 InkWeave · Flutter 跨端重构版

基于仓库 `design/tokens.json` 与上游知识库 **`https://github.com/zukushig/easy-code`** 搭建的跨端 Flutter 工程，采用 **经典 iOS 17/18 分组列表 + 底部悬浮半透明胶囊 Tab 栏**，保留玄猫黑白主色与「墨迹 Inky」陪伴卡片。

当前版本：`v2.8.4+20804`，构建工具链固定为 Flutter `3.50.4`（Dart 3.14）与 Temurin JDK 17。

## 目录结构

- `lib/main.dart` — 应用入口，`LocalStore` 持久化 + `LoadedPackBundle` 实时状态分发 + 跨模块联动
- `lib/theme/ink_weave_tokens.dart` — 颜色、字阶、圆角、顶高光、微标签与终端语义令牌
- `lib/theme/ink_weave_theme.dart` — 浅色（`#F2F2F7`）与 OLED 深色（`#000000`）主题（含等宽数字 `tabularFigures`）
- `lib/models/codetree_models.dart` — `TopicItem`、`TermItem`（含中英双语与关联关系字段）、`TermAlias`、`CodeExample`、`TechHotspotItem`
- `lib/data/github_easy_code_repo.dart` — GitHub `zukushig/easy-code` 热点拉取（ETag 规范化与 HTTPS 安全校验）
- `lib/data/pack_catalog_service.dart` — 远端 `catalog-index.json` 目录与单包严格下载（HTTP 状态校验、路径白名单、manifest SHA-256 校验）
- `lib/data/local_store.dart` — `SharedPreferences` 本地持久化（学习进度、已读热点、镜像源等）；API Key 使用系统安全存储；备份基于 schema 校验后原子导入、失败自动回滚
- `lib/data/bundled_assets.dart` — 内置 `core.seed` 种子包、564 套目录索引与离线热点加载；`brandIcon192/512(brightness)`、`iconDark*`、`iconForeground*` 品牌图标随明暗主题切换
- `lib/data/ai_chat_service.dart` — OpenAI 兼容对话客户端（SSE 流式 `streamAsk`、非流式自动回退、连通性测试、错误分类）
- `lib/data/code_workbench_engine.dart` — 代码工作台本地运行、规则判题（`exact` / `contains` / `regex` / `free`）与 AI 诊断
- `lib/data/review_scheduler.dart` — FSRS 启发式间隔复习调度与四档间隔预览
- `lib/models/lesson_v2_models.dart` — 微课 LessonV2 模型（猜输出、微练、复习）
- `lib/data/seed_data.dart` — 断网首屏可交互演示种子数据
- `lib/widgets/floating_tab_bar.dart` — 共享弹簧滑动指示胶囊 + 镜面高光悬浮 Tab 栏
- `lib/widgets/grouped_card.dart` — `24dp / 0.5dp` 分组卡片（OLED 顶部渐变高光 + 浅色柔影）与内缩分隔线
- `lib/widgets/ink_code_block.dart` — 统一深色代码块（`val_highlight_flutter` 高亮、语言角标、复制与跳转工作台）
- `lib/widgets/ink_motion.dart` — 四组弹簧物理令牌、按压回弹、过渡路由、骨架屏与呼吸状态指示器
- `lib/widgets/knowledge_cloud_view.dart` — 确定性径向知识云图（`CustomPainter`，区分前置/后续/关联关系）
- `lib/widgets/text_input_dialog.dart` — 弹窗自身持有 `TextEditingController` 的文本输入对话框
- `lib/screens/` — 学习 / 词典 / 终端 / AI / 我的 / 科技热点 / 知识包目录 7 个页面
- `assets/icons/` — 水墨应用图标：宣纸浅色主图标 `codetree-icon-{1024,512,192}.png`、玄墨深色伴生版 `codetree-icon-dark-*.png`、透明底自适应前景 `codetree-icon-foreground(-dark).png`，以及单色 SVG 图标
- `test/` — 模型解析、严格下载、本地存储、AI 服务、判题引擎、复习调度、换包与 v2.5–v2.7 特性及回归 Widget 测试（共 98 项）
- `tools/render_launcher_icons.py` — 把矢量前景 SVG 渲染为自适应启动图标 PNG；v2.8.3 起仅作为前景 PNG 缺失时的回退
- `workflows/flutter-build.yml` — GitHub Actions 云端 APK 构建工作流（与 `.github/workflows/flutter-build.yml` 保持镜像一致）

## 本地预览与测试

```bash
cd flutter_app
flutter pub get
flutter analyze
flutter test
dart run flutter_launcher_icons
flutter run -d chrome   # 浏览器热重载调 UI
```

Android 壳工程由 CI 首次运行时通过 `flutter create . --platforms=android --project-name inkweave_codetree --org io.github.zukushig` 生成，应用包名为 `io.github.zukushig.inkweave_codetree`，桌面名称为「玄猫格致」。

> 图标说明：`flutter_app/assets/icons/` 已内置完整的浅色 / 深色主图标与前景 PNG；`design/previews/icon-{1024,512,192}.png` 与主图标保持逐字节一致。修改主图标时请同步覆盖 `design/previews/` 同名文件，否则 CI 的「Restore PNG assets from design previews」步骤会把旧图标复制回来。

## 云端构建 APK

1. 修改 `flutter_app/**` 或 `.github/workflows/flutter-build.yml` 并推送到 `main` 分支会自动触发 `Flutter Cloud Build (Android APK)`，也可以在 Actions 页面手动执行 `workflow_dispatch`。
2. 工作流固定 Flutter `3.50.4` 与 JDK 17，生成 Android 壳工程后从 `design/previews/` 补齐主图标与 3 张状态插画；仅当 `assets/icons/codetree-icon-foreground.png` 缺失时才运行 `tools/render_launcher_icons.py` 回退渲染，避免覆盖水墨位图前景。
3. 依次执行 `flutter pub get`、`flutter analyze`、`flutter test`、`dart run flutter_launcher_icons`，再构建通用包与分 ABI 包：`flutter build apk --release` 与 `flutter build apk --release --split-per-abi`。
4. 用 `aapt2` 校验 4 个 APK 的 `applicationId` 为 `io.github.zukushig.inkweave_codetree`、应用名称为「玄猫格致」，再用 `apksigner` 校验签名证书 SHA-256 与 Secrets 中的 upload keystore 一致；全部通过后才上传 Artifact `inkweave-flutter-release-apk`，内含：
   - `app-release.apk`（通用包）
   - `app-arm64-v8a-release.apk`（绝大多数真机首选）
   - `app-armeabi-v7a-release.apk`（32 位 ARM 老设备）
   - `app-x86_64-release.apk`（模拟器 / x86 设备）

## 正式签名 keystore

工作流在 `Actions → Secrets` 中读取以下 4 项，四项缺一不可；缺任意一项或指纹不一致时，签名校验步骤会判定失败并拒绝上传 Artifact（不会产出调试签名包）：

- `KEYSTORE_BASE64`：执行 `base64 -w0 upload-keystore.jks`（macOS 用 `base64 -i upload-keystore.jks | tr -d '\n'`）得到的单行文本
- `KEYSTORE_PASSWORD`：密钥库密码
- `KEY_ALIAS`：密钥别名（例如 `upload`）
- `KEY_PASSWORD`：密钥密码

工作流通过 Python 写入 `android/key.properties`，密码中的 `$`、反引号等字符不会被 shell 展开；`upload-keystore.jks` 与 `key.properties` 已被 `.gitignore` 排除，并请离线备份密钥文件。

工作流会从 `upload-keystore.jks` 动态提取证书 SHA-256 指纹并与 APK 实际签名比对，更换 keystore 时只需更新 Secrets，无需修改工作流。

## 最新核心能力（截至 `v2.8.4`）

- **水墨双主题品牌图标（v2.8.3–v2.8.4）**：以极简写意水墨猫替换应用图标——宣纸浅色底 `#F3F3EE` 主图标、玄墨深色底 `#131517` OLED 伴随版与透明底自适应前景（按 Android 68% 安全区居中裁切）；「我的」页品牌图标与学习页「墨迹 Inky」头像随明暗主题自动切换，并补齐 `0.75dp` `outlineVariant` 细边。
- **知识云图与微课（v2.6–v2.7）**：知识云图支持两环 19 节点展示、`+N` 溢出计数与快捷操作条；微课播放页改用 `PageView` 同步步骤导航；FSRS 四档间隔提供中文预览（6 小时 / 1 天 / 2.5 天 / 5 天）；本地备份导出/恢复补齐 `readHotspotIds`。
- **去 AI 味视觉与光效/动效**：OLED 顶部高光渐变卡片描边、共享弹簧滑动胶囊悬浮栏、单色 SVG 墨迹图标、减少滥用药丸与星光符号、等宽数字对齐。
- **AI 多轮流式 Markdown**：接入 `gpt_markdown` + `val_highlight_flutter`，支持完整多轮历史、SSE 流式输出与停止保留、可搜索上下文抽屉、代码块直跳工作台、存为节点笔记及接口预设连通性测试。
- **词典双语与详情抽屉**：解析上游 `terms.json` 完整双语与关联字段，`SliverList` 懒加载与关键词高亮，支持双语/中文/英文切换及关联示例、术语、节点、生词复习与 AI 联动。
- **学习、微课与热点打磨**：学习与微课 FSRS 按钮满足 `48dp` 触控底线，微课支持方向感切换与间隔预览；热点同步状态人话化，关联包映射中文名并提供应用内轻阅读与 AI 拆解入口。
- **安全与稳定性基线**：API Key 使用 Android Keystore（`flutter_secure_storage`），`android:allowBackup="false"`，下载强制校验 `manifest.json` SHA-256/长度，备份失败自动回滚快照。

## 推送前检查

`flutter_app/workflows/flutter-build.yml` 与 `.github/workflows/flutter-build.yml` 必须保持一致；`flutter analyze` 应为零问题，`flutter test` 全部通过。

## 内容校验工作流

- `workflows/content-validate.yml`：已从 `v2.3.48` 整合恢复；在 `content/`、`flutter_app/assets/data/` 或 `scripts/validate_all.py` 变动时自动校验 JSON 语法并执行仓库门禁。
- 推送时请将 `flutter_app/workflows/flutter-build.yml` 与 `flutter_app/workflows/content-validate.yml` 一并复制到仓库 `.github/workflows/`。
