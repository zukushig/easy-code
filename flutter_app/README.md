# 玄猫格致 InkWeave · Flutter 跨端重构版

基于仓库 `design/tokens.json`（v3.0.0 / `v2.3.49`）与上游知识库 **`https://github.com/zukushig/easy-code`** 搭建的跨端 Flutter 工程，采用 **经典 iOS 17/18 分组列表 + 底部悬浮半透明胶囊 Tab 栏**，保留玄猫黑白主色与「墨迹 Inky」陪伴卡片。

当前版本：`v2.4.10+20410`，构建工具链固定为 Flutter `3.50.4`（Dart 3.14）与 Temurin JDK 17。

## 目录结构

- `lib/main.dart` — 应用入口，`LocalStore` 持久化 + `LoadedPackBundle` 实时状态分发 + 每日学习进度接线
- `lib/theme/ink_weave_tokens.dart` — 颜色、字阶、圆角、悬浮栏与终端语义令牌
- `lib/theme/ink_weave_theme.dart` — 浅色（`#F2F2F7`）与 OLED 深色（`#000000`）主题
- `lib/models/codetree_models.dart` — `TopicItem`、`TermItem`、`TermAlias`、`CodeExample`、`TechHotspotItem`
- `lib/data/github_easy_code_repo.dart` — GitHub `zukushig/easy-code` 热点拉取（ETag 规范化与 HTTPS 安全校验）
- `lib/data/pack_catalog_service.dart` — 远端 `catalog-index.json` 目录与单包 `topics/terms/examples` 严格下载（HTTP 状态校验、路径白名单、manifest SHA-256 校验）
- `lib/data/local_store.dart` — `SharedPreferences` 本地持久化；API Key 使用系统安全存储；备份基于 schema 校验后原子导入
- `lib/data/ai_chat_service.dart` — OpenAI 兼容对话客户端（多轮历史、上下文预算、错误分类）
- `lib/data/review_scheduler.dart` — FSRS 启发式间隔复习调度
- `lib/data/seed_data.dart` — 断网首屏可交互演示种子数据
- `lib/widgets/floating_tab_bar.dart` — `BackdropFilter` 悬浮半透明胶囊 Tab 栏
- `lib/widgets/grouped_card.dart` — 通用 `24dp / 0.5dp` 分组卡片与内缩分隔线
- `lib/widgets/knowledge_cloud_view.dart` — 确定性径向知识云图（`CustomPainter`，区分前置/后续/关联关系）
- `lib/widgets/text_input_dialog.dart` — 弹窗自身持有 `TextEditingController` 的文本输入对话框
- `lib/screens/` — 学习 / 词典 / 终端 / AI / 我的 / 科技热点 / 知识包目录 7 个页面
- `test/` — 模型解析、严格下载、本地存储、AI 服务、复习调度与换包 Widget 测试
- `tools/render_launcher_icons.py` — 把矢量前景 SVG 渲染为自适应启动图标 PNG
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

## 云端构建 APK

1. 修改 `flutter_app/**` 或 `.github/workflows/flutter-build.yml` 并推送到 `main` 分支会自动触发 `Flutter Cloud Build (Android APK)`，也可以在 Actions 页面手动执行 `workflow_dispatch`。
2. 工作流固定 Flutter `3.50.4` 与 JDK 17，生成 Android 壳工程后补齐 `design/previews/` 中的 PNG 资产，运行 `tools/render_launcher_icons.py` 渲染前景图标，再执行 `flutter analyze`、`flutter test`、`dart run flutter_launcher_icons` 与 `flutter build apk --release`。
3. 打出的 APK 会校验 `applicationId`、应用名称「玄猫格致」以及签名证书 SHA-256 指纹（指纹从 Secrets 中的 upload keystore 动态读取）；全部通过后上传 Artifact `inkweave-flutter-release-apk`。

## 正式签名 keystore

工作流在 `Actions → Secrets` 中读取以下 4 项，缺任意一项时仅会生成 debug 签名测试包，签名指纹校验步骤会判定失败并拒绝上传 Artifact：

- `KEYSTORE_BASE64`：执行 `base64 -w0 upload-keystore.jks`（macOS 用 `base64 -i upload-keystore.jks | tr -d '\n'`）得到的单行文本
- `KEYSTORE_PASSWORD`：密钥库密码
- `KEY_ALIAS`：密钥别名（例如 `upload`）
- `KEY_PASSWORD`：密钥密码

工作流通过 Python 写入 `android/key.properties`，密码中的 `$`、反引号等字符不会被 shell 展开；`upload-keystore.jks` 与 `key.properties` 已被 `.gitignore` 排除，并请离线备份密钥文件。

工作流会从 `upload-keystore.jks` 动态提取证书 SHA-256 指纹并与 APK 实际签名比对，更换 keystore 时只需更新 Secrets，无需修改工作流。

## 最新核心能力（截至 `v2.3.49`）

- **Flutter 3.50 兼容**：界面层迁移到 `material_ui` / `cupertino_ui`，`flutter analyze` 零告警，`flutter_lints` 升级至 6。
- **密钥与备份安全**：AI API Key 迁移到 `flutter_secure_storage`（Android Keystore），旧版明文偏好自动迁移；关闭 Android Auto Backup（`android:allowBackup="false"`）。
- **严格知识包下载**：必需内容文件非 2xx 或空数组时明确抛错并展示原因；路径按段白名单校验；上游提供 `manifest.json` 时校验 SHA-256 与文件长度；`core.seed` 缺省路径回落至 `content/seed/core.seed`。
- **真实术语数据可读**：`TermAlias` 解析上游 `{text, locale, matchType}` 对象，词典与搜索优先展示中文别名。
- **每日学习进度**：按自然日统计当天掌握/复习数量并跨天清零，独立于累计掌握数。
- **知识云图关系分类**：`prerequisite` / `prereq` / `next` 等关系区分前置与后续，`related` / `appliedIn` / `confusedWith` 展示为关联节点，并修复 `CustomPainter` 重绘判定逐坐标比较。
- **学习页与词典**：待复习计数仅统计当前知识包；支持高阶难度筛选；术语按中文别名展示与搜索。
- **AI 助手**：支持停止正在进行的请求、保留最近 6 轮会话上下文、按字符预算截断已选节点摘要，并对 401/403/404/429/5xx/超时/断网给出明确提示。
- **稳定性**：导入备份先校验 `schemaVersion` 与结构再写入，单条损坏复习记录跳过；弹窗输入框控制器由弹窗自身持有，避免关闭动画期间提前释放；热点外链打开异常兜底、远端空热点列表不清空现有内容。
- **启动图标与发布校验**：`flutter_launcher_icons` 生成自适应图标，CI 校验包名、应用名与签名指纹。

## 推送前检查

`flutter_app/workflows/flutter-build.yml` 与 `.github/workflows/flutter-build.yml` 必须保持一致；`flutter analyze` 应为零问题，`flutter test` 全部通过。

## 内容校验工作流

- `workflows/content-validate.yml`：已从 `v2.3.48` 整合恢复；在 `content/`、`flutter_app/assets/data/` 或 `scripts/validate_all.py` 变动时自动校验 JSON 语法并执行仓库门禁。
- 推送时请将 `flutter_app/workflows/flutter-build.yml` 与 `flutter_app/workflows/content-validate.yml` 一并复制到仓库 `.github/workflows/`。
