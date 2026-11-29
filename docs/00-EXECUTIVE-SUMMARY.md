# 00 执行摘要与优化说明

> 本文件是项目的优化说明层，用于提供单一评审入口、决策索引和文档同步规则。专项文档继续承载完整需求、架构、协作、数据、测试与安全约束。

- 文档版本：v0.72.0
- 适用范围：CodeTree 产品与架构规划阶段
- 当前状态：尚未进入 Android 编码、真实 AI（人工智能）联调或设备验证
- 事实来源：专项源文档
- 单文件合集：由 `scripts/merge_docs.py` 生成
- 生成校验：由 `scripts/merge_docs.py --check` 执行

## 1. 本次优化内容

| 已识别问题 | 优化动作 | 落点 | 可核对结果 |
| --- | --- | --- | --- |
| 12 份源文档缺少统一评审入口 | 新增执行摘要、项目一页纸、阅读路径和决策索引 | 本文件 | 合集第 1 章可独立完成范围评审 |
| 合并文档与源文档容易漂移 | 增加确定性生成脚本与 `--check` 校验模式 | `scripts/merge_docs.py` | 源文档变更后可重生成合集与压缩包 |
| Agent（智能体）派发上下文格式不统一 | 新增派发模板，明确最小上下文和返回要求 | `docs/templates/AGENT_DISPATCH.md` | 每次派发都可关联任务卡和验收条件 |
| 规则重复且权威来源不够直观 | 建立文档效力表和同步责任 | 本文件、`README.md` | 冲突按固定顺序处理，不靠临场解释 |
| 关键技术决策散落在架构文档 | 建立决策索引、负责人和进入实现的前置条件 | 本文件第 5 节 | 7 项架构决策可逐项追踪 |
| 里程碑与任务之间缺少一页式映射 | 建立交付包视图 | 本文件第 6 节 | M0～M5 与 WBS（工作分解结构）范围对应 |
| 部分约束文本使用动机条件式表述 | 改为行为锚定的状态与动作描述 | `docs/03-AGENT-COLLABORATION.md`、`docs/07-SECURITY-RELEASE.md` | 生成脚本会扫描并拒绝特定逃逸措辞 |
| 验证依赖人工检查 | 增加脚本自测、正反例校验、链接和任务编号校验 | `scripts/merge_docs.py` | 校验包含锚点、相对链接、任务编号和压缩包完整性 |
| 美术风格缺少统一来源 | 新增墨猫视觉规范、设计令牌和三类图标母版 | `docs/09-VISUAL-DESIGN.md`、`design/tokens.json` | 色值、字阶、圆角、间距、动效和 48dp 触控规则可逐项核对 |
| 知识树延展缺少明确规则 | 定义云图分层、稳定布局、聚合预算、非颜色关系表达和返回行为 | `docs/09-VISUAL-DESIGN.md`、`design/graph/knowledge-cloud.svg` | 同数据重复进入布局一致，第二层展开与等价列表均通过实际交互检查 |
| 每次更新边界不清 | 新增逐次变更记录、版本规则、视觉专项条例与强制校验 | `docs/10-UPDATE-POLICY.md`、PR 模板、CI | 每次更新均记录范围、证据、限制与回退；视觉资产校验进入 CI |

## 2. 一页纸项目卡

| 项目 | 内容 |
| --- | --- |
| 产品 | 原生 Android 编程学习应用，以知识树组织内容，以词典、双语示例、终端和 AI（人工智能）助手形成学习闭环 |
| MVP（最小可行产品） | 离线学习闭环、安全终端、可配置 AI（人工智能）助手、声明式插件、知识包下载和苹果式简约体验 |
| 非目标 | 完整 Linux、社区、账号云同步、付费系统、无限制任意代码执行 |
| 技术形态 | Kotlin（编程语言）、Jetpack Compose（Android 声明式界面工具包）、Room（本地数据库）、FTS（全文检索）、WorkManager（后台任务）、SAF（系统文件访问框架） |
| 关键安全边界 | 终端白名单命令、应用私有目录沙箱、声明式插件、Keystore（密钥库）保护、用户确认后的 AI（人工智能）上下文发送 |
| 当前规划产物 | 51 份源文档、259 份文本工程与设计资产、26 份 PNG 视觉预览、90 项 WBS（工作分解结构）任务、4 个 GitHub 工作流、1 个复合动作、4 个校验脚本、1 份单一全量合集（正文 51 章 + 附录 A）、1 份压缩包 |
| 未开展事项 | Android 源码、自动化测试用例、真实 AI（人工智能）服务联调、真机验证、APK（Android 安装包）构建 |

## 3. 阅读路径

| 角色 | 推荐顺序 |
| --- | --- |
| 协调者 | 本文件 → [03 AI Agent 协作规范](03-AGENT-COLLABORATION.md) → [04 WBS](04-WBS.md) → [06 测试与验收](06-TESTING-ACCEPTANCE.md) |
| 架构负责人 | 本文件 → [02 技术架构](02-ARCHITECTURE.md) → [05 数据与插件规范](05-DATA-CONTENT-PLUGIN.md) → [07 安全与发布](07-SECURITY-RELEASE.md) |
| 功能开发 Agent（智能体） | 本文件 → `AGENTS.md` → [01 PRD](01-PRD.md) → [02 技术架构](02-ARCHITECTURE.md) → 所属任务卡 |
| 内容负责人 | 本文件 → [01 PRD](01-PRD.md) → [05 数据与插件规范](05-DATA-CONTENT-PLUGIN.md) → 内容审查记录 |
| 质量保障 | 本文件 → [01 PRD](01-PRD.md) → [06 测试与验收](06-TESTING-ACCEPTANCE.md) → [07 安全与发布](07-SECURITY-RELEASE.md) |
| 安全负责人 | 本文件 → [07 安全与发布](07-SECURITY-RELEASE.md) → [05 数据与插件规范](05-DATA-CONTENT-PLUGIN.md) → [03 Agent 协作规范](03-AGENT-COLLABORATION.md) |
| 发布负责人 | 本文件 → [08 GitHub 工作流效率规范](08-GITHUB-WORKFLOW.md) → [07 安全与发布](07-SECURITY-RELEASE.md) → [06 测试与验收](06-TESTING-ACCEPTANCE.md) → 生成脚本校验结果 |
| 设计负责人 | 本文件 → [09 视觉与美术设计规范](09-VISUAL-DESIGN.md) → [10 每次更新条例](10-UPDATE-POLICY.md) → [02 技术架构](02-ARCHITECTURE.md) → 视觉资产校验结果 |

## 4. 权威来源与同步规则

| 信息 | 权威来源 | 冲突处理 |
| --- | --- | --- |
| 安全、隐私与法律约束 | [07 安全与发布](07-SECURITY-RELEASE.md) | 安全约束优先，其余文档同步修订 |
| 用户需求与优先级 | [01 PRD](01-PRD.md) | 产品需求优先于实现便利性 |
| 模块边界与公开接口 | [02 技术架构](02-ARCHITECTURE.md)、ADR（架构决策记录） | ADR（架构决策记录）通过后更新生产端、消费端和测试 |
| 内容、词典与插件格式 | [05 数据与插件规范](05-DATA-CONTENT-PLUGIN.md) | 字段语义以规范为准 |
| 任务范围、依赖和状态 | [04 WBS](04-WBS.md)、任务卡 | 任务卡补充执行细节，不改写已冻结需求 |
| 测试与发布门禁 | [06 测试与验收](06-TESTING-ACCEPTANCE.md) | 未通过门禁的任务维持进行中或阻塞 |
| 协作状态机与交接 | [03 Agent 协作规范](03-AGENT-COLLABORATION.md) | 执行记录和实际仓库状态优先于口头摘要 |
| 单一全量合集 | 由 51 份源文档、259 份文本工程与设计资产生成，26 份 PNG 预览入包 | 正文冲突时源文档生效，附录冲突时工程文件生效；运行脚本重生成合集与压缩包 |

同步命令：

```text
python3 scripts/merge_docs.py
python3 scripts/merge_docs.py --check
```

第一条命令生成 `CodeTree-项目文档合集.md`（正文 51 章 + 附录 A 收录 40 份文本工程与设计资产全文）、项目根目录下的 `CodeTree-合并文档包.zip`，并同步一份压缩包到工作区根目录；压缩包另含 15 份 PNG 视觉预览。第二条命令只校验，不写入；除正文锚点、链接、任务编号、约束文本和版本一致性外，还会逐字比对附录文件全文，源文档或资产变更后合集未重生成时会失败。手工编辑合集的内容会在下次生成时被覆盖。

视觉与更新条例校验命令：

```text
python3 scripts/validate_design.py --self-test
python3 scripts/validate_design.py
```

该门禁验证图标三版本、渐变令牌、单色镂空、云图结构、PNG 尺寸、规范页可访问性关键规则和更新条例必备字段。真机视觉、TalkBack 和性能结论必须单独记录。

## 5. 决策索引

| 决策编号 | 主题 | 当前状态 | 负责人 | 里程碑 | 进入实现的前置条件 |
| --- | --- | --- | --- | --- | --- |
| D-001 | Android SDK（软件开发工具包）版本矩阵 | ADR Proposed 已起草，待评审 | ARCH（架构负责人） | M0 | 锁定最小/目标 SDK（软件开发工具包）及依赖兼容矩阵 |
| D-002 | 知识图谱渲染组件 | ADR Proposed 已起草，待评审 | ARCH（架构负责人） | M0 | 完成大图性能、维护成本和版本兼容验证 |
| D-003 | Python/JavaScript 受控运行时 | ADR Proposed 已起草，待评审 | ARCH（架构负责人） | M3 后 | 明确许可、资源限制、取消和卸载行为 |
| D-004 | AI（人工智能）直连与后端代理默认模式 | ADR Proposed 已起草，待评审 | ARCH（架构负责人） | M3 | 明确发行模式、密钥责任和隐私说明 |
| D-005 | 插件签名信任链 | ADR Proposed 已起草，待评审 | SEC（安全负责人） | M4 后 | 明确密钥轮换、撤销和来源展示 |
| D-006 | Room（本地数据库）迁移与内容版本切换 | ADR Proposed 已起草，待评审 | ARCH（架构负责人） | M2 | 完成旧数据迁移和失败回退测试 |
| D-007 | Termux/Linux 适配 | ADR Proposed 已起草，待评审 | ARCH（架构负责人） | P2 | 完成独立威胁模型和发行政策评估 |
| D-008 | 文档合集生成方式 | 原则已定，脚本已交付 | COORD（协调者） | M0 | `scripts/merge_docs.py --check` 通过 |
| D-009 | 墨猫品牌与云图视觉语言 | 设计方向与静态资产已交付 | DESIGN（设计负责人） | M1 | `scripts/validate_design.py` 通过；Android 真机与 TalkBack 验证完成后进入实现验收 |

ADR（架构决策记录）未产出时，对应实现任务维持 Backlog（待办）状态。ADR（架构决策记录）同步到架构、数据、测试和安全文档后，任务才可进入 Ready（可执行）状态。

## 6. 交付包视图

| 交付包 | 里程碑 | WBS（工作分解结构）范围 | 主责角色 | 出口条件 |
| --- | --- | --- | --- | --- |
| 规划基线 | M0 | CT-000-01、本文件、生成脚本 | COORD（协调者）/ARCH（架构负责人） | 文档、决策索引和脚本校验通过 |
| 基础体验 | M1 | CT-000-02～09、CT-700-01 | ARCH（架构负责人）/DESIGN（设计负责人） | 应用可启动，导航和通用状态可测试 |
| 离线学习 | M2 | CT-010、CT-100、CT-200 | DATA（数据负责人）/LEARN（学习模块）/DICT（词典模块） | 飞行模式完成知识树、词典、双语和进度闭环 |
| 知识包与插件 | M4 | CT-300、CT-600 | DATA（数据负责人）/PLUGIN（插件模块） | 下载恢复、校验、启停、卸载和恶意包测试通过 |
| 安全终端 | M3 | CT-400 | TERMINAL（终端模块）/SEC（安全负责人） | 白名单、沙箱、诊断、补全和资源限制通过 |
| AI（人工智能）助手 | M3 | CT-500 | AI（人工智能模块）/QA（质量保障） | 流式、取消、上下文确认和错误状态通过 |
| 体验与发布 | M5 | CT-700-02～06、CT-800 | DESIGN（设计负责人）/QA（质量保障）/RELEASE（发布负责人） | P0（首版必须）门禁、设备矩阵和回滚记录通过 |

## 7. MVP（最小可行产品）验收闭环

1. 用户完成首次引导并选择学习方向。
2. 下载或加载一个已签名校验的知识包。
3. 在飞行模式下打开知识树并进入当前路径节点。
4. 查询关联术语，阅读中文解释、英文语法和双语示例。
5. 在终端运行预置安全示例，检查高亮、诊断、输出和取消状态。
6. 主动选择 AI（人工智能）上下文并请求解释，或验证未配置状态。
7. 返回知识节点保存学习进度；全程不依赖账号、社区或完整 Linux。

## 8. Agent（智能体）最小派发包

派发消息使用 `docs/templates/AGENT_DISPATCH.md` 生成，任务卡使用 `docs/templates/TASK_CARD.md`，暂停或跨角色流转使用 `docs/templates/HANDOFF.md`。

最小派发包必须包含：任务编号、用户价值、已确认事实、已排除方向、目标、非目标、允许修改路径、共享文件、输入契约、输出契约、验收条件、测试命令、禁止动作、交接要求和期望返回格式。

## 9. 质量门禁

| 检查项 | 通过条件 |
| --- | --- |
| 脚本自测 | 标识生成、链接重写、代码块内标题保护、正文/附录分区、围栏自适应、附录正反例全部通过 |
| 章节锚点 | 正文 51 个源文档章节，0 个重复锚点，0 个失效内部引用；附录按原样收录，不参与正文计数 |
| 相对链接 | 0 个未转换的跨文档相对链接 |
| WBS（工作分解结构） | 90 个唯一任务编号，90 条任务定义，0 个重复定义 |
| 约束文本 | 0 处动机条件式禁止、0 处开脱措辞、0 处延后转嫁措辞 |
| 工程与设计附录 | 259 份文本文件的标记、清单、标题与全文逐字一致；工具源码和设计源码里的示例字面量不污染正文校验 |
| 视觉资产 | 3 套同源图标、渐变与令牌一致、单色透明镂空、26 份 PNG 尺寸准确、云图层级完整、规范页具备键盘与减少动效支持 |
| 压缩包 | 包含单一全量合集、51 份源文档、259 份文本工程与设计资产、26 份 PNG 预览，ZIP（压缩包）完整性检查通过 |
| GitHub 工作流 | 4 个工作流与 1 个复合动作通过结构、路径过滤、并发、超时、权限与策略校验 |
| 版本一致性 | README（项目总览）、执行摘要与设计令牌统一为 v0.72.0，执行摘要含 v0.72.0 变更记录 |

## 10. 下一步执行顺序

1. ARCH（架构负责人）按第 5 节组织 D-001～D-007 的 Proposed 草案评审，通过后更新决策状态并同步相关文档。
2. COORD（协调者）把依赖完整的 M0 任务从 Backlog（待办）移入 Ready（可执行）。
3. 每次源文档、工程或视觉资产变更后先运行 `python3 scripts/merge_docs.py` 重生成合集，再运行 `python3 scripts/merge_docs.py --check`、`python3 scripts/validate_workflows.py` 与 `python3 scripts/validate_design.py` 复核。
4. 工程初始化时以 D-001 锁定的版本矩阵建立 Version Catalog（版本目录）。
5. 按第 6 节交付包顺序推进实现，每个里程碑使用第 9 节门禁验收。

## 11. 变更记录

| 版本 | 变更 |
| --- | --- |
| v0.1 | 12 份源文档、90 项 WBS（工作分解结构）任务、静态单文件合集和分卷压缩包 |
| v0.2 | 新增执行摘要、Agent（智能体）派发模板和确定性生成脚本；源文档增至 14 份；更新 README（项目总览）、AGENTS（智能体约束）、协作与安全文档中的引用及行为锚定表述；合集与压缩包改为脚本生成 |
| v0.3 | 新增 GitHub 工作流效率规范（第 8 章）与 4 个分层工作流、复合动作、标签规则、PR（拉取请求）模板、CODEOWNERS 示例；新增工作流确定性校验脚本与时效性比对；源文档增至 15 份；压缩包纳入工作流与校验脚本 |
| v0.4 | 把 12 份工程配置与脚本按原样并入单文件合集，形成正文 15 章 + 附录 A 的单一全量交付入口；生成脚本新增正文/附录分区校验、自适应代码围栏、附录清单与全文一致性校验；统一 README、执行摘要与合集头部滞后的版本号 |
| v0.5 | 新增墨猫视觉规范和逐次更新条例；交付黑灰渐变主图标、自适应前景、单色图标、知识云图与可交互规范页；云图扩散、稳定布局、聚合预算和非颜色关系表达进入设计与测试门禁；设计令牌、SVG、HTML 和 4 份 PNG 并入统一交付；新增设计校验脚本与 CI 门禁；源文档增至 17 份，文本附录增至 19 份 |
| v0.6 | M0 资产基线补齐（CHG-20261128-01）：新增五份内容 JSON Schema、core.seed 种子知识包（AI 草稿）与内容校验脚本并接入 CI；起草七份 ADR（Proposed，待评审）；扩展视觉资产（展开态云图、深浅色首页预览、品牌空状态、512/96 图标预览）；合集头部计数改为按清单动态生成；源文档增至 25 份，文本附录增至 35 份，PNG 预览增至 10 份 |
| v0.7 | 核心体验视觉资产补齐与规范页优化（CHG-20261128-02）：新增节点详情、安全终端、中英词典、AI 助手四组核心界面预览与离线单色墨猫插画；优化 visual-language.html 纳入全量界面与状态画廊；validate_design.py 改为动态资产计数并补齐新资产门禁与反例自测；源文档增至 26 份，文本附录增至 40 份，PNG 预览增至 15 份 |
| v0.8 | 审美预览、知识库与 Agent 协作指导完善（CHG-20261128-03）：新增首次引导与知识包管理预览；新增学习路径 Schema 与 paths.json，core.seed 扩充至 10 节点/13 边/11 术语/20 示例；新增内容审查清单与 PR 评审门禁模板；源文档增至 29 份，文本附录增至 44 份，PNG 预览增至 17 份 |
| v0.9 | 动效云图、生动知识库、版本命名与更新渠道（CHG-20261128-04）：新增弹簧动效与云图聚焦令牌、墨猫微交互彩蛋及四态动效预览；重写 core.seed 10 节点生活化类比摘要；完善按变更大小/类型区分的版本号命名规范；新增第 11 章行业对标、App 内更新渠道与演进路线及更新渠道界面预览；源文档增至 31 份，文本附录增至 46 份，PNG 预览增至 19 份 |
| v0.10 | 品牌命名、新资产与可靠性加固（CHG-20261128-05）：确立猫主题品牌名「喵码树 · MeowTree」与墨猫「墨迹（Inky）」；新增墨迹成就页预览与错误状态单色插画；新增一键全量校验脚本 validate_all.py；validate_content.py 新增孤立节点连通性与示例代码非空校验；validate_design.py 禁止 SVG 内嵌位图；源文档增至 32 份，文本附录增至 49 份，PNG 预览增至 21 份 |
| v0.11 | 品牌重塑玄猫格致、开屏动画与全面优化（CHG-20261128-06）：正式更名「玄猫格致 · InkWeave」（去树字、重文化）；新增浅/深色 680ms 开屏动画预览与交互重播演示；core.seed 扩充至 16 节点/22 边/18 术语/32 示例/3 学习路径；新增知识库编撰指南与 Android 模块脚手架指南；源文档增至 35 份，文本附录增至 51 份，PNG 预览增至 23 份 |
| v0.12 | 知识库实时更新与可部署资产落地（CHG-20261128-07）：新增 live-sync-feed Schema、build_live_feed.py 清单生成脚本、core.seed/live-feed.json 样例、app-live-sync-light 界面预览与 LIVE_SYNC_SPEC 客户端落地规格；源文档增至 37 份，文本附录增至 55 份，PNG 预览增至 24 份 |
| v0.13 | 多知识包扩展、示例实测与 Kotlin 令牌导出（CHG-20261128-08）：新增第二套完整专题包 kotlin.basics（6 节点/7 边/6 术语/12 示例/1 路径）；新增 Python 示例沙箱实测脚本 verify_seed_examples.py（26/26 通过）与 Compose 令牌导出脚本 export_android_tokens.py（生成 InkWeaveTokens.kt）；源文档增至 38 份，文本附录增至 66 份，PNG 预览保持 24 份 |
| v0.14 | 三语专题知识包、Kotlin 领域骨架与本地预览服务（CHG-20261128-09）：新增第三套专题包 js.web-basics（形成 Python+Kotlin+JS 三语 28 节点基线）；新增 InkWeaveModels.kt、LiveSyncVerifier.kt 与本地只读预览服务器 preview_docs.py；源文档增至 39 份，文本附录增至 77 份，PNG 预览保持 24 份 |
| v0.15 | Compose 主题、实时更新仓储与测试骨架（CHG-20261128-10）：新增 InkWeaveTheme.kt、LiveSyncRepository.kt 与 InkWeaveContractTest.kt；export_android_tokens.py 新增 --check 并接入 validate_all.py（10/10 门禁）；源文档增至 40 份，文本附录增至 80 份，PNG 预览保持 24 份 |
| v0.15.1 | 云图稳定布局算法与单测补齐（CHG-20261128-11）：按补丁版本规范递增至 v0.15.1；新增 KnowledgeCloudLayout.kt 与 KnowledgeCloudLayoutTest.kt；源文档增至 41 份，文本附录增至 82 份 |
| v0.16.0 | 全模块 Kotlin 骨架、第四知识包与平板/诊断预览（CHG-20261128-12）：新增终端、词典、AI、Room 迁移四大 Kotlin 模块及单测；新增 git.algorithms 专题包（共 4 包 34 节点 68 示例，34/34 Python 示例实测通过）；新增平板双栏与终端诊断预览；源文档增至 42 份，文本附录增至 97 份，PNG 预览增至 26 份 |
| v0.17.0 | Gradle 版本目录、插件安全门禁、SQL 知识包与资产看板（CHG-20261128-13）：新增 libs.versions.toml、DeclarativePluginValidator.kt 及单测；新增第五套知识包 sql.databases（全库共 5 包 40 节点 80 示例，40/40 Python/SQLite 示例实测通过）；新增资产总览看板 asset-dashboard.html；源文档增至 43 份，文本附录增至 109 份，PNG 预览保持 26 份 |
| v0.18.0 | 七套知识包基线、Compose 云图画布与工程脚手架生成器（CHG-20261128-14）：新增 rust.ownership 与 linux.shell-basics 两套知识包（全库达 7 包 52 节点 104 示例，46/46 Python 示例实测通过）；新增 InkWeaveAppShell.kt、KnowledgeCloudCanvas.kt 与 bootstrap_android_project.py 一键工程脚手架生成器；源文档增至 44 份，文本附录增至 128 份，PNG 预览保持 26 份 |
| v0.19.0 | 第八知识包、全库目录索引与完整 Gradle 工程生成（CHG-20261128-15）：新增 http.networking 知识包（全库达 8 包 58 节点 116 示例，52/52 Python 示例实测通过）；新增 content/catalog-index.json 与 generate_catalog_index.py 校验门禁；bootstrap_android_project.py 升级输出完整 10 模块 build.gradle.kts 与 AndroidManifest.xml；源文档增至 45 份，文本附录增至 138 份 |
| v0.20.0 | 十大知识体系全覆盖与交互式 Web 体验版（CHG-20261128-16）：新增 docker.containers 与 security.appsec 两套知识包（全库达 10 包 70 节点 140 示例，62/62 Python 示例实测通过）；新增零依赖交互式 Web 学习体验版 inkweave-web-app.html；源文档增至 46 份，文本附录增至 155 份 |
| v0.21.0 | Compose 专题知识包、环形 Web 云图与健康/离线工具（CHG-20261128-17）：新增 android.compose 知识包（全库达 11 包 76 节点 152 示例）；inkweave-web-app.html 升级为真实环形 SVG 云图与 LiveSync 检测；新增 check_pack_health.py 与 export_offline_bundle.py；源文档增至 47 份，文本附录增至 165 份 |
| v0.22.0 | 全套 Android 业务界面/数据层 Kotlin 代码与三套高实用知识包（CHG-20261128-18）：新增 PackJsonLoader.kt、LearningProgressTracker.kt、TopicDetailScreen.kt、TerminalAndDictScreens.kt、AiAndPacksScreens.kt 与单测（共 23 份 Kotlin 文件）；新增 python.stdlib、ts.types 与 testing.qa 三套知识包（全库达 14 包 94 节点 188 示例 96 术语，86/86 Python 示例实测通过）；源文档增至 48 份，文本附录增至 195 份 |
| v0.23.0 | 全栈 Android 架构闭环与 16 套知识库（CHG-20261128-19）：新增 InkWeaveViewModel.kt、SecureKeystoreVault.kt、PlayInAppUpdateCoordinator.kt、AppNavigationGraph.kt、InkWeaveStorageBackup.kt 与端到端冒烟测试（共 29 份 Kotlin 文件）；新增 android.architecture 与 data.structures 两套知识包（全库达 16 包 106 节点 212 示例 108 术语，98/98 Python 示例实测通过）；源文档增至 49 份，文本附录增至 217 份 |
| v0.24.0 | Android 入口/后台同步/流式 AI 实现与 18 套知识库（CHG-20261128-20）：新增 MainActivity.kt、InkWeaveApplication.kt、LiveSyncWorker.kt、OpenAiSseClient.kt 与单测（共 34 份 Kotlin 文件）；新增 regex.text 与 concurrency.async 两套知识包（全库达 18 包 118 节点 236 示例 120 术语，116/116 Python 示例实测通过）；源文档增至 50 份，文本附录增至 238 份 |
| v0.25.0 | Room DAO、HTTP 实时传输、引导成就页与 20 套知识库（CHG-20261128-21）：新增 InkWeaveDao.kt、HttpLiveFeedTransport.kt、OnboardingScreen.kt、AchievementsScreen.kt 与单测（共 39 份 Kotlin 文件）；新增 system.design 与 clean.code 两套知识包（全库达 20 包 130 节点 260 示例 132 术语，141/141 Python 示例实测通过）；源文档增至 51 份，文本附录增至 259 份 |
| v0.26.0 | 知识包中心、设置更新页、FTS4 检索与 23 套知识库（CHG-20261128-22）：新增 PackManagerScreen.kt、SettingsAndUpdateScreen.kt、TermDictionaryFtsDao.kt 与 PackAndFtsTest.kt（共 43 份 Kotlin/TOML 文件）；新增 functional.fp、math.cs-foundations 与 devops.ci-cd 三套知识包（全库达 23 包 148 节点 296 示例 150 术语）；源文档增至 52 份，文本附录增至 287 份 |
| v0.27.0 | 测验引擎、离线包安全导入、脱敏诊断与 26 套知识库（CHG-20261128-23）：新增 TopicQuizEngine.kt、OfflinePackImporter.kt、DiagnosticExportService.kt 与 QuizAndImporterTest.kt（共 47 份 Kotlin/TOML 文件）；新增 os.processes-threads、compilers.basics 与 distributed.systems 三套知识包（全库达 26 包 166 节点 332 示例 168 术语）；源文档增至 53 份，文本附录增至 315 份 |
| v0.28.0 | 测验界面、语法高亮、路径规划与 29 套知识库（CHG-20261128-24）：新增 TopicQuizScreen.kt、CodeSandboxHighlightEngine.kt、LearningPathPlanner.kt 与 PlannerAndHighlightTest.kt（共 51 份 Kotlin/TOML 文件）；新增 crypto.applied、graphs.algorithms 与 ml.foundations 三套知识包（全库达 29 包 184 节点 368 示例 186 术语）；源文档增至 54 份，文本附录增至 343 份 |
| v0.29.0 | 知识云筛选、连胜引擎、快照回滚与 32 套知识库（CHG-20261128-25）：新增 KnowledgeCloudFilterBar.kt、StreakAndGoalEngine.kt、PackRollbackManager.kt 与 StreakAndRollbackTest.kt（共 55 份 Kotlin/TOML 文件）；新增 dynamic.programming、design.patterns 与 performance.profiling 三套知识包（全库达 32 包 202 节点 404 示例 204 术语）；源文档增至 55 份，文本附录增至 371 份 |
| v0.30.0 | 路线图界面、离线终端、目录检索与 35 套知识库（CHG-20261128-26）：新增 LearningPathScreen.kt、OfflineTerminalSandboxScreen.kt、PackCatalogSearchEngine.kt 与 CatalogAndPathUiTest.kt（共 59 份 Kotlin/TOML 文件）；新增 databases.internals、cloud.kubernetes 与 observability.sre 三套知识包（全库达 35 包 220 节点 440 示例 222 术语）；源文档增至 56 份，文本附录增至 399 份 |
| v0.31.0 | 词条卡片、冲突裁决、免打扰提醒与 38 套知识库（CHG-20261128-27）：新增 TermDetailSheet.kt、SyncConflictResolver.kt、StudyReminderScheduler.kt 与 ConflictAndReminderTest.kt（共 63 份 Kotlin/TOML 文件）；新增 protocols.serialization、bitops.encoding 与 interview.patterns 三套知识包（全库达 38 包 238 节点 476 示例 240 术语）；源文档增至 57 份，文本附录增至 427 份 |
| v0.32.0 | 书签笔记、依赖拓扑校验与 41 套知识库（CHG-20261128-28）：新增 TopicBookmarkDao.kt、StudyNotesAndBookmarksScreen.kt、PackDependencyResolver.kt 与 BookmarkAndDependencyTest.kt（共 67 份 Kotlin/TOML 文件）；新增 memory.gc、api.rest-graphql 与 math.linear-stats 三套知识包（全库达 41 包 256 节点 512 示例 258 术语）；源文档增至 58 份，文本附录增至 455 份 |
| v0.33.0 | DeepLink 路由、笔记导出、物理引擎与 44 套知识库（CHG-20261128-29）：新增 StudyNoteMarkdownExporter.kt、DeepLinkRouter.kt、KnowledgeCloudPhysicsStep.kt 与 DeepLinkAndPhysicsTest.kt（共 71 份 Kotlin/TOML 文件）；新增 search.indexing、messaging.queues 与 compiler.regex-fsm 三套知识包（全库达 44 包 274 节点 548 示例 276 术语）；源文档增至 59 份，文本附录增至 483 份 |
| v0.34.0 | 每日复习队列、JSON 预检与 47 套知识库（CHG-20261128-30）：新增 ReviewQueueEngine.kt、DailyReviewScreen.kt、JsonSchemaLiteValidator.kt 与 ReviewQueueAndValidatorTest.kt（共 75 份 Kotlin/TOML 文件）；新增 trees.tries-heaps、cli.tooling 与 web.security-auth 三套知识包（全库达 47 包 292 节点 584 示例 294 术语）；源文档增至 60 份，文本附录增至 511 份 |
| v0.35.0 | 推荐引擎、离线归档、无障碍动效与 50 套知识库（CHG-20261128-31）：新增 TopicRecommendationEngine.kt、OfflineBundleExporter.kt、AccessibilityAndMotionPolicy.kt 与 RecommendationAndMotionTest.kt（共 79 份 Kotlin/TOML 文件）；新增 networking.sockets、ai.agents-tools 与 android.performance 三套知识包（全库达 50 包 310 节点 620 示例 312 术语）；源文档增至 61 份，文本附录增至 539 份 |
| v0.36.0 | 热力图、提示词预算、网络门控与 53 套知识库（CHG-20261128-32）：新增 TopicMasteryHeatmapScreen.kt、AiPromptBudgetManager.kt、NetworkConnectivityMonitor.kt 与 BudgetAndConnectivityTest.kt（共 83 份 Kotlin/TOML 文件）；新增 caching.redis-cdn、storage.filesystems 与 frontend.state-render 三套知识包（全库达 53 包 328 节点 656 示例 330 术语）；源文档增至 62 份，文本附录增至 567 份 |
| v0.37.0 | 判题桥接、完整性巡检、状态横幅与 56 套知识库（CHG-20261128-33）：新增 TopicExampleRunnerBridge.kt、PackIntegrityAuditWorker.kt、AppErrorBanner.kt 与 RunnerAndAuditTest.kt（共 87 份 Kotlin/TOML 文件）；新增 event.sourcing-cqrs、data.pipelines-etl 与 systems.hardware-cpu 三套知识包（全库达 56 包 346 节点 692 示例 348 术语）；源文档增至 63 份，文本附录增至 595 份 |
| v0.38.0 | LWW 合并、增量包差异、墨猫映射与 59 套知识库（CHG-20261128-34）：新增 TopicBookmarkSyncAdapter.kt、InkyMascotMoodMapper.kt、OfflinePackDiffCalculator.kt 与 SyncAdapterAndDiffTest.kt（共 91 份 Kotlin/TOML 文件）；新增 networking.grpc-rpc、security.supply-chain 与 algorithms.strings 三套知识包（全库达 59 包 364 节点 728 示例 366 术语）；源文档增至 64 份，文本附录增至 623 份 |
| v0.39.0 | 闪卡复习、小地图导航、版本说明与 62 套知识库（CHG-20261128-35）：新增 TopicFlashcardScreen.kt、KnowledgeCloudMinimapMath.kt、AppReleaseNotesRegistry.kt 与 FlashcardAndMinimapTest.kt（共 95 份 Kotlin/TOML 文件）；新增 devops.iac-terraform、algorithms.geometry 与 python.internals 三套知识包（全库达 62 包 382 节点 764 示例 384 术语）；源文档增至 65 份，文本附录增至 651 份 |
| v0.40.0 | 掌握度 DAO、快捷面板、引导状态机与 65 套知识库（CHG-20261128-36）：新增 TopicMasteryDao.kt、QuickJumpCommandPalette.kt、OnboardingChecklistState.kt 与 MasteryDaoAndOnboardingTest.kt（共 99 份 Kotlin/TOML 文件）；新增 concurrency.lockfree、cloud.serverless-edge 与 testing.property-fuzz 三套知识包（全库达 65 包 400 节点 800 示例 402 术语）；源文档增至 66 份，文本附录增至 679 份 |
| v0.41.0 | 分享卡片、沙盒历史 DAO、空状态卡与 68 套知识库（CHG-20261128-37）：新增 TopicShareCardFormatter.kt、PracticeSandboxHistoryDao.kt、UiEmptyStateCard.kt 与 ShareAndHistoryTest.kt（共 103 份 Kotlin/TOML 文件）；新增 networking.loadbalance、ai.rag-evaluation 与 kotlin.coroutines-flow 三套知识包（全库达 68 包 418 节点 836 示例 420 术语）；源文档增至 67 份，文本附录增至 707 份 |
| v0.42.0 | 测验历史 DAO、启动编排、双语格式与 71 套知识库（CHG-20261128-38）：新增 TopicQuizHistoryDao.kt、AppStartupOrchestrator.kt、LocaleFormattingHelper.kt 与 StartupAndFormattingTest.kt（共 107 份 Kotlin/TOML 文件）；新增 databases.sharding-rep、android.compose-anim 与 security.zero-trust 三套知识包（全库达 71 包 436 节点 872 示例 438 术语）；源文档增至 68 份，文本附录增至 735 份 |
| v0.43.0 | 子图提取、下载重试、学时统计与 74 套知识库（CHG-20261128-39）：新增 TopicGraphSubtreeExtractor.kt、PackDownloadRetryPolicy.kt、StudySessionTimerTracker.kt 与 SubtreeAndRetryTest.kt（共 111 份 Kotlin/TOML 文件）；新增 databases.nosql-graph、ai.llm-serving 与 testing.contract-e2e 三套知识包（全库达 74 包 454 节点 908 示例 456 术语）；源文档增至 69 份，文本附录增至 763 份 |
| v0.44.0 | 进度行、签名信封校验、搜索历史与 77 套知识库（CHG-20261128-40）：新增 TopicProgressBarRow.kt、PackFeedSignatureVerifier.kt、SearchHistoryStore.kt 与 SignatureAndHistoryStoreTest.kt（共 115 份 Kotlin/TOML 文件）；新增 databases.query-opt、linux.ebpf-proc 与 architecture.resilience 三套知识包（全库达 77 包 472 节点 944 示例 474 术语）；源文档增至 70 份，文本附录增至 791 份 |
| v0.45.0 | 难度胶囊、存储配额、领域总览与 80 套知识库（CHG-20261128-41）：新增 TopicDifficultyBadge.kt、OfflineStorageQuotaManager.kt、DomainOverviewScreen.kt 与 QuotaAndDomainOverviewTest.kt（共 119 份 Kotlin/TOML 文件）；新增 data.streaming-kafka、android.modular-di 与 algorithms.backtracking 三套知识包（全库达 80 包 490 节点 980 示例 492 术语）；源文档增至 71 份，文本附录增至 819 份 |
| v0.46.0 | 代码对比卡、偏好存储、目录缓存与 83 套知识库（CHG-20261128-42）：新增 TopicExampleComparisonCard.kt、UserPreferenceStore.kt、OfflinePackCatalogCache.kt 与 PreferenceAndCatalogCacheTest.kt（共 123 份 Kotlin/TOML 文件）；新增 security.owasp-top10、ai.prompt-engineering 与 systems.consensus-paxos 三套知识包（全库达 83 包 508 节点 1016 示例 510 术语）；源文档增至 72 份，文本附录增至 847 份 |
| v0.47.0 | 下载进度卡、DAG 校验、终端高亮与 86 套知识库（CHG-20261128-43）：新增 PackDownloadProgressCard.kt、TopicDependencyGraphValidator.kt、TerminalOutputHighlighter.kt 与 GraphValidatorAndHighlighterTest.kt（共 127 份 Kotlin/TOML 文件）；新增 databases.transactions-mvcc、networking.http3-quic 与 algorithms.greedy-intervals 三套知识包（全库达 86 包 526 节点 1052 示例 528 术语）；源文档增至 73 份，文本附录增至 875 份 |
| v0.48.0 | 目录筛选栏、打卡计算、测验汇总与 89 套知识库（CHG-20261128-44）：新增 PackCatalogFilterChipBar.kt、OfflineStudyStreakCalculator.kt、TopicQuizScoreSummaryCard.kt 与 StudyStreakAndFilterTest.kt（共 131 份 Kotlin/TOML 文件）；新增 compilers.ssa-codegen、storage.lsm-btree 与 ai.vector-search 三套知识包（全库达 89 包 544 节点 1088 示例 546 术语）；源文档增至 74 份，文本附录增至 903 份 |
| v0.49.0 | AI 上下文裁剪、SHA-256 校验、云图栏与 92 套知识库（CHG-20261128-45）：新增 AiTutorContextBuilder.kt、PackIntegrityVerifier.kt、KnowledgeCloudToolbarOverlay.kt 与 TutorContextAndIntegrityTest.kt（共 135 份 Kotlin/TOML 文件）；新增 security.cryptography-tls、systems.memory-allocators 与 algorithms.unionfind-mst 三套知识包（全库达 92 包 562 节点 1124 示例 564 术语）；源文档增至 75 份，文本附录增至 931 份 |
| v0.50.0 | 搜索排序、终端命令解析、目标清单与 95 套知识库（CHG-20261128-46）：新增 PackSearchRanker.kt、TerminalInputCommandParser.kt、TopicObjectiveChecklistCard.kt 与 RankerAndTerminalParserTest.kt（共 139 份 Kotlin/TOML 文件）；新增 distributed.raft-consensus、networking.dns-cdn 与 algorithms.sliding-window 三套知识包（全库达 95 包 580 节点 1160 示例 582 术语）；源文档增至 76 份，文本附录增至 959 份 |
| v0.51.0 | 镜像故障切换、词典模糊匹配、墨迹横幅与 98 套知识库（CHG-20261128-47）：新增 PackMirrorFailoverSelector.kt、DictionaryFuzzyMatcher.kt、InkyStudyTipBanner.kt 与 MirrorAndDictionaryTest.kt（共 143 份 Kotlin/TOML 文件）；新增 concurrency.actors-csp、cloud.service-mesh 与 algorithms.monotonic-stack 三套知识包（全库达 98 包 598 节点 1196 示例 600 术语）；源文档增至 77 份，文本附录增至 987 份 |
| v0.52.0 | 更新横幅、SM-2 调度、代码栏与 101 套知识库（CHG-20261128-48）：新增 PackUpdateDiffBanner.kt、SpacedRepetitionScheduler.kt、CodeSnippetCopyAndShareBar.kt 与 SpacedRepetitionSchedulerTest.kt（共 147 份 Kotlin/TOML 文件）；新增 systems.virtualization-containers、algorithms.bitmask-dp 与 databases.timeseries-olap 三套知识包（全库达 101 包 616 节点 1232 示例 618 术语）；源文档增至 78 份，文本附录增至 1015 份 |
| v0.53.0 | 存储占用卡、笔记提取、测验选项组与 104 套知识库（CHG-20261128-49）：新增 PackStorageFootprintCard.kt、TopicNoteTagExtractor.kt、QuizOptionButtonGroup.kt 与 NoteTagExtractorTest.kt（共 151 份 Kotlin/TOML 文件）；新增 networking.bgp-routing、algorithms.segment-fenwick 与 ai.evals-benchmarks 三套知识包（全库达 104 包 634 节点 1268 示例 636 术语）；源文档增至 79 份，文本附录增至 1043 份 |
| v0.54.0 | 路径进度条、SemVer 校验、沙盒超时保护与 107 套知识库（CHG-20261128-50）：新增 TopicLearningPathProgressBar.kt、PackManifestVersionComparator.kt、SandboxExecutionTimeoutGuard.kt 与 VersionComparatorAndGuardTest.kt（共 155 份 Kotlin/TOML 文件）；新增 distributed.clock-consistency、algorithms.network-flow 与 systems.elf-linking 三套知识包（全库达 107 包 652 节点 1304 示例 654 术语）；源文档增至 80 份，文本附录增至 1071 份 |
| v0.55.0 | 前置标签栏、词典前缀索引、增量规划与 110 套知识库（CHG-20261128-51）：新增 TopicPrerequisitesChipRow.kt、OfflineGlossaryIndexBuilder.kt、PackFeedDeltaPlanner.kt 与 GlossaryIndexAndDeltaPlannerTest.kt（共 159 份 Kotlin/TOML 文件）；新增 ai.transformer-attention、systems.io-uring-epoll 与 databases.duckdb-parquet 三套知识包（全库达 110 包 670 节点 1340 示例 672 术语）；源文档增至 81 份，文本附录增至 1099 份 |
| v0.56.0 | 难度筛选栏、备份清单、AI 引用解析与 113 套知识库（CHG-20261128-52）：新增 TopicDifficultyFilterChips.kt、PackBackupArchiveManifest.kt、AiResponseCitationParser.kt 与 BackupManifestAndCitationTest.kt（共 163 份 Kotlin/TOML 文件）；新增 security.oauth-oidc、algorithms.number-theory 与 architecture.caching-patterns 三套知识包（全库达 113 包 688 节点 1376 示例 690 术语）；源文档增至 82 份，文本附录增至 1127 份 |
| v0.57.0 | 下载队列、节奏估算、词典详情卡与 116 套知识库（CHG-20261128-53）：新增 PackDownloadQueueManager.kt、TopicStudyTimeEstimator.kt、DictionaryTermDetailCard.kt 与 QueueManagerAndEstimatorTest.kt（共 167 份 Kotlin/TOML 文件）；新增 ai.rl-bandits、networking.tls-mtls-mesh 与 algorithms.probability-randomized 三套知识包（全库达 116 包 706 节点 1412 示例 708 术语）；源文档增至 83 份，文本附录增至 1155 份 |
| v0.58.0 | 镜像健康存储、会话汇总、片段栏与 119 套知识库（CHG-20261128-54）：新增 PackMirrorHealthStore.kt、TopicStudySessionSummaryCard.kt、TerminalSnippetPresetSelector.kt 与 MirrorHealthStoreTest.kt（共 171 份 Kotlin/TOML 文件）；新增 systems.compilers-jit、databases.vector-hybrid-rag 与 algorithms.trees-lca-euler 三套知识包（全库达 119 包 724 节点 1448 示例 726 术语）；源文档增至 84 份，文本附录增至 1183 份 |
| v0.59.0 | 分组标题栏、到期复习排序、AI 模板与 122 套知识库（CHG-20261128-55）：新增 PackCategorySectionHeader.kt、TopicReviewDueFilter.kt、AiPromptTemplatePicker.kt 与 ReviewDueFilterTest.kt（共 175 份 Kotlin/TOML 文件）；新增 cloud.terraform-k8s-ops、algorithms.divide-conquer 与 security.api-rate-abuse 三套知识包（全库达 122 包 742 节点 1484 示例 744 术语）；源文档增至 85 份，文本附录增至 1211 份 |
| v0.60.0 | ETag 水位线、收藏筛选、沙盒历史与 125 套知识库（CHG-20261128-56）：新增 PackSyncWatermarkStore.kt、TopicBookmarkFilterBar.kt、CodeSandboxHistoryEntryCard.kt 与 SyncWatermarkStoreTest.kt（共 179 份 Kotlin/TOML 文件）；新增 databases.distributed-sql、algorithms.kmp-aho-corasick 与 ai.lora-quantization 三套知识包（全库达 125 包 760 节点 1520 示例 762 术语）；源文档增至 86 份，文本附录增至 1239 份 |
| v0.61.0 | 环形掌握度、迁移规划、Token 估算与 128 套知识库（CHG-20261128-57）：新增 TopicMasteryProgressRing.kt、OfflinePackMigrationPlan.kt、AiTokenCostEstimator.kt 与 MigrationAndTokenEstimatorTest.kt（共 183 份 Kotlin/TOML 文件）；新增 systems.kernel-scheduling、algorithms.geometry-convex-hull 与 security.secrets-kms 三套知识包（全库达 128 包 778 节点 1556 示例 780 术语）；源文档增至 87 份，文本附录增至 1267 份 |
| v0.62.0 | 卸载规划、快速跳转底栏、每日目标与 131 套知识库（CHG-20261128-58）：新增 PackUninstallCleanupPlanner.kt、TopicQuickJumpBottomSheet.kt、InkyDailyGoalProgressBar.kt 与 UninstallCleanupPlannerTest.kt（共 187 份 Kotlin/TOML 文件）；新增 observability.otel-metrics、algorithms.dp-knapsack-paths 与 architecture.event-driven-saga 三套知识包（全库达 131 包 796 节点 1592 示例 798 术语）；源文档增至 88 份，文本附录增至 1295 份 |
| v0.63.0 | 通知调度、延迟微图、输出对比与 134 套知识库（CHG-20261128-59）：新增 TopicStudyReminderPlanner.kt、PackMirrorLatencySparkline.kt、CodeExampleOutputDiffView.kt 与 StudyReminderPlannerTest.kt（共 191 份 Kotlin/TOML 文件）；新增 systems.storage-raid-nvme、algorithms.heaps-top-k 与 ai.guardrails-safety 三套知识包（全库达 134 包 814 节点 1628 示例 816 术语）；源文档增至 89 份，文本附录增至 1323 份 |
| v0.64.0 | 目录排序、笔记导出、AI 提示与 137 套知识库（CHG-20261128-60）：新增 PackCatalogSortOrderPicker.kt、TopicNoteExportFormatter.kt、AiSafetyDisclaimerBanner.kt 与 CatalogSortAndNoteExportTest.kt（共 195 份 Kotlin/TOML 文件）；新增 networking.websockets-sse、algorithms.backtrack-search 与 systems.debugging-profiling 三套知识包（全库达 137 包 832 节点 1664 示例 834 术语）；源文档增至 90 份，文本附录增至 1351 份 |
| v0.65.0 | 状态徽章、连击倍率、终端确认与 140 套知识库（CHG-20261128-61）：新增 PackCatalogBadgeRow.kt、TopicQuizStreakTracker.kt、OfflineTerminalClearConfirmBar.kt 与 QuizStreakTrackerTest.kt（共 199 份 Kotlin/TOML 文件）；新增 databases.indexes-gin-gist、algorithms.graphs-shortest-path 与 systems.concurrency-atomics 三套知识包（全库达 140 包 850 节点 1700 示例 852 术语）；源文档增至 91 份，文本附录增至 1379 份 |
| v0.66.0 | 反馈横幅、遗忘估算、字号条与 143 套知识库（CHG-20261128-62）：新增 PackFeedbackPromptBanner.kt、TopicMasteryDecayEstimator.kt、TerminalFontScaleControls.kt 与 MasteryDecayEstimatorTest.kt（共 203 份 Kotlin/TOML 文件）；新增 networking.loadbalance-proxy、algorithms.strings-trie-suffix 与 ai.rag-chunking-eval 三套知识包（全库达 143 包 868 节点 1736 示例 870 术语）；源文档增至 92 份，文本附录增至 1407 份 |
| v0.67.0 | 合并全量 CHANGELOG、镜像评分、连胜徽章、终端补全与 146 套知识库（CHG-20261128-63）：将 62 份 CHG 合并为 docs/CHANGELOG.md（源文档精简至 31 份）；新增 PackMirrorLatencyComparator.kt、TopicStudyStreakBadge.kt、TerminalCommandAutoCompleter.kt 与 MirrorLatencyAndAutoCompleteTest.kt（共 207 份 Kotlin/TOML 文件）；新增 compilers.lexer-parser、databases.wal-recovery 与 networking.congestion-tcp 三套知识包（全库达 146 包 886 节点 1772 示例 888 术语）；文本附录增至 1435 份 |
| v0.68.0 | 无障碍语义、增量摘要、输出过滤与 152 套知识库（CHG-20261128-64）：新增 TopicAccessibilityLabelBuilder.kt、PackDiffSummarySheet.kt、TerminalOutputSearchFilter.kt 与 AccessibilityAndOutputFilterTest.kt（共 211 份 Kotlin/TOML 文件）；新增 frontend.browser-eventloop、go.concurrency-gmp、rust.lifetimes-async、cloud.observability-tracing、testing.mutation-chaos 与 data.lakehouse-iceberg 六套知识包（全库达 152 包 922 节点 1844 示例 924 术语）；源文档保持 31 份，文本附录增至 1487 份 |
| v0.69.0 | 批量选包、笔记检索、环境脱敏与 158 套知识库（CHG-20261128-65）：新增 PackCatalogBatchSelector.kt、TopicStudyNoteSearchEngine.kt、TerminalEnvironmentSanitizer.kt 与 NoteSearchAndSanitizerTest.kt（共 215 份 Kotlin/TOML 文件）；新增 frontend.css-layout-wasm、graphics.shaders-pipeline、systems.jvm-bytecode-gc、systems.cpp-raii-move、media.video-codecs-hls 与 iot.embedded-mqtt-rtos 六套知识包（全库达 158 包 958 节点 1916 示例 960 术语）；源文档保持 31 份，文本附录增至 1539 份 |
| v0.70.0 | 依赖环检测、里程碑卡、命令别名与 164 套知识库（CHG-20261128-66）：新增 PackDependencyCycleDetector.kt、TopicMasteryMilestoneCard.kt、TerminalCommandAliasResolver.kt 与 CycleDetectorAndAliasTest.kt（共 219 份 Kotlin/TOML 文件）；新增 kotlin.multiplatform-kmp、python.async-typing-gil、ts.type-gymnastics、security.zero-knowledge-mpc、ai.agents-mcp-evals 与 systems.ebpf-xdp-tracing 六套知识包（全库达 164 包 994 节点 1988 示例 996 术语）；源文档保持 31 份，文本附录增至 1591 份 |
| v0.71.0 | 突破千节点：推荐打分、速率横幅、环形历史与 170 套知识库（CHG-20261128-67）：新增 PackCatalogRecommendationScorer.kt、TopicLearningVelocityBanner.kt、TerminalSnippetHistoryRing.kt 与 RecommendationAndHistoryRingTest.kt（共 223 份 Kotlin/TOML 文件）；新增 functional.types-monads、distributed.crdt-gossip、ml.optimizers-training、android.performance-baseline、storage.nvme-io-uring 与 security.hardware-tee 六套知识包（全库达 170 包 1030 节点 2060 示例 1032 术语）；源文档保持 31 份，文本附录增至 1643 份 |
| v0.72.0 | 存储预算、难度徽章、退出码诊断与 176 套知识库（CHG-20261128-68）：新增 PackStorageBudgetPlanner.kt、TopicQuizDifficultyBadge.kt、TerminalExitCodeFormatter.kt 与 StorageBudgetAndExitCodeTest.kt（共 227 份 Kotlin/TOML 文件）；新增 math.numerical-methods、distributed.blockchain-merkle、media.dsp-audio-fft、algorithms.spatial-geohash、databases.columnar-vectorized 与 compilers.llvm-ir-passes 六套知识包（全库达 176 包 1066 节点 2132 示例 1068 术语）；源文档保持 31 份，文本附录增至 1695 份 |
