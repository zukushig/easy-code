# 玄猫格致 InkWeave · Flutter 跨端重构版

基于仓库 `design/tokens.json` 与上游知识库 **`https://github.com/zukushig/easy-code`** 搭建的跨端 Flutter 工程，采用 **经典 iOS 17/18 分组列表 + 底部悬浮半透明胶囊 Tab 栏**，保留玄猫黑白主色与「墨迹 Inky」陪伴卡片。

当前版本：`v3.11.2+31102`，构建工具链固定为 Flutter `3.50.4`（Dart 3.14）与 Temurin JDK 17。视觉采用纸上墨迹体系（宣纸 `#F6F3EC` / 墨分五色 / 单点朱砂）与内置衬线字体 `InkWeaveSerif`。

## 目录结构

- `lib/main.dart` — 应用入口，`LocalStore` 持久化 + `LoadedPackBundle` 实时状态分发 + 跨模块联动
- `lib/theme/ink_weave_tokens.dart` — 纸墨视觉令牌：宣纸 / 墨分五色 / 单点朱砂 / OLED 纯黑、字阶、圆角、顶高光、微标签、动效与终端语义令牌，与 `assets/tokens/tokens.json` 保持同步
- `lib/theme/ink_weave_theme.dart` — 宣纸浅色（`#F6F3EC`）与 OLED 深色（`#000000`）主题（显式填满 `ColorScheme` 容器角色、等宽数字 `tabularFigures`、`InkWeaveSerif` 衬线大标题）
- `lib/models/codetree_models.dart` — `TopicItem`、`TermItem`（含中英双语与关联关系字段）、`TermAlias`、`CodeExample`、`TechHotspotItem`
- `lib/data/github_easy_code_repo.dart` — GitHub `zukushig/easy-code` 热点拉取（ETag 规范化与 HTTPS 安全校验）
- `lib/data/app_update_service.dart` — 应用内更新检查：HTTPS-only、禁用重定向、响应体 2 MiB 上限；解析 GitHub Releases 最新版本与 ABI 分包（`arm64-v8a` 优先、识别 `app-release.apk` 为通用包、`armeabi-v7a`、`x86_64`），正文 24 小时冷却静默检查
- `lib/data/pack_catalog_service.dart` — 远端 `catalog-index.json` 目录与单包严格下载（HTTP 状态校验、路径白名单、manifest SHA-256 校验）；目录与单包均按「自定义镜像 → GitHub Raw → jsDelivr GitHub CDN」多源回退，单源 12s 超时，SHA-256 校验失败立即中止不回退
- `lib/data/local_store.dart` — `SharedPreferences` 本地持久化（学习进度、已读热点、镜像源等）；API Key 使用系统安全存储；备份基于 schema 校验后原子导入、失败自动回滚
- `lib/data/bundled_assets.dart` — 内置 `core.seed` 种子包、550 套目录索引与离线热点加载（`assets/data/catalog-index.json` 与 `core.seed/` 与根仓库 `content/` 快照保持同步）；`brandIcon192/512(brightness)`、`iconDark*`、`iconForeground*` 品牌图标随明暗主题切换
- `lib/data/ai_chat_service.dart` — OpenAI 兼容对话客户端（SSE 流式 `streamAsk`、非流式自动回退、连通性测试、错误分类）
- `lib/data/code_workbench_engine.dart` — 代码工作台本地运行、规则判题（`exact` / `contains` / `regex` / `free`）与 AI 诊断
- `lib/data/review_scheduler.dart` — FSRS 启发式间隔复习调度与四档间隔预览
- `lib/data/remote_sandbox_runner_backend.dart` — 远端沙箱 Runner 后端（`RunnerConfig` + `RemoteSandboxRunnerBackend`）：强制 `https://`、共享单次 12s 总超时（send + read）、禁用 HTTP 重定向防 Bearer Token 泄露、输出流式上限（默认 128 KiB）、`toJson` 默认剥离明文 `apiKey`；未配置或网络/HTTP/协议异常时自动回退 `LocalRuleRunnerBackend` 并在 `engineLabel` 如实标注回退原因
- `lib/models/lesson_v2_models.dart` — 微课 LessonV2 模型（猜输出、微练、复习）
- `lib/data/seed_data.dart` — 断网首屏可交互演示种子数据
- `lib/widgets/floating_tab_bar.dart` — 共享弹簧滑动指示胶囊 + 镜面高光悬浮 Tab 栏（12px 标签、4dp 朱砂选中圆点、`textScaler.clamp(1.3)`）
- `lib/widgets/ink_line_icons.dart` — 定制 1.5px 墨线导航图标（`CustomPainter` 零依赖矢量线条，学习 / 词典 / 终端 / AI / 我的 5 枚，选中 1.85px、未选中 1.45px）
- `lib/widgets/ink_inline_text.dart` — 行内代码胶囊 `InkInlineText`（等宽字形 + 暖纸底 + `Semantics`），微课 / 词典释义 / 学习页摘要 / 热点摘要统一复用
- `assets/fonts/` — 内置衬线字体 `InkWeaveSerif`（`InkWeaveSerifSC-Bold.otf`，思源宋体同源子集 2.43 MB，SIL OFL 1.1）
- `assets/tokens/tokens.json` — 设计令牌快照（色板、圆角、动效 `sheetMs` / `standardMs: 300`，供回归测试与 Dart 常量比对）
- `lib/widgets/grouped_card.dart` — `24dp / 0.5dp` 分组卡片（OLED 顶部渐变高光 + 浅色柔影）与内缩分隔线
- `lib/widgets/ink_code_block.dart` — 统一深色代码块（`val_highlight_flutter` 高亮、语言角标、复制与跳转工作台）
- `lib/widgets/ink_motion.dart` — 四组弹簧物理令牌、按压回弹、过渡路由、骨架屏与呼吸状态指示器
- `lib/widgets/knowledge_cloud_view.dart` — 确定性径向知识云图（`CustomPainter`，区分前置/后续/关联关系；交错二阶贝塞尔墨线、墨点流向、420ms 笔触生长与有限 2 轮呼吸动画，节点带语义播报）
- `lib/widgets/ink_heatmap_card.dart` — 水墨学习热力图（近 91 天 13×7 单色格子）与跨包待复习汇总（微课节点 / 术语词条到期数与预计耗时）
- `lib/widgets/review_queue_sheet.dart` — 今日复习队列底部抽屉（聚合当前包与跨包到期微课节点及 `term:<id>` 术语词条，支持一键聚焦节点、直达微课与跳到词典）
- `lib/widgets/code_symbol_bar.dart` — 终端编写区虚拟符号键盘（`Tab`、括号、引号、运算符与 `↵` / `⌫`，智能缩进、自动配对与选中包裹，按键触控高度 48dp）
- `lib/widgets/text_input_dialog.dart` — 弹窗自身持有 `TextEditingController` 的文本输入对话框
- `lib/screens/` — 学习 / 词典 / 终端 / AI / 我的 / 科技热点 / 知识包目录 7 个页面
- `assets/icons/` — 水墨应用图标：宣纸浅色主图标 `codetree-icon-{1024,512,192}.png`、玄墨深色伴生版 `codetree-icon-dark-*.png`、透明底自适应前景 `codetree-icon-foreground(-dark).png`，以及单色 SVG 图标
- `test/` — 模型解析、严格下载、本地存储、AI 服务、判题引擎、复习调度、更新检查、换包与 v2.5–v3.11 特性及回归 Widget 测试（共 126 项）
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
>
> 数据快照：内置 `assets/data/catalog-index.json` 与 `assets/data/core.seed/` 需与根仓库 `content/` 保持同步——在仓库根目录执行 `python3 scripts/generate_catalog_index.py` 后，将 `content/catalog-index.json` 与 `content/seed/core.seed/`（`content/` 下 JSON 平铺到 `core.seed/`，连同 `live-feed.json`、`manifest.json`、`LICENSE`）复制进 `assets/data/`。

## 云端构建 APK

1. 修改 `flutter_app/**` 或 `.github/workflows/flutter-build.yml` 并推送到 `main` 分支会自动触发 `Flutter Cloud Build (Android APK)`，也可以在 Actions 页面手动执行 `workflow_dispatch`。
2. 工作流固定 Flutter `3.50.4` 与 JDK 17，生成 Android 壳工程后从 `design/previews/` 补齐主图标与 3 张状态插画；仅当 `assets/icons/codetree-icon-foreground.png` 缺失时才运行 `tools/render_launcher_icons.py` 回退渲染，避免覆盖水墨位图前景。
3. 依次执行 `flutter pub get`、`flutter analyze`、`flutter test`、`dart run flutter_launcher_icons`，再构建通用包与分 ABI 包：`flutter build apk --release` 与 `flutter build apk --release --split-per-abi`。
4. 用 `aapt2` 校验 4 个 APK 的 `applicationId` 为 `io.github.zukushig.inkweave_codetree`、应用名称为「玄猫格致」，再用 `apksigner` 校验签名证书 SHA-256 与 Secrets 中的 upload keystore 一致；全部通过后才上传 Artifact `inkweave-flutter-release-apk`，内含：
   - `app-release.apk`（通用包）
   - `app-arm64-v8a-release.apk`（绝大多数真机首选）
   - `app-armeabi-v7a-release.apk`（32 位 ARM 老设备）
   - `app-x86_64-release.apk`（模拟器 / x86 设备）
5. 校验通过后自动创建或更新对应版本 tag（当前 `v3.11.2`）的 GitHub Release，并上传同一批 4 个 APK。

## 正式签名 keystore

工作流在 `Actions → Secrets` 中读取以下 4 项，四项缺一不可；缺任意一项或指纹不一致时，签名校验步骤会判定失败并拒绝上传 Artifact（不会产出调试签名包）：

- `KEYSTORE_BASE64`：执行 `base64 -w0 upload-keystore.jks`（macOS 用 `base64 -i upload-keystore.jks | tr -d '\n'`）得到的单行文本
- `KEYSTORE_PASSWORD`：密钥库密码
- `KEY_ALIAS`：密钥别名（例如 `upload`）
- `KEY_PASSWORD`：密钥密码

工作流通过 Python 写入 `android/key.properties`，密码中的 `$`、反引号等字符不会被 shell 展开；`upload-keystore.jks` 与 `key.properties` 已被 `.gitignore` 排除，并请离线备份密钥文件。

工作流会从 `upload-keystore.jks` 动态提取证书 SHA-256 指纹并与 APK 实际签名比对，更换 keystore 时只需更新 Secrets，无需修改工作流。

## 最新核心能力（截至 `v3.11.2`）

- **纸上墨迹视觉系统（v3.5.0）**：`InkWeaveTokens` / `InkWeaveTheme` 全面升级为宣纸暖白（`#F6F3EC` / `#FFFEFA` / `#EFEAE0`）、墨分五色（`#171614` / `#5E5A52` / `#746F65`）与单点朱砂（`#B23A2C` / `#D95743`），显式填满 `ColorScheme` 全部容器角色；`assets/tokens/tokens.json` 与 Dart 常量同步（`standardMs: 300`）；修复词典 FSRS 选中态对比度，新增共享 `InkInlineText` 行内代码胶囊。
- **页面结构与信息密度重构（v3.6.0–v3.7.0、v3.11.0）**：学习页首屏收敛为焦墨底「继续学习」主卡，知识云图与学习节律热力图收拢为双列入口卡进入独立二级页；终端页改为纸白高对比「运行」主按钮、短代码自动收紧高度、命令行练习默认折叠；科技热点关联包收敛为单行文字链接；我的页危险操作独立置底；AI 快捷问法改为 `Wrap` 自动换行。
- **旗舰细节与墨线图标（v3.8.0–v3.10.0）**：`GroupedCard` 浅色模式升级暖描边与柔和纸感阴影；`FloatingTabBar` 标签 12px 并为当前项加 4dp 朱砂圆点；定制 1.5px 墨线导航图标 `InkLineIcon`（`CustomPainter` 零依赖矢量线条），取代实心与描边混用的 Material 图标。
- **内置衬线字体与词典治理（v3.9.0–v3.9.3）**：内置 `InkWeaveSerif`（`InkWeaveSerifSC-Bold.otf`，思源宋体同源子集，SIL OFL 1.1）应用于 AppBar 与大标题层级；`DictScreen.displayDefinition` 过滤同义反复模板释义并诚实提示兜底；终端行号 gutter 与「收起 / 展开符号栏」；个人页版本号去重。
- **跨页打磨与稳定性修复（v3.11.1–v3.11.2）**：词典详情接入 `SelectionArea` + `InkInlineText` 划词复制；词典抽屉改 `SingleChildScrollView`；学习页跨页聚焦计入首屏头部锚点；终端行号 gutter 绑定 `ScrollController` 同步滚动；热点摘要支持长按复制；远端沙箱与更新检查移除无超时 `drain<void>()`，改为 `listen + cancel().timeout(200ms)`；修复悬浮底栏 `minHeight` 回归（标签项改用 `Center(heightFactor: 1)` 包裹，避免在底部槽位松散有界高度下把底栏撑满全屏）；`InkWeaveTokens.packCount` 与规范目录同步为 550 套。

- **应用内更新检查与 APK 下载（v3.4.0–v3.4.1）**：新增 `AppUpdateService`（HTTPS-only、禁用重定向、响应体 2 MiB 上限、零额外原生插件）；启动时按 24 小时冷却静默检查 `zukushig/easy-code` 最新 GitHub Release，发现新版本弹出更新说明与 ABI 分包列表（`arm64-v8a` / 通用包 `app-release.apk` / `armeabi-v7a` / `x86_64`），点击经系统浏览器下载；「我的」页提供「自动检测更新」开关与「检查更新」入口；检查失败不写冷却、不清空已知更新标记，`launchUrl` 带异常兜底。
- **热点学习笔记管理闭环（v3.3.0）**：`TechHotspotsScreen` 新增 AppBar「热点笔记」角标入口与底部管理抽屉，支持查看、复制、编辑、删除 `hotspot:*` 笔记（删除加二次确认），阅读抽屉内可直接「查看 / 编辑笔记」。
- **复习队列术语直达与词典检索（v3.3.0）**：`ReviewQueueSheet` 展示知识包术语中文名，`DictScreen` 支持按 `term.id` 检索并通过 `externalOpenTermId/Token` 自动打开词条详情抽屉。
- **远端代码沙箱接入与安全加固（v3.3.0–v3.4.1）**：沙箱配置弹窗接入动态后端；禁用 HTTP 重定向防 Bearer Token 泄露、流式响应体上限、共享单次 12s 总超时并主动取消流订阅，沙箱 Key 通过 `FlutterSecureStorage` 持久化。
- **UI 细节打磨（v3.3.0、v3.4.1）**：`TextInputDialog` 改用玄猫黑白描边消除默认蓝色焦点框；镜像源弹窗与 AI 接口弹窗文案精简；知识包目录错误横幅纵向排布；「我的」页头部与每日目标行支持大字号省略防溢出；`CodeSymbolBar` 修复首行 `\n` 光标 0 换行越界。
- **终端可插拔运行后端（v3.0.0）**：`RemoteSandboxRunnerBackend` 以强制 HTTPS、共享 12s 总超时、流式响应上限与 `apiKey` 脱敏对接远端沙箱；未配置或请求异常自动回退本地规则后端并标注原因，`TerminalScreen` 支持可选 `runnerBackend` 注入。
- **学习 + 词典联动（v3.1.0）**：微课全部 5 步行内反引号代码统一渲染为等宽浅底代码片段；今日复习队列中到期的术语词条可点击直达「词典」标签页（含可选 `onOpenTermReview` / `onOpenDictTab` 回调，向后兼容）。
- **热点内容闭环（v3.2.0）**：科技热点详情抽屉新增「存为学习笔记」，笔记按 `hotspot:<id>` 写入现有主题笔记并随 `LocalStore` 持久化，自动纳入 JSON 导出/导入备份。
- **终端虚拟符号键盘（v3.2.1）**：编写区底部嵌入暗底横向可滚动符号栏，支持 Python 4 空格 / 其他 2 空格智能缩进、括号引号自动配对与选中包裹，点击后保持编辑器焦点不收起系统键盘。
- **今日复习队列（v2.9.6）**：点击 `InkHeatmapCard` 弹出底部抽屉，聚合当前包与跨包到期微课节点及术语词条，支持一键聚焦节点或直达微课/词典；词典评分后即时显示「已记录评分 · 下次复习：X后」。
- **真机细节打磨（v2.9.7–v2.9.8、v3.2.2）**：知识云图关系胶囊单行省略与更强贝塞尔曲率；每日目标胶囊精简文案并恢复「节点」单位；行内代码渲染告别裸露反引号；热点笔记保存提示改用悬浮 `SnackBar`；`flutter analyze` 零问题、126 项测试全部通过。
- **水墨学习热力图与统一复习汇总（v2.9.0）**：`InkHeatmapCard` 复用 `reviewStates`（微课节点与 `term:<id>` 术语词条），展示今日待复习数量与预计耗时、近 91 天 13×7 宣纸→淡墨→浓墨→焦墨单色热力图与活跃天数，已接入学习页伴学卡与知识云图之间。
- **多镜像自动回退（v2.9.1–v2.9.2）**：目录与单包下载按「用户自定义镜像 → GitHub Raw → 官方 jsDelivr GitHub CDN」自动回退，单源超时 10–12s；`manifest.json` / SHA-256 校验失败立即抛错中止，绝不静默跳过篡改风险。
- **知识云图动效与无障碍（v2.8.7–v2.9.5）**：贝塞尔弧线与虚线关联层级、420ms 笔触生长切换、流向墨点与中心墨晕；呼吸动效改为有限 2 轮并响应 `TickerMode`；环上节点和热力图补齐语义播报；终端浅色模式代码区锁定透明底修复白底白字。
- **AI 离线速览与多轮体验（v2.8.8）**：未配置在线接口且已勾选节点时展示「当前节点离线速览」卡片；AI 多轮流式 Markdown、停止保留、上下文抽屉、代码块跳工作台与连通性测试沿用。
- **水墨双主题品牌图标（v2.8.3–v2.8.4）**：宣纸浅色底 `#F3F3EE` 主图标、玄墨深色底 `#131517` OLED 伴生版与透明底自适应前景（Android 68% 安全区）；「我的」页品牌图标与学习页「墨迹 Inky」头像随明暗主题自动切换。
- **词典双语与详情抽屉**：解析上游 `terms.json` 完整双语与关联字段，`SliverList` 懒加载与关键词高亮，支持双语/中文/英文切换、生词复习评分即时刷新间隔预览及关联示例/术语/节点/AI 联动。
- **学习、微课与热点打磨**：学习与微课 FSRS 按钮满足 `48dp` 触控底线，知识云图支持两环 19 节点、`+N` 溢出与快捷操作条；微课 `PageView` 同步步骤导航；热点同步状态人话化并提供应用内轻阅读与 AI 拆解入口。
- **安全与稳定性基线**：API Key 使用 Android Keystore（`flutter_secure_storage`），`android:allowBackup="false"`，下载强制校验 `manifest.json` SHA-256/长度，备份失败自动回滚快照。

## 推送前检查

`flutter_app/workflows/flutter-build.yml` 与 `.github/workflows/flutter-build.yml` 必须保持一致；`flutter analyze` 应为零问题，`flutter test` 全部通过。

## 内容校验工作流

- `workflows/content-validate.yml`：已从 `v2.3.48` 整合恢复；在 `content/`、`flutter_app/assets/data/` 或 `scripts/validate_all.py` 变动时自动校验 JSON 语法并执行仓库门禁。
- 推送时请将 `flutter_app/workflows/flutter-build.yml` 与 `flutter_app/workflows/content-validate.yml` 一并复制到仓库 `.github/workflows/`。
