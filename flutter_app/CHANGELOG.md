## 3.16.1+31601 (2027-01-02)

- **检查更新弹窗摘要化**（`profile_screen.dart`）：仅截取最新一版更新说明并清理原始 `## / ** / \`` Markdown 符号，不再倾倒全部历史开发日志。
- **AI 404 诊断与输入框优化**（`ai_chat_service.dart`、`ai_screen.dart`）：404 报错明确提示检查 `/v1`（勿重复填 `/chat/completions`）；`HTTPS Base URL` 输入框支持 1–2 行完整显示域名并附带格式提示。
- 版本号、设计令牌与 `User-Agent` 同步对齐至 `3.16.1`。
- **种子包术语释义补齐**：合入 `terms.seed.patched.json`，`assets/data/core.seed/terms.json` 的 6 个核心术语（程序、输入输出、变量、赋值、循环、range）由模板占位文案替换为正式释义，并同步 `manifest.json` 中 `content/terms.json` 的 SHA-256 与 sizeBytes。
- 重新纳入 v3.15.0 发版时补的两处过期测试断言修正（云图汇总文案「关联 N（非前置）」、未配置模型时 AI 按钮文案），`flutter analyze` 无问题、`flutter test` 全绿，确保发版 CI 通过。

## 3.16.0+31600 (2027-01-02)

修复真机录屏与截图（1000012914.mp4 / 1000012912.jpg）核实的全部核心问题：
- **选中态 Chip 文字消失只剩白勾 `✓`**：`ink_weave_theme.dart` 的 `ChipThemeData` 补齐 `secondaryLabelStyle`（`color: scheme.onPrimary`），一次性修复学习页、微课步骤条、终端下栏与我的页全部选中态 Chip 撞色隐形问题。
- **版本号单点对齐（修复装 3.15 却显示 v3.11.2 且误报更新）**：同步更新 `InkWeaveTokens.documentVersion`、`assets/tokens/tokens.json`、`pubspec.yaml` 与 `User-Agent` 至 `3.16.0`。
- **行内加粗解析**：`InkInlineText` 同时支持 `` `code` `` 与 `**bold**`，消除学习卡片、微课与 AI 回复里的裸星号。
- **远端沙箱弹窗去重**：`terminal_screen.dart` 开关副标题精简为一句，保留下方单张内联数据边界说明卡。
- **AI 连接状态诚实化**：`ai_screen.dart` 头部未经过实时连通验证时显示「已配置」而非「已连接」，避免 404 时仍误导为已连接。

## 3.15.0+31500 (2027-01-02)

修复全量代码审查报告全部 6 项问题（1 P1 / 4 P2 / 1 P3）：
- **[P1]** `code_workbench_engine.dart`：本地规则引擎支持最小 Python 变量赋值绑定与 `for <var> in range(<int>):`（上限 100 次）求值，`basics.variables` 与 `python.for-loop` 的 `solutionCode` 可正确通过 exact 判题。
- **[P2]** `pack_catalog_service.dart`：`parseExamples` 保留 `isDrill`（兼容显式字段及 `*.drill` 命名约定），禁用微练 starter 直接判通过的捷径。
- **[P2]** `main.dart`：`onOpenWorkbench` 与 `onOpenDictTab` 在切换主 Tab 前统一执行 `_navKey.currentState?.popUntil((r) => r.isFirst)`，解决云图/节律二级页挡住目标 Tab 的问题。
- **[P2]** `terminal_screen.dart`：`didUpdateWidget` 载入示例时改为 `addPostFrameCallback` 延迟弹 Toast，消除 debug/测试模式下的 build 阶段 `setState` 断言。
- **[P2]** `pack_catalog_screen.dart`：`_selectPack` 增加 `_downloadingPackId != null` 并发守卫，且 `finally` 仅清空当前包状态，防止重复下载与二次 pop。
- **[P3]** `ai_chat_service.dart`：SSE `lineStream` 补充 `.timeout(const Duration(seconds: 25))`，确保连接挂起时可达「流式响应超时」分支并保留已生成内容。
- 同步更新 `User-Agent` 至 `InkWeave-CodeTree-Flutter/3.15.0`。
- 修正两处 3.12 改版后遗留的过期测试断言（`v2349_improvements_test.dart` 云图汇总文案「关联 N（非前置）」、`v250_upgrade_test.dart` 未配置模型时的 AI 按钮文案），`flutter analyze` 无问题、`flutter test` 129 项全绿，确保发版 CI 通过。

## 3.14.2+31402 (2027-01-02)

- **科技热点体验打磨（R2-11）**：
  - `tech_hotspots_screen.dart` 同步状态由泛化「刚刚同步 / 已是最新」升级为带本地时间戳的「同步于 HH:MM / 已是最新 · HH:MM」。
  - 详情抽屉在缺失或非安全 HTTPS 原文链接时明确显示「暂无可用原文链接（仅保留本地摘要）」。
  - 列表卡片元数据在无原文链接时追加 `· 无原文` 标注。
- 同步更新 `User-Agent` 至 `InkWeave-CodeTree-Flutter/3.14.2`。

## 3.14.1+31401 (2027-01-02)

- **接入单一数据源**：`ink_heatmap_card.dart` 改为调用 `ReviewScheduler.summarizeDue()` 汇总跨包节点与词条待复习数量，移除重复循环计数。
- **补充单元测试**：新增 `test/v3140_review_summary_test.dart`，覆盖 `ReviewScheduler.summarizeDue()`、`DictScreen.isPlaceholderDefinition()` 与 `AiServiceState.label`。
- 同步更新 `User-Agent` 至 `InkWeave-CodeTree-Flutter/3.14.1`。

## 3.14.0+31400 (2027-01-02)

- **R2-01 / R2-02（待复习统一聚合模型）**：`review_scheduler.dart` 新增 `ReviewDueSummary` 与 `ReviewScheduler.summarizeDue()`，以单一数据源显式拆分当前包节点 / 跨包节点 / 术语词条三类到期数量（不破坏既有 API）。
- **R2-05（统一 AI 服务状态机）**：`ai_chat_service.dart` 新增 `AiServiceState` 枚举与中文 `label` 扩展，供 AI 页、词典与终端共享统一状态口径。
- **R2-03（词典列表前置标注）**：`dict_screen.dart` 列表卡片在 `termTypeLabel` 后为占位词条追加 `· 待补充`，打开前即可辨识。
- 同步更新 `User-Agent` 至 `InkWeave-CodeTree-Flutter/3.14.0`。

## 3.13.0+31300 (2027-01-02)

- **R2-03（统一占位词条判定）**：`DictScreen` 新增静态方法 `isPlaceholderDefinition()`，详情页与 `displayDefinition()` 共享同一判定逻辑。
- **R2-07（远端沙箱启用态披露卡片）**：`terminal_screen.dart` 开关开启后展示内联数据边界说明卡（发送字段、服务归属、API Key 不随备份导出、即时回退机制）。
- **移动端视觉打磨**：
  - `ink_heatmap_card.dart` 图例左侧补充「近 90 天 · 按每日学习/复习次数着色」说明。
  - `ink_weave_tokens.dart` 适度提亮深色模式 `darkTextTertiary`（`#8B8478` → `#9A9386`），提升低亮度环境可读性。
  - `knowledge_cloud_view.dart` 为中心节点标题包裹 `Tooltip`，长按/悬停可查看完整节点名称。
- 同步更新 `User-Agent` 至 `InkWeave-CodeTree-Flutter/3.13.0`。

## 3.12.2+31202 (2027-01-02)

- **R2-02（掌握状态与 FSRS 评分规则明示）**：`learn_screen.dart` 复习评分行上方新增说明，明确「复习评分仅更新下次复习间隔，不覆盖上方掌握状态」。
- **R2-08 / R2-09（运行上下文与执行引擎标注）**：`terminal_screen.dart` 运行结果状态栏补充 `run.engineLabel`，直观区分 `local-rules` 等执行引擎、退出码与耗时。
- 同步更新 `User-Agent` 至 `InkWeave-CodeTree-Flutter/3.12.2`。

## 3.12.1+31201 (2027-01-02)

- **R2-03（词典占位词条提示）**：`dict_screen.dart` 词条详情的「复习节奏」上方新增检测，若中文释义仍为占位文案则提示先查看所属知识点或 AI 讲解后再评分。
- **R2-04（卡片操作语义清晰化）**：`learn_screen.dart` 将含义模糊的「翻回」改为「收起详解」。
- **R2-06（知识云图关联语义）**：`knowledge_cloud_view.dart` 将顶部关联数文案明确标注为「关联 N（非前置）」，区分有向依赖与关联连线。
- **R2-11（筛选标签防截断）**：`pack_catalog_screen.dart` 为 `FilterChip` 补充显式内边距及 `maxLines: 1, softWrap: false`，确保「全部」图文在窄屏与选中态清晰可读。
- 同步更新 `User-Agent` 至 `InkWeave-CodeTree-Flutter/3.12.1`。

## 3.12.0+31200 (2027-01-02)

- **R2-01（待复习统计口径明确化）**：`learn_screen.dart` 首页提示语显式标注「当前知识包」统计范围，并引导跨包待复习前往「学习节律」查看。
- **R2-05（AI 连接状态跨页统一）**：`DictScreen` 与 `_TermDetailSheet` 新增可选参数 `aiConfigured`（默认 `true`），`main.dart` 透传 `_aiConfig.isConfigured`；未连接模型时词典详情按钮明确提示「尚未连接模型 · 点此前往 AI 页配置」。
- **R2-07 / R2-08（远端沙箱数据边界披露）**：`terminal_screen.dart` 启用开关补充数据发送范围（代码、输入、超时参数）、API Key 不随备份导出与回退本地规则模拟的说明。
- **R2-10（知识包同步信息增强）**：`pack_catalog_screen.dart` 在 304 缓存命中提示中补充当前包总数与本地检查时间（`HH:MM`）。
- 同步更新 `User-Agent` 至 `InkWeave-CodeTree-Flutter/3.12.0`。

# 更新日志

## 3.11.2 (2027-01-02)

- 修复 P0 编译阻断：在 `terminal_screen.dart` 补齐 `_symbolBarVisible` 与 `_shellExpanded` 声明。
- 修复 P0 unused_field：在 `tech_hotspots_screen.dart` 头部恢复 `_lastSyncedAtLabel` 同步状态展示。
- 修复 P1 悬浮底栏溢出与跳动：`floating_tab_bar.dart` 改用 `minHeight`、为朱砂圆点常驻预留占位，并对标签应用 `textScaler.clamp(maxScaleFactor: 1.3)`。
- 修复 P1 令牌漂移：同步 `assets/tokens/tokens.json` 与 Dart `InkWeaveTokens`（纸墨色板、零负字距、`standardMs: 300`）。
- 修复 P1 远程沙箱挂起：`remote_sandbox_runner_backend.dart` 与 `app_update_service.dart` 移除无超时 `drain<void>()`，改为 `listen + cancel().timeout(200ms)`，并更新 `User-Agent` 至 `3.11.2`。
- 修复 P2 交互体验：词典 FSRS 选中态仅显示 `✓ 档位` 避免与反馈区间矛盾；词典抽屉改为 `SingleChildScrollView + Column`；学习页跨页聚焦计入首屏头部锚点，主卡「开始自测」自动展开自测卡并滚动定位；终端行号 gutter 绑定 `ScrollController` 同步滚动；热点摘要包裹 `SelectionArea` 恢复长按复制。
- 同步 `assets/fonts/LICENSE-OFL.txt` 完整 SIL OFL 1.1 文本并加入 `pubspec.yaml` 资源清单；`InkInlineText` 行内代码胶囊补齐 `Semantics`；更新 `codetree_core_test.dart` 与 `v2351_motion_test.dart` 过期断言。
- 合入回归修复：`floating_tab_bar.dart` 标签项改用 `Center(heightFactor: 1)` 包裹，修复 `minHeight` 改动后在底部槽位松散有界高度下把底栏撑满全屏的问题；`InkWeaveTokens.packCount` 同步规范目录为 550 套；更新 `test/v250_upgrade_test.dart` 中 `standardMs: 300` 与纸墨换新后的 `rimTop/rimBottom/searchHighlight` 断言。

## 3.11.1 (2027-01-02)

- 统一行内代码渲染：移除 `lesson_player_screen.dart` 重复的 `_buildInlineCodeText`，改为复用共享 `InkInlineText`（暖纸胶囊样式）并覆盖微练提示文案。
- 词典详情页中英文释义接入 `SelectionArea` + `InkInlineText`，在保留划词复制能力的同时将反引号片段渲染为等宽胶囊。

## 3.11.0 (2027-01-02)

- 学习页信息密度重构：将 `KnowledgeCloudView`（知识云图）与 `InkHeatmapCard`（学习节律）收拢为双列编辑风入口卡，点击进入各自独立二级子页，首屏直接呈现「继续学习」主卡与核心节点列表。
- 同步更新 `test/codetree_core_test.dart`，覆盖学习页新副标题与「知识云图」二级页跳转。

## 3.10.0 (2027-01-02)
- 定制 `1.5px` 墨线导航图标（新增 `lib/widgets/ink_line_icons.dart`）：用零依赖 `CustomPainter` 矢量线条重绘底栏 5 个图标（学习宣纸册 / 词典签页 / 终端 `>_` / 墨线对话气泡 / 简约人物），选中态线宽 `1.85px`、未选中态 `1.45px`，彻底告别实心与描边 Material 图标混用。

## 3.9.3 (2027-01-02)
- 个人页版本号去重（`profile_screen.dart`）：移除顶部重复的版本胶囊，将「检查更新」无新版本副标题改为「点击检查新版本」，版本号统一收敛至「关于」卡片一处展示。

## 3.9.2 (2027-01-02)
- 终端进阶打磨（`terminal_screen.dart`）：代码编辑区左侧新增实时联动行号 gutter（等宽 `tabularFigures`）；编辑器顶栏新增 `收起 / 展开符号栏` 按钮控制 `CodeSymbolBar` 显隐。

## 3.9.1 (2027-01-02)
- 词典模板释义兜底治理（`dict_screen.dart`）：新增 `DictScreen.displayDefinition` 过滤「XX相关核心概念：XX」一类同义反复模板释义，诚实提示「暂无正式释义，可查看所属知识点或让 AI 讲透。」；在 `test/v380_ui_polish_test.dart` 补齐单测。

## 3.9.0 (2027-01-02)
- 内置衬线标题字体（`InkWeaveSerif`）：从 `Noto Serif CJK SC Bold`（思源宋体同源，SIL OFL 1.1）提取 GB2312 一级字库 + 常用标点 + 全量 UI/数据字符子集（3,907 码点，`2.43 MB`），写入 `assets/fonts/InkWeaveSerifSC-Bold.otf`，仅应用于 `AppBar`、`displayLarge`、`headlineMedium`、`titleLarge` 大标题层级，摆脱系统点阵字体干扰。

## 3.8.1 (2027-01-02)
- 回归测试补齐（`test/v380_ui_polish_test.dart`）：新增 4 项自动化验证，覆盖「纸·墨·印」显式 `ColorScheme` 容器色、`InkInlineText` 去反引号渲染、`FloatingTabBar` 12px 标签，以及 `ProfileScreen` 在 `360×640 + 1.6x` 大字号下零溢出。

## 3.8.0 (2027-01-02)
- 卡片与底栏旗舰细节：
  - `GroupedCard` 浅色模式升级为 `0.75dp` 宣纸暖描边（`outlineVariant`）与 `blurRadius: 8` 柔和纸感阴影。
  - `FloatingTabBar` 标签字号提升至 `12px`，当前激活项新增 `4dp` 朱砂印章圆点（`#B23A2C` / `#D95743`），形成全站克制的单点品牌记忆。
- `TechHotspotsScreen` 列表与阅读抽屉摘要接入 `InkInlineText`，统一行内代码胶囊渲染。

## 3.7.0 (2027-01-02)
- 学习页旗舰焦点卡（`learn_screen.dart`）：首屏升级为焦墨底/宣纸白字「继续学习」主卡，直接展示下一待学知识点标题、极细进度条与主操作（`进入微课` / `开始自测`），同时保留 `换包` 与 `看热点` 快捷入口；消除副标题与卡片内的知识包名重复，移除「墨迹 Inky」提示卡无动作的右侧箭头。
- 学习节律热力图（`ink_heatmap_card.dart`）：文案更新为「近 90 天学习节律」与「少 → 多」，空格底色对齐宣纸次级色 `#EFEAE0`。

## 3.6.0 (2027-01-02)
- P2 页面结构重构：
  - 终端工作台（`terminal_screen.dart`）：深色表面「运行」按钮改为纸白底焦墨字高对比主按钮；短代码（<=4 行）编辑器自动收紧高度；「命令行练习」默认折叠，单屏即可覆盖编写—运行—结果闭环。
  - 科技热点（`tech_hotspots_screen.dart`）：列表中 3 个整行灰色关联包药丸收敛为单行黛蓝文字链接 `相关：包名 1、包名 2 +N ›`，显著提升单屏信息密度。
  - 我的（`profile_screen.dart`）：危险操作「重置已掌握进度」移出「关于」，独立置底为确认卡片。
  - AI 助手（`ai_screen.dart`）：快捷问法改为自动换行 `Wrap`（避免第 3 项被横滑硬裁切）；顶栏接口按钮改为直观的「未连接 / 已连接」状态入口。

## 3.5.0 (2027-01-02)
- 纸上墨迹视觉系统（P0 止血 + P1 令牌与主题）：`InkWeaveTokens` 与 `InkWeaveTheme` 全面升级为宣纸暖白（`#F6F3EC` / `#FFFEFA` / `#EFEAE0`）、墨分五色（`#171614` / `#5E5A52` / `#746F65`）与单点朱砂（`#B23A2C` / `#D95743`），显式填满 `ColorScheme` 全部容器角色，去掉中文标题负字距，增强开关关闭态对比度。
- P0 修复词典 FSRS 选中黑底无字（`dict_screen.dart`）：选中态改为显式 `scheme.primary` / `scheme.onPrimary` 并加 `✓` 标记，修复硬编码 `labelMedium` 颜色覆盖问题。
- 新增共享 `InkInlineText`（`lib/widgets/ink_inline_text.dart`），学习页节点摘要告别原始反引号（`` `Tools` `` / `` `Resources` `` / `` `pass@k` ``）。
- 去 AI 味与排版收敛：AI 页去黑话（`尚未连接模型`、`参考节点`、`连接模型`、`这个节点`、`问点什么…`）；终端页改为`命令行练习`与简洁运行提示；科技热点 AppBar 改图标刷新按钮；个人页每日目标改为单行 4 等分分段按钮（消除 3+1 换行）。

## 3.4.1 (2027-01-02)
- P0 修复：`TechHotspotsScreen._notes` 改为 `late final` 清零 `prefer_final_fields`（并通过 `didUpdateWidget` 与父级同步、删除笔记加二次确认）。
- P2 修复：
  - `ProfileScreen` 头部 Row 与每日目标 Row 增加 `Expanded` / `ellipsis`，消除 360dp + 1.6x 大字号溢出；补传 `onOpenReleasePage` 兜底无 APK 资产的 Release 抽屉。
  - `CodeSymbolBar.applyKey` 修复文档首字符为 `\n` 且光标在 `0` 时按 `↵` 触发 `RangeError` 的边界崩溃。
  - `main.dart` 自动更新失败不再写入 24h 冷却时间、不清空已知有更新标记，且 `launchUrl` 补 `try/catch`。
  - `AppUpdateService` 识别 `app-release.apk` 为「通用包（全架构）」并流式限制响应体上限（2 MiB）。
  - `RemoteSandboxRunnerBackend` 共享单次 `12s` 总超时（send + read），超时主动取消流订阅，User-Agent 更新至 `3.4.1`。
- 测试：补充首行 `\n` 光标 0 换行回归测试与 `app-release.apk` 识别测试。

## 3.4.0 (2027-01-02)
- 我的页自动检测更新与 APK 下载：新增 `AppUpdateService`（HTTPS-only、禁用重定向、零额外原生插件），启动时按 24 小时冷却静默检查 `zukushig/easy-code` GitHub Releases 最新版；`ProfileScreen` 新增「自动检测更新」开关与「检查更新」入口，发现新版本弹出更新说明与 ABI 分包（`arm64-v8a` / `universal` / `armeabi-v7a` / `x86_64`）列表，点击经系统浏览器拉取下载。
- 测试：新增 `test/v340_update_test.dart` 覆盖语义化版本比较、APK 排序/HTTPS 过滤与 MockClient 检查更新流程。

## 3.3.0 (2027-01-02)
- UI 打磨（基于真机截图）：`TextInputDialog` 改用玄猫黑白 `focusedBorder` / `enabledBorder`，消除默认蓝色焦点框；镜像源弹窗精简占位符并补 `helperText`；知识包目录错误横幅改为上文下右按钮纵向排布；AI 接口弹窗 `API Key` 标签精简防截断，预设标签单行等宽排布，`测试连接` 按钮撑满宽度。
- 热点学习笔记闭环：`TechHotspotsScreen` 新增 AppBar「热点笔记」角标入口与底部管理抽屉，支持查看、复制、编辑与删除 `hotspot:*` 笔记，并在阅读抽屉直接显示「查看 / 编辑笔记」。
- 复习队列术语直达：`ReviewQueueSheet` 支持展示当前知识包术语中文名，`DictScreen` 支持按 `term.id` 检索并通过 `externalOpenTermId/Token` 自动打开对应词条详情抽屉。
- 远端代码沙箱接入与安全加固：`RemoteSandboxRunnerBackend` 禁用 HTTP 重定向（防 Bearer Token 泄露）、流式限制响应体上限（默认 128 KiB），`LocalStore` 通过 `FlutterSecureStorage` 持久化沙箱 Key，`TerminalScreen` 新增「沙箱」配置弹窗并接入动态后端。
- 测试：补充重定向拒绝、响应体超限、智能换行缩进与 `CodeSymbolBar` Widget 交互测试。

## 3.2.2 (2027-01-02)
- P0 修复（基于 Flutter 3.50.4 实测报告清零全部编译错误与分析告警）：
  - `lib/widgets/review_queue_sheet.dart`：`InkWeaveTokens.radiusCard` → `InkWeaveTokens.radiusLarge`。
  - `lib/data/remote_sandbox_runner_backend.dart`：两处 `return _runFallback(...)` 补上 `await` 消除 `unawaited_return_in_try_block`；细分 `FormatException` 与网络异常回退原因。
  - `lib/widgets/knowledge_cloud_view.dart`：3 处 `TickerMode.of(context)` 替换为 `TickerMode.valuesOf(context).enabled`。
  - `test/v290_features_test.dart`：对齐热力图「跨包待复习 · 微课节点 1 · 术语词条 1」文案。
  - `test/v250_upgrade_test.dart`：版本断言改为比对 `InkWeaveTokens.documentVersion` 与 `tokens.json` 一致；学习卡片点击前恢复 `ensureVisible`。
- P2 精修：
  - `lib/widgets/code_symbol_bar.dart`：按键触控高度提升至 `48dp`，`↵` 换行支持继承当前行前导缩进。
  - `lib/screens/tech_hotspots_screen.dart`：热点笔记保存提示改为 `SnackBarBehavior.floating`。
  - `lib/screens/profile_screen.dart`：每日目标胶囊恢复「节点」单位与 `VisualDensity.compact`，与进度文案一致。

## 3.2.1 (2027-01-02)
- 终端虚拟符号键盘（`lib/widgets/code_symbol_bar.dart`）：
  - 在 `main.py · 编写区` 底部嵌入暗底横向可滚动符号栏（`Tab`、`()`、`{}`、`[]`、`""`、`''`、`:`、`=`、`==`、`!=`、`_`、`,`、`.`、`;`、`->`、`=>`、`<`、`>`、`#`、`↵`、`⌫`）。
  - 支持智能缩进（Python 4 空格 / 其他 2 空格）、括号引号自动配对与选中包裹，点击后通过 `_editorFocusNode` 保持焦点不收起系统键盘。
  - 新增 `test/v321_symbol_bar_test.dart`（3 条纯函数单元测试）。

## 3.2.0 (2027-01-02)
- 方向 C · 热点内容闭环：
  - `tech_hotspots_screen.dart` 详情抽屉新增「存为学习笔记」按钮（可选 `onSaveNote` 回调，100% 向后兼容）。
  - `main.dart` 将热点笔记按 `hotspot:<id>` 写入现有 `_topicNotes` 并通过 `LocalStore.setTopicNotes` 持久化，自动纳入 JSON 导出/导入备份，零结构迁移。
  - 同步 `pubspec.yaml`、`ink_weave_tokens.dart`、`tokens.json`、`README.md` 至 `v3.2.0+30200`。

## 3.1.0 (2027-01-02)
- 方向 B · 「学习 + 词典」联动深化：
  - `lesson_player_screen.dart`：将 `_buildInlineCodeText` 行内代码渲染从「直觉引入」扩展到微课全部 5 步（先猜后讲反馈、常见陷阱、动手微练题干、自测题干与解析）。
  - `review_queue_sheet.dart`、`learn_screen.dart` 与 `main.dart`：到期术语词条支持点击直达「词典」标签页（新增可选 `onOpenTermReview` / `onOpenDictTab` 回调，100% 向后兼容）。
  - 版本同步为 `v3.1.0+30100`。

## 3.0.0 (2027-01-02)
- 方向 A · 「终端」可插拔真运行闭环基础：
  - 新增 `lib/data/remote_sandbox_runner_backend.dart`（`RunnerConfig` + `RemoteSandboxRunnerBackend`）：强制 `https://`、超时 `12s`、输出上限 `64 KiB`、`toJson` 默认剥离明文 `apiKey`；未配置或网络/HTTP 异常时自动回退至 `LocalRuleRunnerBackend` 并在 `engineLabel` 如实标明回退原因。
  - `terminal_screen.dart` 新增可选 `runnerBackend` 注入参数（默认保持本地规则后端，100% 向后兼容）。
  - 新增 `test/v300_runner_test.dart`（4 条离线单元测试，覆盖协议解析、HTTPS 拦截、503 回退与密钥脱敏）。
  - 版本同步为 `v3.0.0+30000`。

## 2.9.8 (2027-01-02)
- 真机细节打磨（基于 `1000012857` / `1000012858` 实测截图）：
  - `lesson_player_screen.dart`：新增 `_buildInlineCodeText`，将「直觉引入」中的行内反引号 `` `code` `` 渲染为等宽浅底代码片段，告别裸露反引号，并提升行高至 `1.55`。
  - `profile_screen.dart`：每日目标胶囊精简为 `3 个 / 5 个 / 8 个 / 12 个` 避免 `12 节点` 孤立换行；「联网科技热点」副标题由截断的 raw URL 改为 `离线快照 · 联网自动拉取最新热点`。
  - 同步 `documentVersion`、`tokens.json` 与 `README.md` 版本号至 `v2.9.8`。

## 2.9.7 (2027-01-02)
- 真机细节打磨（基于 `1000012855` / `1000012856` 实测截图）：
  - `knowledge_cloud_view.dart`：为 `前置 / 后续 / 关联` 胶囊补充 `maxLines: 1, overflow: TextOverflow.ellipsis`，修复长标题硬裁切（如 `Pr` 被截断）；小幅增强贝塞尔弧线曲率（`0.16 → 0.22`，最小 `14dp`），让短路径连线更具水墨枝脉感。
  - `terminal_screen.dart`：受控沙箱命令行输入提示精简为 `输入命令（help / ls）`，避免宽字体下截断。

## 2.9.6 (2027-01-02)
- 统一今日复习队列（`lib/widgets/review_queue_sheet.dart`）：点击 `InkHeatmapCard` 即可弹出底部抽屉，聚合当前包与跨包到期微课节点及 `term:<id>` 术语词条；支持一键聚焦节点或直达微课。
- 词典抽屉反馈完善（`lib/screens/dict_screen.dart`）：点击 FSRS 评分后在按钮下方显示「已记录评分 · 下次复习：X后」。
- 新增 `ReviewQueueSheet` 交互单测（`test/v290_features_test.dart`）。

## 2.9.5 (2027-01-02)
- P3 文档对齐：`README.md`、`ink_weave_tokens.dart` 与 `assets/tokens/tokens.json` 的版本号同步更新为 `v2.9.5`。
- P3 无障碍：`KnowledgeCloudView` 环上节点补充 `Semantics(button: true, label: ...)`（播报前置/后续/关联/节点）；`InkHeatmapCard` 补充整体活跃天数与跨包待复习语义标签。
- P3 测试补充：`test/v290_features_test.dart` 新增 `downloadPack` SHA-256 校验失败立即中止（不回退 CDN）与 `KnowledgeCloudView` 有限呼吸动画可 `pumpAndSettle` 收敛两条回归测试。

## 2.9.4 (2027-01-02)
- P0 审查清零（对应 Flutter 3.50.4 实测审查报告）：
  - 删除 `lib/data/bundled_assets.dart` 冗余 `Brightness` 导入，修复 `flutter analyze` `unnecessary_import`。
  - `knowledge_cloud_view.dart` 将无限呼吸改为 2 轮有限周期并监听 `TickerMode.of(context)`、缓存 `Listenable.merge`；`main.dart` 为 `IndexedStack` 中的 `LearnScreen` 包裹 `TickerMode(enabled: _selectedIndex == 0)`，解决切 Tab 后台重绘与 `pumpAndSettle` 超时。
  - 修复 `test/v290_features_test.dart` mock 中文响应为 UTF-8 `Response.bytes` 并补齐 `charset=utf-8`。
  - 更新 `test/codetree_core_test.dart` 断言以兼容 AI 离线速览卡重复展示已选节点标题。
  - 恢复 `test/v250_upgrade_test.dart` 的 `find.textContaining('良好 · ')` + `find.ancestor` 断言。
- P2/P3 修复：
  - `dict_screen.dart` 术语详情抽屉维护局部 `_reviewState` / `_lastGrade`，评分后即时刷新间隔预览并高亮选中态。
  - `main.dart` `onRateTermReview` 同步更新 `_dailyStudied`，修复个人页目标进度滞后。
  - `ink_heatmap_card.dart` 明确文案为「跨包待复习 · 微课节点 X · 术语词条 Y」。
  - `pack_catalog_service.dart` 统一 `_fetchManifest` 超时为 `12s`。
  - `pubspec.yaml` 移除已无引用的 `flutter_svg` 依赖。

## 2.9.3 (2027-01-02)
- 回归测试（`test/v290_features_test.dart`）：新增 4 条单元/组件测试，覆盖 `InkWeaveTokens.packCount == 564`、`BundledAssets.brandIcon192/512` 明暗切换、`InkHeatmapCard` 微课/术语统一到期与活跃天数统计，以及 `fetchCatalogWithEtag` 遇 503 自动回退 `cdn.jsdelivr.net` 并返回 `sourceUrl`。

## 2.9.2 (2027-01-02)
- 单包下载多镜像自动回退（`lib/data/pack_catalog_service.dart`）：将 `downloadPack` 拆分为多源重试 + `_downloadPackFromRoot`，按「用户自定义镜像 → GitHub Raw → 官方 jsDelivr GitHub CDN」顺序回退，单请求超时收紧为 `12s`；遇到 `SHA-256` / `manifest` 校验失败时立即中止抛错，绝不静默跳过篡改风险。

## 2.9.1 (2027-01-02)
- 多镜像自动回退（`lib/data/pack_catalog_service.dart`）：`fetchCatalogWithEtag` 遇到 DNS 解析失败、超时或异常状态码时，自动按「用户自定义镜像 → GitHub Raw → 官方 jsDelivr GitHub CDN」顺序回退；仅向主源发送 `If-None-Match` 避免跨 CDN 弱 ETag 冲突，单源超时缩短至 `10s`，并向后兼容地新增可选 `sourceUrl` 字段。

## 2.9.0 (2027-01-02)
- 水墨学习热力图与统一复习汇总（`lib/widgets/ink_heatmap_card.dart`）：
  - 直接复用现有 `reviewStates`（兼容微课节点与 `term:<id>` 术语词条），无需备份字段迁移或新增依赖。
  - 汇总今日待复习微课/术语数量与预计耗时（分钟）；展示近 91 天（13×7）宣纸 → 淡墨 → 浓墨 → 焦墨（深色模式为玄墨 → 月白）单色热力图与活跃天数。
  - 已接入 `learn_screen.dart` 伴学卡与知识云图之间。

## 2.8.8 (2027-01-02)
- AI 助手离线体验（`ai_screen.dart`）：未配置在线接口且已勾选节点时，在空状态页补充「当前节点离线速览」卡片（展示最多 2 个已选节点的标题、难度标签与摘要），消除大片空白并提升离线实用性。

## 2.8.7 (2027-01-02)
- 知识云图动效升级（`knowledge_cloud_view.dart`）：
  - 生硬直线改为交错二阶贝塞尔弧线 + 淡墨晕染底层，`关联/其他` 连线改为虚线以突出主路径层次。
  - 新增切换中心节点时的 `420ms` 笔触生长展开（`PathMetric.extractPath`）、中心节点缩放淡入（`AnimatedSwitcher`）与周边节点平滑位移（`AnimatedPositioned` + `Curves.easeOutCubic`）。
  - 前置（外→中）与后续（中→外）路径附带轻柔流向墨点，中心增加呼吸扩散墨晕环；全程尊重系统 `MediaQuery.disableAnimations`（减少动态效果）。
  - 顺带修正中心节点 `left` 偏移（由 `cx - 50` 修正为 `cx - _centerWidth / 2`，精确居中）。

## 2.8.6 (2027-01-02)
- P0 修复（`terminal_screen.dart`）：修复浅色模式下代码编写区因全局 `InputDecorationTheme` 填充白底导致的“白底白字”失读问题，显式锁定 `fillColor: Colors.transparent`、`filled: true`、透明无边框及 `#64D2FF` 光标色。
- P0 对齐（`ink_weave_tokens.dart`）：`packCount` 从 `563` 更新为 `564`，同步修正学习页与知识包目录搜索提示；顺带更新 `pack_catalog_service.dart` 注释。
- P1 排版（`pack_catalog_screen.dart`）：副标题精简为 `X 主题 · Y 术语 · Z 例` 消除孤字「例」；离线/DNS 报错提示条新增「切镜像」直达按钮。
- P1 视觉（`tech_hotspots_screen.dart`）：离线横幅内白底矩形缩略图替换为融合主题色的 `Icons.cloud_off_rounded`；筛选胶囊顺序调整为「全部 / 分类」在前、「未读 / 仅收藏」在后。
- P1 精简（`ai_screen.dart`）：副标题精简为 `未配置接口 · 兼容 OpenAI HTTPS`，输入框提示精简为 `输入问题（引用已选节点）`，避免宽字体下截断与孤字换行。
- P1 云图（`knowledge_cloud_view.dart`）：适度放宽中心与双环节点胶囊宽度（`100/84/68` → `118/96/78`），减轻窄屏与宽字体截断。

## 2.8.4 (2027-01-01)
- 主题适配：`BundledAssets` 新增 `iconDark192`/`iconDark512`、`iconForeground`/`iconForegroundDark` 及 `brandIcon192(brightness)` / `brandIcon512(brightness)`；顺带修正注释中的目录套数为 `564`。
- 个人页：`profile_screen.dart` 品牌图标随浅色/深色主题自动切换宣纸浅色版与玄墨 OLED 版，并增加 `0.75dp` `outlineVariant` 细边。
- 伴学卡：`learn_screen.dart` 中「墨迹 Inky」头像由旧单色 SVG 升级为圆形裁切的水墨玄猫图标，同步适配明暗主题，并移除不再使用的 `flutter_svg` 导入。

## 2.8.3 (2027-01-01)
- 视觉：替换为极简写意印象派水墨应用图标（宣纸浅色底 `#F3F3EE` 主图标 + 玄墨深色底 `#131517` OLED 伴生版 + 无字朱砂方印）。
- 资源：补齐 `codetree-icon-{1024,512,192}.png`、`codetree-icon-dark-{1024,512,192}.png` 及透明底自适应前景 `codetree-icon-foreground(-dark).png`（按 Android 68% 安全区居中裁切）。
- 配置：将 `pubspec.yaml` 中 `adaptive_icon_background` 更新为 `#F3F3EE`；更新 `workflows/flutter-build.yml`，仅在前景 PNG 缺失时才回退运行 `render_launcher_icons.py`，防止 CI 覆盖水墨位图前景。

## v2.5.0+20500 (`CHG-20270101-172`)
- **视觉去 AI 味与光效基座**：`GroupedCard` 新增深色 OLED 顶部高光渐变细描边与浅色轻柔环境阴影；`FloatingTabBar` 升级为共享弹簧滑动胶囊指示器 + 镜面高光边 + 高对比度降级，并将 `auto_awesome` 星光图标替换为克制的对话图标；`InkWeaveTokens` 同步 `radiusTag`、高光与检索高亮令牌，`InkWeaveTheme` 启用 `FontFeature.tabularFigures()` 与克制 `ChipThemeData`；`ink_motion.dart` 补齐 `InkSprings` 四组弹簧与 `InkBreathingStatus`。
- **共享代码块高亮**：新增 `InkCodeBlock`，集成 `val_highlight_flutter`（由 `gpt_markdown` 引入并显式声明），统一 `InkWeaveTokens.terminalBg`、语言角标、复制按钮与「工作台」直跳。
- **AI 多轮流式 Markdown**：`AiChatService` 新增 `parseSseContentDelta`、`streamAsk`（SSE 增量流式 + 非流式 JSON 自动回退）与 `testConnection`；`AiScreen` 升级为完整多轮文档式对话流（`gpt_markdown` 渲染 + 未闭合代码围栏防闪烁）、可搜索节点上下文抽屉、动态快捷指令、存为节点笔记、代码块跳工作台及常用 OpenAI 兼容服务预设。
- **词典双语与详情抽屉**：`TermItem` 向后兼容扩展 `termType` / `definitionEn` / `exampleIds` / `relatedTermIds` / `topicIds` / `reviewStatus`；`DictScreen` 改为 `SliverList.builder` 懒加载、关键词高亮、简洁三层双语排版与无多余药丸，新增双语对照详情抽屉（关联示例直跳工作台、关联术语/节点跳转、问 AI 解释及 `aiDraft` 诚实标示）。
- **学习、微课与热点打磨**：`LearnScreen` 替换为真实单色 SVG 墨猫图标与状态驱动提示、`SliverList` 懒加载、卡片翻面平滑展开，修复 FSRS 四档按钮至 `48dp` 触控底线；`LessonPlayerScreen` 去除 emoji 反馈改为语义图标、方向感切换动画、代码块高亮与间隔预览；`TechHotspotsScreen` 同步状态文案人话化、`matchedPackIds` 映射中文包名并新增应用内轻阅读抽屉与 AI 拆解联动；`TerminalScreen` 替换 `auto_awesome` 为诊断图标。
- **测试**：新增 `test/v250_upgrade_test.dart` 并同步更新 `test/v2351_motion_test.dart`。
- **发布前核验修复**：补齐 `PackCatalogService.parseTerms` 与 `LoadedPackBundle` 缓存往返的词条扩展字段解析；修复词典分组首尾行与详情抽屉非均匀边框配圆角导致的 paint 断言崩溃；修复 AI 流式中途停止/切包时 `_sending` 未复位与 completer 悬挂，并避免用户上滑阅读时被流式滚动拽回底部；修正热点 Reader Sheet 到 AI 页的双重 pop 跳转，热点 AI 拆解与词典问 AI 真正落到 AI 页；AI 代码片段跳工作台采用 `free` 自由预览判题模式；学习页响应外部聚焦时自动复位筛选并滚动定位到目标卡片；`tokens.json` 同步新增高光/微标签/弹簧令牌。

## v2.4.17+20417 (`CHG-20270101-171`)
- **P0 清零**：移除 `main.dart` 未使用 import，`flutter analyze` 零问题；修复 `code_workbench_engine_test.dart` 中文响应夹具编码（UTF-8 bytes + charset），`flutter test` 76 项全通过。
- **微练判题修复**：`CodeExample` 新增 `isDrill`，`LocalRuleRunnerBackend` 不再对未修改的 starterCode 直接返回 `expectedOutput`；非 Python 微练跳过 Python 冒号规则并支持 `console.log` / `println` / `sysout` / `fmt.Print` / `println!` / `echo` 字面量打印预览，无法解析时明确提示使用 AI 诊断；`matchesExpectedOutput` 不再让空期望值恒真。
- **AI 诊断竞态修复**：诊断始终按当前代码快照重新运行；编辑、运行、应用/撤销补丁均递增 `_diagnoseSeq`，旧请求返回时校验代码与示例未变。
- **安全收紧**：旧版明文 API Key 迁移失败时改为仅保留内存态并清理明文偏好，启动时提示重新保存；下载知识包强制要求 `manifest.json` 并为 `topics/terms/examples` 与清单声明的 `edges/lessons` 校验 SHA-256/size，缺失或下载失败直接拒绝；镜像源地址拒绝查询串与片段。
- **备份与缓存**：备份导入增加失败回滚快照；导入包无缓存回退种子包时持久化元数据并提示；目录缓存解析/编码移到 `compute`，列表按 80 条增量渲染「加载更多」，ETag 在缓存失效/回退内置目录时清空。
- **布局与无障碍回归**：AI 页标题、知识云图头部、学习卡片按钮组、终端编辑区标题与视窗标签改用 `Expanded/Flexible/Wrap/FittedBox`，360dp + 1.6x 字号无溢出；新增 `test/v2417_regression_test.dart` 覆盖备份安全、底栏无障碍与大字号布局。
- 同步 `README`、`assets/tokens/tokens.json`、`InkWeaveTokens.documentVersion` 版本号至 `v2.4.17`。

## v2.4.13+20413 (`CHG-20270101-170`)
- 对齐 `v2.5.1` 知识包 Schema：`DrillTask` 新增可选字段 `language`、`validationMode`（`exact`/`contains`/`regex`）与 `solutionCode`（向后兼容旧包）。
- `TerminalScreen` 新增 `injectedLanguage`，编辑区标题随当前微练语言动态显示 `main.py` / `main.js` / `main.ts` / `Main.kt` / `main.rs` / `main.go` / `query.sql` / `script.sh` 等文件名。
- 在 `test/lesson_v2_test.dart` 补充新字段解析与往返序列化单测。

## v2.4.12+20412 (`CHG-20270101-169`)
- 升级 `workflows/flutter-build.yml` 与 `workflows/content-validate.yml` 中官方 GitHub Actions 至 Node 24 运行时版本（`actions/checkout@v7`、`actions/setup-java@v6`、`actions/upload-artifact@v7`、`actions/setup-python@v7`），消除 Node.js 20 弃用警告。

## v2.4.11+20411 (`CHG-20270101-168`)
- **P2-2 安全存储收紧（`local_store.dart`）**：`flutter_secure_storage` 写入失败时不再静默降级写入明文 `SharedPreferences`，改为仅保留当前会话内存态并暴露 `aiApiKeyStoredInMemoryOnly`。
- **P2-8 下载校验强化（`pack_catalog_service.dart`）**：将 `edges.json` 与 `lessons.json` 同步纳入 `manifest.json` SHA-256/`sizeBytes` 校验；`fetchRequiredList` 将 `FormatException` 包装为带文件名的 `PackDownloadException`。
- **CI 权限收紧（`workflows/content-validate.yml`）**：补齐 `permissions: contents: read` 与 `persist-credentials: false`。

## v2.4.10+20410 (`CHG-20270101-167`)
- 新增 `describeCatalogError()`，在目录刷新与知识包下载失败时透出真实原因（15 秒超时 / HTTP 404/403 / DNS 网络失败 / JSON 解析异常），不再统一吞成「无法连接 GitHub」。
- `PackCatalogService.fetchCatalog` / `downloadPack` 新增可选 HTTPS `baseUrl` 参数，`LocalStore` 新增 `repoMirrorBaseUrl`；`PackCatalogScreen` 右上角新增镜像源配置弹窗（留空恢复默认 GitHub raw 源）。
- 在 `test/catalog_isolate_test.dart` 补充 `describeCatalogError` 单元测试。

## v2.4.9+20409 (`CHG-20270101-166`)
- **P2-1**：`main.dart` 备份导入时核对缓存包与导入 `activePackId` 是否一致，同步刷新 `_lessonsByTopicId` 并清空 `_injectedDrillExample`，避免串包。
- **P2-5**：`pack_catalog_screen.dart` 新增 `_loadSeq` 防旧刷新覆盖新结果，目录列表改用 `ListView.separated` 懒渲染。
- **P2-6**：`lesson_player_screen.dart` 顶部 5 步 `ChoiceChip` 改为横向滚动 `Row`，避免 320dp 窄屏与大字号溢出。
- **P3-6**：`ai_chat_service.dart` 将 `choices`/`message` 硬转改为 `is List`/`is Map` 安全检查，格式异常时返回明确提示。

## v2.4.8+20408 (`CHG-20270101-165`)
- **P0 全清**：修复 `tech_hotspots_screen.dart:208` `_loading -> _isRefreshing`；修复 `terminal_screen.dart:592` 非法插值 `\$`；修复 `code_workbench_engine_test.dart:83` JSON 夹具改为 `jsonEncode`（消除 2 条 info lint 与断言失败）；同步 `codetree_core_test.dart` 断言并让 `PackCatalogEntry.fromJson` 兼容 `titleZh`。
- **P1 全清**：修复首次点击「AI 诊断」在 `_diagnosis == null` 时的空断言崩溃；分隔条 `Semantics` 补齐 `increasedValue`/`decreasedValue`；`main.dart` 移除销毁 5 个 Tab 状态的 `AnimatedSwitcher` 包裹；`FloatingTabBar` 改用 `Expanded + FittedBox` 消除 360dp 溢出并在 `Semantics` 补齐 `onTap`；`LocalStore._applyBackup` 禁止覆盖本机 `aiBaseUrl` 防止 API Key 外泄。
- **P2/P3 清理**：`TerminalScreen` 增加 `_diagnoseSeq` 防乱序覆盖与重复请求；`AiScreen` 仅将 `isLive && !cancelled` 回复写入上下文历史；`LessonV2.fromJson` 改为安全类型判断；统一版本号为 `v2.4.8+20408`、`pack_catalog_screen` 占位文案改为 `563`、移除未使用的 `cupertino_ui`、`InkShimmerList` 在减弱动效下停止 ticker、`TextInputDialog` 支持滚动。

## v2.4.7+20407 (`CHG-20270101-164`)
- `LessonV2`（及其子模型）补齐 `toJson()`，`LoadedPackBundle` 新增可选 `lessons` 字段并支持缓存序列化，完全兼容既有 `schemaVersion: 1` 知识包。
- `PackCatalogService.downloadPack()` 同步拉取可选的 `content/lessons.json`（缺失时平滑返回空列表）。
- `main.dart` 在恢复缓存包与切换知识包时同步更新 `_lessonsByTopicId` 并清理上一套包的微练上下文，避免 `core.seed` 微课串包。

## v2.4.6+20406 (`CHG-20270101-163`)
- 为 `TerminalScreen` 代码编辑区、可拖拽分屏分隔条（支持 `slider` + `onIncrease`/`onDecrease` 读屏调整比例）及下层视窗标签（输出/对照/诊断）补齐 `Semantics` 无障碍语义。
- 为 `LessonPlayerScreen` 顶部微课进度条与「先猜后讲」预测选项补齐 `Semantics` 语义标签与选中状态播报。

## v2.4.5+20405 (`CHG-20270101-162`)
- 在 `pack_catalog_service.dart` 抽出顶层 `parseCatalogIndexJson(String raw)`，在远端拉取与离线回退（`BundledAssets.loadCatalogIndex()`）两处统一使用 `compute()` Isolate 后台解析 403KB `catalog-index.json`，避免主线程掉帧。
- 新增 `test/catalog_isolate_test.dart` 单元测试覆盖正常解析、空 `packId` 过滤与非法 JSON 异常。

## v2.4.4+20404 (`CHG-20270101-161`)
- 新增 `LessonV2.toDrillExample()`，将微课 `drill.starterCode` 与 `expectedOutput` 映射为工作台 `CodeExample`。
- `TerminalScreen` 新增 `injectedExample` / `injectedExampleToken` 与微练快选条，点击「去工作台练手」后自动载入对应微练代码与期望输出。
- `main.dart` 打通微课播放器与终端工作台的直传闭环，并保持与既有知识包示例切换兼容。

## v2.4.3+20403 (`CHG-20270101-160`)

### 打通微课入口与工作台联动
- `lib/data/bundled_assets.dart`：新增 `loadCoreSeedLessons()` 从内置 `assets/data/core.seed/lessons.json` 加载 3 节标杆微课。
- `lib/screens/learn_screen.dart` & `lib/main.dart`：支持微课的节点翻转卡片新增「开始微课」按钮，点击通过 `InkSpringPageRoute` 打开 `LessonPlayerScreen`；微课内可一键跳至开发工作台并实时写入 `ReviewScheduler` 与每日进度。

## v2.4.2+20402 (`CHG-20270101-159`)

### 5 步微课播放器（Lesson v2）
- `assets/data/core.seed/lessons.json`：整合由 `scripts/compile_pack.py` 编译生成的 3 节标杆微课。
- `lib/models/lesson_v2_models.dart`（新增）：实现 `LessonV2`、`PredictQuestion`、`DrillTask`、`LessonReview` 数据模型。
- `lib/screens/lesson_player_screen.dart`（新增）：实现 `引入 → 猜输出（错项针对性解释） → 陷阱 → 渐进提示微练（可跳工作台） → FSRS 四档自测` 完整 5 步交互闭环。
- `test/lesson_v2_test.dart`（新增）：覆盖 `LessonV2.fromJson` 与播放器错/对项即时反馈测试。

## v2.3.54+20354 (`CHG-20270101-158`)

### AI 诊断闭环与工作台联动
- `lib/data/ai_chat_service.dart`：新增 `diagnoseCode(...)`，自动打包代码、输出/报错与参考示例（不含 API Key 与无关笔记），解析结构化 JSON（兼容去除 Markdown 代码围栏），离线或异常时无缝回退至本地规则诊断。
- `lib/screens/terminal_screen.dart` & `lib/main.dart`：接入 `aiConfig` 与工作台顶部「AI诊断」按钮；诊断结果来源标示 `AI 教练` 徽章。
- `test/code_workbench_engine_test.dart`：新增 `AiChatService.diagnoseCode` 在线 JSON 解析与异常回退单测。

## v2.3.53+20353 (`CHG-20270101-157`)

### 仿 IDE 上下分屏开发工作台
- `lib/data/code_workbench_engine.dart`（新增）：抽象可插拔 `CodeRunnerBackend`（预留后续接入端侧轻量 Python/JS 解释器），实现 `LocalRuleRunnerBackend`、逐行对照 `computeLineDiff`、新手语法规则检查 `findBasicSyntaxIssue` 与 3 级渐进诊断 `diagnoseLocally`。
- `lib/screens/terminal_screen.dart`：升级为仿真实 IDE 的上下可调分屏工作台（上层带行宽/撤销/运行的等宽编写区 + 可拖拽分隔条 + 下层「输出 / 对照 / 诊断」三标签视窗），支持 3 级渐进提示、一键应用补丁与撤销，并保留底部受控沙箱命令行与历史芯片。
- `test/code_workbench_engine_test.dart`（新增）：覆盖 Diff 算法、语法诊断、本地运行后端与渐进诊断建议单元测试。

## v2.3.52+20352 (`CHG-20270101-156`)

### 离线恢复与真机反馈修复
- `lib/screens/pack_catalog_screen.dart`：联网失败且列表为空时强制回退读取内置 `assets/data/catalog-index.json`；移除易混淆的静态方块/假按钮插画 `empty-state-mono.png`，改为简洁图标 + 真实「重新加载目录」按钮；补齐 `RefreshIndicator` 下拉刷新、橡皮筋滚动与错误卡片内联「重试」按钮。
- `lib/screens/tech_hotspots_screen.dart`：补齐 `RefreshIndicator` 下拉刷新、`inkBounceScrollPhysics` 与错误卡片内联「重试」按钮。
- `lib/screens/terminal_screen.dart`：将 `_history` 最近 6 条命令渲染为可点击快捷芯片，点击即可重跑。
- `lib/theme/ink_weave_tokens.dart` & `pubspec.yaml`：将 `packCount` 与实际 `catalog-index.json`（563 套）对齐，同步版本号至 `v2.3.52` / `2.3.52+20352`。

## v2.3.51+20351 (`CHG-20270101-155`)

### 动效系统与真机缺陷修复
- `lib/widgets/ink_motion.dart`（新增）：提供 `inkBounceScrollPhysics`（橡皮筋回弹滚动）、`BouncyPressable`（基于 `AnimationController` + `SpringSimulation` 的可打断按压回弹）、`InkSpringPageRoute`（淡入淡出+轻微滑入过渡路由，支持返回中断与减弱动效）与 `InkShimmerList`（黑白单色呼吸骨架加载动画）。
- `lib/widgets/floating_tab_bar.dart`：修复真机底部 5 个 `CupertinoIcons` 缺字框（`☒`），全部替换为已打包的 Material `Icons.*`；叠加 `BouncyPressable` 按压回弹与 `AnimatedScale` 弹性放大。
- `lib/widgets/grouped_card.dart`、`lib/main.dart`、主页面列表：为可点击卡片接入回弹按压，Tab 切换接入可打断 `AnimatedSwitcher` 淡入微移过渡，子页面跳转切至 `InkSpringPageRoute`，目录页加载态升级为 `InkShimmerList`。
- `test/v2351_motion_test.dart`（新增）：覆盖可打断回弹、骨架屏与 Material 图标渲染测试。

## v2.3.50+20350 (`CHG-20270101-154`)

### 安全与无障碍
- `lib/widgets/floating_tab_bar.dart`：为 5 个底部 Tab 补充 `Semantics(button, selected, label)` 读屏语义标签，并联动系统级 `MediaQuery.maybeDisableAnimationsOf(context)` 减弱动画设置。
- `lib/screens/terminal_screen.dart`：抽离纯函数 `resolveSandboxCommand(...)`，支持白名单命令大小写归一化，严格校验 `cat` 目标并拦截 `..` / `/` / `\` 路径穿越；新增最近 6 条会话命令历史记录。
- `test/v2350_a11y_sandbox_test.dart`：新增沙箱安全解析单元测试与 `FloatingTabBar` 语义标签 Widget 测试。

## v2.3.49+20349

### 工程与依赖
- 迁移 Flutter 3.50 界面导入：`material_ui` / `cupertino_ui` 替换已弃用的 `package:flutter/material.dart` 与 Cupertino 图标引用。
- 依赖新增 `crypto`、`flutter_secure_storage`、`flutter_launcher_icons`；开发依赖升级 `flutter_lints ^6.0.0`。
- `flutter analyze` 零问题，测试数量由 30 个增加到 49 个。

### 数据与网络
- `TermAlias` 兼容上游 `{text, locale, matchType}` 对象别名，`TermItem.localizedName` 优先展示中文别名，修复真实 `terms.json` 别名显示为对象字符串的问题。
- 知识包下载强制校验必需文件 HTTP 状态与 JSON 数组结构，失败抛出 `PackDownloadException`；`edges.json` 仍允许缺失。
- 知识包路径改为分段白名单校验并拒绝查询串、编码字符、空分段；`core.seed` 缺省路径修正为 `content/seed/core.seed`。
- 上游存在 `manifest.json` 时校验 `topics/terms/examples` 的 SHA-256 与字节长度；`PackCatalogEntry` 的 counts 字段兼容字符串与浮点数。
- 目录接口非 2xx 不再静默返回空列表；下载失败时展示具体原因。

### 本地存储与备份
- AI API Key 改用系统安全存储，自动迁移旧版 `pref_ai_api_key`，备份 JSON 依然不包含密钥。
- 新增按自然日统计的每日学习进度，掌握节点与完成复习时累加，跨天自动清零。
- 备份导入先完整解析并校验 `schemaVersion`，全部合法后统一写入；`dailyGoal` 钳制到 1..99；损坏的单条复习记录跳过。
- 恢复备份后重新加载当前知识包缓存，缓存缺失时回退内置种子包。

### 界面与交互
- 知识云图按 `relation` 区分前置、后续与关联节点，`shouldRepaint` 逐坐标比较目标点。
- 学习页待复习计数仅统计当前知识包节点，并补充高阶难度筛选。
- 词典按本地化名称展示与搜索。
- AI 助手支持停止请求、保留最近 6 轮会话、上下文预算截断与网络错误分类提示。
- 笔记、接口配置、备份导入弹窗的文本控制器改由弹窗自身持有，消除关闭动画期间提前释放风险。
- 热点页外链打开失败兜底；远端返回空列表时保留当前内容与缓存。

### 构建与发布
- `flutter-build.yml` 固定 Flutter 3.50.4 与 JDK 17，补充顶层 `permissions`、`concurrency` 与 checkout `persist-credentials: false`。
- 修复签名密码写入方式，改用 Python 直接生成 `android/key.properties`。
- 注入 `INTERNET` 权限、`android:allowBackup="false"` 与应用名称「玄猫格致」，新增 `flutter_launcher_icons` 自适应图标生成步骤。
- APK 构建后校验 `applicationId`、应用名称与签名证书指纹。
- 新增 `tools/render_launcher_icons.py` 从 SVG 渲染透明底前景图标。

## v2.3.48

- 初始 Flutter 跨端重构版本快照。
