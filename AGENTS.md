# AGENTS.md — CodeTree Agent 强制约束

本文件适用于整个项目。完整规则见 `docs/03-AGENT-COLLABORATION.md`，任务见 `docs/04-WBS.md`。

## 开始前

1. 先读 `README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`docs/01-PRD.md` 和任务相关专项文档；涉及视觉或通用更新时同时读取 `docs/09-VISUAL-DESIGN.md` 与 `docs/10-UPDATE-POLICY.md`。
2. 只认领状态为 Ready 的任务；依赖未完成时不得自行假设接口已经存在。
3. 明确任务 ID、目标、非目标、目录所有权、依赖、验收标准和测试证据。
4. 发现需求或契约冲突时停止相关改动，提交 `CONTRACT_CHANGE` 或 `BLOCKED`，不得静默扩张范围。

## 执行中

- 一个任务只能有一个当前负责人；并行任务不得同时修改同一文件或公开契约。
- 共享文件、导航入口、依赖版本、数据库 Schema、插件 API 必须提前登记。
- 不覆盖其他 Agent 的改动，不重置工作区，不删除用户文件，不强推共享分支。
- 不读取、打印或提交真实 API 密钥；只使用环境变量、秘密文件路径或测试替身。
- 插件默认只能包含声明式内容；禁止直接执行导入的 dex、so、脚本或 shell 命令。
- 终端只能访问授权沙箱；网络、文件、执行和上下文发送均受权限与资源限制。
- AI 回答不得伪装成编译或测试结果；示例、替身和真实服务结果必须明确区分。
- 每次重试必须带来新证据，不得机械重复失败命令或盲目重发网络写请求。
- 视觉实现只消费统一设计令牌；不得在业务页面新增私有色板、渐变或动效时长。
- 图标变更按主图标、自适应前景、单色层和 PNG 预览整组处理；云图变更保留稳定布局与返回状态。
- 每次更新按 `docs/10-UPDATE-POLICY.md` 记录范围、前后差异、影响、验证、限制和回退。

## 完成前

1. 对照任务验收条件逐项检查，而非只确认代码存在。
2. 执行与改动相匹配的单元、集成、UI、安全或设备测试。
3. 记录实际命令、环境、退出状态和关键结果；构建通过不等于功能通过。
4. 更新受影响文档、任务状态和交接记录。
5. 视觉与文档更新执行 `python3 scripts/validate_design.py`；内容资产更新执行 `python3 scripts/validate_content.py`；源文件或资产更新后执行 `python3 scripts/merge_docs.py --check`。
6. 未验证、部分实现或存在失败测试时，不得标记 Done。

## 最小交接内容

任务 ID、当前状态、完成项、未完成项、修改文件、契约变化、测试证据、已知风险、阻塞原因、建议下一负责人。

派发模板：`docs/templates/AGENT_DISPATCH.md`；任务卡：`docs/templates/TASK_CARD.md`；交接模板：`docs/templates/HANDOFF.md`。

## 补充协作模板

- 内容审查：`docs/templates/CONTENT_REVIEW.md`
- PR 独立评审：`docs/templates/PR_REVIEW_CHECKLIST.md`
- 一键全量校验：`python3 scripts/validate_all.py`（快速模式 `--fast`）
- 模块脚手架与知识编撰：`docs/templates/MODULE_SCAFFOLD_GUIDE.md`、`docs/12-KNOWLEDGE-CURATION-GUIDE.md`
- 知识库实时更新：`docs/templates/LIVE_SYNC_SPEC.md`、`scripts/build_live_feed.py`
