# 玄猫格致 InkWeave · Flutter 跨端重构版

基于仓库 `design/tokens.json`（v3.0.0 / `v2.3.39`）与上游知识库 **`https://github.com/zukushig/easy-code`** 搭建的跨端 Flutter 工程，采用 **经典 iOS 17/18 分组列表 + 底部悬浮半透明胶囊 Tab 栏**，保留玄猫黑白主色与「墨迹 Inky」陪伴卡片。

## 目录结构

- `lib/main.dart` — 应用入口，`LocalStore` 持久化 + `LoadedPackBundle` 实时状态分发
- `lib/theme/ink_weave_tokens.dart` — 颜色、字阶、圆角、悬浮栏与终端语义令牌
- `lib/theme/ink_weave_theme.dart` — 浅色（`#F2F2F7`）与 OLED 深色（`#000000`）主题
- `lib/models/codetree_models.dart` — `TopicItem`、`TermItem`、`CodeExample`、`TechHotspotItem`
- `lib/data/github_easy_code_repo.dart` — GitHub `zukushig/easy-code` 热点拉取（ETag 规范化与 HTTPS 安全校验）
- `lib/data/pack_catalog_service.dart` — 远端 `catalog-index.json` 目录与单包 `topics/terms/examples` 下载解析（含路径穿越防护）
- `lib/data/local_store.dart` — `SharedPreferences` 本地持久化
- `lib/data/seed_data.dart` — 断网首屏可交互演示种子数据
- `lib/widgets/floating_tab_bar.dart` — `BackdropFilter` 悬浮半透明胶囊 Tab 栏
- `lib/widgets/grouped_card.dart` — 通用 `24dp / 0.5dp` 分组卡片与内缩分隔线
- `lib/widgets/knowledge_cloud_view.dart` — 确定性 BFS 径向知识云图（`CustomPainter`）
- `lib/screens/` — 学习 / 词典 / 终端 / AI / 我的 / 科技热点 / 知识包目录 7 个页面
- `test/codetree_core_test.dart` — 模型解析、`LoadedPackBundle` 下载、安全校验与换包 Widget 测试
- `workflows/flutter-build.yml` — GitHub Actions 云端 APK 构建模板（免本地 Gradle）

## 本地极速预览与测试（可选）

```bash
cd flutter_app
flutter create . --platforms=web,android,ios
flutter pub get
flutter test            # 运行全部单元与 Widget 测试
flutter run -d chrome   # 浏览器秒开热重载调 UI（免开 Android 模拟器）
```

## 推送到 GitHub 并云端构建 APK

1. 将 `flutter_app/` 放入仓库根目录，并把工作流模板复制到 GitHub Actions 目录：

```bash
mkdir -p .github/workflows
cp flutter_app/workflows/flutter-build.yml .github/workflows/flutter-build.yml
```

2. 提交并推送到 `https://github.com/zukushig/easy-code` 的 `main` 分支：

```bash
git add flutter_app .github/workflows/flutter-build.yml
git commit -m "feat(flutter): add InkWeave Flutter app and cloud APK workflow"
git push origin main
```

3. 触发与下载 APK：
   - 推送改动 `flutter_app/**` 或 `.github/workflows/flutter-build.yml` 到 `main` 会**自动触发** `Flutter Cloud Build (Android APK)`。
   - 也可打开仓库 **Actions** → 左侧选择 **Flutter Cloud Build (Android APK)** → 点击 **Run workflow** 手动触发。
   - 构建完成后，在对应运行记录的 **Artifacts** 区域下载 `inkweave-flutter-release-apk`（内含 `app-release.apk`）。

> 注：该模板使用 Flutter `stable` 与 Temurin JDK 17；首次运行时会自动执行 `flutter create . --platforms=android` 补齐缺失的 Android 壳工程，并在打包前运行 `flutter pub get` 与 `flutter analyze`。若要发布到应用商店，请另行配置正式签名 keystore 与 GitHub Secrets。

## 正式签名 keystore（可选）

不配置 Secrets 时，工作流会默认使用测试签名打出可直接安装体验的 APK。若需正式分发或长期原地覆盖更新，可在仓库 **Settings → Secrets and variables → Actions** 添加以下 4 项：

- `KEYSTORE_BASE64`：执行 `base64 -w0 upload-keystore.jks`（macOS 用 `base64 -i upload-keystore.jks | tr -d '\n'`）得到的单行文本
- `KEYSTORE_PASSWORD`：密钥库密码
- `KEY_ALIAS`：密钥别名（例如 `upload`）
- `KEY_PASSWORD`：密钥密码

> **注意**：`upload-keystore.jks` 与密码绝不要提交到 Git 仓库，并请自行离线备份。若要让生成的 `android/app/build.gradle(.kts)` 读取 `android/key.properties` 正式签名，在首次导出 Android 工程后按 Flutter 官方文档加上 `signingConfigs.release` 即可。
