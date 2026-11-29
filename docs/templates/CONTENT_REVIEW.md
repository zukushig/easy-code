# 内容与知识库审查清单模板

> 适用于 `CONTENT`（内容负责人）与 `QA` 对 `content/seed/` 或后续知识包进行人工审查与示例实测；未经本清单签字通过的 `aiDraft` 内容不得作为 `reviewed` 或 `verifiedExample` 分发。

| 字段 | 内容 |
| --- | --- |
| 审查批次 | `CR-YYYYMMDD-NN` |
| 知识包 ID 与版本 | `core.seed` / `vX.Y.Z` |
| 关联任务 ID | `CT-xxx-xx` |
| 审查人 | `CONTENT` / `QA` |
| 审查日期 | `YYYY-MM-DD` |

## 1. 知识图谱与学习路径检查

- [ ] 节点稳定 ID 符合 `^[a-z0-9][a-z0-9.-]*$`，未随显示标题改动既有 ID。
- [ ] `prerequisite` 有向边无环，`related`、`appliedIn`、`confusedWith` 语义准确。
- [ ] `paths.json` 中每个 `topicId` 均存在于 `topics.json`，学习难度递进合理。

## 2. 术语与双语一致性检查

- [ ] 每个术语的 `localizedDefinitions` 同时包含准确、通俗的中文解释与英文定义。
- [ ] `aliases` 覆盖常见中英文别名与缩写，未引入歧义映射。
- [ ] `Topic.termIds` 与 `Term.topicIds` 双向引用一致。

## 3. 示例执行与沙箱安全检查

- [ ] 每条 `demo` 与 `exercise` 示例均已在受控沙箱或对应语言运行时实际执行。
- [ ] 实测输出与 `expectedOutput` 完全一致，`verificationStatus` 更新为 `executed`。
- [ ] 示例不含网络请求、系统命令注入或越权路径访问。

## 4. 许可与清单完整性

- [ ] `LICENSE` 与 `source` 字段来源清晰，无未授权第三方版权文本。
- [ ] 运行 `python3 scripts/validate_content.py --self-test` 与 `python3 scripts/validate_content.py` 退出码为 `0`。
- [ ] `manifest.json` 内 `sha256` 与 `sizeBytes` 与实际文件逐字节一致。

## 5. 审查结论与遗留边界

- 结论：`通过 / 退回修订`
- 状态变更：`aiDraft → reviewed / verifiedExample`
- 遗留问题与复核人：`<记录具体条目或标注无遗留>`
