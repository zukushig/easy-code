# 12 知识库编撰与趣味化风格指南

> 本指南供 `CONTENT` 与后续知识包编写 Agent（智能体）使用，确保「玄猫格致 · InkWeave」的每个知识点既准确严谨，又明析生动、富有趣味。

## 1. 类比四步法

每条知识节点的 `summary` 与 `explanation` 建议遵循以下结构：

1. **生活意象（1 句话）**：用常见事物建立第一直觉（如「变量像贴标签的收纳盒」「异常捕获是代码的安全气囊」），避免一上来堆砌抽象定义。
2. **核心机制（1 句话）**：点明输入、变化与输出边界（例如说明 `return` 与 `print` 的本质差异）。
3. **常见误区（可选）**：用 `confusedWith` 关系边或示例注释点破初学者最易踩的坑（如 `val` 与 `var`、列表 `O(n)` 与字典 `O(1)`）。
4. **终端验证（必选）**：配套 `purpose=demo` 与 `purpose=exercise` 两条最小可运行代码，预期输出清晰可比对。

## 2. 权威课程基线参考

扩充 Python 与通用编程基线时，优先对齐官方文档章节结构，确保术语与行为边界零偏差：

- 控制流与条件/循环：[Python Official Tutorial: Control Flow](https://docs.python.org/3/tutorial/controlflow.html)
- 列表、字典与推导式：[Python Official Tutorial: Data Structures](https://docs.python.org/3/tutorial/datastructures.html)
- 异常与资源清理：[Python Official Tutorial: Errors and Exceptions](https://docs.python.org/3/tutorial/errors.html)

## 3. 质量与安全红线

- 中英文摘要必须语义对称，不直译失真，也不使用未解释的生僻行话。
- 禁止编写依赖外网请求、系统命令注入或越权路径写入的示例代码。
- 所有 `aiDraft` 内容必须经 `CONTENT` 依 [内容审查清单](templates/CONTENT_REVIEW.md) 实测通过后，才可升级为 `reviewed` / `verifiedExample`。
