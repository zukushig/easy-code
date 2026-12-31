# 更新日志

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
