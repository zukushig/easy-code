# 玄猫格致 InkWeave（工程代号 CodeTree）项目文档

> **玄猫格致（InkWeave）**，工程代号 CodeTree，吉祥物为墨猫「墨迹（Inky）」：一款原生 Android 编程学习应用，以知识树组织内容，以词典、双语示例、终端和 AI 助手形成学习闭环。

- 文档版本：v2.3.24
- 文档状态：v2.3.24 资产基线（31 份源文档、4,625 份工程与设计文本附录、26 份 PNG 预览、512 套离线知识包、451 份 Kotlin/TOML 源码与配置统一交付）
- 当前阶段：原型与多模块 Android 工程预检就绪（10 模块、42/42 预检通过、11/11 门禁通过）
- 默认交付平台：Android 手机
- 首个里程碑：可离线使用的学习 MVP

## 1. 产品目标

让初学者能够从一个概念出发，完成「理解概念 → 查询术语 → 阅读双语语法 → 运行示例 → 请求 AI 解释 → 记录掌握状态」的完整过程。进阶用户可以按需下载知识包，并通过受控插件扩展内容、语言规则和运行环境。

首版优先保证学习闭环、离线能力和安全性，不以完整 Linux、社区、账号体系或云同步作为前置条件。

## 2. 文档导航

| 文档 | 用途 | 主要读者 |
| --- | --- | --- |
| [00 执行摘要与优化说明](docs/00-EXECUTIVE-SUMMARY.md) | 单一评审入口、决策索引、交付包视图和文档同步规则 | 全员 |
| [01 产品需求](docs/01-PRD.md) | 用户场景、功能需求、优先级、非目标和需求验收 | 全员 |
| [02 技术架构](docs/02-ARCHITECTURE.md) | 模块边界、数据流、存储、接口和关键技术决策 | 架构与开发 Agent（智能体） |
| [03 AI Agent 协作规范](docs/03-AGENT-COLLABORATION.md) | 角色、认领、并行、交接、评审、阻塞和完成定义 | 所有 Agent（智能体）与协调者 |
| [04 工作分解结构 WBS](docs/04-WBS.md) | 阶段、任务、子任务、依赖、负责人和交付物 | 协调者与执行 Agent（智能体） |
| [05 数据、内容与插件规范](docs/05-DATA-CONTENT-PLUGIN.md) | 知识图谱、词典、内容包、插件清单和版本兼容 | 内容、数据与插件 Agent（智能体） |
| [06 测试与验收](docs/06-TESTING-ACCEPTANCE.md) | 测试分层、需求追踪、设备矩阵和发布门禁 | QA（质量保障）与执行 Agent（智能体） |
| [07 安全、隐私与发布](docs/07-SECURITY-RELEASE.md) | 密钥、终端沙箱、插件安全、权限、发布和回滚 | 安全、QA（质量保障）与发布 Agent（智能体） |
| [08 GitHub 工作流效率规范](docs/08-GITHUB-WORKFLOW.md) | 分层触发、缓存、并发取消、门禁与国内镜像边界 | RELEASE（发布负责人）/QA（质量保障） |
| [09 视觉与美术设计规范](docs/09-VISUAL-DESIGN.md) | 墨猫图标、黑灰渐变、设计令牌、云图扩散与视觉验收 | DESIGN（设计负责人）/功能开发 Agent（智能体） |
| [10 每次更新条例](docs/10-UPDATE-POLICY.md) | 变更记录、版本命名规范、资产同步、验证证据与回退 | 全员与协调者 |
| [11 行业对标与演进路线](docs/11-ROADMAP-AND-UPDATE-CHANNEL.md) | 同类产品借鉴、App 内更新渠道与演进路线 | 全员与协调者 |
| [12 知识库编撰指南](docs/12-KNOWLEDGE-CURATION-GUIDE.md) | 类比四步法、趣味释义与课程基线参考 | 内容与 AI Agent |
| [ADR-2026-001～007](docs/adr/ADR-2026-001-sdk-matrix.md) | D-001～D-007 架构决策草案（Proposed，待评审） | 架构与受影响模块负责人 |
| [全量版本变更记录（CHANGELOG）](docs/CHANGELOG.md) | v0.6 ~ v2.3.24 全量版本演进、变更单合并归档与工程统计 | 全员与协调者 |
| [Agent 派发模板](docs/templates/AGENT_DISPATCH.md) | 生成任务派发上下文与返回要求 | 协调者与执行 Agent（智能体） |
| [任务卡模板](docs/templates/TASK_CARD.md) | 拆分和认领任务时复制 | 协调者与执行 Agent（智能体） |
| [交接模板](docs/templates/HANDOFF.md) | 暂停、阻塞、跨 Agent（智能体）交接时复制 | 所有 Agent（智能体） |
| [架构决策模板](docs/templates/ADR.md) | 记录重要技术取舍 | 架构 Agent（智能体） |
| [内容审查清单模板](docs/templates/CONTENT_REVIEW.md) | 知识库节点、术语与示例人工审查 | 内容与 QA Agent（智能体） |
| [Agent 评审门禁模板](docs/templates/PR_REVIEW_CHECKLIST.md) | PR 合并前的独立评审与门禁核对 | ARCH/SEC/DESIGN/QA |
| [模块脚手架指南](docs/templates/MODULE_SCAFFOLD_GUIDE.md) | Android 多模块依赖拓扑与包名约定 | 功能开发 Agent |
| [知识库实时更新规格](docs/templates/LIVE_SYNC_SPEC.md) | ETag 轮询、增量校验与 Room 事务切换 | 数据/插件/开发 Agent |

仓库根目录的 [AGENTS.md](AGENTS.md) 是 Agent（智能体）执行时的强制约束摘要；专项规范仍以本目录文档为准。任务派发使用 `docs/templates/AGENT_DISPATCH.md`，暂停或跨角色流转使用 `docs/templates/HANDOFF.md`。

### 2.1 文档同步

源文档、工程配置、设计文本资产是事实来源；`CodeTree-项目文档合集.md` 由 `scripts/merge_docs.py` 生成，正文为 31 份源文档，附录 A 按原样收录 4,625 份工程与设计文本文件。26 份 PNG 预览随 `CodeTree-合并文档包.zip` 交付。修改源文件后运行：

```text
python3 scripts/merge_docs.py
python3 scripts/merge_docs.py --check
python3 scripts/validate_all.py
```

第一条命令生成项目根目录下的单文件合集与压缩包，并同步一份压缩包到工作区根目录。第二条命令只校验，不写入；源文档、设计文本资产或二进制预览变更后合集未重生成时会失败，附录文件清单、标题、全文一致性和版本一致性也会一并校验。手工编辑合集的内容会在下次生成时被覆盖。

视觉与每次更新条例必须单独复核：

```text
python3 scripts/validate_design.py --self-test
python3 scripts/validate_design.py
```

校验覆盖图标三版本、渐变令牌、单色镂空、云图结构、PNG 尺寸、规范页可访问性关键规则和更新条例必备字段。它属于静态资产门禁，不替代真机视觉、TalkBack 或帧率验证。

工作流配置变更后运行：

```text
python3 scripts/validate_workflows.py --self-test
python3 scripts/validate_workflows.py
```

校验器检查 YAML（配置标记语言）结构、路径过滤、并发、超时、权限、缓存动作引用、PR（拉取请求）模板与约束文本，详见 [08 GitHub 工作流效率规范](docs/08-GITHUB-WORKFLOW.md)。

## 3. MVP 范围

### 必须交付

1. 原生 Android 应用外壳、简约设计系统、首次启动引导。
2. 可缩放知识树、节点详情、关联跳转、学习路径和进度记录。
3. 中英词典、别名及模糊检索、术语与知识树双向关联。
4. 中文解释、英文语法和双语对照示例。
5. 安全终端外壳、内置命令、应用私有文件沙箱、语法高亮、诊断和模糊补全。
6. OpenAI 兼容接口适配、流式回答、用户可控的上下文引用。
7. 声明式内容插件导入、校验、依赖检查、启停和卸载。
8. 知识包选择、后台下载、断点续传、完整性校验、更新与删除。

### 后续版本

- Python/JavaScript 受控运行时、Termux 适配和更完整 Linux 工具链。
- 签名可执行插件、社区内容市场、账号与云同步。
- 学习排行榜、社交分享和付费课程。

## 4. 文档效力与变更顺序

出现冲突时，按以下优先级处理，并提交变更说明，不允许静默选择对自己方便的解释：

1. 安全、隐私与法律约束。
2. 已确认的产品需求及用户明确指示。
3. 架构决策记录（ADR）和公开接口契约。
4. 数据、内容和插件规范。
5. WBS 任务卡与一般说明。
6. Agent 临时笔记、聊天记录和推测。

涉及公开数据模型、插件 API、AI Provider、终端运行时或跨模块状态的变更，先更新契约和 ADR，再修改实现与测试。

## 5. Agent 启动流程

1. 阅读 `AGENTS.md`、本文件和任务所属专项文档。
2. 在 WBS 中找到任务，核对依赖已满足，并补齐独立任务卡。
3. 确认目标、非目标、允许修改的目录、验收标准和测试命令。
4. 声明认领后再修改；共享文件和公开契约需先协调。
5. 实现后执行与行为相匹配的验证，保留命令、环境和结果。
6. 提交交接记录；未通过验收的任务保持进行中或阻塞，不得提前完成。

## 6. 编号与目录约定

- 需求：`LRN` 学习、`DIC` 词典、`TRM` 终端、`AIA` AI、`PLG` 插件、`PKG` 内容包、`UI` 体验、`NFR` 非功能。
- 任务：`CT-阶段-序号`，例如 `CT-400-03`；子任务使用 `CT-400-03-A`。
- 架构决策：`ADR-YYYY-NNN`；缺陷：`BUG-模块-序号`。
- 建议源码模块：`app`、`core:*`、`feature:*`、`content:*`、`plugin-api`。
- 项目规划产物保存在 `docs/`；Agent 临时文件不得混入最终内容包或发布包。

## 7. 当前状态

本仓库已包含 31 份源文档、512 套离线知识包（3,082 个主题、6,164 个双语示例、3,084 条术语，其中 6,039/6,039 Python 示例经隔离实测通过）、451 份 Kotlin/TOML 文件与 10 模块 Gradle 工程生成脚本（预检 42/42、资源哈希 24/24）。仓库不包含 API 密钥与预编译 APK；在安装 Android SDK/Gradle 的环境中可通过 `scripts/build_android_apk.py` 生成完整工程并构建 APK/AAB。后续任何进度声明必须以可核对的源码、测试记录、截图、构建产物或设备运行记录为依据。
