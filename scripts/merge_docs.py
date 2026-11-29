#!/usr/bin/env python3
"""生成并校验 CodeTree 单文件全量合集（源文档正文 + 工程配置与脚本附录）。"""

from __future__ import annotations

import argparse
import re
import shutil
import sys
import zipfile
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MERGED = ROOT / "CodeTree-项目文档合集.md"
ARCHIVE = ROOT / "CodeTree-合并文档包.zip"
MIRROR_ARCHIVE = ROOT.parent / "CodeTree-合并文档包.zip"

SOURCE_ORDER = [
    ("docs/00-EXECUTIVE-SUMMARY.md", "执行摘要与优化说明"),
    ("README.md", "项目总览"),
    ("AGENTS.md", "Agent 强制约束"),
    ("docs/01-PRD.md", "产品需求"),
    ("docs/02-ARCHITECTURE.md", "技术架构"),
    ("docs/03-AGENT-COLLABORATION.md", "AI Agent 协作规范"),
    ("docs/04-WBS.md", "工作分解结构"),
    ("docs/05-DATA-CONTENT-PLUGIN.md", "数据、内容与插件规范"),
    ("docs/06-TESTING-ACCEPTANCE.md", "测试与验收"),
    ("docs/07-SECURITY-RELEASE.md", "安全、隐私与发布"),
    ("docs/08-GITHUB-WORKFLOW.md", "GitHub 工作流效率规范"),
    ("docs/09-VISUAL-DESIGN.md", "视觉与美术设计规范"),
    ("docs/10-UPDATE-POLICY.md", "每次更新条例"),
    ("docs/11-ROADMAP-AND-UPDATE-CHANNEL.md", "行业对标、App 内更新渠道与演进路线"),
    ("docs/12-KNOWLEDGE-CURATION-GUIDE.md", "知识库编撰与趣味化风格指南"),
    ("docs/adr/ADR-2026-001-sdk-matrix.md", "ADR-2026-001 SDK 版本矩阵"),
    ("docs/adr/ADR-2026-002-graph-rendering.md", "ADR-2026-002 图谱渲染组件"),
    ("docs/adr/ADR-2026-003-controlled-runtimes.md", "ADR-2026-003 受控运行时"),
    ("docs/adr/ADR-2026-004-ai-provider-mode.md", "ADR-2026-004 AI 默认模式"),
    ("docs/adr/ADR-2026-005-plugin-signing.md", "ADR-2026-005 插件签名信任链"),
    ("docs/adr/ADR-2026-006-room-migration.md", "ADR-2026-006 Room 拆分与迁移"),
    ("docs/adr/ADR-2026-007-termux-linux.md", "ADR-2026-007 Termux 路线"),
    ("docs/CHANGELOG.md", "全量版本变更记录（CHANGELOG）"),
    ("docs/templates/AGENT_DISPATCH.md", "Agent 派发模板"),
    ("docs/templates/TASK_CARD.md", "任务卡模板"),
    ("docs/templates/HANDOFF.md", "交接模板"),
    ("docs/templates/ADR.md", "架构决策模板"),
    ("docs/templates/CONTENT_REVIEW.md", "内容与知识库审查清单模板"),
    ("docs/templates/PR_REVIEW_CHECKLIST.md", "Agent 评审与合并门禁清单模板"),
    ("docs/templates/MODULE_SCAFFOLD_GUIDE.md", "Android 模块脚手架与依赖边界指南"),
    ("docs/templates/LIVE_SYNC_SPEC.md", "知识库实时更新落地规格"),
]

# 收录进附录与压缩包的工程产物：(相对路径, 代码围栏语言, 作用说明)
ENGINEERING_FILES = [
    (".github/workflows/ci.yml", "yaml", "轻量校验工作流"),
    (".github/workflows/android.yml", "yaml", "Android 源码构建工作流"),
    (".github/workflows/nightly.yml", "yaml", "夜间全量与合集时效性校验"),
    (".github/workflows/release.yml", "yaml", "发布制品与校验和工作流"),
    (".github/actions/setup-android/action.yml", "yaml", "JDK/Gradle/SDK 复合动作"),
    (".github/actions/setup-android/codetree-mirrors.gradle", "gradle", "可选国内镜像初始化脚本"),
    (".github/labeler.yml", "yaml", "PR 路径标签规则"),
    (".github/CODEOWNERS.example", "text", "代码所有者配置示例"),
    (".github/PULL_REQUEST_TEMPLATE.md", "markdown", "拉取请求模板"),
    ("scripts/merge_docs.py", "python", "合集生成与校验脚本"),
    ("scripts/validate_workflows.py", "python", "工作流结构与策略校验脚本"),
    ("scripts/validate_design.py", "python", "视觉资产与更新条例校验脚本"),
    ("scripts/requirements-ci.txt", "text", "CI Python 依赖锁定"),
    ("design/tokens.json", "json", "墨猫视觉设计令牌"),
    ("design/icons/codetree-icon.svg", "svg", "黑灰渐变猫主题主图标"),
    ("design/icons/codetree-icon-foreground.svg", "svg", "Android 自适应图标前景"),
    ("design/icons/codetree-icon-mono.svg", "svg", "Android 单色主题图标"),
    ("design/graph/knowledge-cloud.svg", "svg", "知识树云图扩散示意"),
    ("design/visual-language.html", "html", "可交互视觉规范预览页"),
    ("scripts/validate_content.py", "python", "内容契约与种子包校验脚本"),
    ("scripts/validate_all.py", "python", "统一一键全量校验脚本"),
    ("scripts/build_live_feed.py", "python", "知识库实时更新清单生成脚本"),
    ("scripts/verify_seed_examples.py", "python", "Python 示例沙箱实测校验脚本"),
    ("scripts/export_android_tokens.py", "python", "Jetpack Compose 设计令牌导出脚本"),
    ("design/android/InkWeaveTokens.kt", "kotlin", "自动生成的 Jetpack Compose 令牌常量"),
    ("design/android/InkWeaveModels.kt", "kotlin", "与 Schema 对齐的 Kotlin 领域模型骨架"),
    ("design/android/LiveSyncVerifier.kt", "kotlin", "知识库实时更新 SHA-256 与差分校验工具"),
    ("design/android/InkWeaveTheme.kt", "kotlin", "Compose 浅深色主题与开屏动效骨架"),
    ("design/android/LiveSyncRepository.kt", "kotlin", "知识库实时更新仓储与事务状态机"),
    ("design/android/InkWeaveContractTest.kt", "kotlin", "LiveSync 契约 JUnit4 单元测试骨架"),
    ("design/android/KnowledgeCloudLayout.kt", "kotlin", "知识云图确定性有界 BFS 布局算法"),
    ("design/android/KnowledgeCloudLayoutTest.kt", "kotlin", "知识云图布局 JUnit4 单元测试"),
    ("design/android/SafeTerminalEngine.kt", "kotlin", "安全终端白名单命令引擎"),
    ("design/android/DictionarySearchEngine.kt", "kotlin", "中英词典加权模糊检索引擎"),
    ("design/android/AiAssistantClient.kt", "kotlin", "AI 助手显式上下文构造器"),
    ("design/android/InkWeaveDatabase.kt", "kotlin", "Room 实体、FTS 与迁移骨架"),
    ("design/android/SafeTerminalAndDictTest.kt", "kotlin", "终端词典与 AI 单元测试"),
    ("design/android/libs.versions.toml", "toml", "Gradle Version Catalog 依赖版本目录"),
    ("design/android/DeclarativePluginValidator.kt", "kotlin", "声明式插件安全门禁校验器"),
    ("design/android/DeclarativePluginValidatorTest.kt", "kotlin", "声明式插件校验单元测试"),
    ("design/android/PackJsonLoader.kt", "kotlin", "知识包 JSON 本地加载与反序列化"),
    ("design/android/LearningProgressTracker.kt", "kotlin", "学习进度状态机与前置推荐引擎"),
    ("design/android/TopicDetailScreen.kt", "kotlin", "节点详情与双语语法 Compose 页面"),
    ("design/android/TerminalAndDictScreens.kt", "kotlin", "安全终端与中英词典 Compose 页面"),
    ("design/android/AiAndPacksScreens.kt", "kotlin", "AI 助手与增量更新 Compose 页面"),
    ("design/android/LearningProgressTrackerTest.kt", "kotlin", "学习进度状态机 JUnit4 单测"),
    ("design/android/InkWeaveViewModel.kt", "kotlin", "统一应用 StateFlow 状态容器"),
    ("design/android/SecureKeystoreVault.kt", "kotlin", "密钥隔离与日志脱敏工具"),
    ("design/android/PlayInAppUpdateCoordinator.kt", "kotlin", "Play 与直装双轨更新协调器"),
    ("design/android/AppNavigationGraph.kt", "kotlin", "全页面导航路由表与回退栈"),
    ("design/android/InkWeaveStorageBackup.kt", "kotlin", "学习进度本地备份与恢复工具"),
    ("design/android/EndToEndSmokeTest.kt", "kotlin", "MVP 端到端闭环冒烟测试"),
    ("design/android/MainActivity.kt", "kotlin", "应用入口 MainActivity"),
    ("design/android/InkWeaveApplication.kt", "kotlin", "Application 启动类与 WorkManager 调度"),
    ("design/android/LiveSyncWorker.kt", "kotlin", "后台知识库同步 CoroutineWorker"),
    ("design/android/OpenAiSseClient.kt", "kotlin", "HTTPS 流式 AI 客户端"),
    ("design/android/AndroidAppBuildTest.kt", "kotlin", "SSE 安全与导航路由单元测试"),
    ("design/android/InkWeaveDao.kt", "kotlin", "Room DAO 与原子事务接口"),
    ("design/android/HttpLiveFeedTransport.kt", "kotlin", "HTTPS 与 ETag 304 传输实现"),
    ("design/android/OnboardingScreen.kt", "kotlin", "首次启动三段引导 Compose 页面"),
    ("design/android/AchievementsScreen.kt", "kotlin", "墨迹成就与单色徽章墙 Compose 页面"),
    ("design/android/LiveFeedTransportTest.kt", "kotlin", "传输安全与自动回滚单元测试"),
    ("design/android/PackManagerScreen.kt", "kotlin", "知识包中心与断点续传页面"),
    ("design/android/SettingsAndUpdateScreen.kt", "kotlin", "设置与双轨更新页面"),
    ("design/android/TermDictionaryFtsDao.kt", "kotlin", "Room FTS4 术语全文检索 DAO"),
    ("design/android/PackAndFtsTest.kt", "kotlin", "双轨更新与 FTS4 分页单元测试"),
    ("design/android/TopicQuizEngine.kt", "kotlin", "交互测验评分与间隔重复引擎"),
    ("design/android/OfflinePackImporter.kt", "kotlin", ".ctpack 离线包防穿越与 SHA-256 校验器"),
    ("design/android/DiagnosticExportService.kt", "kotlin", "本地脱敏诊断快照导出服务"),
    ("design/android/QuizAndImporterTest.kt", "kotlin", "测验、离线导入与脱敏单元测试"),
    ("design/android/TopicQuizScreen.kt", "kotlin", "随堂测验交互页面"),
    ("design/android/CodeSandboxHighlightEngine.kt", "kotlin", "零依赖代码语法高亮分词器"),
    ("design/android/LearningPathPlanner.kt", "kotlin", "学习路径前置解锁规划引擎"),
    ("design/android/PlannerAndHighlightTest.kt", "kotlin", "路径规划与高亮分词单元测试"),
    ("design/android/KnowledgeCloudFilterBar.kt", "kotlin", "知识云领域与掌握度筛选栏"),
    ("design/android/StreakAndGoalEngine.kt", "kotlin", "连续学习天数与每日目标引擎"),
    ("design/android/PackRollbackManager.kt", "kotlin", "知识包快照与失败自动回滚器"),
    ("design/android/StreakAndRollbackTest.kt", "kotlin", "连胜计算与自动回滚单元测试"),
    ("design/android/LearningPathScreen.kt", "kotlin", "学习路径路线图页面"),
    ("design/android/OfflineTerminalSandboxScreen.kt", "kotlin", "离线只读终端沙盒页面"),
    ("design/android/PackCatalogSearchEngine.kt", "kotlin", "知识包目录双语检索引擎"),
    ("design/android/CatalogAndPathUiTest.kt", "kotlin", "目录检索与路径规划单元测试"),
    ("design/android/TermDetailSheet.kt", "kotlin", "双语词条详情卡片"),
    ("design/android/SyncConflictResolver.kt", "kotlin", "知识包同步冲突裁决器"),
    ("design/android/StudyReminderScheduler.kt", "kotlin", "免打扰学习提醒调度器"),
    ("design/android/ConflictAndReminderTest.kt", "kotlin", "冲突裁决与提醒调度单元测试"),
    ("design/android/TopicBookmarkDao.kt", "kotlin", "离线书签与学习笔记 Room DAO"),
    ("design/android/StudyNotesAndBookmarksScreen.kt", "kotlin", "书签收藏与离线笔记页面"),
    ("design/android/PackDependencyResolver.kt", "kotlin", "知识包依赖图拓扑排序校验器"),
    ("design/android/BookmarkAndDependencyTest.kt", "kotlin", "依赖拓扑与书签实体单元测试"),
    ("design/android/StudyNoteMarkdownExporter.kt", "kotlin", "离线笔记 Markdown 导出器"),
    ("design/android/DeepLinkRouter.kt", "kotlin", "安全 Deep Link 路由解析器"),
    ("design/android/KnowledgeCloudPhysicsStep.kt", "kotlin", "知识云物理碰撞分离解算器"),
    ("design/android/DeepLinkAndPhysicsTest.kt", "kotlin", "Deep Link 与物理引擎单元测试"),
    ("design/android/ReviewQueueEngine.kt", "kotlin", "间隔重复每日复习队列引擎"),
    ("design/android/DailyReviewScreen.kt", "kotlin", "每日待复习队列页面"),
    ("design/android/JsonSchemaLiteValidator.kt", "kotlin", "轻量清单 JSON 契约预检器"),
    ("design/android/ReviewQueueAndValidatorTest.kt", "kotlin", "复习队列与 JSON 预检单元测试"),
    ("design/android/TopicRecommendationEngine.kt", "kotlin", "个性化下一节点推荐引擎"),
    ("design/android/OfflineBundleExporter.kt", "kotlin", "离线 .ctpack 归档清单构建器"),
    ("design/android/AccessibilityAndMotionPolicy.kt", "kotlin", "无障碍触控与减弱动效策略"),
    ("design/android/RecommendationAndMotionTest.kt", "kotlin", "推荐引擎与动效策略单元测试"),
    ("design/android/TopicMasteryHeatmapScreen.kt", "kotlin", "学习热力图与领域掌握度页面"),
    ("design/android/AiPromptBudgetManager.kt", "kotlin", "AI 提示词预算裁剪与脱敏器"),
    ("design/android/NetworkConnectivityMonitor.kt", "kotlin", "离线与计费网络同步门控"),
    ("design/android/BudgetAndConnectivityTest.kt", "kotlin", "预算脱敏与网络门控单元测试"),
    ("design/android/TopicExampleRunnerBridge.kt", "kotlin", "示例代码输出规范化判题桥接"),
    ("design/android/PackIntegrityAuditWorker.kt", "kotlin", "知识包 SHA-256 完整性巡检器"),
    ("design/android/AppErrorBanner.kt", "kotlin", "无障碍通用状态横幅组件"),
    ("design/android/RunnerAndAuditTest.kt", "kotlin", "判题规范化与巡检单元测试"),
    ("design/android/TopicBookmarkSyncAdapter.kt", "kotlin", "LWW 书签笔记合并适配器"),
    ("design/android/InkyMascotMoodMapper.kt", "kotlin", "墨猫墨迹状态文案与无障碍映射"),
    ("design/android/OfflinePackDiffCalculator.kt", "kotlin", "知识包增量文件差异计算器"),
    ("design/android/SyncAdapterAndDiffTest.kt", "kotlin", "LWW 合并与增量差异单元测试"),
    ("design/android/TopicFlashcardScreen.kt", "kotlin", "间隔重复闪卡翻面复习页面"),
    ("design/android/KnowledgeCloudMinimapMath.kt", "kotlin", "知识云缩略小地图坐标映射"),
    ("design/android/AppReleaseNotesRegistry.kt", "kotlin", "应用内版本更新说明注册表"),
    ("design/android/FlashcardAndMinimapTest.kt", "kotlin", "小地图坐标与版本说明单元测试"),
    ("design/android/TopicMasteryDao.kt", "kotlin", "Room 掌握度与间隔复习 DAO"),
    ("design/android/QuickJumpCommandPalette.kt", "kotlin", "全局快捷跳转命令面板"),
    ("design/android/OnboardingChecklistState.kt", "kotlin", "首次使用新手引导状态机"),
    ("design/android/MasteryDaoAndOnboardingTest.kt", "kotlin", "引导清单与掌握度实体单元测试"),
    ("design/android/TopicShareCardFormatter.kt", "kotlin", "节点分享卡片脱敏格式化器"),
    ("design/android/PracticeSandboxHistoryDao.kt", "kotlin", "沙盒运行历史 Room DAO"),
    ("design/android/UiEmptyStateCard.kt", "kotlin", "无障碍空状态引导卡片组件"),
    ("design/android/ShareAndHistoryTest.kt", "kotlin", "分享脱敏与沙盒历史单元测试"),
    ("design/android/TopicQuizHistoryDao.kt", "kotlin", "测验作答历史 Room DAO"),
    ("design/android/AppStartupOrchestrator.kt", "kotlin", "启动阶段主线程预算编排器"),
    ("design/android/LocaleFormattingHelper.kt", "kotlin", "中英双语时长与 XP 格式化器"),
    ("design/android/StartupAndFormattingTest.kt", "kotlin", "启动编排与格式化单元测试"),
    ("design/android/TopicGraphSubtreeExtractor.kt", "kotlin", "知识云 k-hop 局部子图提取器"),
    ("design/android/PackDownloadRetryPolicy.kt", "kotlin", "知识包下载指数退避重试策略"),
    ("design/android/StudySessionTimerTracker.kt", "kotlin", "空闲过滤有效学习时长累计器"),
    ("design/android/SubtreeAndRetryTest.kt", "kotlin", "子图提取、重试与学时单元测试"),
    ("design/android/TopicProgressBarRow.kt", "kotlin", "通用进度条行 Compose 组件"),
    ("design/android/PackFeedSignatureVerifier.kt", "kotlin", "Feed 签名信封与固定公钥校验器"),
    ("design/android/SearchHistoryStore.kt", "kotlin", "LRU 搜索历史与凭据过滤存储"),
    ("design/android/SignatureAndHistoryStoreTest.kt", "kotlin", "签名信封与搜索历史单元测试"),
    ("design/android/TopicDifficultyBadge.kt", "kotlin", "节点难度与学时胶囊组件"),
    ("design/android/OfflineStorageQuotaManager.kt", "kotlin", "离线知识包存储配额管理器"),
    ("design/android/DomainOverviewScreen.kt", "kotlin", "知识领域聚合总览页面"),
    ("design/android/QuotaAndDomainOverviewTest.kt", "kotlin", "配额驱逐与难度标签单元测试"),
    ("design/android/TopicExampleComparisonCard.kt", "kotlin", "双示例行号高亮对比卡片"),
    ("design/android/UserPreferenceStore.kt", "kotlin", "用户偏好边界夹紧序列化器"),
    ("design/android/OfflinePackCatalogCache.kt", "kotlin", "知识包目录原子内存缓存"),
    ("design/android/PreferenceAndCatalogCacheTest.kt", "kotlin", "偏好序列化与目录缓存单元测试"),
    ("design/asset-dashboard.html", "html", "玄猫格致工程与资产总览看板"),
    ("design/inkweave-web-app.html", "html", "玄猫格致交互式 Web 学习体验版"),
    ("design/android/InkWeaveAppShell.kt", "kotlin", "五入口底部导航与主题外壳"),
    ("design/android/KnowledgeCloudCanvas.kt", "kotlin", "知识云图 Compose 画布与手势缩放"),
    ("scripts/bootstrap_android_project.py", "python", "Android 多模块 Gradle 脚手架生成器"),
    ("scripts/generate_catalog_index.py", "python", "全库目录索引生成与校验脚本"),
    ("scripts/check_pack_health.py", "python", "知识库健康度与分布统计脚本"),
    ("scripts/export_offline_bundle.py", "python", "离线 Web 学习站导出脚本"),
    ("content/catalog-index.json", "json", "全量知识包统一目录索引"),
    ("scripts/preview_docs.py", "python", "本地只读预览服务器脚本"),
    ("content/schemas/topic.schema.json", "json", "知识节点 JSON Schema"),
    ("content/schemas/topic-edge.schema.json", "json", "节点关系 JSON Schema"),
    ("content/schemas/term.schema.json", "json", "术语 JSON Schema"),
    ("content/schemas/syntax-example.schema.json", "json", "双语示例 JSON Schema"),
    ("content/schemas/manifest.schema.json", "json", "知识包/插件清单 JSON Schema"),
    ("content/schemas/learning-path.schema.json", "json", "学习路径 JSON Schema"),
    ("content/schemas/live-sync-feed.schema.json", "json", "知识库实时更新清单 JSON Schema"),
    ("content/seed/core.seed/manifest.json", "json", "种子知识包清单"),
    ("content/seed/core.seed/content/topics.json", "json", "种子知识节点（AI 草稿）"),
    ("content/seed/core.seed/content/edges.json", "json", "种子节点关系（AI 草稿）"),
    ("content/seed/core.seed/content/terms.json", "json", "种子术语（AI 草稿）"),
    ("content/seed/core.seed/content/examples.json", "json", "种子双语示例（AI 草稿）"),
    ("content/seed/core.seed/content/paths.json", "json", "种子学习路径（AI 草稿）"),
    ("content/seed/core.seed/live-feed.json", "json", "种子知识包实时更新订阅清单"),
    ("content/packs/kotlin.basics/manifest.json", "json", "Kotlin 专题知识包清单"),
    ("content/packs/kotlin.basics/live-feed.json", "json", "Kotlin 专题实时更新清单"),
    ("content/packs/kotlin.basics/content/topics.json", "json", "Kotlin 专题知识节点"),
    ("content/packs/kotlin.basics/content/edges.json", "json", "Kotlin 专题关系边"),
    ("content/packs/kotlin.basics/content/terms.json", "json", "Kotlin 专题术语"),
    ("content/packs/kotlin.basics/content/examples.json", "json", "Kotlin 专题双语示例"),
    ("content/packs/kotlin.basics/content/paths.json", "json", "Kotlin 专题学习路径"),
    ("content/packs/kotlin.basics/LICENSE", "text", "Kotlin 专题许可声明"),
    ("content/packs/js.web-basics/manifest.json", "json", "JS 专题知识包清单"),
    ("content/packs/js.web-basics/live-feed.json", "json", "JS 专题实时更新清单"),
    ("content/packs/js.web-basics/content/topics.json", "json", "JS 专题知识节点"),
    ("content/packs/js.web-basics/content/edges.json", "json", "JS 专题关系边"),
    ("content/packs/js.web-basics/content/terms.json", "json", "JS 专题术语"),
    ("content/packs/js.web-basics/content/examples.json", "json", "JS 专题双语示例"),
    ("content/packs/js.web-basics/content/paths.json", "json", "JS 专题学习路径"),
    ("content/packs/js.web-basics/LICENSE", "text", "JS 专题许可声明"),
    ("content/packs/git.algorithms/manifest.json", "json", "Git 与算法知识包清单"),
    ("content/packs/git.algorithms/live-feed.json", "json", "Git 与算法实时更新清单"),
    ("content/packs/git.algorithms/content/topics.json", "json", "Git 与算法知识节点"),
    ("content/packs/git.algorithms/content/edges.json", "json", "Git 与算法关系边"),
    ("content/packs/git.algorithms/content/terms.json", "json", "Git 与算法术语"),
    ("content/packs/git.algorithms/content/examples.json", "json", "Git 与算法双语示例"),
    ("content/packs/git.algorithms/content/paths.json", "json", "Git 与算法学习路径"),
    ("content/packs/git.algorithms/LICENSE", "text", "Git 与算法许可声明"),
    ("content/packs/sql.databases/manifest.json", "json", "SQL 与数据库知识包清单"),
    ("content/packs/sql.databases/live-feed.json", "json", "SQL 与数据库实时更新清单"),
    ("content/packs/sql.databases/content/topics.json", "json", "SQL 与数据库知识节点"),
    ("content/packs/sql.databases/content/edges.json", "json", "SQL 与数据库关系边"),
    ("content/packs/sql.databases/content/terms.json", "json", "SQL 与数据库术语"),
    ("content/packs/sql.databases/content/examples.json", "json", "SQL 与数据库双语示例"),
    ("content/packs/sql.databases/content/paths.json", "json", "SQL 与数据库学习路径"),
    ("content/packs/sql.databases/LICENSE", "text", "SQL 与数据库许可声明"),
    ("content/packs/rust.ownership/manifest.json", "json", "Rust 所有权知识包清单"),
    ("content/packs/rust.ownership/live-feed.json", "json", "Rust 所有权实时更新清单"),
    ("content/packs/rust.ownership/content/topics.json", "json", "Rust 所有权知识节点"),
    ("content/packs/rust.ownership/content/edges.json", "json", "Rust 所有权关系边"),
    ("content/packs/rust.ownership/content/terms.json", "json", "Rust 所有权术语"),
    ("content/packs/rust.ownership/content/examples.json", "json", "Rust 所有权双语示例"),
    ("content/packs/rust.ownership/content/paths.json", "json", "Rust 所有权学习路径"),
    ("content/packs/rust.ownership/LICENSE", "text", "Rust 所有权许可声明"),
    ("content/packs/linux.shell-basics/manifest.json", "json", "Linux 命令行知识包清单"),
    ("content/packs/linux.shell-basics/live-feed.json", "json", "Linux 命令行实时更新清单"),
    ("content/packs/linux.shell-basics/content/topics.json", "json", "Linux 命令行知识节点"),
    ("content/packs/linux.shell-basics/content/edges.json", "json", "Linux 命令行关系边"),
    ("content/packs/linux.shell-basics/content/terms.json", "json", "Linux 命令行术语"),
    ("content/packs/linux.shell-basics/content/examples.json", "json", "Linux 命令行双语示例"),
    ("content/packs/linux.shell-basics/content/paths.json", "json", "Linux 命令行学习路径"),
    ("content/packs/linux.shell-basics/LICENSE", "text", "Linux 命令行许可声明"),
    ("content/packs/http.networking/manifest.json", "json", "HTTP 与流式通信知识包清单"),
    ("content/packs/http.networking/live-feed.json", "json", "HTTP 与流式通信实时更新清单"),
    ("content/packs/http.networking/content/topics.json", "json", "HTTP 与流式通信知识节点"),
    ("content/packs/http.networking/content/edges.json", "json", "HTTP 与流式通信关系边"),
    ("content/packs/http.networking/content/terms.json", "json", "HTTP 与流式通信术语"),
    ("content/packs/http.networking/content/examples.json", "json", "HTTP 与流式通信双语示例"),
    ("content/packs/http.networking/content/paths.json", "json", "HTTP 与流式通信学习路径"),
    ("content/packs/http.networking/LICENSE", "text", "HTTP 与流式通信许可声明"),
    ("content/packs/docker.containers/manifest.json", "json", "Docker 容器知识包清单"),
    ("content/packs/docker.containers/live-feed.json", "json", "Docker 容器实时更新清单"),
    ("content/packs/docker.containers/content/topics.json", "json", "Docker 容器知识节点"),
    ("content/packs/docker.containers/content/edges.json", "json", "Docker 容器关系边"),
    ("content/packs/docker.containers/content/terms.json", "json", "Docker 容器术语"),
    ("content/packs/docker.containers/content/examples.json", "json", "Docker 容器双语示例"),
    ("content/packs/docker.containers/content/paths.json", "json", "Docker 容器学习路径"),
    ("content/packs/docker.containers/LICENSE", "text", "Docker 容器许可声明"),
    ("content/packs/security.appsec/manifest.json", "json", "应用安全知识包清单"),
    ("content/packs/security.appsec/live-feed.json", "json", "应用安全实时更新清单"),
    ("content/packs/security.appsec/content/topics.json", "json", "应用安全知识节点"),
    ("content/packs/security.appsec/content/edges.json", "json", "应用安全关系边"),
    ("content/packs/security.appsec/content/terms.json", "json", "应用安全术语"),
    ("content/packs/security.appsec/content/examples.json", "json", "应用安全双语示例"),
    ("content/packs/security.appsec/content/paths.json", "json", "应用安全学习路径"),
    ("content/packs/security.appsec/LICENSE", "text", "应用安全许可声明"),
    ("content/packs/android.compose/manifest.json", "json", "Jetpack Compose 知识包清单"),
    ("content/packs/android.compose/live-feed.json", "json", "Jetpack Compose 实时更新清单"),
    ("content/packs/android.compose/content/topics.json", "json", "Jetpack Compose 知识节点"),
    ("content/packs/android.compose/content/edges.json", "json", "Jetpack Compose 关系边"),
    ("content/packs/android.compose/content/terms.json", "json", "Jetpack Compose 术语"),
    ("content/packs/android.compose/content/examples.json", "json", "Jetpack Compose 双语示例"),
    ("content/packs/android.compose/content/paths.json", "json", "Jetpack Compose 学习路径"),
    ("content/packs/android.compose/LICENSE", "text", "Jetpack Compose 许可声明"),
    ("content/packs/python.stdlib/manifest.json", "json", "Python 标准库知识包清单"),
    ("content/packs/python.stdlib/live-feed.json", "json", "Python 标准库实时更新清单"),
    ("content/packs/python.stdlib/content/topics.json", "json", "Python 标准库知识节点"),
    ("content/packs/python.stdlib/content/edges.json", "json", "Python 标准库关系边"),
    ("content/packs/python.stdlib/content/terms.json", "json", "Python 标准库术语"),
    ("content/packs/python.stdlib/content/examples.json", "json", "Python 标准库双语示例"),
    ("content/packs/python.stdlib/content/paths.json", "json", "Python 标准库学习路径"),
    ("content/packs/python.stdlib/LICENSE", "text", "Python 标准库许可声明"),
    ("content/packs/ts.types/manifest.json", "json", "TypeScript 类型知识包清单"),
    ("content/packs/ts.types/live-feed.json", "json", "TypeScript 类型实时更新清单"),
    ("content/packs/ts.types/content/topics.json", "json", "TypeScript 类型知识节点"),
    ("content/packs/ts.types/content/edges.json", "json", "TypeScript 类型关系边"),
    ("content/packs/ts.types/content/terms.json", "json", "TypeScript 类型术语"),
    ("content/packs/ts.types/content/examples.json", "json", "TypeScript 类型双语示例"),
    ("content/packs/ts.types/content/paths.json", "json", "TypeScript 类型学习路径"),
    ("content/packs/ts.types/LICENSE", "text", "TypeScript 类型许可声明"),
    ("content/packs/testing.qa/manifest.json", "json", "自动化测试与 QA 知识包清单"),
    ("content/packs/testing.qa/live-feed.json", "json", "自动化测试与 QA 实时更新清单"),
    ("content/packs/testing.qa/content/topics.json", "json", "自动化测试与 QA 知识节点"),
    ("content/packs/testing.qa/content/edges.json", "json", "自动化测试与 QA 关系边"),
    ("content/packs/testing.qa/content/terms.json", "json", "自动化测试与 QA 术语"),
    ("content/packs/testing.qa/content/examples.json", "json", "自动化测试与 QA 双语示例"),
    ("content/packs/testing.qa/content/paths.json", "json", "自动化测试与 QA 学习路径"),
    ("content/packs/testing.qa/LICENSE", "text", "自动化测试与 QA 许可声明"),
    ("content/packs/android.architecture/manifest.json", "json", "Android 架构知识包清单"),
    ("content/packs/android.architecture/live-feed.json", "json", "Android 架构实时更新清单"),
    ("content/packs/android.architecture/content/topics.json", "json", "Android 架构知识节点"),
    ("content/packs/android.architecture/content/edges.json", "json", "Android 架构关系边"),
    ("content/packs/android.architecture/content/terms.json", "json", "Android 架构术语"),
    ("content/packs/android.architecture/content/examples.json", "json", "Android 架构双语示例"),
    ("content/packs/android.architecture/content/paths.json", "json", "Android 架构学习路径"),
    ("content/packs/android.architecture/LICENSE", "text", "Android 架构许可声明"),
    ("content/packs/data.structures/manifest.json", "json", "数据结构知识包清单"),
    ("content/packs/data.structures/live-feed.json", "json", "数据结构实时更新清单"),
    ("content/packs/data.structures/content/topics.json", "json", "数据结构知识节点"),
    ("content/packs/data.structures/content/edges.json", "json", "数据结构关系边"),
    ("content/packs/data.structures/content/terms.json", "json", "数据结构术语"),
    ("content/packs/data.structures/content/examples.json", "json", "数据结构双语示例"),
    ("content/packs/data.structures/content/paths.json", "json", "数据结构学习路径"),
    ("content/packs/data.structures/LICENSE", "text", "数据结构许可声明"),
    ("content/packs/regex.text/manifest.json", "json", "正则表达式知识包清单"),
    ("content/packs/regex.text/live-feed.json", "json", "正则表达式实时更新清单"),
    ("content/packs/regex.text/content/topics.json", "json", "正则表达式知识节点"),
    ("content/packs/regex.text/content/edges.json", "json", "正则表达式关系边"),
    ("content/packs/regex.text/content/terms.json", "json", "正则表达式术语"),
    ("content/packs/regex.text/content/examples.json", "json", "正则表达式双语示例"),
    ("content/packs/regex.text/content/paths.json", "json", "正则表达式学习路径"),
    ("content/packs/regex.text/LICENSE", "text", "正则表达式许可声明"),
    ("content/packs/concurrency.async/manifest.json", "json", "并发与异步知识包清单"),
    ("content/packs/concurrency.async/live-feed.json", "json", "并发与异步实时更新清单"),
    ("content/packs/concurrency.async/content/topics.json", "json", "并发与异步知识节点"),
    ("content/packs/concurrency.async/content/edges.json", "json", "并发与异步关系边"),
    ("content/packs/concurrency.async/content/terms.json", "json", "并发与异步术语"),
    ("content/packs/concurrency.async/content/examples.json", "json", "并发与异步双语示例"),
    ("content/packs/concurrency.async/content/paths.json", "json", "并发与异步学习路径"),
    ("content/packs/concurrency.async/LICENSE", "text", "并发与异步许可声明"),
    ("content/packs/system.design/manifest.json", "json", "系统设计知识包清单"),
    ("content/packs/system.design/live-feed.json", "json", "系统设计实时更新清单"),
    ("content/packs/system.design/content/topics.json", "json", "系统设计知识节点"),
    ("content/packs/system.design/content/edges.json", "json", "系统设计关系边"),
    ("content/packs/system.design/content/terms.json", "json", "系统设计术语"),
    ("content/packs/system.design/content/examples.json", "json", "系统设计双语示例"),
    ("content/packs/system.design/content/paths.json", "json", "系统设计学习路径"),
    ("content/packs/system.design/LICENSE", "text", "系统设计许可声明"),
    ("content/packs/clean.code/manifest.json", "json", "代码整洁知识包清单"),
    ("content/packs/clean.code/live-feed.json", "json", "代码整洁实时更新清单"),
    ("content/packs/clean.code/content/topics.json", "json", "代码整洁知识节点"),
    ("content/packs/clean.code/content/edges.json", "json", "代码整洁关系边"),
    ("content/packs/clean.code/content/terms.json", "json", "代码整洁术语"),
    ("content/packs/clean.code/content/examples.json", "json", "代码整洁双语示例"),
    ("content/packs/clean.code/content/paths.json", "json", "代码整洁学习路径"),
    ("content/packs/clean.code/LICENSE", "text", "代码整洁许可声明"),
    ("content/packs/functional.fp/manifest.json", "json", "函数式编程知识包清单"),
    ("content/packs/functional.fp/live-feed.json", "json", "函数式编程实时更新清单"),
    ("content/packs/functional.fp/content/topics.json", "json", "函数式编程知识节点"),
    ("content/packs/functional.fp/content/edges.json", "json", "函数式编程关系边"),
    ("content/packs/functional.fp/content/terms.json", "json", "函数式编程术语"),
    ("content/packs/functional.fp/content/examples.json", "json", "函数式编程双语示例"),
    ("content/packs/functional.fp/content/paths.json", "json", "函数式编程学习路径"),
    ("content/packs/functional.fp/LICENSE", "text", "函数式编程许可声明"),
    ("content/packs/math.cs-foundations/manifest.json", "json", "计算机数学基础知识包清单"),
    ("content/packs/math.cs-foundations/live-feed.json", "json", "计算机数学基础实时更新清单"),
    ("content/packs/math.cs-foundations/content/topics.json", "json", "计算机数学基础知识节点"),
    ("content/packs/math.cs-foundations/content/edges.json", "json", "计算机数学基础关系边"),
    ("content/packs/math.cs-foundations/content/terms.json", "json", "计算机数学基础术语"),
    ("content/packs/math.cs-foundations/content/examples.json", "json", "计算机数学基础双语示例"),
    ("content/packs/math.cs-foundations/content/paths.json", "json", "计算机数学基础学习路径"),
    ("content/packs/math.cs-foundations/LICENSE", "text", "计算机数学基础许可声明"),
    ("content/packs/devops.ci-cd/manifest.json", "json", "持续集成与交付知识包清单"),
    ("content/packs/devops.ci-cd/live-feed.json", "json", "持续集成与交付实时更新清单"),
    ("content/packs/devops.ci-cd/content/topics.json", "json", "持续集成与交付知识节点"),
    ("content/packs/devops.ci-cd/content/edges.json", "json", "持续集成与交付关系边"),
    ("content/packs/devops.ci-cd/content/terms.json", "json", "持续集成与交付术语"),
    ("content/packs/devops.ci-cd/content/examples.json", "json", "持续集成与交付双语示例"),
    ("content/packs/devops.ci-cd/content/paths.json", "json", "持续集成与交付学习路径"),
    ("content/packs/devops.ci-cd/LICENSE", "text", "持续集成与交付许可声明"),
    ("content/packs/os.processes-threads/manifest.json", "json", "操作系统进程与调度知识包清单"),
    ("content/packs/os.processes-threads/live-feed.json", "json", "操作系统进程与调度实时更新清单"),
    ("content/packs/os.processes-threads/content/topics.json", "json", "操作系统进程与调度知识节点"),
    ("content/packs/os.processes-threads/content/edges.json", "json", "操作系统进程与调度关系边"),
    ("content/packs/os.processes-threads/content/terms.json", "json", "操作系统进程与调度术语"),
    ("content/packs/os.processes-threads/content/examples.json", "json", "操作系统进程与调度双语示例"),
    ("content/packs/os.processes-threads/content/paths.json", "json", "操作系统进程与调度学习路径"),
    ("content/packs/os.processes-threads/LICENSE", "text", "操作系统进程与调度许可声明"),
    ("content/packs/compilers.basics/manifest.json", "json", "编译原理与解释器知识包清单"),
    ("content/packs/compilers.basics/live-feed.json", "json", "编译原理与解释器实时更新清单"),
    ("content/packs/compilers.basics/content/topics.json", "json", "编译原理与解释器知识节点"),
    ("content/packs/compilers.basics/content/edges.json", "json", "编译原理与解释器关系边"),
    ("content/packs/compilers.basics/content/terms.json", "json", "编译原理与解释器术语"),
    ("content/packs/compilers.basics/content/examples.json", "json", "编译原理与解释器双语示例"),
    ("content/packs/compilers.basics/content/paths.json", "json", "编译原理与解释器学习路径"),
    ("content/packs/compilers.basics/LICENSE", "text", "编译原理与解释器许可声明"),
    ("content/packs/distributed.systems/manifest.json", "json", "分布式系统原语知识包清单"),
    ("content/packs/distributed.systems/live-feed.json", "json", "分布式系统原语实时更新清单"),
    ("content/packs/distributed.systems/content/topics.json", "json", "分布式系统原语知识节点"),
    ("content/packs/distributed.systems/content/edges.json", "json", "分布式系统原语关系边"),
    ("content/packs/distributed.systems/content/terms.json", "json", "分布式系统原语术语"),
    ("content/packs/distributed.systems/content/examples.json", "json", "分布式系统原语双语示例"),
    ("content/packs/distributed.systems/content/paths.json", "json", "分布式系统原语学习路径"),
    ("content/packs/distributed.systems/LICENSE", "text", "分布式系统原语许可声明"),
    ("content/packs/crypto.applied/manifest.json", "json", "应用密码学与验签知识包清单"),
    ("content/packs/crypto.applied/live-feed.json", "json", "应用密码学与验签实时更新清单"),
    ("content/packs/crypto.applied/content/topics.json", "json", "应用密码学与验签知识节点"),
    ("content/packs/crypto.applied/content/edges.json", "json", "应用密码学与验签关系边"),
    ("content/packs/crypto.applied/content/terms.json", "json", "应用密码学与验签术语"),
    ("content/packs/crypto.applied/content/examples.json", "json", "应用密码学与验签双语示例"),
    ("content/packs/crypto.applied/content/paths.json", "json", "应用密码学与验签学习路径"),
    ("content/packs/crypto.applied/LICENSE", "text", "应用密码学与验签许可声明"),
    ("content/packs/graphs.algorithms/manifest.json", "json", "图论与路径搜索算法知识包清单"),
    ("content/packs/graphs.algorithms/live-feed.json", "json", "图论与路径搜索算法实时更新清单"),
    ("content/packs/graphs.algorithms/content/topics.json", "json", "图论与路径搜索算法知识节点"),
    ("content/packs/graphs.algorithms/content/edges.json", "json", "图论与路径搜索算法关系边"),
    ("content/packs/graphs.algorithms/content/terms.json", "json", "图论与路径搜索算法术语"),
    ("content/packs/graphs.algorithms/content/examples.json", "json", "图论与路径搜索算法双语示例"),
    ("content/packs/graphs.algorithms/content/paths.json", "json", "图论与路径搜索算法学习路径"),
    ("content/packs/graphs.algorithms/LICENSE", "text", "图论与路径搜索算法许可声明"),
    ("content/packs/ml.foundations/manifest.json", "json", "机器学习与向量检索知识包清单"),
    ("content/packs/ml.foundations/live-feed.json", "json", "机器学习与向量检索实时更新清单"),
    ("content/packs/ml.foundations/content/topics.json", "json", "机器学习与向量检索知识节点"),
    ("content/packs/ml.foundations/content/edges.json", "json", "机器学习与向量检索关系边"),
    ("content/packs/ml.foundations/content/terms.json", "json", "机器学习与向量检索术语"),
    ("content/packs/ml.foundations/content/examples.json", "json", "机器学习与向量检索双语示例"),
    ("content/packs/ml.foundations/content/paths.json", "json", "机器学习与向量检索学习路径"),
    ("content/packs/ml.foundations/LICENSE", "text", "机器学习与向量检索许可声明"),
    ("content/packs/dynamic.programming/manifest.json", "json", "动态规划与状态转移知识包清单"),
    ("content/packs/dynamic.programming/live-feed.json", "json", "动态规划与状态转移实时更新清单"),
    ("content/packs/dynamic.programming/content/topics.json", "json", "动态规划与状态转移知识节点"),
    ("content/packs/dynamic.programming/content/edges.json", "json", "动态规划与状态转移关系边"),
    ("content/packs/dynamic.programming/content/terms.json", "json", "动态规划与状态转移术语"),
    ("content/packs/dynamic.programming/content/examples.json", "json", "动态规划与状态转移双语示例"),
    ("content/packs/dynamic.programming/content/paths.json", "json", "动态规划与状态转移学习路径"),
    ("content/packs/dynamic.programming/LICENSE", "text", "动态规划与状态转移许可声明"),
    ("content/packs/design.patterns/manifest.json", "json", "经典软件设计模式知识包清单"),
    ("content/packs/design.patterns/live-feed.json", "json", "经典软件设计模式实时更新清单"),
    ("content/packs/design.patterns/content/topics.json", "json", "经典软件设计模式知识节点"),
    ("content/packs/design.patterns/content/edges.json", "json", "经典软件设计模式关系边"),
    ("content/packs/design.patterns/content/terms.json", "json", "经典软件设计模式术语"),
    ("content/packs/design.patterns/content/examples.json", "json", "经典软件设计模式双语示例"),
    ("content/packs/design.patterns/content/paths.json", "json", "经典软件设计模式学习路径"),
    ("content/packs/design.patterns/LICENSE", "text", "经典软件设计模式许可声明"),
    ("content/packs/performance.profiling/manifest.json", "json", "性能剖析与缓存复杂度知识包清单"),
    ("content/packs/performance.profiling/live-feed.json", "json", "性能剖析与缓存复杂度实时更新清单"),
    ("content/packs/performance.profiling/content/topics.json", "json", "性能剖析与缓存复杂度知识节点"),
    ("content/packs/performance.profiling/content/edges.json", "json", "性能剖析与缓存复杂度关系边"),
    ("content/packs/performance.profiling/content/terms.json", "json", "性能剖析与缓存复杂度术语"),
    ("content/packs/performance.profiling/content/examples.json", "json", "性能剖析与缓存复杂度双语示例"),
    ("content/packs/performance.profiling/content/paths.json", "json", "性能剖析与缓存复杂度学习路径"),
    ("content/packs/performance.profiling/LICENSE", "text", "性能剖析与缓存复杂度许可声明"),
    ("content/packs/databases.internals/manifest.json", "json", "数据库内核与索引引擎知识包清单"),
    ("content/packs/databases.internals/live-feed.json", "json", "数据库内核与索引引擎实时更新清单"),
    ("content/packs/databases.internals/content/topics.json", "json", "数据库内核与索引引擎知识节点"),
    ("content/packs/databases.internals/content/edges.json", "json", "数据库内核与索引引擎关系边"),
    ("content/packs/databases.internals/content/terms.json", "json", "数据库内核与索引引擎术语"),
    ("content/packs/databases.internals/content/examples.json", "json", "数据库内核与索引引擎双语示例"),
    ("content/packs/databases.internals/content/paths.json", "json", "数据库内核与索引引擎学习路径"),
    ("content/packs/databases.internals/LICENSE", "text", "数据库内核与索引引擎许可声明"),
    ("content/packs/cloud.kubernetes/manifest.json", "json", "Kubernetes 云原生编排知识包清单"),
    ("content/packs/cloud.kubernetes/live-feed.json", "json", "Kubernetes 云原生编排实时更新清单"),
    ("content/packs/cloud.kubernetes/content/topics.json", "json", "Kubernetes 云原生编排知识节点"),
    ("content/packs/cloud.kubernetes/content/edges.json", "json", "Kubernetes 云原生编排关系边"),
    ("content/packs/cloud.kubernetes/content/terms.json", "json", "Kubernetes 云原生编排术语"),
    ("content/packs/cloud.kubernetes/content/examples.json", "json", "Kubernetes 云原生编排双语示例"),
    ("content/packs/cloud.kubernetes/content/paths.json", "json", "Kubernetes 云原生编排学习路径"),
    ("content/packs/cloud.kubernetes/LICENSE", "text", "Kubernetes 云原生编排许可声明"),
    ("content/packs/observability.sre/manifest.json", "json", "可观测性与 SRE 稳定性知识包清单"),
    ("content/packs/observability.sre/live-feed.json", "json", "可观测性与 SRE 稳定性实时更新清单"),
    ("content/packs/observability.sre/content/topics.json", "json", "可观测性与 SRE 稳定性知识节点"),
    ("content/packs/observability.sre/content/edges.json", "json", "可观测性与 SRE 稳定性关系边"),
    ("content/packs/observability.sre/content/terms.json", "json", "可观测性与 SRE 稳定性术语"),
    ("content/packs/observability.sre/content/examples.json", "json", "可观测性与 SRE 稳定性双语示例"),
    ("content/packs/observability.sre/content/paths.json", "json", "可观测性与 SRE 稳定性学习路径"),
    ("content/packs/observability.sre/LICENSE", "text", "可观测性与 SRE 稳定性许可声明"),
    ("content/packs/protocols.serialization/manifest.json", "json", "协议编码与序列化知识包清单"),
    ("content/packs/protocols.serialization/live-feed.json", "json", "协议编码与序列化实时更新清单"),
    ("content/packs/protocols.serialization/content/topics.json", "json", "协议编码与序列化知识节点"),
    ("content/packs/protocols.serialization/content/edges.json", "json", "协议编码与序列化关系边"),
    ("content/packs/protocols.serialization/content/terms.json", "json", "协议编码与序列化术语"),
    ("content/packs/protocols.serialization/content/examples.json", "json", "协议编码与序列化双语示例"),
    ("content/packs/protocols.serialization/content/paths.json", "json", "协议编码与序列化学习路径"),
    ("content/packs/protocols.serialization/LICENSE", "text", "协议编码与序列化许可声明"),
    ("content/packs/bitops.encoding/manifest.json", "json", "位运算与底层编码知识包清单"),
    ("content/packs/bitops.encoding/live-feed.json", "json", "位运算与底层编码实时更新清单"),
    ("content/packs/bitops.encoding/content/topics.json", "json", "位运算与底层编码知识节点"),
    ("content/packs/bitops.encoding/content/edges.json", "json", "位运算与底层编码关系边"),
    ("content/packs/bitops.encoding/content/terms.json", "json", "位运算与底层编码术语"),
    ("content/packs/bitops.encoding/content/examples.json", "json", "位运算与底层编码双语示例"),
    ("content/packs/bitops.encoding/content/paths.json", "json", "位运算与底层编码学习路径"),
    ("content/packs/bitops.encoding/LICENSE", "text", "位运算与底层编码许可声明"),
    ("content/packs/interview.patterns/manifest.json", "json", "高频编码面试模板知识包清单"),
    ("content/packs/interview.patterns/live-feed.json", "json", "高频编码面试模板实时更新清单"),
    ("content/packs/interview.patterns/content/topics.json", "json", "高频编码面试模板知识节点"),
    ("content/packs/interview.patterns/content/edges.json", "json", "高频编码面试模板关系边"),
    ("content/packs/interview.patterns/content/terms.json", "json", "高频编码面试模板术语"),
    ("content/packs/interview.patterns/content/examples.json", "json", "高频编码面试模板双语示例"),
    ("content/packs/interview.patterns/content/paths.json", "json", "高频编码面试模板学习路径"),
    ("content/packs/interview.patterns/LICENSE", "text", "高频编码面试模板许可声明"),
    ("content/packs/memory.gc/manifest.json", "json", "内存管理与 GC知识包清单"),
    ("content/packs/memory.gc/live-feed.json", "json", "内存管理与 GC实时更新清单"),
    ("content/packs/memory.gc/content/topics.json", "json", "内存管理与 GC知识节点"),
    ("content/packs/memory.gc/content/edges.json", "json", "内存管理与 GC关系边"),
    ("content/packs/memory.gc/content/terms.json", "json", "内存管理与 GC术语"),
    ("content/packs/memory.gc/content/examples.json", "json", "内存管理与 GC双语示例"),
    ("content/packs/memory.gc/content/paths.json", "json", "内存管理与 GC学习路径"),
    ("content/packs/memory.gc/LICENSE", "text", "内存管理与 GC许可声明"),
    ("content/packs/api.rest-graphql/manifest.json", "json", "API 契约与限流设计知识包清单"),
    ("content/packs/api.rest-graphql/live-feed.json", "json", "API 契约与限流设计实时更新清单"),
    ("content/packs/api.rest-graphql/content/topics.json", "json", "API 契约与限流设计知识节点"),
    ("content/packs/api.rest-graphql/content/edges.json", "json", "API 契约与限流设计关系边"),
    ("content/packs/api.rest-graphql/content/terms.json", "json", "API 契约与限流设计术语"),
    ("content/packs/api.rest-graphql/content/examples.json", "json", "API 契约与限流设计双语示例"),
    ("content/packs/api.rest-graphql/content/paths.json", "json", "API 契约与限流设计学习路径"),
    ("content/packs/api.rest-graphql/LICENSE", "text", "API 契约与限流设计许可声明"),
    ("content/packs/math.linear-stats/manifest.json", "json", "线性代数与统计模拟知识包清单"),
    ("content/packs/math.linear-stats/live-feed.json", "json", "线性代数与统计模拟实时更新清单"),
    ("content/packs/math.linear-stats/content/topics.json", "json", "线性代数与统计模拟知识节点"),
    ("content/packs/math.linear-stats/content/edges.json", "json", "线性代数与统计模拟关系边"),
    ("content/packs/math.linear-stats/content/terms.json", "json", "线性代数与统计模拟术语"),
    ("content/packs/math.linear-stats/content/examples.json", "json", "线性代数与统计模拟双语示例"),
    ("content/packs/math.linear-stats/content/paths.json", "json", "线性代数与统计模拟学习路径"),
    ("content/packs/math.linear-stats/LICENSE", "text", "线性代数与统计模拟许可声明"),
    ("content/packs/search.indexing/manifest.json", "json", "全文检索与倒排索引知识包清单"),
    ("content/packs/search.indexing/live-feed.json", "json", "全文检索与倒排索引实时更新清单"),
    ("content/packs/search.indexing/content/topics.json", "json", "全文检索与倒排索引知识节点"),
    ("content/packs/search.indexing/content/edges.json", "json", "全文检索与倒排索引关系边"),
    ("content/packs/search.indexing/content/terms.json", "json", "全文检索与倒排索引术语"),
    ("content/packs/search.indexing/content/examples.json", "json", "全文检索与倒排索引双语示例"),
    ("content/packs/search.indexing/content/paths.json", "json", "全文检索与倒排索引学习路径"),
    ("content/packs/search.indexing/LICENSE", "text", "全文检索与倒排索引许可声明"),
    ("content/packs/messaging.queues/manifest.json", "json", "消息队列与事件驱动知识包清单"),
    ("content/packs/messaging.queues/live-feed.json", "json", "消息队列与事件驱动实时更新清单"),
    ("content/packs/messaging.queues/content/topics.json", "json", "消息队列与事件驱动知识节点"),
    ("content/packs/messaging.queues/content/edges.json", "json", "消息队列与事件驱动关系边"),
    ("content/packs/messaging.queues/content/terms.json", "json", "消息队列与事件驱动术语"),
    ("content/packs/messaging.queues/content/examples.json", "json", "消息队列与事件驱动双语示例"),
    ("content/packs/messaging.queues/content/paths.json", "json", "消息队列与事件驱动学习路径"),
    ("content/packs/messaging.queues/LICENSE", "text", "消息队列与事件驱动许可声明"),
    ("content/packs/compiler.regex-fsm/manifest.json", "json", "自动机与正则引擎知识包清单"),
    ("content/packs/compiler.regex-fsm/live-feed.json", "json", "自动机与正则引擎实时更新清单"),
    ("content/packs/compiler.regex-fsm/content/topics.json", "json", "自动机与正则引擎知识节点"),
    ("content/packs/compiler.regex-fsm/content/edges.json", "json", "自动机与正则引擎关系边"),
    ("content/packs/compiler.regex-fsm/content/terms.json", "json", "自动机与正则引擎术语"),
    ("content/packs/compiler.regex-fsm/content/examples.json", "json", "自动机与正则引擎双语示例"),
    ("content/packs/compiler.regex-fsm/content/paths.json", "json", "自动机与正则引擎学习路径"),
    ("content/packs/compiler.regex-fsm/LICENSE", "text", "自动机与正则引擎许可声明"),
    ("content/packs/trees.tries-heaps/manifest.json", "json", "树、堆与区间索引结构知识包清单"),
    ("content/packs/trees.tries-heaps/live-feed.json", "json", "树、堆与区间索引结构实时更新清单"),
    ("content/packs/trees.tries-heaps/content/topics.json", "json", "树、堆与区间索引结构知识节点"),
    ("content/packs/trees.tries-heaps/content/edges.json", "json", "树、堆与区间索引结构关系边"),
    ("content/packs/trees.tries-heaps/content/terms.json", "json", "树、堆与区间索引结构术语"),
    ("content/packs/trees.tries-heaps/content/examples.json", "json", "树、堆与区间索引结构双语示例"),
    ("content/packs/trees.tries-heaps/content/paths.json", "json", "树、堆与区间索引结构学习路径"),
    ("content/packs/trees.tries-heaps/LICENSE", "text", "树、堆与区间索引结构许可声明"),
    ("content/packs/cli.tooling/manifest.json", "json", "命令行工具与自动化脚本知识包清单"),
    ("content/packs/cli.tooling/live-feed.json", "json", "命令行工具与自动化脚本实时更新清单"),
    ("content/packs/cli.tooling/content/topics.json", "json", "命令行工具与自动化脚本知识节点"),
    ("content/packs/cli.tooling/content/edges.json", "json", "命令行工具与自动化脚本关系边"),
    ("content/packs/cli.tooling/content/terms.json", "json", "命令行工具与自动化脚本术语"),
    ("content/packs/cli.tooling/content/examples.json", "json", "命令行工具与自动化脚本双语示例"),
    ("content/packs/cli.tooling/content/paths.json", "json", "命令行工具与自动化脚本学习路径"),
    ("content/packs/cli.tooling/LICENSE", "text", "命令行工具与自动化脚本许可声明"),
    ("content/packs/web.security-auth/manifest.json", "json", "身份认证与会话安全知识包清单"),
    ("content/packs/web.security-auth/live-feed.json", "json", "身份认证与会话安全实时更新清单"),
    ("content/packs/web.security-auth/content/topics.json", "json", "身份认证与会话安全知识节点"),
    ("content/packs/web.security-auth/content/edges.json", "json", "身份认证与会话安全关系边"),
    ("content/packs/web.security-auth/content/terms.json", "json", "身份认证与会话安全术语"),
    ("content/packs/web.security-auth/content/examples.json", "json", "身份认证与会话安全双语示例"),
    ("content/packs/web.security-auth/content/paths.json", "json", "身份认证与会话安全学习路径"),
    ("content/packs/web.security-auth/LICENSE", "text", "身份认证与会话安全许可声明"),
    ("content/packs/networking.sockets/manifest.json", "json", "底层网络编程与传输协议知识包清单"),
    ("content/packs/networking.sockets/live-feed.json", "json", "底层网络编程与传输协议实时更新清单"),
    ("content/packs/networking.sockets/content/topics.json", "json", "底层网络编程与传输协议知识节点"),
    ("content/packs/networking.sockets/content/edges.json", "json", "底层网络编程与传输协议关系边"),
    ("content/packs/networking.sockets/content/terms.json", "json", "底层网络编程与传输协议术语"),
    ("content/packs/networking.sockets/content/examples.json", "json", "底层网络编程与传输协议双语示例"),
    ("content/packs/networking.sockets/content/paths.json", "json", "底层网络编程与传输协议学习路径"),
    ("content/packs/networking.sockets/LICENSE", "text", "底层网络编程与传输协议许可声明"),
    ("content/packs/ai.agents-tools/manifest.json", "json", "AI Agent 工具调用与护栏知识包清单"),
    ("content/packs/ai.agents-tools/live-feed.json", "json", "AI Agent 工具调用与护栏实时更新清单"),
    ("content/packs/ai.agents-tools/content/topics.json", "json", "AI Agent 工具调用与护栏知识节点"),
    ("content/packs/ai.agents-tools/content/edges.json", "json", "AI Agent 工具调用与护栏关系边"),
    ("content/packs/ai.agents-tools/content/terms.json", "json", "AI Agent 工具调用与护栏术语"),
    ("content/packs/ai.agents-tools/content/examples.json", "json", "AI Agent 工具调用与护栏双语示例"),
    ("content/packs/ai.agents-tools/content/paths.json", "json", "AI Agent 工具调用与护栏学习路径"),
    ("content/packs/ai.agents-tools/LICENSE", "text", "AI Agent 工具调用与护栏许可声明"),
    ("content/packs/android.performance/manifest.json", "json", "Android 性能与内存调优知识包清单"),
    ("content/packs/android.performance/live-feed.json", "json", "Android 性能与内存调优实时更新清单"),
    ("content/packs/android.performance/content/topics.json", "json", "Android 性能与内存调优知识节点"),
    ("content/packs/android.performance/content/edges.json", "json", "Android 性能与内存调优关系边"),
    ("content/packs/android.performance/content/terms.json", "json", "Android 性能与内存调优术语"),
    ("content/packs/android.performance/content/examples.json", "json", "Android 性能与内存调优双语示例"),
    ("content/packs/android.performance/content/paths.json", "json", "Android 性能与内存调优学习路径"),
    ("content/packs/android.performance/LICENSE", "text", "Android 性能与内存调优许可声明"),
    ("content/packs/caching.redis-cdn/manifest.json", "json", "缓存架构与 CDN 加速知识包清单"),
    ("content/packs/caching.redis-cdn/live-feed.json", "json", "缓存架构与 CDN 加速实时更新清单"),
    ("content/packs/caching.redis-cdn/content/topics.json", "json", "缓存架构与 CDN 加速知识节点"),
    ("content/packs/caching.redis-cdn/content/edges.json", "json", "缓存架构与 CDN 加速关系边"),
    ("content/packs/caching.redis-cdn/content/terms.json", "json", "缓存架构与 CDN 加速术语"),
    ("content/packs/caching.redis-cdn/content/examples.json", "json", "缓存架构与 CDN 加速双语示例"),
    ("content/packs/caching.redis-cdn/content/paths.json", "json", "缓存架构与 CDN 加速学习路径"),
    ("content/packs/caching.redis-cdn/LICENSE", "text", "缓存架构与 CDN 加速许可声明"),
    ("content/packs/storage.filesystems/manifest.json", "json", "文件系统与持久化知识包清单"),
    ("content/packs/storage.filesystems/live-feed.json", "json", "文件系统与持久化实时更新清单"),
    ("content/packs/storage.filesystems/content/topics.json", "json", "文件系统与持久化知识节点"),
    ("content/packs/storage.filesystems/content/edges.json", "json", "文件系统与持久化关系边"),
    ("content/packs/storage.filesystems/content/terms.json", "json", "文件系统与持久化术语"),
    ("content/packs/storage.filesystems/content/examples.json", "json", "文件系统与持久化双语示例"),
    ("content/packs/storage.filesystems/content/paths.json", "json", "文件系统与持久化学习路径"),
    ("content/packs/storage.filesystems/LICENSE", "text", "文件系统与持久化许可声明"),
    ("content/packs/frontend.state-render/manifest.json", "json", "现代前端状态与渲染知识包清单"),
    ("content/packs/frontend.state-render/live-feed.json", "json", "现代前端状态与渲染实时更新清单"),
    ("content/packs/frontend.state-render/content/topics.json", "json", "现代前端状态与渲染知识节点"),
    ("content/packs/frontend.state-render/content/edges.json", "json", "现代前端状态与渲染关系边"),
    ("content/packs/frontend.state-render/content/terms.json", "json", "现代前端状态与渲染术语"),
    ("content/packs/frontend.state-render/content/examples.json", "json", "现代前端状态与渲染双语示例"),
    ("content/packs/frontend.state-render/content/paths.json", "json", "现代前端状态与渲染学习路径"),
    ("content/packs/frontend.state-render/LICENSE", "text", "现代前端状态与渲染许可声明"),
    ("content/packs/event.sourcing-cqrs/manifest.json", "json", "事件溯源与 CQRS知识包清单"),
    ("content/packs/event.sourcing-cqrs/live-feed.json", "json", "事件溯源与 CQRS实时更新清单"),
    ("content/packs/event.sourcing-cqrs/content/topics.json", "json", "事件溯源与 CQRS知识节点"),
    ("content/packs/event.sourcing-cqrs/content/edges.json", "json", "事件溯源与 CQRS关系边"),
    ("content/packs/event.sourcing-cqrs/content/terms.json", "json", "事件溯源与 CQRS术语"),
    ("content/packs/event.sourcing-cqrs/content/examples.json", "json", "事件溯源与 CQRS双语示例"),
    ("content/packs/event.sourcing-cqrs/content/paths.json", "json", "事件溯源与 CQRS学习路径"),
    ("content/packs/event.sourcing-cqrs/LICENSE", "text", "事件溯源与 CQRS许可声明"),
    ("content/packs/data.pipelines-etl/manifest.json", "json", "数据管道与 ETL 处理知识包清单"),
    ("content/packs/data.pipelines-etl/live-feed.json", "json", "数据管道与 ETL 处理实时更新清单"),
    ("content/packs/data.pipelines-etl/content/topics.json", "json", "数据管道与 ETL 处理知识节点"),
    ("content/packs/data.pipelines-etl/content/edges.json", "json", "数据管道与 ETL 处理关系边"),
    ("content/packs/data.pipelines-etl/content/terms.json", "json", "数据管道与 ETL 处理术语"),
    ("content/packs/data.pipelines-etl/content/examples.json", "json", "数据管道与 ETL 处理双语示例"),
    ("content/packs/data.pipelines-etl/content/paths.json", "json", "数据管道与 ETL 处理学习路径"),
    ("content/packs/data.pipelines-etl/LICENSE", "text", "数据管道与 ETL 处理许可声明"),
    ("content/packs/systems.hardware-cpu/manifest.json", "json", "CPU 缓存与硬件架构知识包清单"),
    ("content/packs/systems.hardware-cpu/live-feed.json", "json", "CPU 缓存与硬件架构实时更新清单"),
    ("content/packs/systems.hardware-cpu/content/topics.json", "json", "CPU 缓存与硬件架构知识节点"),
    ("content/packs/systems.hardware-cpu/content/edges.json", "json", "CPU 缓存与硬件架构关系边"),
    ("content/packs/systems.hardware-cpu/content/terms.json", "json", "CPU 缓存与硬件架构术语"),
    ("content/packs/systems.hardware-cpu/content/examples.json", "json", "CPU 缓存与硬件架构双语示例"),
    ("content/packs/systems.hardware-cpu/content/paths.json", "json", "CPU 缓存与硬件架构学习路径"),
    ("content/packs/systems.hardware-cpu/LICENSE", "text", "CPU 缓存与硬件架构许可声明"),
    ("content/packs/networking.grpc-rpc/manifest.json", "json", "gRPC 与 RPC 服务治理知识包清单"),
    ("content/packs/networking.grpc-rpc/live-feed.json", "json", "gRPC 与 RPC 服务治理实时更新清单"),
    ("content/packs/networking.grpc-rpc/content/topics.json", "json", "gRPC 与 RPC 服务治理知识节点"),
    ("content/packs/networking.grpc-rpc/content/edges.json", "json", "gRPC 与 RPC 服务治理关系边"),
    ("content/packs/networking.grpc-rpc/content/terms.json", "json", "gRPC 与 RPC 服务治理术语"),
    ("content/packs/networking.grpc-rpc/content/examples.json", "json", "gRPC 与 RPC 服务治理双语示例"),
    ("content/packs/networking.grpc-rpc/content/paths.json", "json", "gRPC 与 RPC 服务治理学习路径"),
    ("content/packs/networking.grpc-rpc/LICENSE", "text", "gRPC 与 RPC 服务治理许可声明"),
    ("content/packs/security.supply-chain/manifest.json", "json", "软件供应链安全与 SBOM知识包清单"),
    ("content/packs/security.supply-chain/live-feed.json", "json", "软件供应链安全与 SBOM实时更新清单"),
    ("content/packs/security.supply-chain/content/topics.json", "json", "软件供应链安全与 SBOM知识节点"),
    ("content/packs/security.supply-chain/content/edges.json", "json", "软件供应链安全与 SBOM关系边"),
    ("content/packs/security.supply-chain/content/terms.json", "json", "软件供应链安全与 SBOM术语"),
    ("content/packs/security.supply-chain/content/examples.json", "json", "软件供应链安全与 SBOM双语示例"),
    ("content/packs/security.supply-chain/content/paths.json", "json", "软件供应链安全与 SBOM学习路径"),
    ("content/packs/security.supply-chain/LICENSE", "text", "软件供应链安全与 SBOM许可声明"),
    ("content/packs/algorithms.strings/manifest.json", "json", "高级字符串算法与匹配知识包清单"),
    ("content/packs/algorithms.strings/live-feed.json", "json", "高级字符串算法与匹配实时更新清单"),
    ("content/packs/algorithms.strings/content/topics.json", "json", "高级字符串算法与匹配知识节点"),
    ("content/packs/algorithms.strings/content/edges.json", "json", "高级字符串算法与匹配关系边"),
    ("content/packs/algorithms.strings/content/terms.json", "json", "高级字符串算法与匹配术语"),
    ("content/packs/algorithms.strings/content/examples.json", "json", "高级字符串算法与匹配双语示例"),
    ("content/packs/algorithms.strings/content/paths.json", "json", "高级字符串算法与匹配学习路径"),
    ("content/packs/algorithms.strings/LICENSE", "text", "高级字符串算法与匹配许可声明"),
    ("content/packs/devops.iac-terraform/manifest.json", "json", "基础设施即代码 IaC知识包清单"),
    ("content/packs/devops.iac-terraform/live-feed.json", "json", "基础设施即代码 IaC实时更新清单"),
    ("content/packs/devops.iac-terraform/content/topics.json", "json", "基础设施即代码 IaC知识节点"),
    ("content/packs/devops.iac-terraform/content/edges.json", "json", "基础设施即代码 IaC关系边"),
    ("content/packs/devops.iac-terraform/content/terms.json", "json", "基础设施即代码 IaC术语"),
    ("content/packs/devops.iac-terraform/content/examples.json", "json", "基础设施即代码 IaC双语示例"),
    ("content/packs/devops.iac-terraform/content/paths.json", "json", "基础设施即代码 IaC学习路径"),
    ("content/packs/devops.iac-terraform/LICENSE", "text", "基础设施即代码 IaC许可声明"),
    ("content/packs/algorithms.geometry/manifest.json", "json", "计算几何与空间索引知识包清单"),
    ("content/packs/algorithms.geometry/live-feed.json", "json", "计算几何与空间索引实时更新清单"),
    ("content/packs/algorithms.geometry/content/topics.json", "json", "计算几何与空间索引知识节点"),
    ("content/packs/algorithms.geometry/content/edges.json", "json", "计算几何与空间索引关系边"),
    ("content/packs/algorithms.geometry/content/terms.json", "json", "计算几何与空间索引术语"),
    ("content/packs/algorithms.geometry/content/examples.json", "json", "计算几何与空间索引双语示例"),
    ("content/packs/algorithms.geometry/content/paths.json", "json", "计算几何与空间索引学习路径"),
    ("content/packs/algorithms.geometry/LICENSE", "text", "计算几何与空间索引许可声明"),
    ("content/packs/python.internals/manifest.json", "json", "Python 运行时与元编程知识包清单"),
    ("content/packs/python.internals/live-feed.json", "json", "Python 运行时与元编程实时更新清单"),
    ("content/packs/python.internals/content/topics.json", "json", "Python 运行时与元编程知识节点"),
    ("content/packs/python.internals/content/edges.json", "json", "Python 运行时与元编程关系边"),
    ("content/packs/python.internals/content/terms.json", "json", "Python 运行时与元编程术语"),
    ("content/packs/python.internals/content/examples.json", "json", "Python 运行时与元编程双语示例"),
    ("content/packs/python.internals/content/paths.json", "json", "Python 运行时与元编程学习路径"),
    ("content/packs/python.internals/LICENSE", "text", "Python 运行时与元编程许可声明"),
    ("content/packs/concurrency.lockfree/manifest.json", "json", "无锁并发与原子操作知识包清单"),
    ("content/packs/concurrency.lockfree/live-feed.json", "json", "无锁并发与原子操作实时更新清单"),
    ("content/packs/concurrency.lockfree/content/topics.json", "json", "无锁并发与原子操作知识节点"),
    ("content/packs/concurrency.lockfree/content/edges.json", "json", "无锁并发与原子操作关系边"),
    ("content/packs/concurrency.lockfree/content/terms.json", "json", "无锁并发与原子操作术语"),
    ("content/packs/concurrency.lockfree/content/examples.json", "json", "无锁并发与原子操作双语示例"),
    ("content/packs/concurrency.lockfree/content/paths.json", "json", "无锁并发与原子操作学习路径"),
    ("content/packs/concurrency.lockfree/LICENSE", "text", "无锁并发与原子操作许可声明"),
    ("content/packs/cloud.serverless-edge/manifest.json", "json", "无服务器计算与边缘函数知识包清单"),
    ("content/packs/cloud.serverless-edge/live-feed.json", "json", "无服务器计算与边缘函数实时更新清单"),
    ("content/packs/cloud.serverless-edge/content/topics.json", "json", "无服务器计算与边缘函数知识节点"),
    ("content/packs/cloud.serverless-edge/content/edges.json", "json", "无服务器计算与边缘函数关系边"),
    ("content/packs/cloud.serverless-edge/content/terms.json", "json", "无服务器计算与边缘函数术语"),
    ("content/packs/cloud.serverless-edge/content/examples.json", "json", "无服务器计算与边缘函数双语示例"),
    ("content/packs/cloud.serverless-edge/content/paths.json", "json", "无服务器计算与边缘函数学习路径"),
    ("content/packs/cloud.serverless-edge/LICENSE", "text", "无服务器计算与边缘函数许可声明"),
    ("content/packs/testing.property-fuzz/manifest.json", "json", "属性测试与模糊测试知识包清单"),
    ("content/packs/testing.property-fuzz/live-feed.json", "json", "属性测试与模糊测试实时更新清单"),
    ("content/packs/testing.property-fuzz/content/topics.json", "json", "属性测试与模糊测试知识节点"),
    ("content/packs/testing.property-fuzz/content/edges.json", "json", "属性测试与模糊测试关系边"),
    ("content/packs/testing.property-fuzz/content/terms.json", "json", "属性测试与模糊测试术语"),
    ("content/packs/testing.property-fuzz/content/examples.json", "json", "属性测试与模糊测试双语示例"),
    ("content/packs/testing.property-fuzz/content/paths.json", "json", "属性测试与模糊测试学习路径"),
    ("content/packs/testing.property-fuzz/LICENSE", "text", "属性测试与模糊测试许可声明"),
    ("content/packs/networking.loadbalance/manifest.json", "json", "负载均衡与流量调度知识包清单"),
    ("content/packs/networking.loadbalance/live-feed.json", "json", "负载均衡与流量调度实时更新清单"),
    ("content/packs/networking.loadbalance/content/topics.json", "json", "负载均衡与流量调度知识节点"),
    ("content/packs/networking.loadbalance/content/edges.json", "json", "负载均衡与流量调度关系边"),
    ("content/packs/networking.loadbalance/content/terms.json", "json", "负载均衡与流量调度术语"),
    ("content/packs/networking.loadbalance/content/examples.json", "json", "负载均衡与流量调度双语示例"),
    ("content/packs/networking.loadbalance/content/paths.json", "json", "负载均衡与流量调度学习路径"),
    ("content/packs/networking.loadbalance/LICENSE", "text", "负载均衡与流量调度许可声明"),
    ("content/packs/ai.rag-evaluation/manifest.json", "json", "RAG 检索与评测体系知识包清单"),
    ("content/packs/ai.rag-evaluation/live-feed.json", "json", "RAG 检索与评测体系实时更新清单"),
    ("content/packs/ai.rag-evaluation/content/topics.json", "json", "RAG 检索与评测体系知识节点"),
    ("content/packs/ai.rag-evaluation/content/edges.json", "json", "RAG 检索与评测体系关系边"),
    ("content/packs/ai.rag-evaluation/content/terms.json", "json", "RAG 检索与评测体系术语"),
    ("content/packs/ai.rag-evaluation/content/examples.json", "json", "RAG 检索与评测体系双语示例"),
    ("content/packs/ai.rag-evaluation/content/paths.json", "json", "RAG 检索与评测体系学习路径"),
    ("content/packs/ai.rag-evaluation/LICENSE", "text", "RAG 检索与评测体系许可声明"),
    ("content/packs/kotlin.coroutines-flow/manifest.json", "json", "Kotlin 协程与 Flow 并发知识包清单"),
    ("content/packs/kotlin.coroutines-flow/live-feed.json", "json", "Kotlin 协程与 Flow 并发实时更新清单"),
    ("content/packs/kotlin.coroutines-flow/content/topics.json", "json", "Kotlin 协程与 Flow 并发知识节点"),
    ("content/packs/kotlin.coroutines-flow/content/edges.json", "json", "Kotlin 协程与 Flow 并发关系边"),
    ("content/packs/kotlin.coroutines-flow/content/terms.json", "json", "Kotlin 协程与 Flow 并发术语"),
    ("content/packs/kotlin.coroutines-flow/content/examples.json", "json", "Kotlin 协程与 Flow 并发双语示例"),
    ("content/packs/kotlin.coroutines-flow/content/paths.json", "json", "Kotlin 协程与 Flow 并发学习路径"),
    ("content/packs/kotlin.coroutines-flow/LICENSE", "text", "Kotlin 协程与 Flow 并发许可声明"),
    ("content/packs/databases.sharding-rep/manifest.json", "json", "数据库分片与主从复制知识包清单"),
    ("content/packs/databases.sharding-rep/live-feed.json", "json", "数据库分片与主从复制实时更新清单"),
    ("content/packs/databases.sharding-rep/content/topics.json", "json", "数据库分片与主从复制知识节点"),
    ("content/packs/databases.sharding-rep/content/edges.json", "json", "数据库分片与主从复制关系边"),
    ("content/packs/databases.sharding-rep/content/terms.json", "json", "数据库分片与主从复制术语"),
    ("content/packs/databases.sharding-rep/content/examples.json", "json", "数据库分片与主从复制双语示例"),
    ("content/packs/databases.sharding-rep/content/paths.json", "json", "数据库分片与主从复制学习路径"),
    ("content/packs/databases.sharding-rep/LICENSE", "text", "数据库分片与主从复制许可声明"),
    ("content/packs/android.compose-anim/manifest.json", "json", "Compose 动画与手势交互知识包清单"),
    ("content/packs/android.compose-anim/live-feed.json", "json", "Compose 动画与手势交互实时更新清单"),
    ("content/packs/android.compose-anim/content/topics.json", "json", "Compose 动画与手势交互知识节点"),
    ("content/packs/android.compose-anim/content/edges.json", "json", "Compose 动画与手势交互关系边"),
    ("content/packs/android.compose-anim/content/terms.json", "json", "Compose 动画与手势交互术语"),
    ("content/packs/android.compose-anim/content/examples.json", "json", "Compose 动画与手势交互双语示例"),
    ("content/packs/android.compose-anim/content/paths.json", "json", "Compose 动画与手势交互学习路径"),
    ("content/packs/android.compose-anim/LICENSE", "text", "Compose 动画与手势交互许可声明"),
    ("content/packs/security.zero-trust/manifest.json", "json", "零信任架构与微隔离知识包清单"),
    ("content/packs/security.zero-trust/live-feed.json", "json", "零信任架构与微隔离实时更新清单"),
    ("content/packs/security.zero-trust/content/topics.json", "json", "零信任架构与微隔离知识节点"),
    ("content/packs/security.zero-trust/content/edges.json", "json", "零信任架构与微隔离关系边"),
    ("content/packs/security.zero-trust/content/terms.json", "json", "零信任架构与微隔离术语"),
    ("content/packs/security.zero-trust/content/examples.json", "json", "零信任架构与微隔离双语示例"),
    ("content/packs/security.zero-trust/content/paths.json", "json", "零信任架构与微隔离学习路径"),
    ("content/packs/security.zero-trust/LICENSE", "text", "零信任架构与微隔离许可声明"),
    ("content/packs/databases.nosql-graph/manifest.json", "json", "NoSQL 与图数据库建模知识包清单"),
    ("content/packs/databases.nosql-graph/live-feed.json", "json", "NoSQL 与图数据库建模实时更新清单"),
    ("content/packs/databases.nosql-graph/content/topics.json", "json", "NoSQL 与图数据库建模知识节点"),
    ("content/packs/databases.nosql-graph/content/edges.json", "json", "NoSQL 与图数据库建模关系边"),
    ("content/packs/databases.nosql-graph/content/terms.json", "json", "NoSQL 与图数据库建模术语"),
    ("content/packs/databases.nosql-graph/content/examples.json", "json", "NoSQL 与图数据库建模双语示例"),
    ("content/packs/databases.nosql-graph/content/paths.json", "json", "NoSQL 与图数据库建模学习路径"),
    ("content/packs/databases.nosql-graph/LICENSE", "text", "NoSQL 与图数据库建模许可声明"),
    ("content/packs/ai.llm-serving/manifest.json", "json", "大模型推理服务与调度知识包清单"),
    ("content/packs/ai.llm-serving/live-feed.json", "json", "大模型推理服务与调度实时更新清单"),
    ("content/packs/ai.llm-serving/content/topics.json", "json", "大模型推理服务与调度知识节点"),
    ("content/packs/ai.llm-serving/content/edges.json", "json", "大模型推理服务与调度关系边"),
    ("content/packs/ai.llm-serving/content/terms.json", "json", "大模型推理服务与调度术语"),
    ("content/packs/ai.llm-serving/content/examples.json", "json", "大模型推理服务与调度双语示例"),
    ("content/packs/ai.llm-serving/content/paths.json", "json", "大模型推理服务与调度学习路径"),
    ("content/packs/ai.llm-serving/LICENSE", "text", "大模型推理服务与调度许可声明"),
    ("content/packs/testing.contract-e2e/manifest.json", "json", "契约测试与 E2E 稳定性知识包清单"),
    ("content/packs/testing.contract-e2e/live-feed.json", "json", "契约测试与 E2E 稳定性实时更新清单"),
    ("content/packs/testing.contract-e2e/content/topics.json", "json", "契约测试与 E2E 稳定性知识节点"),
    ("content/packs/testing.contract-e2e/content/edges.json", "json", "契约测试与 E2E 稳定性关系边"),
    ("content/packs/testing.contract-e2e/content/terms.json", "json", "契约测试与 E2E 稳定性术语"),
    ("content/packs/testing.contract-e2e/content/examples.json", "json", "契约测试与 E2E 稳定性双语示例"),
    ("content/packs/testing.contract-e2e/content/paths.json", "json", "契约测试与 E2E 稳定性学习路径"),
    ("content/packs/testing.contract-e2e/LICENSE", "text", "契约测试与 E2E 稳定性许可声明"),
    ("content/packs/databases.query-opt/manifest.json", "json", "SQL 查询优化器与执行计划知识包清单"),
    ("content/packs/databases.query-opt/live-feed.json", "json", "SQL 查询优化器与执行计划实时更新清单"),
    ("content/packs/databases.query-opt/content/topics.json", "json", "SQL 查询优化器与执行计划知识节点"),
    ("content/packs/databases.query-opt/content/edges.json", "json", "SQL 查询优化器与执行计划关系边"),
    ("content/packs/databases.query-opt/content/terms.json", "json", "SQL 查询优化器与执行计划术语"),
    ("content/packs/databases.query-opt/content/examples.json", "json", "SQL 查询优化器与执行计划双语示例"),
    ("content/packs/databases.query-opt/content/paths.json", "json", "SQL 查询优化器与执行计划学习路径"),
    ("content/packs/databases.query-opt/LICENSE", "text", "SQL 查询优化器与执行计划许可声明"),
    ("content/packs/linux.ebpf-proc/manifest.json", "json", "Linux 进程资源隔离与观测知识包清单"),
    ("content/packs/linux.ebpf-proc/live-feed.json", "json", "Linux 进程资源隔离与观测实时更新清单"),
    ("content/packs/linux.ebpf-proc/content/topics.json", "json", "Linux 进程资源隔离与观测知识节点"),
    ("content/packs/linux.ebpf-proc/content/edges.json", "json", "Linux 进程资源隔离与观测关系边"),
    ("content/packs/linux.ebpf-proc/content/terms.json", "json", "Linux 进程资源隔离与观测术语"),
    ("content/packs/linux.ebpf-proc/content/examples.json", "json", "Linux 进程资源隔离与观测双语示例"),
    ("content/packs/linux.ebpf-proc/content/paths.json", "json", "Linux 进程资源隔离与观测学习路径"),
    ("content/packs/linux.ebpf-proc/LICENSE", "text", "Linux 进程资源隔离与观测许可声明"),
    ("content/packs/architecture.resilience/manifest.json", "json", "高可用容错与韧性架构知识包清单"),
    ("content/packs/architecture.resilience/live-feed.json", "json", "高可用容错与韧性架构实时更新清单"),
    ("content/packs/architecture.resilience/content/topics.json", "json", "高可用容错与韧性架构知识节点"),
    ("content/packs/architecture.resilience/content/edges.json", "json", "高可用容错与韧性架构关系边"),
    ("content/packs/architecture.resilience/content/terms.json", "json", "高可用容错与韧性架构术语"),
    ("content/packs/architecture.resilience/content/examples.json", "json", "高可用容错与韧性架构双语示例"),
    ("content/packs/architecture.resilience/content/paths.json", "json", "高可用容错与韧性架构学习路径"),
    ("content/packs/architecture.resilience/LICENSE", "text", "高可用容错与韧性架构许可声明"),
    ("content/packs/data.streaming-kafka/manifest.json", "json", "实时流计算与 Kafka 核心知识包清单"),
    ("content/packs/data.streaming-kafka/live-feed.json", "json", "实时流计算与 Kafka 核心实时更新清单"),
    ("content/packs/data.streaming-kafka/content/topics.json", "json", "实时流计算与 Kafka 核心知识节点"),
    ("content/packs/data.streaming-kafka/content/edges.json", "json", "实时流计算与 Kafka 核心关系边"),
    ("content/packs/data.streaming-kafka/content/terms.json", "json", "实时流计算与 Kafka 核心术语"),
    ("content/packs/data.streaming-kafka/content/examples.json", "json", "实时流计算与 Kafka 核心双语示例"),
    ("content/packs/data.streaming-kafka/content/paths.json", "json", "实时流计算与 Kafka 核心学习路径"),
    ("content/packs/data.streaming-kafka/LICENSE", "text", "实时流计算与 Kafka 核心许可声明"),
    ("content/packs/android.modular-di/manifest.json", "json", "Android 模块化与依赖注入知识包清单"),
    ("content/packs/android.modular-di/live-feed.json", "json", "Android 模块化与依赖注入实时更新清单"),
    ("content/packs/android.modular-di/content/topics.json", "json", "Android 模块化与依赖注入知识节点"),
    ("content/packs/android.modular-di/content/edges.json", "json", "Android 模块化与依赖注入关系边"),
    ("content/packs/android.modular-di/content/terms.json", "json", "Android 模块化与依赖注入术语"),
    ("content/packs/android.modular-di/content/examples.json", "json", "Android 模块化与依赖注入双语示例"),
    ("content/packs/android.modular-di/content/paths.json", "json", "Android 模块化与依赖注入学习路径"),
    ("content/packs/android.modular-di/LICENSE", "text", "Android 模块化与依赖注入许可声明"),
    ("content/packs/algorithms.backtracking/manifest.json", "json", "回溯搜索、剪枝与约束求解知识包清单"),
    ("content/packs/algorithms.backtracking/live-feed.json", "json", "回溯搜索、剪枝与约束求解实时更新清单"),
    ("content/packs/algorithms.backtracking/content/topics.json", "json", "回溯搜索、剪枝与约束求解知识节点"),
    ("content/packs/algorithms.backtracking/content/edges.json", "json", "回溯搜索、剪枝与约束求解关系边"),
    ("content/packs/algorithms.backtracking/content/terms.json", "json", "回溯搜索、剪枝与约束求解术语"),
    ("content/packs/algorithms.backtracking/content/examples.json", "json", "回溯搜索、剪枝与约束求解双语示例"),
    ("content/packs/algorithms.backtracking/content/paths.json", "json", "回溯搜索、剪枝与约束求解学习路径"),
    ("content/packs/algorithms.backtracking/LICENSE", "text", "回溯搜索、剪枝与约束求解许可声明"),
    ("content/packs/security.owasp-top10/manifest.json", "json", "OWASP Top 10 安全防御知识包清单"),
    ("content/packs/security.owasp-top10/live-feed.json", "json", "OWASP Top 10 安全防御实时更新清单"),
    ("content/packs/security.owasp-top10/content/topics.json", "json", "OWASP Top 10 安全防御知识节点"),
    ("content/packs/security.owasp-top10/content/edges.json", "json", "OWASP Top 10 安全防御关系边"),
    ("content/packs/security.owasp-top10/content/terms.json", "json", "OWASP Top 10 安全防御术语"),
    ("content/packs/security.owasp-top10/content/examples.json", "json", "OWASP Top 10 安全防御双语示例"),
    ("content/packs/security.owasp-top10/content/paths.json", "json", "OWASP Top 10 安全防御学习路径"),
    ("content/packs/security.owasp-top10/LICENSE", "text", "OWASP Top 10 安全防御许可声明"),
    ("content/packs/ai.prompt-engineering/manifest.json", "json", "提示词工程与结构化护栏知识包清单"),
    ("content/packs/ai.prompt-engineering/live-feed.json", "json", "提示词工程与结构化护栏实时更新清单"),
    ("content/packs/ai.prompt-engineering/content/topics.json", "json", "提示词工程与结构化护栏知识节点"),
    ("content/packs/ai.prompt-engineering/content/edges.json", "json", "提示词工程与结构化护栏关系边"),
    ("content/packs/ai.prompt-engineering/content/terms.json", "json", "提示词工程与结构化护栏术语"),
    ("content/packs/ai.prompt-engineering/content/examples.json", "json", "提示词工程与结构化护栏双语示例"),
    ("content/packs/ai.prompt-engineering/content/paths.json", "json", "提示词工程与结构化护栏学习路径"),
    ("content/packs/ai.prompt-engineering/LICENSE", "text", "提示词工程与结构化护栏许可声明"),
    ("content/packs/systems.consensus-paxos/manifest.json", "json", "分布式共识进阶 Raft 与 Paxos知识包清单"),
    ("content/packs/systems.consensus-paxos/live-feed.json", "json", "分布式共识进阶 Raft 与 Paxos实时更新清单"),
    ("content/packs/systems.consensus-paxos/content/topics.json", "json", "分布式共识进阶 Raft 与 Paxos知识节点"),
    ("content/packs/systems.consensus-paxos/content/edges.json", "json", "分布式共识进阶 Raft 与 Paxos关系边"),
    ("content/packs/systems.consensus-paxos/content/terms.json", "json", "分布式共识进阶 Raft 与 Paxos术语"),
    ("content/packs/systems.consensus-paxos/content/examples.json", "json", "分布式共识进阶 Raft 与 Paxos双语示例"),
    ("content/packs/systems.consensus-paxos/content/paths.json", "json", "分布式共识进阶 Raft 与 Paxos学习路径"),
    ("content/packs/systems.consensus-paxos/LICENSE", "text", "分布式共识进阶 Raft 与 Paxos许可声明"),
    ("design/android/PackDownloadProgressCard.kt", "kotlin", "Android 知识包下载进度与 SHA-256 校验卡片"),
    ("design/android/TopicDependencyGraphValidator.kt", "kotlin", "Android 知识图谱拓扑排序与环路检测校验器"),
    ("design/android/TerminalOutputHighlighter.kt", "kotlin", "Android 离线终端输出高亮与源行号提取器"),
    ("design/android/GraphValidatorAndHighlighterTest.kt", "kotlin", "Android 图谱校验与终端高亮单元测试"),
    ("content/packs/databases.transactions-mvcc/LICENSE", "text", "数据库事务与 MVCC 隔离知识包许可证"),
    ("content/packs/databases.transactions-mvcc/manifest.json", "json", "数据库事务与 MVCC 隔离知识包清单"),
    ("content/packs/databases.transactions-mvcc/content/topics.json", "json", "数据库事务与 MVCC 隔离知识包主题"),
    ("content/packs/databases.transactions-mvcc/content/edges.json", "json", "数据库事务与 MVCC 隔离知识包依赖边"),
    ("content/packs/databases.transactions-mvcc/content/terms.json", "json", "数据库事务与 MVCC 隔离知识包术语"),
    ("content/packs/databases.transactions-mvcc/content/examples.json", "json", "数据库事务与 MVCC 隔离知识包示例"),
    ("content/packs/databases.transactions-mvcc/content/paths.json", "json", "数据库事务与 MVCC 隔离知识包学习路径"),
    ("content/packs/databases.transactions-mvcc/live-feed.json", "json", "数据库事务与 MVCC 隔离知识包实时更新流清单"),
    ("content/packs/networking.http3-quic/LICENSE", "text", "HTTP/3 与 QUIC 传输协议知识包许可证"),
    ("content/packs/networking.http3-quic/manifest.json", "json", "HTTP/3 与 QUIC 传输协议知识包清单"),
    ("content/packs/networking.http3-quic/content/topics.json", "json", "HTTP/3 与 QUIC 传输协议知识包主题"),
    ("content/packs/networking.http3-quic/content/edges.json", "json", "HTTP/3 与 QUIC 传输协议知识包依赖边"),
    ("content/packs/networking.http3-quic/content/terms.json", "json", "HTTP/3 与 QUIC 传输协议知识包术语"),
    ("content/packs/networking.http3-quic/content/examples.json", "json", "HTTP/3 与 QUIC 传输协议知识包示例"),
    ("content/packs/networking.http3-quic/content/paths.json", "json", "HTTP/3 与 QUIC 传输协议知识包学习路径"),
    ("content/packs/networking.http3-quic/live-feed.json", "json", "HTTP/3 与 QUIC 传输协议知识包实时更新流清单"),
    ("content/packs/algorithms.greedy-intervals/LICENSE", "text", "贪心算法与区间调度知识包许可证"),
    ("content/packs/algorithms.greedy-intervals/manifest.json", "json", "贪心算法与区间调度知识包清单"),
    ("content/packs/algorithms.greedy-intervals/content/topics.json", "json", "贪心算法与区间调度知识包主题"),
    ("content/packs/algorithms.greedy-intervals/content/edges.json", "json", "贪心算法与区间调度知识包依赖边"),
    ("content/packs/algorithms.greedy-intervals/content/terms.json", "json", "贪心算法与区间调度知识包术语"),
    ("content/packs/algorithms.greedy-intervals/content/examples.json", "json", "贪心算法与区间调度知识包示例"),
    ("content/packs/algorithms.greedy-intervals/content/paths.json", "json", "贪心算法与区间调度知识包学习路径"),
    ("content/packs/algorithms.greedy-intervals/live-feed.json", "json", "贪心算法与区间调度知识包实时更新流清单"),
    ("design/android/PackCatalogFilterChipBar.kt", "kotlin", "Android 知识包目录多维筛选标签栏"),
    ("design/android/OfflineStudyStreakCalculator.kt", "kotlin", "Android 离线学习连续打卡与冻结日计算器"),
    ("design/android/TopicQuizScoreSummaryCard.kt", "kotlin", "Android 测验得分汇总与薄弱项复习卡片"),
    ("design/android/StudyStreakAndFilterTest.kt", "kotlin", "Android 连续打卡与冻结日单元测试"),
    ("content/packs/compilers.ssa-codegen/LICENSE", "text", "编译器 SSA 与指令生成知识包许可证"),
    ("content/packs/compilers.ssa-codegen/manifest.json", "json", "编译器 SSA 与指令生成知识包清单"),
    ("content/packs/compilers.ssa-codegen/content/topics.json", "json", "编译器 SSA 与指令生成知识包主题"),
    ("content/packs/compilers.ssa-codegen/content/edges.json", "json", "编译器 SSA 与指令生成知识包依赖边"),
    ("content/packs/compilers.ssa-codegen/content/terms.json", "json", "编译器 SSA 与指令生成知识包术语"),
    ("content/packs/compilers.ssa-codegen/content/examples.json", "json", "编译器 SSA 与指令生成知识包示例"),
    ("content/packs/compilers.ssa-codegen/content/paths.json", "json", "编译器 SSA 与指令生成知识包学习路径"),
    ("content/packs/compilers.ssa-codegen/live-feed.json", "json", "编译器 SSA 与指令生成知识包实时更新流清单"),
    ("content/packs/storage.lsm-btree/LICENSE", "text", "存储引擎 B+ 树与 LSM-Tree 知识包许可证"),
    ("content/packs/storage.lsm-btree/manifest.json", "json", "存储引擎 B+ 树与 LSM-Tree 知识包清单"),
    ("content/packs/storage.lsm-btree/content/topics.json", "json", "存储引擎 B+ 树与 LSM-Tree 知识包主题"),
    ("content/packs/storage.lsm-btree/content/edges.json", "json", "存储引擎 B+ 树与 LSM-Tree 知识包依赖边"),
    ("content/packs/storage.lsm-btree/content/terms.json", "json", "存储引擎 B+ 树与 LSM-Tree 知识包术语"),
    ("content/packs/storage.lsm-btree/content/examples.json", "json", "存储引擎 B+ 树与 LSM-Tree 知识包示例"),
    ("content/packs/storage.lsm-btree/content/paths.json", "json", "存储引擎 B+ 树与 LSM-Tree 知识包学习路径"),
    ("content/packs/storage.lsm-btree/live-feed.json", "json", "存储引擎 B+ 树与 LSM-Tree 知识包实时更新流清单"),
    ("content/packs/ai.vector-search/LICENSE", "text", "向量检索与 HNSW 近似搜索知识包许可证"),
    ("content/packs/ai.vector-search/manifest.json", "json", "向量检索与 HNSW 近似搜索知识包清单"),
    ("content/packs/ai.vector-search/content/topics.json", "json", "向量检索与 HNSW 近似搜索知识包主题"),
    ("content/packs/ai.vector-search/content/edges.json", "json", "向量检索与 HNSW 近似搜索知识包依赖边"),
    ("content/packs/ai.vector-search/content/terms.json", "json", "向量检索与 HNSW 近似搜索知识包术语"),
    ("content/packs/ai.vector-search/content/examples.json", "json", "向量检索与 HNSW 近似搜索知识包示例"),
    ("content/packs/ai.vector-search/content/paths.json", "json", "向量检索与 HNSW 近似搜索知识包学习路径"),
    ("content/packs/ai.vector-search/live-feed.json", "json", "向量检索与 HNSW 近似搜索知识包实时更新流清单"),
    ("design/android/AiTutorContextBuilder.kt", "kotlin", "Android AI 导师上下文预算裁剪构建器"),
    ("design/android/PackIntegrityVerifier.kt", "kotlin", "Android 知识包 SHA-256 完整性校验器"),
    ("design/android/KnowledgeCloudToolbarOverlay.kt", "kotlin", "Android 知识云图悬浮缩放控制栏"),
    ("design/android/TutorContextAndIntegrityTest.kt", "kotlin", "Android AI 上下文与包校验单元测试"),
    ("content/packs/security.cryptography-tls/LICENSE", "text", "密码学与 TLS 1.3 握手知识包许可证"),
    ("content/packs/security.cryptography-tls/manifest.json", "json", "密码学与 TLS 1.3 握手知识包清单"),
    ("content/packs/security.cryptography-tls/content/topics.json", "json", "密码学与 TLS 1.3 握手知识包主题"),
    ("content/packs/security.cryptography-tls/content/edges.json", "json", "密码学与 TLS 1.3 握手知识包依赖边"),
    ("content/packs/security.cryptography-tls/content/terms.json", "json", "密码学与 TLS 1.3 握手知识包术语"),
    ("content/packs/security.cryptography-tls/content/examples.json", "json", "密码学与 TLS 1.3 握手知识包示例"),
    ("content/packs/security.cryptography-tls/content/paths.json", "json", "密码学与 TLS 1.3 握手知识包学习路径"),
    ("content/packs/security.cryptography-tls/live-feed.json", "json", "密码学与 TLS 1.3 握手知识包实时更新流清单"),
    ("content/packs/systems.memory-allocators/LICENSE", "text", "内存分配器与虚存管理知识包许可证"),
    ("content/packs/systems.memory-allocators/manifest.json", "json", "内存分配器与虚存管理知识包清单"),
    ("content/packs/systems.memory-allocators/content/topics.json", "json", "内存分配器与虚存管理知识包主题"),
    ("content/packs/systems.memory-allocators/content/edges.json", "json", "内存分配器与虚存管理知识包依赖边"),
    ("content/packs/systems.memory-allocators/content/terms.json", "json", "内存分配器与虚存管理知识包术语"),
    ("content/packs/systems.memory-allocators/content/examples.json", "json", "内存分配器与虚存管理知识包示例"),
    ("content/packs/systems.memory-allocators/content/paths.json", "json", "内存分配器与虚存管理知识包学习路径"),
    ("content/packs/systems.memory-allocators/live-feed.json", "json", "内存分配器与虚存管理知识包实时更新流清单"),
    ("content/packs/algorithms.unionfind-mst/LICENSE", "text", "并查集与最小生成树知识包许可证"),
    ("content/packs/algorithms.unionfind-mst/manifest.json", "json", "并查集与最小生成树知识包清单"),
    ("content/packs/algorithms.unionfind-mst/content/topics.json", "json", "并查集与最小生成树知识包主题"),
    ("content/packs/algorithms.unionfind-mst/content/edges.json", "json", "并查集与最小生成树知识包依赖边"),
    ("content/packs/algorithms.unionfind-mst/content/terms.json", "json", "并查集与最小生成树知识包术语"),
    ("content/packs/algorithms.unionfind-mst/content/examples.json", "json", "并查集与最小生成树知识包示例"),
    ("content/packs/algorithms.unionfind-mst/content/paths.json", "json", "并查集与最小生成树知识包学习路径"),
    ("content/packs/algorithms.unionfind-mst/live-feed.json", "json", "并查集与最小生成树知识包实时更新流清单"),
    ("design/android/PackSearchRanker.kt", "kotlin", "Android 离线知识包多信号搜索排序器"),
    ("design/android/TerminalInputCommandParser.kt", "kotlin", "Android 离线终端命令解析与联网拦截器"),
    ("design/android/TopicObjectiveChecklistCard.kt", "kotlin", "Android 节点学习目标勾选清单卡片"),
    ("design/android/RankerAndTerminalParserTest.kt", "kotlin", "Android 搜索排序与终端解析单元测试"),
    ("content/packs/distributed.raft-consensus/LICENSE", "text", "Raft 共识与状态机复制知识包许可证"),
    ("content/packs/distributed.raft-consensus/manifest.json", "json", "Raft 共识与状态机复制知识包清单"),
    ("content/packs/distributed.raft-consensus/content/topics.json", "json", "Raft 共识与状态机复制知识包主题"),
    ("content/packs/distributed.raft-consensus/content/edges.json", "json", "Raft 共识与状态机复制知识包依赖边"),
    ("content/packs/distributed.raft-consensus/content/terms.json", "json", "Raft 共识与状态机复制知识包术语"),
    ("content/packs/distributed.raft-consensus/content/examples.json", "json", "Raft 共识与状态机复制知识包示例"),
    ("content/packs/distributed.raft-consensus/content/paths.json", "json", "Raft 共识与状态机复制知识包学习路径"),
    ("content/packs/distributed.raft-consensus/live-feed.json", "json", "Raft 共识与状态机复制知识包实时更新流清单"),
    ("content/packs/networking.dns-cdn/LICENSE", "text", "DNS 解析与 CDN 边缘路由知识包许可证"),
    ("content/packs/networking.dns-cdn/manifest.json", "json", "DNS 解析与 CDN 边缘路由知识包清单"),
    ("content/packs/networking.dns-cdn/content/topics.json", "json", "DNS 解析与 CDN 边缘路由知识包主题"),
    ("content/packs/networking.dns-cdn/content/edges.json", "json", "DNS 解析与 CDN 边缘路由知识包依赖边"),
    ("content/packs/networking.dns-cdn/content/terms.json", "json", "DNS 解析与 CDN 边缘路由知识包术语"),
    ("content/packs/networking.dns-cdn/content/examples.json", "json", "DNS 解析与 CDN 边缘路由知识包示例"),
    ("content/packs/networking.dns-cdn/content/paths.json", "json", "DNS 解析与 CDN 边缘路由知识包学习路径"),
    ("content/packs/networking.dns-cdn/live-feed.json", "json", "DNS 解析与 CDN 边缘路由知识包实时更新流清单"),
    ("content/packs/algorithms.sliding-window/LICENSE", "text", "滑动窗口与双指针技巧知识包许可证"),
    ("content/packs/algorithms.sliding-window/manifest.json", "json", "滑动窗口与双指针技巧知识包清单"),
    ("content/packs/algorithms.sliding-window/content/topics.json", "json", "滑动窗口与双指针技巧知识包主题"),
    ("content/packs/algorithms.sliding-window/content/edges.json", "json", "滑动窗口与双指针技巧知识包依赖边"),
    ("content/packs/algorithms.sliding-window/content/terms.json", "json", "滑动窗口与双指针技巧知识包术语"),
    ("content/packs/algorithms.sliding-window/content/examples.json", "json", "滑动窗口与双指针技巧知识包示例"),
    ("content/packs/algorithms.sliding-window/content/paths.json", "json", "滑动窗口与双指针技巧知识包学习路径"),
    ("content/packs/algorithms.sliding-window/live-feed.json", "json", "滑动窗口与双指针技巧知识包实时更新流清单"),
    ("design/android/PackMirrorFailoverSelector.kt", "kotlin", "Android 知识包镜像源延迟排序与故障切换选择器"),
    ("design/android/DictionaryFuzzyMatcher.kt", "kotlin", "Android 双语术语词典模糊容错匹配器"),
    ("design/android/InkyStudyTipBanner.kt", "kotlin", "Android 墨迹 Inky 学习提示横幅组件"),
    ("design/android/MirrorAndDictionaryTest.kt", "kotlin", "Android 镜像切换与词典模糊匹配单元测试"),
    ("content/packs/concurrency.actors-csp/LICENSE", "text", "Actor 模型与 CSP 并发通信知识包许可证"),
    ("content/packs/concurrency.actors-csp/manifest.json", "json", "Actor 模型与 CSP 并发通信知识包清单"),
    ("content/packs/concurrency.actors-csp/content/topics.json", "json", "Actor 模型与 CSP 并发通信知识包主题"),
    ("content/packs/concurrency.actors-csp/content/edges.json", "json", "Actor 模型与 CSP 并发通信知识包依赖边"),
    ("content/packs/concurrency.actors-csp/content/terms.json", "json", "Actor 模型与 CSP 并发通信知识包术语"),
    ("content/packs/concurrency.actors-csp/content/examples.json", "json", "Actor 模型与 CSP 并发通信知识包示例"),
    ("content/packs/concurrency.actors-csp/content/paths.json", "json", "Actor 模型与 CSP 并发通信知识包学习路径"),
    ("content/packs/concurrency.actors-csp/live-feed.json", "json", "Actor 模型与 CSP 并发通信知识包实时更新流清单"),
    ("content/packs/cloud.service-mesh/LICENSE", "text", "服务网格与流量治理知识包许可证"),
    ("content/packs/cloud.service-mesh/manifest.json", "json", "服务网格与流量治理知识包清单"),
    ("content/packs/cloud.service-mesh/content/topics.json", "json", "服务网格与流量治理知识包主题"),
    ("content/packs/cloud.service-mesh/content/edges.json", "json", "服务网格与流量治理知识包依赖边"),
    ("content/packs/cloud.service-mesh/content/terms.json", "json", "服务网格与流量治理知识包术语"),
    ("content/packs/cloud.service-mesh/content/examples.json", "json", "服务网格与流量治理知识包示例"),
    ("content/packs/cloud.service-mesh/content/paths.json", "json", "服务网格与流量治理知识包学习路径"),
    ("content/packs/cloud.service-mesh/live-feed.json", "json", "服务网格与流量治理知识包实时更新流清单"),
    ("content/packs/algorithms.monotonic-stack/LICENSE", "text", "单调栈与单调队列知识包许可证"),
    ("content/packs/algorithms.monotonic-stack/manifest.json", "json", "单调栈与单调队列知识包清单"),
    ("content/packs/algorithms.monotonic-stack/content/topics.json", "json", "单调栈与单调队列知识包主题"),
    ("content/packs/algorithms.monotonic-stack/content/edges.json", "json", "单调栈与单调队列知识包依赖边"),
    ("content/packs/algorithms.monotonic-stack/content/terms.json", "json", "单调栈与单调队列知识包术语"),
    ("content/packs/algorithms.monotonic-stack/content/examples.json", "json", "单调栈与单调队列知识包示例"),
    ("content/packs/algorithms.monotonic-stack/content/paths.json", "json", "单调栈与单调队列知识包学习路径"),
    ("content/packs/algorithms.monotonic-stack/live-feed.json", "json", "单调栈与单调队列知识包实时更新流清单"),
    ("design/android/PackUpdateDiffBanner.kt", "kotlin", "Android 知识包版本更新差异提示横幅"),
    ("design/android/SpacedRepetitionScheduler.kt", "kotlin", "Android 基于 SM-2 的间隔重复复习调度器"),
    ("design/android/CodeSnippetCopyAndShareBar.kt", "kotlin", "Android 示例代码块复制与沙盒运行操作栏"),
    ("design/android/SpacedRepetitionSchedulerTest.kt", "kotlin", "Android 间隔重复复习调度器单元测试"),
    ("content/packs/systems.virtualization-containers/LICENSE", "text", "虚拟化与容器隔离原理知识包许可证"),
    ("content/packs/systems.virtualization-containers/manifest.json", "json", "虚拟化与容器隔离原理知识包清单"),
    ("content/packs/systems.virtualization-containers/content/topics.json", "json", "虚拟化与容器隔离原理知识包主题"),
    ("content/packs/systems.virtualization-containers/content/edges.json", "json", "虚拟化与容器隔离原理知识包依赖边"),
    ("content/packs/systems.virtualization-containers/content/terms.json", "json", "虚拟化与容器隔离原理知识包术语"),
    ("content/packs/systems.virtualization-containers/content/examples.json", "json", "虚拟化与容器隔离原理知识包示例"),
    ("content/packs/systems.virtualization-containers/content/paths.json", "json", "虚拟化与容器隔离原理知识包学习路径"),
    ("content/packs/systems.virtualization-containers/live-feed.json", "json", "虚拟化与容器隔离原理知识包实时更新流清单"),
    ("content/packs/algorithms.bitmask-dp/LICENSE", "text", "状态压缩动态规划知识包许可证"),
    ("content/packs/algorithms.bitmask-dp/manifest.json", "json", "状态压缩动态规划知识包清单"),
    ("content/packs/algorithms.bitmask-dp/content/topics.json", "json", "状态压缩动态规划知识包主题"),
    ("content/packs/algorithms.bitmask-dp/content/edges.json", "json", "状态压缩动态规划知识包依赖边"),
    ("content/packs/algorithms.bitmask-dp/content/terms.json", "json", "状态压缩动态规划知识包术语"),
    ("content/packs/algorithms.bitmask-dp/content/examples.json", "json", "状态压缩动态规划知识包示例"),
    ("content/packs/algorithms.bitmask-dp/content/paths.json", "json", "状态压缩动态规划知识包学习路径"),
    ("content/packs/algorithms.bitmask-dp/live-feed.json", "json", "状态压缩动态规划知识包实时更新流清单"),
    ("content/packs/databases.timeseries-olap/LICENSE", "text", "时序数据库与列式 OLAP 知识包许可证"),
    ("content/packs/databases.timeseries-olap/manifest.json", "json", "时序数据库与列式 OLAP 知识包清单"),
    ("content/packs/databases.timeseries-olap/content/topics.json", "json", "时序数据库与列式 OLAP 知识包主题"),
    ("content/packs/databases.timeseries-olap/content/edges.json", "json", "时序数据库与列式 OLAP 知识包依赖边"),
    ("content/packs/databases.timeseries-olap/content/terms.json", "json", "时序数据库与列式 OLAP 知识包术语"),
    ("content/packs/databases.timeseries-olap/content/examples.json", "json", "时序数据库与列式 OLAP 知识包示例"),
    ("content/packs/databases.timeseries-olap/content/paths.json", "json", "时序数据库与列式 OLAP 知识包学习路径"),
    ("content/packs/databases.timeseries-olap/live-feed.json", "json", "时序数据库与列式 OLAP 知识包实时更新流清单"),
    ("design/android/PackStorageFootprintCard.kt", "kotlin", "Android 离线存储占用统计卡片"),
    ("design/android/TopicNoteTagExtractor.kt", "kotlin", "Android 学习笔记标签与双链引用提取器"),
    ("design/android/QuizOptionButtonGroup.kt", "kotlin", "Android 测验选择题选项按钮组"),
    ("design/android/NoteTagExtractorTest.kt", "kotlin", "Android 笔记标签与双链提取单元测试"),
    ("content/packs/networking.bgp-routing/LICENSE", "text", "BGP 路由与自治系统互联知识包许可证"),
    ("content/packs/networking.bgp-routing/manifest.json", "json", "BGP 路由与自治系统互联知识包清单"),
    ("content/packs/networking.bgp-routing/content/topics.json", "json", "BGP 路由与自治系统互联知识包主题"),
    ("content/packs/networking.bgp-routing/content/edges.json", "json", "BGP 路由与自治系统互联知识包依赖边"),
    ("content/packs/networking.bgp-routing/content/terms.json", "json", "BGP 路由与自治系统互联知识包术语"),
    ("content/packs/networking.bgp-routing/content/examples.json", "json", "BGP 路由与自治系统互联知识包示例"),
    ("content/packs/networking.bgp-routing/content/paths.json", "json", "BGP 路由与自治系统互联知识包学习路径"),
    ("content/packs/networking.bgp-routing/live-feed.json", "json", "BGP 路由与自治系统互联知识包实时更新流清单"),
    ("content/packs/algorithms.segment-fenwick/LICENSE", "text", "线段树与树状数组知识包许可证"),
    ("content/packs/algorithms.segment-fenwick/manifest.json", "json", "线段树与树状数组知识包清单"),
    ("content/packs/algorithms.segment-fenwick/content/topics.json", "json", "线段树与树状数组知识包主题"),
    ("content/packs/algorithms.segment-fenwick/content/edges.json", "json", "线段树与树状数组知识包依赖边"),
    ("content/packs/algorithms.segment-fenwick/content/terms.json", "json", "线段树与树状数组知识包术语"),
    ("content/packs/algorithms.segment-fenwick/content/examples.json", "json", "线段树与树状数组知识包示例"),
    ("content/packs/algorithms.segment-fenwick/content/paths.json", "json", "线段树与树状数组知识包学习路径"),
    ("content/packs/algorithms.segment-fenwick/live-feed.json", "json", "线段树与树状数组知识包实时更新流清单"),
    ("content/packs/ai.evals-benchmarks/LICENSE", "text", "大模型评测与基准指标知识包许可证"),
    ("content/packs/ai.evals-benchmarks/manifest.json", "json", "大模型评测与基准指标知识包清单"),
    ("content/packs/ai.evals-benchmarks/content/topics.json", "json", "大模型评测与基准指标知识包主题"),
    ("content/packs/ai.evals-benchmarks/content/edges.json", "json", "大模型评测与基准指标知识包依赖边"),
    ("content/packs/ai.evals-benchmarks/content/terms.json", "json", "大模型评测与基准指标知识包术语"),
    ("content/packs/ai.evals-benchmarks/content/examples.json", "json", "大模型评测与基准指标知识包示例"),
    ("content/packs/ai.evals-benchmarks/content/paths.json", "json", "大模型评测与基准指标知识包学习路径"),
    ("content/packs/ai.evals-benchmarks/live-feed.json", "json", "大模型评测与基准指标知识包实时更新流清单"),
    ("design/android/TopicLearningPathProgressBar.kt", "kotlin", "Android 学习路径完成度与剩余耗时进度条"),
    ("design/android/PackManifestVersionComparator.kt", "kotlin", "Android 知识包 SemVer 版本与兼容性校验器"),
    ("design/android/SandboxExecutionTimeoutGuard.kt", "kotlin", "Android 离线终端沙盒超时与输出截断保护器"),
    ("design/android/VersionComparatorAndGuardTest.kt", "kotlin", "Android 版本比较与沙盒超时保护单元测试"),
    ("content/packs/distributed.clock-consistency/LICENSE", "text", "分布式时钟与一致性模型知识包许可证"),
    ("content/packs/distributed.clock-consistency/manifest.json", "json", "分布式时钟与一致性模型知识包清单"),
    ("content/packs/distributed.clock-consistency/content/topics.json", "json", "分布式时钟与一致性模型知识包主题"),
    ("content/packs/distributed.clock-consistency/content/edges.json", "json", "分布式时钟与一致性模型知识包依赖边"),
    ("content/packs/distributed.clock-consistency/content/terms.json", "json", "分布式时钟与一致性模型知识包术语"),
    ("content/packs/distributed.clock-consistency/content/examples.json", "json", "分布式时钟与一致性模型知识包示例"),
    ("content/packs/distributed.clock-consistency/content/paths.json", "json", "分布式时钟与一致性模型知识包学习路径"),
    ("content/packs/distributed.clock-consistency/live-feed.json", "json", "分布式时钟与一致性模型知识包实时更新流清单"),
    ("content/packs/algorithms.network-flow/LICENSE", "text", "网络流与二分图匹配知识包许可证"),
    ("content/packs/algorithms.network-flow/manifest.json", "json", "网络流与二分图匹配知识包清单"),
    ("content/packs/algorithms.network-flow/content/topics.json", "json", "网络流与二分图匹配知识包主题"),
    ("content/packs/algorithms.network-flow/content/edges.json", "json", "网络流与二分图匹配知识包依赖边"),
    ("content/packs/algorithms.network-flow/content/terms.json", "json", "网络流与二分图匹配知识包术语"),
    ("content/packs/algorithms.network-flow/content/examples.json", "json", "网络流与二分图匹配知识包示例"),
    ("content/packs/algorithms.network-flow/content/paths.json", "json", "网络流与二分图匹配知识包学习路径"),
    ("content/packs/algorithms.network-flow/live-feed.json", "json", "网络流与二分图匹配知识包实时更新流清单"),
    ("content/packs/systems.elf-linking/LICENSE", "text", "ELF 链接装载与动态库知识包许可证"),
    ("content/packs/systems.elf-linking/manifest.json", "json", "ELF 链接装载与动态库知识包清单"),
    ("content/packs/systems.elf-linking/content/topics.json", "json", "ELF 链接装载与动态库知识包主题"),
    ("content/packs/systems.elf-linking/content/edges.json", "json", "ELF 链接装载与动态库知识包依赖边"),
    ("content/packs/systems.elf-linking/content/terms.json", "json", "ELF 链接装载与动态库知识包术语"),
    ("content/packs/systems.elf-linking/content/examples.json", "json", "ELF 链接装载与动态库知识包示例"),
    ("content/packs/systems.elf-linking/content/paths.json", "json", "ELF 链接装载与动态库知识包学习路径"),
    ("content/packs/systems.elf-linking/live-feed.json", "json", "ELF 链接装载与动态库知识包实时更新流清单"),
    ("design/android/TopicPrerequisitesChipRow.kt", "kotlin", "Android 前置知识节点掌握状态横向标签栏"),
    ("design/android/OfflineGlossaryIndexBuilder.kt", "kotlin", "Android 离线双语词典前缀倒排分桶索引"),
    ("design/android/PackFeedDeltaPlanner.kt", "kotlin", "Android 知识包增量更新最小差异规划器"),
    ("design/android/GlossaryIndexAndDeltaPlannerTest.kt", "kotlin", "Android 词典索引与增量差异规划单元测试"),
    ("content/packs/ai.transformer-attention/LICENSE", "text", "Transformer 注意力与推理优化知识包许可证"),
    ("content/packs/ai.transformer-attention/manifest.json", "json", "Transformer 注意力与推理优化知识包清单"),
    ("content/packs/ai.transformer-attention/content/topics.json", "json", "Transformer 注意力与推理优化知识包主题"),
    ("content/packs/ai.transformer-attention/content/edges.json", "json", "Transformer 注意力与推理优化知识包依赖边"),
    ("content/packs/ai.transformer-attention/content/terms.json", "json", "Transformer 注意力与推理优化知识包术语"),
    ("content/packs/ai.transformer-attention/content/examples.json", "json", "Transformer 注意力与推理优化知识包示例"),
    ("content/packs/ai.transformer-attention/content/paths.json", "json", "Transformer 注意力与推理优化知识包学习路径"),
    ("content/packs/ai.transformer-attention/live-feed.json", "json", "Transformer 注意力与推理优化知识包实时更新流清单"),
    ("content/packs/systems.io-uring-epoll/LICENSE", "text", "高并发网络 IO 模型与零拷贝知识包许可证"),
    ("content/packs/systems.io-uring-epoll/manifest.json", "json", "高并发网络 IO 模型与零拷贝知识包清单"),
    ("content/packs/systems.io-uring-epoll/content/topics.json", "json", "高并发网络 IO 模型与零拷贝知识包主题"),
    ("content/packs/systems.io-uring-epoll/content/edges.json", "json", "高并发网络 IO 模型与零拷贝知识包依赖边"),
    ("content/packs/systems.io-uring-epoll/content/terms.json", "json", "高并发网络 IO 模型与零拷贝知识包术语"),
    ("content/packs/systems.io-uring-epoll/content/examples.json", "json", "高并发网络 IO 模型与零拷贝知识包示例"),
    ("content/packs/systems.io-uring-epoll/content/paths.json", "json", "高并发网络 IO 模型与零拷贝知识包学习路径"),
    ("content/packs/systems.io-uring-epoll/live-feed.json", "json", "高并发网络 IO 模型与零拷贝知识包实时更新流清单"),
    ("content/packs/databases.duckdb-parquet/LICENSE", "text", "列存 Parquet 与向量化执行知识包许可证"),
    ("content/packs/databases.duckdb-parquet/manifest.json", "json", "列存 Parquet 与向量化执行知识包清单"),
    ("content/packs/databases.duckdb-parquet/content/topics.json", "json", "列存 Parquet 与向量化执行知识包主题"),
    ("content/packs/databases.duckdb-parquet/content/edges.json", "json", "列存 Parquet 与向量化执行知识包依赖边"),
    ("content/packs/databases.duckdb-parquet/content/terms.json", "json", "列存 Parquet 与向量化执行知识包术语"),
    ("content/packs/databases.duckdb-parquet/content/examples.json", "json", "列存 Parquet 与向量化执行知识包示例"),
    ("content/packs/databases.duckdb-parquet/content/paths.json", "json", "列存 Parquet 与向量化执行知识包学习路径"),
    ("content/packs/databases.duckdb-parquet/live-feed.json", "json", "列存 Parquet 与向量化执行知识包实时更新流清单"),
    ("design/android/TopicDifficultyFilterChips.kt", "kotlin", "Android 节点难度统计筛选标签栏"),
    ("design/android/PackBackupArchiveManifest.kt", "kotlin", "Android 离线知识包备份清单序列化器"),
    ("design/android/AiResponseCitationParser.kt", "kotlin", "Android AI 回复内嵌节点与术语引用解析器"),
    ("design/android/BackupManifestAndCitationTest.kt", "kotlin", "Android 备份清单与 AI 引用解析单元测试"),
    ("content/packs/security.oauth-oidc/LICENSE", "text", "OAuth 2.1 与 OIDC 身份认证知识包许可证"),
    ("content/packs/security.oauth-oidc/manifest.json", "json", "OAuth 2.1 与 OIDC 身份认证知识包清单"),
    ("content/packs/security.oauth-oidc/content/topics.json", "json", "OAuth 2.1 与 OIDC 身份认证知识包主题"),
    ("content/packs/security.oauth-oidc/content/edges.json", "json", "OAuth 2.1 与 OIDC 身份认证知识包依赖边"),
    ("content/packs/security.oauth-oidc/content/terms.json", "json", "OAuth 2.1 与 OIDC 身份认证知识包术语"),
    ("content/packs/security.oauth-oidc/content/examples.json", "json", "OAuth 2.1 与 OIDC 身份认证知识包示例"),
    ("content/packs/security.oauth-oidc/content/paths.json", "json", "OAuth 2.1 与 OIDC 身份认证知识包学习路径"),
    ("content/packs/security.oauth-oidc/live-feed.json", "json", "OAuth 2.1 与 OIDC 身份认证知识包实时更新流清单"),
    ("content/packs/algorithms.number-theory/LICENSE", "text", "数论与密码学数学基础知识包许可证"),
    ("content/packs/algorithms.number-theory/manifest.json", "json", "数论与密码学数学基础知识包清单"),
    ("content/packs/algorithms.number-theory/content/topics.json", "json", "数论与密码学数学基础知识包主题"),
    ("content/packs/algorithms.number-theory/content/edges.json", "json", "数论与密码学数学基础知识包依赖边"),
    ("content/packs/algorithms.number-theory/content/terms.json", "json", "数论与密码学数学基础知识包术语"),
    ("content/packs/algorithms.number-theory/content/examples.json", "json", "数论与密码学数学基础知识包示例"),
    ("content/packs/algorithms.number-theory/content/paths.json", "json", "数论与密码学数学基础知识包学习路径"),
    ("content/packs/algorithms.number-theory/live-feed.json", "json", "数论与密码学数学基础知识包实时更新流清单"),
    ("content/packs/architecture.caching-patterns/LICENSE", "text", "高并发缓存架构与一致性知识包许可证"),
    ("content/packs/architecture.caching-patterns/manifest.json", "json", "高并发缓存架构与一致性知识包清单"),
    ("content/packs/architecture.caching-patterns/content/topics.json", "json", "高并发缓存架构与一致性知识包主题"),
    ("content/packs/architecture.caching-patterns/content/edges.json", "json", "高并发缓存架构与一致性知识包依赖边"),
    ("content/packs/architecture.caching-patterns/content/terms.json", "json", "高并发缓存架构与一致性知识包术语"),
    ("content/packs/architecture.caching-patterns/content/examples.json", "json", "高并发缓存架构与一致性知识包示例"),
    ("content/packs/architecture.caching-patterns/content/paths.json", "json", "高并发缓存架构与一致性知识包学习路径"),
    ("content/packs/architecture.caching-patterns/live-feed.json", "json", "高并发缓存架构与一致性知识包实时更新流清单"),
    ("design/android/PackDownloadQueueManager.kt", "kotlin", "Android 知识包有界并发下载队列管理器"),
    ("design/android/TopicStudyTimeEstimator.kt", "kotlin", "Android 学习节点剩余耗时与节奏估算器"),
    ("design/android/DictionaryTermDetailCard.kt", "kotlin", "Android 双语词典术语详情与关联节点卡片"),
    ("design/android/QueueManagerAndEstimatorTest.kt", "kotlin", "Android 下载队列与节奏估算单元测试"),
    ("content/packs/ai.rl-bandits/LICENSE", "text", "强化学习与多臂老虎机知识包许可证"),
    ("content/packs/ai.rl-bandits/manifest.json", "json", "强化学习与多臂老虎机知识包清单"),
    ("content/packs/ai.rl-bandits/content/topics.json", "json", "强化学习与多臂老虎机知识包主题"),
    ("content/packs/ai.rl-bandits/content/edges.json", "json", "强化学习与多臂老虎机知识包依赖边"),
    ("content/packs/ai.rl-bandits/content/terms.json", "json", "强化学习与多臂老虎机知识包术语"),
    ("content/packs/ai.rl-bandits/content/examples.json", "json", "强化学习与多臂老虎机知识包示例"),
    ("content/packs/ai.rl-bandits/content/paths.json", "json", "强化学习与多臂老虎机知识包学习路径"),
    ("content/packs/ai.rl-bandits/live-feed.json", "json", "强化学习与多臂老虎机知识包实时更新流清单"),
    ("content/packs/networking.tls-mtls-mesh/LICENSE", "text", "零信任 mTLS 与证书轮换知识包许可证"),
    ("content/packs/networking.tls-mtls-mesh/manifest.json", "json", "零信任 mTLS 与证书轮换知识包清单"),
    ("content/packs/networking.tls-mtls-mesh/content/topics.json", "json", "零信任 mTLS 与证书轮换知识包主题"),
    ("content/packs/networking.tls-mtls-mesh/content/edges.json", "json", "零信任 mTLS 与证书轮换知识包依赖边"),
    ("content/packs/networking.tls-mtls-mesh/content/terms.json", "json", "零信任 mTLS 与证书轮换知识包术语"),
    ("content/packs/networking.tls-mtls-mesh/content/examples.json", "json", "零信任 mTLS 与证书轮换知识包示例"),
    ("content/packs/networking.tls-mtls-mesh/content/paths.json", "json", "零信任 mTLS 与证书轮换知识包学习路径"),
    ("content/packs/networking.tls-mtls-mesh/live-feed.json", "json", "零信任 mTLS 与证书轮换知识包实时更新流清单"),
    ("content/packs/algorithms.probability-randomized/LICENSE", "text", "随机算法与概率工程知识包许可证"),
    ("content/packs/algorithms.probability-randomized/manifest.json", "json", "随机算法与概率工程知识包清单"),
    ("content/packs/algorithms.probability-randomized/content/topics.json", "json", "随机算法与概率工程知识包主题"),
    ("content/packs/algorithms.probability-randomized/content/edges.json", "json", "随机算法与概率工程知识包依赖边"),
    ("content/packs/algorithms.probability-randomized/content/terms.json", "json", "随机算法与概率工程知识包术语"),
    ("content/packs/algorithms.probability-randomized/content/examples.json", "json", "随机算法与概率工程知识包示例"),
    ("content/packs/algorithms.probability-randomized/content/paths.json", "json", "随机算法与概率工程知识包学习路径"),
    ("content/packs/algorithms.probability-randomized/live-feed.json", "json", "随机算法与概率工程知识包实时更新流清单"),
    ("design/android/PackMirrorHealthStore.kt", "kotlin", "Android 镜像源 EWMA 延迟与失败健康存储"),
    ("design/android/TopicStudySessionSummaryCard.kt", "kotlin", "Android 学习会话结束汇总卡片"),
    ("design/android/TerminalSnippetPresetSelector.kt", "kotlin", "Android 离线终端快捷片段选择器"),
    ("design/android/MirrorHealthStoreTest.kt", "kotlin", "Android 镜像健康存储单元测试"),
    ("content/packs/systems.compilers-jit/LICENSE", "text", "JIT 即时编译与运行时优化知识包许可证"),
    ("content/packs/systems.compilers-jit/manifest.json", "json", "JIT 即时编译与运行时优化知识包清单"),
    ("content/packs/systems.compilers-jit/content/topics.json", "json", "JIT 即时编译与运行时优化知识包主题"),
    ("content/packs/systems.compilers-jit/content/edges.json", "json", "JIT 即时编译与运行时优化知识包依赖边"),
    ("content/packs/systems.compilers-jit/content/terms.json", "json", "JIT 即时编译与运行时优化知识包术语"),
    ("content/packs/systems.compilers-jit/content/examples.json", "json", "JIT 即时编译与运行时优化知识包示例"),
    ("content/packs/systems.compilers-jit/content/paths.json", "json", "JIT 即时编译与运行时优化知识包学习路径"),
    ("content/packs/systems.compilers-jit/live-feed.json", "json", "JIT 即时编译与运行时优化知识包实时更新流清单"),
    ("content/packs/databases.vector-hybrid-rag/LICENSE", "text", "混合检索 BM25 与 RRF 融合知识包许可证"),
    ("content/packs/databases.vector-hybrid-rag/manifest.json", "json", "混合检索 BM25 与 RRF 融合知识包清单"),
    ("content/packs/databases.vector-hybrid-rag/content/topics.json", "json", "混合检索 BM25 与 RRF 融合知识包主题"),
    ("content/packs/databases.vector-hybrid-rag/content/edges.json", "json", "混合检索 BM25 与 RRF 融合知识包依赖边"),
    ("content/packs/databases.vector-hybrid-rag/content/terms.json", "json", "混合检索 BM25 与 RRF 融合知识包术语"),
    ("content/packs/databases.vector-hybrid-rag/content/examples.json", "json", "混合检索 BM25 与 RRF 融合知识包示例"),
    ("content/packs/databases.vector-hybrid-rag/content/paths.json", "json", "混合检索 BM25 与 RRF 融合知识包学习路径"),
    ("content/packs/databases.vector-hybrid-rag/live-feed.json", "json", "混合检索 BM25 与 RRF 融合知识包实时更新流清单"),
    ("content/packs/algorithms.trees-lca-euler/LICENSE", "text", "树上算法 LCA 与欧拉序知识包许可证"),
    ("content/packs/algorithms.trees-lca-euler/manifest.json", "json", "树上算法 LCA 与欧拉序知识包清单"),
    ("content/packs/algorithms.trees-lca-euler/content/topics.json", "json", "树上算法 LCA 与欧拉序知识包主题"),
    ("content/packs/algorithms.trees-lca-euler/content/edges.json", "json", "树上算法 LCA 与欧拉序知识包依赖边"),
    ("content/packs/algorithms.trees-lca-euler/content/terms.json", "json", "树上算法 LCA 与欧拉序知识包术语"),
    ("content/packs/algorithms.trees-lca-euler/content/examples.json", "json", "树上算法 LCA 与欧拉序知识包示例"),
    ("content/packs/algorithms.trees-lca-euler/content/paths.json", "json", "树上算法 LCA 与欧拉序知识包学习路径"),
    ("content/packs/algorithms.trees-lca-euler/live-feed.json", "json", "树上算法 LCA 与欧拉序知识包实时更新流清单"),
    ("design/android/PackCategorySectionHeader.kt", "kotlin", "Android 知识包领域分组折叠标题栏"),
    ("design/android/TopicReviewDueFilter.kt", "kotlin", "Android 到期复习节点筛选与逾期排序器"),
    ("design/android/AiPromptTemplatePicker.kt", "kotlin", "Android AI 导师快捷提问模板选择栏"),
    ("design/android/ReviewDueFilterTest.kt", "kotlin", "Android 到期复习筛选与排序单元测试"),
    ("content/packs/cloud.terraform-k8s-ops/LICENSE", "text", "Kubernetes 调度与资源治理知识包许可证"),
    ("content/packs/cloud.terraform-k8s-ops/manifest.json", "json", "Kubernetes 调度与资源治理知识包清单"),
    ("content/packs/cloud.terraform-k8s-ops/content/topics.json", "json", "Kubernetes 调度与资源治理知识包主题"),
    ("content/packs/cloud.terraform-k8s-ops/content/edges.json", "json", "Kubernetes 调度与资源治理知识包依赖边"),
    ("content/packs/cloud.terraform-k8s-ops/content/terms.json", "json", "Kubernetes 调度与资源治理知识包术语"),
    ("content/packs/cloud.terraform-k8s-ops/content/examples.json", "json", "Kubernetes 调度与资源治理知识包示例"),
    ("content/packs/cloud.terraform-k8s-ops/content/paths.json", "json", "Kubernetes 调度与资源治理知识包学习路径"),
    ("content/packs/cloud.terraform-k8s-ops/live-feed.json", "json", "Kubernetes 调度与资源治理知识包实时更新流清单"),
    ("content/packs/algorithms.divide-conquer/LICENSE", "text", "分治算法与快速选择知识包许可证"),
    ("content/packs/algorithms.divide-conquer/manifest.json", "json", "分治算法与快速选择知识包清单"),
    ("content/packs/algorithms.divide-conquer/content/topics.json", "json", "分治算法与快速选择知识包主题"),
    ("content/packs/algorithms.divide-conquer/content/edges.json", "json", "分治算法与快速选择知识包依赖边"),
    ("content/packs/algorithms.divide-conquer/content/terms.json", "json", "分治算法与快速选择知识包术语"),
    ("content/packs/algorithms.divide-conquer/content/examples.json", "json", "分治算法与快速选择知识包示例"),
    ("content/packs/algorithms.divide-conquer/content/paths.json", "json", "分治算法与快速选择知识包学习路径"),
    ("content/packs/algorithms.divide-conquer/live-feed.json", "json", "分治算法与快速选择知识包实时更新流清单"),
    ("content/packs/security.api-rate-abuse/LICENSE", "text", "API 防刷与安全网关策略知识包许可证"),
    ("content/packs/security.api-rate-abuse/manifest.json", "json", "API 防刷与安全网关策略知识包清单"),
    ("content/packs/security.api-rate-abuse/content/topics.json", "json", "API 防刷与安全网关策略知识包主题"),
    ("content/packs/security.api-rate-abuse/content/edges.json", "json", "API 防刷与安全网关策略知识包依赖边"),
    ("content/packs/security.api-rate-abuse/content/terms.json", "json", "API 防刷与安全网关策略知识包术语"),
    ("content/packs/security.api-rate-abuse/content/examples.json", "json", "API 防刷与安全网关策略知识包示例"),
    ("content/packs/security.api-rate-abuse/content/paths.json", "json", "API 防刷与安全网关策略知识包学习路径"),
    ("content/packs/security.api-rate-abuse/live-feed.json", "json", "API 防刷与安全网关策略知识包实时更新流清单"),
    ("design/android/PackSyncWatermarkStore.kt", "kotlin", "Android 知识包同步 ETag 水位线存储"),
    ("design/android/TopicBookmarkFilterBar.kt", "kotlin", "Android 收藏与笔记筛选标签栏"),
    ("design/android/CodeSandboxHistoryEntryCard.kt", "kotlin", "Android 离线沙盒历史执行记录卡片"),
    ("design/android/SyncWatermarkStoreTest.kt", "kotlin", "Android 同步水位线存储单元测试"),
    ("content/packs/databases.distributed-sql/LICENSE", "text", "分布式 SQL 与两阶段提交知识包许可证"),
    ("content/packs/databases.distributed-sql/manifest.json", "json", "分布式 SQL 与两阶段提交知识包清单"),
    ("content/packs/databases.distributed-sql/content/topics.json", "json", "分布式 SQL 与两阶段提交知识包主题"),
    ("content/packs/databases.distributed-sql/content/edges.json", "json", "分布式 SQL 与两阶段提交知识包依赖边"),
    ("content/packs/databases.distributed-sql/content/terms.json", "json", "分布式 SQL 与两阶段提交知识包术语"),
    ("content/packs/databases.distributed-sql/content/examples.json", "json", "分布式 SQL 与两阶段提交知识包示例"),
    ("content/packs/databases.distributed-sql/content/paths.json", "json", "分布式 SQL 与两阶段提交知识包学习路径"),
    ("content/packs/databases.distributed-sql/live-feed.json", "json", "分布式 SQL 与两阶段提交知识包实时更新流清单"),
    ("content/packs/algorithms.kmp-aho-corasick/LICENSE", "text", "字符串自动机 KMP 与 AC 知识包许可证"),
    ("content/packs/algorithms.kmp-aho-corasick/manifest.json", "json", "字符串自动机 KMP 与 AC 知识包清单"),
    ("content/packs/algorithms.kmp-aho-corasick/content/topics.json", "json", "字符串自动机 KMP 与 AC 知识包主题"),
    ("content/packs/algorithms.kmp-aho-corasick/content/edges.json", "json", "字符串自动机 KMP 与 AC 知识包依赖边"),
    ("content/packs/algorithms.kmp-aho-corasick/content/terms.json", "json", "字符串自动机 KMP 与 AC 知识包术语"),
    ("content/packs/algorithms.kmp-aho-corasick/content/examples.json", "json", "字符串自动机 KMP 与 AC 知识包示例"),
    ("content/packs/algorithms.kmp-aho-corasick/content/paths.json", "json", "字符串自动机 KMP 与 AC 知识包学习路径"),
    ("content/packs/algorithms.kmp-aho-corasick/live-feed.json", "json", "字符串自动机 KMP 与 AC 知识包实时更新流清单"),
    ("content/packs/ai.lora-quantization/LICENSE", "text", "大模型微调 LoRA 与量化知识包许可证"),
    ("content/packs/ai.lora-quantization/manifest.json", "json", "大模型微调 LoRA 与量化知识包清单"),
    ("content/packs/ai.lora-quantization/content/topics.json", "json", "大模型微调 LoRA 与量化知识包主题"),
    ("content/packs/ai.lora-quantization/content/edges.json", "json", "大模型微调 LoRA 与量化知识包依赖边"),
    ("content/packs/ai.lora-quantization/content/terms.json", "json", "大模型微调 LoRA 与量化知识包术语"),
    ("content/packs/ai.lora-quantization/content/examples.json", "json", "大模型微调 LoRA 与量化知识包示例"),
    ("content/packs/ai.lora-quantization/content/paths.json", "json", "大模型微调 LoRA 与量化知识包学习路径"),
    ("content/packs/ai.lora-quantization/live-feed.json", "json", "大模型微调 LoRA 与量化知识包实时更新流清单"),
    ("design/android/TopicMasteryProgressRing.kt", "kotlin", "Android 知识节点掌握度环形进度指示器"),
    ("design/android/OfflinePackMigrationPlan.kt", "kotlin", "Android 离线知识包数据结构迁移规划器"),
    ("design/android/AiTokenCostEstimator.kt", "kotlin", "Android AI 导师中英文混合 Token 离线估算器"),
    ("design/android/MigrationAndTokenEstimatorTest.kt", "kotlin", "Android 结构迁移与 Token 估算单元测试"),
    ("content/packs/systems.kernel-scheduling/LICENSE", "text", "操作系统调度与 CFS 公平队列知识包许可证"),
    ("content/packs/systems.kernel-scheduling/manifest.json", "json", "操作系统调度与 CFS 公平队列知识包清单"),
    ("content/packs/systems.kernel-scheduling/content/topics.json", "json", "操作系统调度与 CFS 公平队列知识包主题"),
    ("content/packs/systems.kernel-scheduling/content/edges.json", "json", "操作系统调度与 CFS 公平队列知识包依赖边"),
    ("content/packs/systems.kernel-scheduling/content/terms.json", "json", "操作系统调度与 CFS 公平队列知识包术语"),
    ("content/packs/systems.kernel-scheduling/content/examples.json", "json", "操作系统调度与 CFS 公平队列知识包示例"),
    ("content/packs/systems.kernel-scheduling/content/paths.json", "json", "操作系统调度与 CFS 公平队列知识包学习路径"),
    ("content/packs/systems.kernel-scheduling/live-feed.json", "json", "操作系统调度与 CFS 公平队列知识包实时更新流清单"),
    ("content/packs/algorithms.geometry-convex-hull/LICENSE", "text", "计算几何与凸包扫描知识包许可证"),
    ("content/packs/algorithms.geometry-convex-hull/manifest.json", "json", "计算几何与凸包扫描知识包清单"),
    ("content/packs/algorithms.geometry-convex-hull/content/topics.json", "json", "计算几何与凸包扫描知识包主题"),
    ("content/packs/algorithms.geometry-convex-hull/content/edges.json", "json", "计算几何与凸包扫描知识包依赖边"),
    ("content/packs/algorithms.geometry-convex-hull/content/terms.json", "json", "计算几何与凸包扫描知识包术语"),
    ("content/packs/algorithms.geometry-convex-hull/content/examples.json", "json", "计算几何与凸包扫描知识包示例"),
    ("content/packs/algorithms.geometry-convex-hull/content/paths.json", "json", "计算几何与凸包扫描知识包学习路径"),
    ("content/packs/algorithms.geometry-convex-hull/live-feed.json", "json", "计算几何与凸包扫描知识包实时更新流清单"),
    ("content/packs/security.secrets-kms/LICENSE", "text", "密钥管理 KMS 与信封加密知识包许可证"),
    ("content/packs/security.secrets-kms/manifest.json", "json", "密钥管理 KMS 与信封加密知识包清单"),
    ("content/packs/security.secrets-kms/content/topics.json", "json", "密钥管理 KMS 与信封加密知识包主题"),
    ("content/packs/security.secrets-kms/content/edges.json", "json", "密钥管理 KMS 与信封加密知识包依赖边"),
    ("content/packs/security.secrets-kms/content/terms.json", "json", "密钥管理 KMS 与信封加密知识包术语"),
    ("content/packs/security.secrets-kms/content/examples.json", "json", "密钥管理 KMS 与信封加密知识包示例"),
    ("content/packs/security.secrets-kms/content/paths.json", "json", "密钥管理 KMS 与信封加密知识包学习路径"),
    ("content/packs/security.secrets-kms/live-feed.json", "json", "密钥管理 KMS 与信封加密知识包实时更新流清单"),
    ("design/android/PackUninstallCleanupPlanner.kt", "kotlin", "Android 知识包卸载依赖检查与空间回收规划器"),
    ("design/android/TopicQuickJumpBottomSheet.kt", "kotlin", "Android 知识包内节点快速跳转底栏"),
    ("design/android/InkyDailyGoalProgressBar.kt", "kotlin", "Android 墨迹每日 XP 学习目标进度条"),
    ("design/android/UninstallCleanupPlannerTest.kt", "kotlin", "Android 卸载依赖与空间回收单元测试"),
    ("content/packs/observability.otel-metrics/LICENSE", "text", "OpenTelemetry 指标与链路采样知识包许可证"),
    ("content/packs/observability.otel-metrics/manifest.json", "json", "OpenTelemetry 指标与链路采样知识包清单"),
    ("content/packs/observability.otel-metrics/content/topics.json", "json", "OpenTelemetry 指标与链路采样知识包主题"),
    ("content/packs/observability.otel-metrics/content/edges.json", "json", "OpenTelemetry 指标与链路采样知识包依赖边"),
    ("content/packs/observability.otel-metrics/content/terms.json", "json", "OpenTelemetry 指标与链路采样知识包术语"),
    ("content/packs/observability.otel-metrics/content/examples.json", "json", "OpenTelemetry 指标与链路采样知识包示例"),
    ("content/packs/observability.otel-metrics/content/paths.json", "json", "OpenTelemetry 指标与链路采样知识包学习路径"),
    ("content/packs/observability.otel-metrics/live-feed.json", "json", "OpenTelemetry 指标与链路采样知识包实时更新流清单"),
    ("content/packs/algorithms.dp-knapsack-paths/LICENSE", "text", "经典背包与网格路径 DP 知识包许可证"),
    ("content/packs/algorithms.dp-knapsack-paths/manifest.json", "json", "经典背包与网格路径 DP 知识包清单"),
    ("content/packs/algorithms.dp-knapsack-paths/content/topics.json", "json", "经典背包与网格路径 DP 知识包主题"),
    ("content/packs/algorithms.dp-knapsack-paths/content/edges.json", "json", "经典背包与网格路径 DP 知识包依赖边"),
    ("content/packs/algorithms.dp-knapsack-paths/content/terms.json", "json", "经典背包与网格路径 DP 知识包术语"),
    ("content/packs/algorithms.dp-knapsack-paths/content/examples.json", "json", "经典背包与网格路径 DP 知识包示例"),
    ("content/packs/algorithms.dp-knapsack-paths/content/paths.json", "json", "经典背包与网格路径 DP 知识包学习路径"),
    ("content/packs/algorithms.dp-knapsack-paths/live-feed.json", "json", "经典背包与网格路径 DP 知识包实时更新流清单"),
    ("content/packs/architecture.event-driven-saga/LICENSE", "text", "Saga 分布式长事务与编排知识包许可证"),
    ("content/packs/architecture.event-driven-saga/manifest.json", "json", "Saga 分布式长事务与编排知识包清单"),
    ("content/packs/architecture.event-driven-saga/content/topics.json", "json", "Saga 分布式长事务与编排知识包主题"),
    ("content/packs/architecture.event-driven-saga/content/edges.json", "json", "Saga 分布式长事务与编排知识包依赖边"),
    ("content/packs/architecture.event-driven-saga/content/terms.json", "json", "Saga 分布式长事务与编排知识包术语"),
    ("content/packs/architecture.event-driven-saga/content/examples.json", "json", "Saga 分布式长事务与编排知识包示例"),
    ("content/packs/architecture.event-driven-saga/content/paths.json", "json", "Saga 分布式长事务与编排知识包学习路径"),
    ("content/packs/architecture.event-driven-saga/live-feed.json", "json", "Saga 分布式长事务与编排知识包实时更新流清单"),
    ("design/android/TopicStudyReminderPlanner.kt", "kotlin", "Android 免打扰时段与到期复习通知调度器"),
    ("design/android/PackMirrorLatencySparkline.kt", "kotlin", "Android 镜像节点延迟走势折线微图"),
    ("design/android/CodeExampleOutputDiffView.kt", "kotlin", "Android 示例预期与实际输出对比视图"),
    ("design/android/StudyReminderPlannerTest.kt", "kotlin", "Android 复习通知调度单元测试"),
    ("content/packs/systems.storage-raid-nvme/LICENSE", "text", "NVMe 队列与 RAID 存储冗余知识包许可证"),
    ("content/packs/systems.storage-raid-nvme/manifest.json", "json", "NVMe 队列与 RAID 存储冗余知识包清单"),
    ("content/packs/systems.storage-raid-nvme/content/topics.json", "json", "NVMe 队列与 RAID 存储冗余知识包主题"),
    ("content/packs/systems.storage-raid-nvme/content/edges.json", "json", "NVMe 队列与 RAID 存储冗余知识包依赖边"),
    ("content/packs/systems.storage-raid-nvme/content/terms.json", "json", "NVMe 队列与 RAID 存储冗余知识包术语"),
    ("content/packs/systems.storage-raid-nvme/content/examples.json", "json", "NVMe 队列与 RAID 存储冗余知识包示例"),
    ("content/packs/systems.storage-raid-nvme/content/paths.json", "json", "NVMe 队列与 RAID 存储冗余知识包学习路径"),
    ("content/packs/systems.storage-raid-nvme/live-feed.json", "json", "NVMe 队列与 RAID 存储冗余知识包实时更新流清单"),
    ("content/packs/algorithms.heaps-top-k/LICENSE", "text", "堆与优先队列 Top-K 模型知识包许可证"),
    ("content/packs/algorithms.heaps-top-k/manifest.json", "json", "堆与优先队列 Top-K 模型知识包清单"),
    ("content/packs/algorithms.heaps-top-k/content/topics.json", "json", "堆与优先队列 Top-K 模型知识包主题"),
    ("content/packs/algorithms.heaps-top-k/content/edges.json", "json", "堆与优先队列 Top-K 模型知识包依赖边"),
    ("content/packs/algorithms.heaps-top-k/content/terms.json", "json", "堆与优先队列 Top-K 模型知识包术语"),
    ("content/packs/algorithms.heaps-top-k/content/examples.json", "json", "堆与优先队列 Top-K 模型知识包示例"),
    ("content/packs/algorithms.heaps-top-k/content/paths.json", "json", "堆与优先队列 Top-K 模型知识包学习路径"),
    ("content/packs/algorithms.heaps-top-k/live-feed.json", "json", "堆与优先队列 Top-K 模型知识包实时更新流清单"),
    ("content/packs/ai.guardrails-safety/LICENSE", "text", "AI 安全护栏与内容过滤知识包许可证"),
    ("content/packs/ai.guardrails-safety/manifest.json", "json", "AI 安全护栏与内容过滤知识包清单"),
    ("content/packs/ai.guardrails-safety/content/topics.json", "json", "AI 安全护栏与内容过滤知识包主题"),
    ("content/packs/ai.guardrails-safety/content/edges.json", "json", "AI 安全护栏与内容过滤知识包依赖边"),
    ("content/packs/ai.guardrails-safety/content/terms.json", "json", "AI 安全护栏与内容过滤知识包术语"),
    ("content/packs/ai.guardrails-safety/content/examples.json", "json", "AI 安全护栏与内容过滤知识包示例"),
    ("content/packs/ai.guardrails-safety/content/paths.json", "json", "AI 安全护栏与内容过滤知识包学习路径"),
    ("content/packs/ai.guardrails-safety/live-feed.json", "json", "AI 安全护栏与内容过滤知识包实时更新流清单"),
    ("design/android/PackCatalogSortOrderPicker.kt", "kotlin", "Android 知识包目录多维排序选择器"),
    ("design/android/TopicNoteExportFormatter.kt", "kotlin", "Android 学习笔记 Markdown 导出格式化器"),
    ("design/android/AiSafetyDisclaimerBanner.kt", "kotlin", "Android AI 助教本地沙盒验证提示横幅"),
    ("design/android/CatalogSortAndNoteExportTest.kt", "kotlin", "Android 目录排序与笔记导出单元测试"),
    ("content/packs/networking.websockets-sse/LICENSE", "text", "WebSocket 与 SSE 实时推送知识包许可证"),
    ("content/packs/networking.websockets-sse/manifest.json", "json", "WebSocket 与 SSE 实时推送知识包清单"),
    ("content/packs/networking.websockets-sse/content/topics.json", "json", "WebSocket 与 SSE 实时推送知识包主题"),
    ("content/packs/networking.websockets-sse/content/edges.json", "json", "WebSocket 与 SSE 实时推送知识包依赖边"),
    ("content/packs/networking.websockets-sse/content/terms.json", "json", "WebSocket 与 SSE 实时推送知识包术语"),
    ("content/packs/networking.websockets-sse/content/examples.json", "json", "WebSocket 与 SSE 实时推送知识包示例"),
    ("content/packs/networking.websockets-sse/content/paths.json", "json", "WebSocket 与 SSE 实时推送知识包学习路径"),
    ("content/packs/networking.websockets-sse/live-feed.json", "json", "WebSocket 与 SSE 实时推送知识包实时更新流清单"),
    ("content/packs/algorithms.backtrack-search/LICENSE", "text", "回溯搜索与剪枝优化知识包许可证"),
    ("content/packs/algorithms.backtrack-search/manifest.json", "json", "回溯搜索与剪枝优化知识包清单"),
    ("content/packs/algorithms.backtrack-search/content/topics.json", "json", "回溯搜索与剪枝优化知识包主题"),
    ("content/packs/algorithms.backtrack-search/content/edges.json", "json", "回溯搜索与剪枝优化知识包依赖边"),
    ("content/packs/algorithms.backtrack-search/content/terms.json", "json", "回溯搜索与剪枝优化知识包术语"),
    ("content/packs/algorithms.backtrack-search/content/examples.json", "json", "回溯搜索与剪枝优化知识包示例"),
    ("content/packs/algorithms.backtrack-search/content/paths.json", "json", "回溯搜索与剪枝优化知识包学习路径"),
    ("content/packs/algorithms.backtrack-search/live-feed.json", "json", "回溯搜索与剪枝优化知识包实时更新流清单"),
    ("content/packs/systems.debugging-profiling/LICENSE", "text", "系统性能剖析与火焰图知识包许可证"),
    ("content/packs/systems.debugging-profiling/manifest.json", "json", "系统性能剖析与火焰图知识包清单"),
    ("content/packs/systems.debugging-profiling/content/topics.json", "json", "系统性能剖析与火焰图知识包主题"),
    ("content/packs/systems.debugging-profiling/content/edges.json", "json", "系统性能剖析与火焰图知识包依赖边"),
    ("content/packs/systems.debugging-profiling/content/terms.json", "json", "系统性能剖析与火焰图知识包术语"),
    ("content/packs/systems.debugging-profiling/content/examples.json", "json", "系统性能剖析与火焰图知识包示例"),
    ("content/packs/systems.debugging-profiling/content/paths.json", "json", "系统性能剖析与火焰图知识包学习路径"),
    ("content/packs/systems.debugging-profiling/live-feed.json", "json", "系统性能剖析与火焰图知识包实时更新流清单"),
    ("design/android/PackCatalogBadgeRow.kt", "kotlin", "Android 知识包目录状态徽章栏"),
    ("design/android/TopicQuizStreakTracker.kt", "kotlin", "Android 测验连击倍率与经验追踪器"),
    ("design/android/OfflineTerminalClearConfirmBar.kt", "kotlin", "Android 离线终端重置二次确认横幅"),
    ("design/android/QuizStreakTrackerTest.kt", "kotlin", "Android 测验连击倍率单元测试"),
    ("content/packs/databases.indexes-gin-gist/LICENSE", "text", "PostgreSQL GIN 与 GiST 高级索引知识包许可证"),
    ("content/packs/databases.indexes-gin-gist/manifest.json", "json", "PostgreSQL GIN 与 GiST 高级索引知识包清单"),
    ("content/packs/databases.indexes-gin-gist/content/topics.json", "json", "PostgreSQL GIN 与 GiST 高级索引知识包主题"),
    ("content/packs/databases.indexes-gin-gist/content/edges.json", "json", "PostgreSQL GIN 与 GiST 高级索引知识包依赖边"),
    ("content/packs/databases.indexes-gin-gist/content/terms.json", "json", "PostgreSQL GIN 与 GiST 高级索引知识包术语"),
    ("content/packs/databases.indexes-gin-gist/content/examples.json", "json", "PostgreSQL GIN 与 GiST 高级索引知识包示例"),
    ("content/packs/databases.indexes-gin-gist/content/paths.json", "json", "PostgreSQL GIN 与 GiST 高级索引知识包学习路径"),
    ("content/packs/databases.indexes-gin-gist/live-feed.json", "json", "PostgreSQL GIN 与 GiST 高级索引知识包实时更新流清单"),
    ("content/packs/algorithms.graphs-shortest-path/LICENSE", "text", "图论最短路与拓扑排序知识包许可证"),
    ("content/packs/algorithms.graphs-shortest-path/manifest.json", "json", "图论最短路与拓扑排序知识包清单"),
    ("content/packs/algorithms.graphs-shortest-path/content/topics.json", "json", "图论最短路与拓扑排序知识包主题"),
    ("content/packs/algorithms.graphs-shortest-path/content/edges.json", "json", "图论最短路与拓扑排序知识包依赖边"),
    ("content/packs/algorithms.graphs-shortest-path/content/terms.json", "json", "图论最短路与拓扑排序知识包术语"),
    ("content/packs/algorithms.graphs-shortest-path/content/examples.json", "json", "图论最短路与拓扑排序知识包示例"),
    ("content/packs/algorithms.graphs-shortest-path/content/paths.json", "json", "图论最短路与拓扑排序知识包学习路径"),
    ("content/packs/algorithms.graphs-shortest-path/live-feed.json", "json", "图论最短路与拓扑排序知识包实时更新流清单"),
    ("content/packs/systems.concurrency-atomics/LICENSE", "text", "无锁原子操作与内存序知识包许可证"),
    ("content/packs/systems.concurrency-atomics/manifest.json", "json", "无锁原子操作与内存序知识包清单"),
    ("content/packs/systems.concurrency-atomics/content/topics.json", "json", "无锁原子操作与内存序知识包主题"),
    ("content/packs/systems.concurrency-atomics/content/edges.json", "json", "无锁原子操作与内存序知识包依赖边"),
    ("content/packs/systems.concurrency-atomics/content/terms.json", "json", "无锁原子操作与内存序知识包术语"),
    ("content/packs/systems.concurrency-atomics/content/examples.json", "json", "无锁原子操作与内存序知识包示例"),
    ("content/packs/systems.concurrency-atomics/content/paths.json", "json", "无锁原子操作与内存序知识包学习路径"),
    ("content/packs/systems.concurrency-atomics/live-feed.json", "json", "无锁原子操作与内存序知识包实时更新流清单"),
    ("design/android/PackFeedbackPromptBanner.kt", "kotlin", "Android 完成知识包质量反馈引导横幅"),
    ("design/android/TopicMasteryDecayEstimator.kt", "kotlin", "Android 遗忘曲线记忆保留率估算器"),
    ("design/android/TerminalFontScaleControls.kt", "kotlin", "Android 离线终端代码字号调节控制条"),
    ("design/android/MasteryDecayEstimatorTest.kt", "kotlin", "Android 记忆保留率遗忘曲线单元测试"),
    ("content/packs/networking.loadbalance-proxy/LICENSE", "text", "四七层负载均衡与反向代理知识包许可证"),
    ("content/packs/networking.loadbalance-proxy/manifest.json", "json", "四七层负载均衡与反向代理知识包清单"),
    ("content/packs/networking.loadbalance-proxy/content/topics.json", "json", "四七层负载均衡与反向代理知识包主题"),
    ("content/packs/networking.loadbalance-proxy/content/edges.json", "json", "四七层负载均衡与反向代理知识包依赖边"),
    ("content/packs/networking.loadbalance-proxy/content/terms.json", "json", "四七层负载均衡与反向代理知识包术语"),
    ("content/packs/networking.loadbalance-proxy/content/examples.json", "json", "四七层负载均衡与反向代理知识包示例"),
    ("content/packs/networking.loadbalance-proxy/content/paths.json", "json", "四七层负载均衡与反向代理知识包学习路径"),
    ("content/packs/networking.loadbalance-proxy/live-feed.json", "json", "四七层负载均衡与反向代理知识包实时更新流清单"),
    ("content/packs/algorithms.strings-trie-suffix/LICENSE", "text", "字典树与后缀数组基础知识包许可证"),
    ("content/packs/algorithms.strings-trie-suffix/manifest.json", "json", "字典树与后缀数组基础知识包清单"),
    ("content/packs/algorithms.strings-trie-suffix/content/topics.json", "json", "字典树与后缀数组基础知识包主题"),
    ("content/packs/algorithms.strings-trie-suffix/content/edges.json", "json", "字典树与后缀数组基础知识包依赖边"),
    ("content/packs/algorithms.strings-trie-suffix/content/terms.json", "json", "字典树与后缀数组基础知识包术语"),
    ("content/packs/algorithms.strings-trie-suffix/content/examples.json", "json", "字典树与后缀数组基础知识包示例"),
    ("content/packs/algorithms.strings-trie-suffix/content/paths.json", "json", "字典树与后缀数组基础知识包学习路径"),
    ("content/packs/algorithms.strings-trie-suffix/live-feed.json", "json", "字典树与后缀数组基础知识包实时更新流清单"),
    ("content/packs/ai.rag-chunking-eval/LICENSE", "text", "RAG 切分策略与检索评估知识包许可证"),
    ("content/packs/ai.rag-chunking-eval/manifest.json", "json", "RAG 切分策略与检索评估知识包清单"),
    ("content/packs/ai.rag-chunking-eval/content/topics.json", "json", "RAG 切分策略与检索评估知识包主题"),
    ("content/packs/ai.rag-chunking-eval/content/edges.json", "json", "RAG 切分策略与检索评估知识包依赖边"),
    ("content/packs/ai.rag-chunking-eval/content/terms.json", "json", "RAG 切分策略与检索评估知识包术语"),
    ("content/packs/ai.rag-chunking-eval/content/examples.json", "json", "RAG 切分策略与检索评估知识包示例"),
    ("content/packs/ai.rag-chunking-eval/content/paths.json", "json", "RAG 切分策略与检索评估知识包学习路径"),
    ("content/packs/ai.rag-chunking-eval/live-feed.json", "json", "RAG 切分策略与检索评估知识包实时更新流清单"),
    ("design/android/PackMirrorLatencyComparator.kt", "kotlin", "Android 镜像 RTT 与错误率综合评分排序器"),
    ("design/android/TopicStudyStreakBadge.kt", "kotlin", "Android 连续学习天数与护盾状态徽章组件"),
    ("design/android/TerminalCommandAutoCompleter.kt", "kotlin", "Android 离线沙盒终端命令前缀补全引擎"),
    ("design/android/MirrorLatencyAndAutoCompleteTest.kt", "kotlin", "Android 镜像评分与终端命令补全单元测试"),
    ("content/packs/compilers.lexer-parser/LICENSE", "text", "词法分析与递归下降语法解析知识包许可证"),
    ("content/packs/compilers.lexer-parser/manifest.json", "json", "词法分析与递归下降语法解析知识包清单"),
    ("content/packs/compilers.lexer-parser/content/topics.json", "json", "词法分析与递归下降语法解析知识包主题"),
    ("content/packs/compilers.lexer-parser/content/edges.json", "json", "词法分析与递归下降语法解析知识包依赖边"),
    ("content/packs/compilers.lexer-parser/content/terms.json", "json", "词法分析与递归下降语法解析知识包术语"),
    ("content/packs/compilers.lexer-parser/content/examples.json", "json", "词法分析与递归下降语法解析知识包示例"),
    ("content/packs/compilers.lexer-parser/content/paths.json", "json", "词法分析与递归下降语法解析知识包学习路径"),
    ("content/packs/compilers.lexer-parser/live-feed.json", "json", "词法分析与递归下降语法解析知识包实时更新流清单"),
    ("content/packs/databases.wal-recovery/LICENSE", "text", "预写日志 WAL 与 ARIES 崩溃恢复知识包许可证"),
    ("content/packs/databases.wal-recovery/manifest.json", "json", "预写日志 WAL 与 ARIES 崩溃恢复知识包清单"),
    ("content/packs/databases.wal-recovery/content/topics.json", "json", "预写日志 WAL 与 ARIES 崩溃恢复知识包主题"),
    ("content/packs/databases.wal-recovery/content/edges.json", "json", "预写日志 WAL 与 ARIES 崩溃恢复知识包依赖边"),
    ("content/packs/databases.wal-recovery/content/terms.json", "json", "预写日志 WAL 与 ARIES 崩溃恢复知识包术语"),
    ("content/packs/databases.wal-recovery/content/examples.json", "json", "预写日志 WAL 与 ARIES 崩溃恢复知识包示例"),
    ("content/packs/databases.wal-recovery/content/paths.json", "json", "预写日志 WAL 与 ARIES 崩溃恢复知识包学习路径"),
    ("content/packs/databases.wal-recovery/live-feed.json", "json", "预写日志 WAL 与 ARIES 崩溃恢复知识包实时更新流清单"),
    ("content/packs/networking.congestion-tcp/LICENSE", "text", "TCP 拥塞控制与流量调控知识包许可证"),
    ("content/packs/networking.congestion-tcp/manifest.json", "json", "TCP 拥塞控制与流量调控知识包清单"),
    ("content/packs/networking.congestion-tcp/content/topics.json", "json", "TCP 拥塞控制与流量调控知识包主题"),
    ("content/packs/networking.congestion-tcp/content/edges.json", "json", "TCP 拥塞控制与流量调控知识包依赖边"),
    ("content/packs/networking.congestion-tcp/content/terms.json", "json", "TCP 拥塞控制与流量调控知识包术语"),
    ("content/packs/networking.congestion-tcp/content/examples.json", "json", "TCP 拥塞控制与流量调控知识包示例"),
    ("content/packs/networking.congestion-tcp/content/paths.json", "json", "TCP 拥塞控制与流量调控知识包学习路径"),
    ("content/packs/networking.congestion-tcp/live-feed.json", "json", "TCP 拥塞控制与流量调控知识包实时更新流清单"),
    ("design/android/TopicAccessibilityLabelBuilder.kt", "kotlin", "Android TalkBack 无障碍节点语义描述构建器"),
    ("design/android/PackDiffSummarySheet.kt", "kotlin", "Android 知识包增量更新摘要弹窗组件"),
    ("design/android/TerminalOutputSearchFilter.kt", "kotlin", "Android 离线终端输出关键字过滤与行号定位工具"),
    ("design/android/AccessibilityAndOutputFilterTest.kt", "kotlin", "Android 无障碍语义与终端输出过滤单元测试"),
    ("content/packs/frontend.browser-eventloop/LICENSE", "text", "浏览器渲染管线与事件循环知识包许可证"),
    ("content/packs/frontend.browser-eventloop/manifest.json", "json", "浏览器渲染管线与事件循环知识包清单"),
    ("content/packs/frontend.browser-eventloop/content/topics.json", "json", "浏览器渲染管线与事件循环知识包主题"),
    ("content/packs/frontend.browser-eventloop/content/edges.json", "json", "浏览器渲染管线与事件循环知识包依赖边"),
    ("content/packs/frontend.browser-eventloop/content/terms.json", "json", "浏览器渲染管线与事件循环知识包术语"),
    ("content/packs/frontend.browser-eventloop/content/examples.json", "json", "浏览器渲染管线与事件循环知识包示例"),
    ("content/packs/frontend.browser-eventloop/content/paths.json", "json", "浏览器渲染管线与事件循环知识包学习路径"),
    ("content/packs/frontend.browser-eventloop/live-feed.json", "json", "浏览器渲染管线与事件循环知识包实时更新流清单"),
    ("content/packs/go.concurrency-gmp/LICENSE", "text", "Go 并发原语与 GMP 调度模型知识包许可证"),
    ("content/packs/go.concurrency-gmp/manifest.json", "json", "Go 并发原语与 GMP 调度模型知识包清单"),
    ("content/packs/go.concurrency-gmp/content/topics.json", "json", "Go 并发原语与 GMP 调度模型知识包主题"),
    ("content/packs/go.concurrency-gmp/content/edges.json", "json", "Go 并发原语与 GMP 调度模型知识包依赖边"),
    ("content/packs/go.concurrency-gmp/content/terms.json", "json", "Go 并发原语与 GMP 调度模型知识包术语"),
    ("content/packs/go.concurrency-gmp/content/examples.json", "json", "Go 并发原语与 GMP 调度模型知识包示例"),
    ("content/packs/go.concurrency-gmp/content/paths.json", "json", "Go 并发原语与 GMP 调度模型知识包学习路径"),
    ("content/packs/go.concurrency-gmp/live-feed.json", "json", "Go 并发原语与 GMP 调度模型知识包实时更新流清单"),
    ("content/packs/rust.lifetimes-async/LICENSE", "text", "Rust 生命周期标注与异步 Future知识包许可证"),
    ("content/packs/rust.lifetimes-async/manifest.json", "json", "Rust 生命周期标注与异步 Future知识包清单"),
    ("content/packs/rust.lifetimes-async/content/topics.json", "json", "Rust 生命周期标注与异步 Future知识包主题"),
    ("content/packs/rust.lifetimes-async/content/edges.json", "json", "Rust 生命周期标注与异步 Future知识包依赖边"),
    ("content/packs/rust.lifetimes-async/content/terms.json", "json", "Rust 生命周期标注与异步 Future知识包术语"),
    ("content/packs/rust.lifetimes-async/content/examples.json", "json", "Rust 生命周期标注与异步 Future知识包示例"),
    ("content/packs/rust.lifetimes-async/content/paths.json", "json", "Rust 生命周期标注与异步 Future知识包学习路径"),
    ("content/packs/rust.lifetimes-async/live-feed.json", "json", "Rust 生命周期标注与异步 Future知识包实时更新流清单"),
    ("content/packs/cloud.observability-tracing/LICENSE", "text", "分布式链路追踪与日志关联知识包许可证"),
    ("content/packs/cloud.observability-tracing/manifest.json", "json", "分布式链路追踪与日志关联知识包清单"),
    ("content/packs/cloud.observability-tracing/content/topics.json", "json", "分布式链路追踪与日志关联知识包主题"),
    ("content/packs/cloud.observability-tracing/content/edges.json", "json", "分布式链路追踪与日志关联知识包依赖边"),
    ("content/packs/cloud.observability-tracing/content/terms.json", "json", "分布式链路追踪与日志关联知识包术语"),
    ("content/packs/cloud.observability-tracing/content/examples.json", "json", "分布式链路追踪与日志关联知识包示例"),
    ("content/packs/cloud.observability-tracing/content/paths.json", "json", "分布式链路追踪与日志关联知识包学习路径"),
    ("content/packs/cloud.observability-tracing/live-feed.json", "json", "分布式链路追踪与日志关联知识包实时更新流清单"),
    ("content/packs/testing.mutation-chaos/LICENSE", "text", "变异测试与混沌工程知识包许可证"),
    ("content/packs/testing.mutation-chaos/manifest.json", "json", "变异测试与混沌工程知识包清单"),
    ("content/packs/testing.mutation-chaos/content/topics.json", "json", "变异测试与混沌工程知识包主题"),
    ("content/packs/testing.mutation-chaos/content/edges.json", "json", "变异测试与混沌工程知识包依赖边"),
    ("content/packs/testing.mutation-chaos/content/terms.json", "json", "变异测试与混沌工程知识包术语"),
    ("content/packs/testing.mutation-chaos/content/examples.json", "json", "变异测试与混沌工程知识包示例"),
    ("content/packs/testing.mutation-chaos/content/paths.json", "json", "变异测试与混沌工程知识包学习路径"),
    ("content/packs/testing.mutation-chaos/live-feed.json", "json", "变异测试与混沌工程知识包实时更新流清单"),
    ("content/packs/data.lakehouse-iceberg/LICENSE", "text", "数据湖仓表格式与 Iceberg 原理知识包许可证"),
    ("content/packs/data.lakehouse-iceberg/manifest.json", "json", "数据湖仓表格式与 Iceberg 原理知识包清单"),
    ("content/packs/data.lakehouse-iceberg/content/topics.json", "json", "数据湖仓表格式与 Iceberg 原理知识包主题"),
    ("content/packs/data.lakehouse-iceberg/content/edges.json", "json", "数据湖仓表格式与 Iceberg 原理知识包依赖边"),
    ("content/packs/data.lakehouse-iceberg/content/terms.json", "json", "数据湖仓表格式与 Iceberg 原理知识包术语"),
    ("content/packs/data.lakehouse-iceberg/content/examples.json", "json", "数据湖仓表格式与 Iceberg 原理知识包示例"),
    ("content/packs/data.lakehouse-iceberg/content/paths.json", "json", "数据湖仓表格式与 Iceberg 原理知识包学习路径"),
    ("content/packs/data.lakehouse-iceberg/live-feed.json", "json", "数据湖仓表格式与 Iceberg 原理知识包实时更新流清单"),
    ("design/android/PackCatalogBatchSelector.kt", "kotlin", "Android 知识包批量选择与下载体积预估管理器"),
    ("design/android/TopicStudyNoteSearchEngine.kt", "kotlin", "Android 本地学习笔记关键字与标签联合检索引擎"),
    ("design/android/TerminalEnvironmentSanitizer.kt", "kotlin", "Android 离线终端环境变量白名单过滤脱敏工具"),
    ("design/android/NoteSearchAndSanitizerTest.kt", "kotlin", "Android 笔记联合检索与终端环境脱敏单元测试"),
    ("content/packs/frontend.css-layout-wasm/LICENSE", "text", "CSS 现代布局与 WebAssembly 性能知识包许可证"),
    ("content/packs/frontend.css-layout-wasm/manifest.json", "json", "CSS 现代布局与 WebAssembly 性能知识包清单"),
    ("content/packs/frontend.css-layout-wasm/content/topics.json", "json", "CSS 现代布局与 WebAssembly 性能知识包主题"),
    ("content/packs/frontend.css-layout-wasm/content/edges.json", "json", "CSS 现代布局与 WebAssembly 性能知识包依赖边"),
    ("content/packs/frontend.css-layout-wasm/content/terms.json", "json", "CSS 现代布局与 WebAssembly 性能知识包术语"),
    ("content/packs/frontend.css-layout-wasm/content/examples.json", "json", "CSS 现代布局与 WebAssembly 性能知识包示例"),
    ("content/packs/frontend.css-layout-wasm/content/paths.json", "json", "CSS 现代布局与 WebAssembly 性能知识包学习路径"),
    ("content/packs/frontend.css-layout-wasm/live-feed.json", "json", "CSS 现代布局与 WebAssembly 性能知识包实时更新流清单"),
    ("content/packs/graphics.shaders-pipeline/LICENSE", "text", "计算机图形学与着色器管线知识包许可证"),
    ("content/packs/graphics.shaders-pipeline/manifest.json", "json", "计算机图形学与着色器管线知识包清单"),
    ("content/packs/graphics.shaders-pipeline/content/topics.json", "json", "计算机图形学与着色器管线知识包主题"),
    ("content/packs/graphics.shaders-pipeline/content/edges.json", "json", "计算机图形学与着色器管线知识包依赖边"),
    ("content/packs/graphics.shaders-pipeline/content/terms.json", "json", "计算机图形学与着色器管线知识包术语"),
    ("content/packs/graphics.shaders-pipeline/content/examples.json", "json", "计算机图形学与着色器管线知识包示例"),
    ("content/packs/graphics.shaders-pipeline/content/paths.json", "json", "计算机图形学与着色器管线知识包学习路径"),
    ("content/packs/graphics.shaders-pipeline/live-feed.json", "json", "计算机图形学与着色器管线知识包实时更新流清单"),
    ("content/packs/systems.jvm-bytecode-gc/LICENSE", "text", "JVM 字节码与垃圾回收机制知识包许可证"),
    ("content/packs/systems.jvm-bytecode-gc/manifest.json", "json", "JVM 字节码与垃圾回收机制知识包清单"),
    ("content/packs/systems.jvm-bytecode-gc/content/topics.json", "json", "JVM 字节码与垃圾回收机制知识包主题"),
    ("content/packs/systems.jvm-bytecode-gc/content/edges.json", "json", "JVM 字节码与垃圾回收机制知识包依赖边"),
    ("content/packs/systems.jvm-bytecode-gc/content/terms.json", "json", "JVM 字节码与垃圾回收机制知识包术语"),
    ("content/packs/systems.jvm-bytecode-gc/content/examples.json", "json", "JVM 字节码与垃圾回收机制知识包示例"),
    ("content/packs/systems.jvm-bytecode-gc/content/paths.json", "json", "JVM 字节码与垃圾回收机制知识包学习路径"),
    ("content/packs/systems.jvm-bytecode-gc/live-feed.json", "json", "JVM 字节码与垃圾回收机制知识包实时更新流清单"),
    ("content/packs/systems.cpp-raii-move/LICENSE", "text", "现代 C++ RAII 与移动语义知识包许可证"),
    ("content/packs/systems.cpp-raii-move/manifest.json", "json", "现代 C++ RAII 与移动语义知识包清单"),
    ("content/packs/systems.cpp-raii-move/content/topics.json", "json", "现代 C++ RAII 与移动语义知识包主题"),
    ("content/packs/systems.cpp-raii-move/content/edges.json", "json", "现代 C++ RAII 与移动语义知识包依赖边"),
    ("content/packs/systems.cpp-raii-move/content/terms.json", "json", "现代 C++ RAII 与移动语义知识包术语"),
    ("content/packs/systems.cpp-raii-move/content/examples.json", "json", "现代 C++ RAII 与移动语义知识包示例"),
    ("content/packs/systems.cpp-raii-move/content/paths.json", "json", "现代 C++ RAII 与移动语义知识包学习路径"),
    ("content/packs/systems.cpp-raii-move/live-feed.json", "json", "现代 C++ RAII 与移动语义知识包实时更新流清单"),
    ("content/packs/media.video-codecs-hls/LICENSE", "text", "音视频编解码与流媒体传输知识包许可证"),
    ("content/packs/media.video-codecs-hls/manifest.json", "json", "音视频编解码与流媒体传输知识包清单"),
    ("content/packs/media.video-codecs-hls/content/topics.json", "json", "音视频编解码与流媒体传输知识包主题"),
    ("content/packs/media.video-codecs-hls/content/edges.json", "json", "音视频编解码与流媒体传输知识包依赖边"),
    ("content/packs/media.video-codecs-hls/content/terms.json", "json", "音视频编解码与流媒体传输知识包术语"),
    ("content/packs/media.video-codecs-hls/content/examples.json", "json", "音视频编解码与流媒体传输知识包示例"),
    ("content/packs/media.video-codecs-hls/content/paths.json", "json", "音视频编解码与流媒体传输知识包学习路径"),
    ("content/packs/media.video-codecs-hls/live-feed.json", "json", "音视频编解码与流媒体传输知识包实时更新流清单"),
    ("content/packs/iot.embedded-mqtt-rtos/LICENSE", "text", "嵌入式 RTOS 与物联网 MQTT 协议知识包许可证"),
    ("content/packs/iot.embedded-mqtt-rtos/manifest.json", "json", "嵌入式 RTOS 与物联网 MQTT 协议知识包清单"),
    ("content/packs/iot.embedded-mqtt-rtos/content/topics.json", "json", "嵌入式 RTOS 与物联网 MQTT 协议知识包主题"),
    ("content/packs/iot.embedded-mqtt-rtos/content/edges.json", "json", "嵌入式 RTOS 与物联网 MQTT 协议知识包依赖边"),
    ("content/packs/iot.embedded-mqtt-rtos/content/terms.json", "json", "嵌入式 RTOS 与物联网 MQTT 协议知识包术语"),
    ("content/packs/iot.embedded-mqtt-rtos/content/examples.json", "json", "嵌入式 RTOS 与物联网 MQTT 协议知识包示例"),
    ("content/packs/iot.embedded-mqtt-rtos/content/paths.json", "json", "嵌入式 RTOS 与物联网 MQTT 协议知识包学习路径"),
    ("content/packs/iot.embedded-mqtt-rtos/live-feed.json", "json", "嵌入式 RTOS 与物联网 MQTT 协议知识包实时更新流清单"),
    ("design/android/PackDependencyCycleDetector.kt", "kotlin", "Android 知识包依赖环三色 DFS 检测器"),
    ("design/android/TopicMasteryMilestoneCard.kt", "kotlin", "Android 学习里程碑进度卡片组件"),
    ("design/android/TerminalCommandAliasResolver.kt", "kotlin", "Android 离线终端命令别名展开解析器"),
    ("design/android/CycleDetectorAndAliasTest.kt", "kotlin", "Android 依赖环检测与终端别名解析单元测试"),
    ("content/packs/kotlin.multiplatform-kmp/LICENSE", "text", "Kotlin Multiplatform 跨端共享架构知识包许可证"),
    ("content/packs/kotlin.multiplatform-kmp/manifest.json", "json", "Kotlin Multiplatform 跨端共享架构知识包清单"),
    ("content/packs/kotlin.multiplatform-kmp/content/topics.json", "json", "Kotlin Multiplatform 跨端共享架构知识包主题"),
    ("content/packs/kotlin.multiplatform-kmp/content/edges.json", "json", "Kotlin Multiplatform 跨端共享架构知识包依赖边"),
    ("content/packs/kotlin.multiplatform-kmp/content/terms.json", "json", "Kotlin Multiplatform 跨端共享架构知识包术语"),
    ("content/packs/kotlin.multiplatform-kmp/content/examples.json", "json", "Kotlin Multiplatform 跨端共享架构知识包示例"),
    ("content/packs/kotlin.multiplatform-kmp/content/paths.json", "json", "Kotlin Multiplatform 跨端共享架构知识包学习路径"),
    ("content/packs/kotlin.multiplatform-kmp/live-feed.json", "json", "Kotlin Multiplatform 跨端共享架构知识包实时更新流清单"),
    ("content/packs/python.async-typing-gil/LICENSE", "text", "Python 异步协程、类型系统与 GIL 演进知识包许可证"),
    ("content/packs/python.async-typing-gil/manifest.json", "json", "Python 异步协程、类型系统与 GIL 演进知识包清单"),
    ("content/packs/python.async-typing-gil/content/topics.json", "json", "Python 异步协程、类型系统与 GIL 演进知识包主题"),
    ("content/packs/python.async-typing-gil/content/edges.json", "json", "Python 异步协程、类型系统与 GIL 演进知识包依赖边"),
    ("content/packs/python.async-typing-gil/content/terms.json", "json", "Python 异步协程、类型系统与 GIL 演进知识包术语"),
    ("content/packs/python.async-typing-gil/content/examples.json", "json", "Python 异步协程、类型系统与 GIL 演进知识包示例"),
    ("content/packs/python.async-typing-gil/content/paths.json", "json", "Python 异步协程、类型系统与 GIL 演进知识包学习路径"),
    ("content/packs/python.async-typing-gil/live-feed.json", "json", "Python 异步协程、类型系统与 GIL 演进知识包实时更新流清单"),
    ("content/packs/ts.type-gymnastics/LICENSE", "text", "TypeScript 类型体操与条件推断知识包许可证"),
    ("content/packs/ts.type-gymnastics/manifest.json", "json", "TypeScript 类型体操与条件推断知识包清单"),
    ("content/packs/ts.type-gymnastics/content/topics.json", "json", "TypeScript 类型体操与条件推断知识包主题"),
    ("content/packs/ts.type-gymnastics/content/edges.json", "json", "TypeScript 类型体操与条件推断知识包依赖边"),
    ("content/packs/ts.type-gymnastics/content/terms.json", "json", "TypeScript 类型体操与条件推断知识包术语"),
    ("content/packs/ts.type-gymnastics/content/examples.json", "json", "TypeScript 类型体操与条件推断知识包示例"),
    ("content/packs/ts.type-gymnastics/content/paths.json", "json", "TypeScript 类型体操与条件推断知识包学习路径"),
    ("content/packs/ts.type-gymnastics/live-feed.json", "json", "TypeScript 类型体操与条件推断知识包实时更新流清单"),
    ("content/packs/security.zero-knowledge-mpc/LICENSE", "text", "零知识证明与安全多方计算基础知识包许可证"),
    ("content/packs/security.zero-knowledge-mpc/manifest.json", "json", "零知识证明与安全多方计算基础知识包清单"),
    ("content/packs/security.zero-knowledge-mpc/content/topics.json", "json", "零知识证明与安全多方计算基础知识包主题"),
    ("content/packs/security.zero-knowledge-mpc/content/edges.json", "json", "零知识证明与安全多方计算基础知识包依赖边"),
    ("content/packs/security.zero-knowledge-mpc/content/terms.json", "json", "零知识证明与安全多方计算基础知识包术语"),
    ("content/packs/security.zero-knowledge-mpc/content/examples.json", "json", "零知识证明与安全多方计算基础知识包示例"),
    ("content/packs/security.zero-knowledge-mpc/content/paths.json", "json", "零知识证明与安全多方计算基础知识包学习路径"),
    ("content/packs/security.zero-knowledge-mpc/live-feed.json", "json", "零知识证明与安全多方计算基础知识包实时更新流清单"),
    ("content/packs/ai.agents-mcp-evals/LICENSE", "text", "AI Agent 工具调用与多智能体评测知识包许可证"),
    ("content/packs/ai.agents-mcp-evals/manifest.json", "json", "AI Agent 工具调用与多智能体评测知识包清单"),
    ("content/packs/ai.agents-mcp-evals/content/topics.json", "json", "AI Agent 工具调用与多智能体评测知识包主题"),
    ("content/packs/ai.agents-mcp-evals/content/edges.json", "json", "AI Agent 工具调用与多智能体评测知识包依赖边"),
    ("content/packs/ai.agents-mcp-evals/content/terms.json", "json", "AI Agent 工具调用与多智能体评测知识包术语"),
    ("content/packs/ai.agents-mcp-evals/content/examples.json", "json", "AI Agent 工具调用与多智能体评测知识包示例"),
    ("content/packs/ai.agents-mcp-evals/content/paths.json", "json", "AI Agent 工具调用与多智能体评测知识包学习路径"),
    ("content/packs/ai.agents-mcp-evals/live-feed.json", "json", "AI Agent 工具调用与多智能体评测知识包实时更新流清单"),
    ("content/packs/systems.ebpf-xdp-tracing/LICENSE", "text", "eBPF 内核可编程与 XDP 网络知识包许可证"),
    ("content/packs/systems.ebpf-xdp-tracing/manifest.json", "json", "eBPF 内核可编程与 XDP 网络知识包清单"),
    ("content/packs/systems.ebpf-xdp-tracing/content/topics.json", "json", "eBPF 内核可编程与 XDP 网络知识包主题"),
    ("content/packs/systems.ebpf-xdp-tracing/content/edges.json", "json", "eBPF 内核可编程与 XDP 网络知识包依赖边"),
    ("content/packs/systems.ebpf-xdp-tracing/content/terms.json", "json", "eBPF 内核可编程与 XDP 网络知识包术语"),
    ("content/packs/systems.ebpf-xdp-tracing/content/examples.json", "json", "eBPF 内核可编程与 XDP 网络知识包示例"),
    ("content/packs/systems.ebpf-xdp-tracing/content/paths.json", "json", "eBPF 内核可编程与 XDP 网络知识包学习路径"),
    ("content/packs/systems.ebpf-xdp-tracing/live-feed.json", "json", "eBPF 内核可编程与 XDP 网络知识包实时更新流清单"),
    ("design/android/PackCatalogRecommendationScorer.kt", "kotlin", "Android 知识包推荐综合打分排序器"),
    ("design/android/TopicLearningVelocityBanner.kt", "kotlin", "Android 学习速率与千节点里程碑预测横幅"),
    ("design/android/TerminalSnippetHistoryRing.kt", "kotlin", "Android 离线终端去重环形历史命令缓冲区"),
    ("design/android/RecommendationAndHistoryRingTest.kt", "kotlin", "Android 推荐打分与终端环形历史单元测试"),
    ("content/packs/functional.types-monads/LICENSE", "text", "函数式类型系统、函子与 Monad知识包许可证"),
    ("content/packs/functional.types-monads/manifest.json", "json", "函数式类型系统、函子与 Monad知识包清单"),
    ("content/packs/functional.types-monads/content/topics.json", "json", "函数式类型系统、函子与 Monad知识包主题"),
    ("content/packs/functional.types-monads/content/edges.json", "json", "函数式类型系统、函子与 Monad知识包依赖边"),
    ("content/packs/functional.types-monads/content/terms.json", "json", "函数式类型系统、函子与 Monad知识包术语"),
    ("content/packs/functional.types-monads/content/examples.json", "json", "函数式类型系统、函子与 Monad知识包示例"),
    ("content/packs/functional.types-monads/content/paths.json", "json", "函数式类型系统、函子与 Monad知识包学习路径"),
    ("content/packs/functional.types-monads/live-feed.json", "json", "函数式类型系统、函子与 Monad知识包实时更新流清单"),
    ("content/packs/distributed.crdt-gossip/LICENSE", "text", "CRDT 无冲突复制与 Gossip 协议知识包许可证"),
    ("content/packs/distributed.crdt-gossip/manifest.json", "json", "CRDT 无冲突复制与 Gossip 协议知识包清单"),
    ("content/packs/distributed.crdt-gossip/content/topics.json", "json", "CRDT 无冲突复制与 Gossip 协议知识包主题"),
    ("content/packs/distributed.crdt-gossip/content/edges.json", "json", "CRDT 无冲突复制与 Gossip 协议知识包依赖边"),
    ("content/packs/distributed.crdt-gossip/content/terms.json", "json", "CRDT 无冲突复制与 Gossip 协议知识包术语"),
    ("content/packs/distributed.crdt-gossip/content/examples.json", "json", "CRDT 无冲突复制与 Gossip 协议知识包示例"),
    ("content/packs/distributed.crdt-gossip/content/paths.json", "json", "CRDT 无冲突复制与 Gossip 协议知识包学习路径"),
    ("content/packs/distributed.crdt-gossip/live-feed.json", "json", "CRDT 无冲突复制与 Gossip 协议知识包实时更新流清单"),
    ("content/packs/ml.optimizers-training/LICENSE", "text", "深度学习优化器与训练稳定性知识包许可证"),
    ("content/packs/ml.optimizers-training/manifest.json", "json", "深度学习优化器与训练稳定性知识包清单"),
    ("content/packs/ml.optimizers-training/content/topics.json", "json", "深度学习优化器与训练稳定性知识包主题"),
    ("content/packs/ml.optimizers-training/content/edges.json", "json", "深度学习优化器与训练稳定性知识包依赖边"),
    ("content/packs/ml.optimizers-training/content/terms.json", "json", "深度学习优化器与训练稳定性知识包术语"),
    ("content/packs/ml.optimizers-training/content/examples.json", "json", "深度学习优化器与训练稳定性知识包示例"),
    ("content/packs/ml.optimizers-training/content/paths.json", "json", "深度学习优化器与训练稳定性知识包学习路径"),
    ("content/packs/ml.optimizers-training/live-feed.json", "json", "深度学习优化器与训练稳定性知识包实时更新流清单"),
    ("content/packs/android.performance-baseline/LICENSE", "text", "Android 启动优化、Baseline Profiles 与 R8知识包许可证"),
    ("content/packs/android.performance-baseline/manifest.json", "json", "Android 启动优化、Baseline Profiles 与 R8知识包清单"),
    ("content/packs/android.performance-baseline/content/topics.json", "json", "Android 启动优化、Baseline Profiles 与 R8知识包主题"),
    ("content/packs/android.performance-baseline/content/edges.json", "json", "Android 启动优化、Baseline Profiles 与 R8知识包依赖边"),
    ("content/packs/android.performance-baseline/content/terms.json", "json", "Android 启动优化、Baseline Profiles 与 R8知识包术语"),
    ("content/packs/android.performance-baseline/content/examples.json", "json", "Android 启动优化、Baseline Profiles 与 R8知识包示例"),
    ("content/packs/android.performance-baseline/content/paths.json", "json", "Android 启动优化、Baseline Profiles 与 R8知识包学习路径"),
    ("content/packs/android.performance-baseline/live-feed.json", "json", "Android 启动优化、Baseline Profiles 与 R8知识包实时更新流清单"),
    ("content/packs/storage.nvme-io-uring/LICENSE", "text", "现代存储栈、NVMe 与写放大知识包许可证"),
    ("content/packs/storage.nvme-io-uring/manifest.json", "json", "现代存储栈、NVMe 与写放大知识包清单"),
    ("content/packs/storage.nvme-io-uring/content/topics.json", "json", "现代存储栈、NVMe 与写放大知识包主题"),
    ("content/packs/storage.nvme-io-uring/content/edges.json", "json", "现代存储栈、NVMe 与写放大知识包依赖边"),
    ("content/packs/storage.nvme-io-uring/content/terms.json", "json", "现代存储栈、NVMe 与写放大知识包术语"),
    ("content/packs/storage.nvme-io-uring/content/examples.json", "json", "现代存储栈、NVMe 与写放大知识包示例"),
    ("content/packs/storage.nvme-io-uring/content/paths.json", "json", "现代存储栈、NVMe 与写放大知识包学习路径"),
    ("content/packs/storage.nvme-io-uring/live-feed.json", "json", "现代存储栈、NVMe 与写放大知识包实时更新流清单"),
    ("content/packs/security.hardware-tee/LICENSE", "text", "硬件可信执行环境 TEE 与机密计算知识包许可证"),
    ("content/packs/security.hardware-tee/manifest.json", "json", "硬件可信执行环境 TEE 与机密计算知识包清单"),
    ("content/packs/security.hardware-tee/content/topics.json", "json", "硬件可信执行环境 TEE 与机密计算知识包主题"),
    ("content/packs/security.hardware-tee/content/edges.json", "json", "硬件可信执行环境 TEE 与机密计算知识包依赖边"),
    ("content/packs/security.hardware-tee/content/terms.json", "json", "硬件可信执行环境 TEE 与机密计算知识包术语"),
    ("content/packs/security.hardware-tee/content/examples.json", "json", "硬件可信执行环境 TEE 与机密计算知识包示例"),
    ("content/packs/security.hardware-tee/content/paths.json", "json", "硬件可信执行环境 TEE 与机密计算知识包学习路径"),
    ("content/packs/security.hardware-tee/live-feed.json", "json", "硬件可信执行环境 TEE 与机密计算知识包实时更新流清单"),
    ("design/android/PackStorageBudgetPlanner.kt", "kotlin", "Android 离线下载存储预算规划器"),
    ("design/android/TopicQuizDifficultyBadge.kt", "kotlin", "Android 测验难度与耗时胶囊徽章组件"),
    ("design/android/TerminalExitCodeFormatter.kt", "kotlin", "Android 离线终端进程退出码诊断格式化器"),
    ("design/android/StorageBudgetAndExitCodeTest.kt", "kotlin", "Android 存储预算与退出码诊断单元测试"),
    ("content/packs/math.numerical-methods/LICENSE", "text", "数值计算方法与常微分求解知识包许可证"),
    ("content/packs/math.numerical-methods/manifest.json", "json", "数值计算方法与常微分求解知识包清单"),
    ("content/packs/math.numerical-methods/content/topics.json", "json", "数值计算方法与常微分求解知识包主题"),
    ("content/packs/math.numerical-methods/content/edges.json", "json", "数值计算方法与常微分求解知识包依赖边"),
    ("content/packs/math.numerical-methods/content/terms.json", "json", "数值计算方法与常微分求解知识包术语"),
    ("content/packs/math.numerical-methods/content/examples.json", "json", "数值计算方法与常微分求解知识包示例"),
    ("content/packs/math.numerical-methods/content/paths.json", "json", "数值计算方法与常微分求解知识包学习路径"),
    ("content/packs/math.numerical-methods/live-feed.json", "json", "数值计算方法与常微分求解知识包实时更新流清单"),
    ("content/packs/distributed.blockchain-merkle/LICENSE", "text", "区块链状态树、UTXO 与权益证明知识包许可证"),
    ("content/packs/distributed.blockchain-merkle/manifest.json", "json", "区块链状态树、UTXO 与权益证明知识包清单"),
    ("content/packs/distributed.blockchain-merkle/content/topics.json", "json", "区块链状态树、UTXO 与权益证明知识包主题"),
    ("content/packs/distributed.blockchain-merkle/content/edges.json", "json", "区块链状态树、UTXO 与权益证明知识包依赖边"),
    ("content/packs/distributed.blockchain-merkle/content/terms.json", "json", "区块链状态树、UTXO 与权益证明知识包术语"),
    ("content/packs/distributed.blockchain-merkle/content/examples.json", "json", "区块链状态树、UTXO 与权益证明知识包示例"),
    ("content/packs/distributed.blockchain-merkle/content/paths.json", "json", "区块链状态树、UTXO 与权益证明知识包学习路径"),
    ("content/packs/distributed.blockchain-merkle/live-feed.json", "json", "区块链状态树、UTXO 与权益证明知识包实时更新流清单"),
    ("content/packs/media.dsp-audio-fft/LICENSE", "text", "数字信号处理 DSP 与傅里叶变换知识包许可证"),
    ("content/packs/media.dsp-audio-fft/manifest.json", "json", "数字信号处理 DSP 与傅里叶变换知识包清单"),
    ("content/packs/media.dsp-audio-fft/content/topics.json", "json", "数字信号处理 DSP 与傅里叶变换知识包主题"),
    ("content/packs/media.dsp-audio-fft/content/edges.json", "json", "数字信号处理 DSP 与傅里叶变换知识包依赖边"),
    ("content/packs/media.dsp-audio-fft/content/terms.json", "json", "数字信号处理 DSP 与傅里叶变换知识包术语"),
    ("content/packs/media.dsp-audio-fft/content/examples.json", "json", "数字信号处理 DSP 与傅里叶变换知识包示例"),
    ("content/packs/media.dsp-audio-fft/content/paths.json", "json", "数字信号处理 DSP 与傅里叶变换知识包学习路径"),
    ("content/packs/media.dsp-audio-fft/live-feed.json", "json", "数字信号处理 DSP 与傅里叶变换知识包实时更新流清单"),
    ("content/packs/algorithms.spatial-geohash/LICENSE", "text", "空间索引、Geohash 与四叉树知识包许可证"),
    ("content/packs/algorithms.spatial-geohash/manifest.json", "json", "空间索引、Geohash 与四叉树知识包清单"),
    ("content/packs/algorithms.spatial-geohash/content/topics.json", "json", "空间索引、Geohash 与四叉树知识包主题"),
    ("content/packs/algorithms.spatial-geohash/content/edges.json", "json", "空间索引、Geohash 与四叉树知识包依赖边"),
    ("content/packs/algorithms.spatial-geohash/content/terms.json", "json", "空间索引、Geohash 与四叉树知识包术语"),
    ("content/packs/algorithms.spatial-geohash/content/examples.json", "json", "空间索引、Geohash 与四叉树知识包示例"),
    ("content/packs/algorithms.spatial-geohash/content/paths.json", "json", "空间索引、Geohash 与四叉树知识包学习路径"),
    ("content/packs/algorithms.spatial-geohash/live-feed.json", "json", "空间索引、Geohash 与四叉树知识包实时更新流清单"),
    ("content/packs/databases.columnar-vectorized/LICENSE", "text", "列式存储、向量化执行与压缩知识包许可证"),
    ("content/packs/databases.columnar-vectorized/manifest.json", "json", "列式存储、向量化执行与压缩知识包清单"),
    ("content/packs/databases.columnar-vectorized/content/topics.json", "json", "列式存储、向量化执行与压缩知识包主题"),
    ("content/packs/databases.columnar-vectorized/content/edges.json", "json", "列式存储、向量化执行与压缩知识包依赖边"),
    ("content/packs/databases.columnar-vectorized/content/terms.json", "json", "列式存储、向量化执行与压缩知识包术语"),
    ("content/packs/databases.columnar-vectorized/content/examples.json", "json", "列式存储、向量化执行与压缩知识包示例"),
    ("content/packs/databases.columnar-vectorized/content/paths.json", "json", "列式存储、向量化执行与压缩知识包学习路径"),
    ("content/packs/databases.columnar-vectorized/live-feed.json", "json", "列式存储、向量化执行与压缩知识包实时更新流清单"),
    ("content/packs/compilers.llvm-ir-passes/LICENSE", "text", "LLVM IR 中间表示与经典优化 Pass知识包许可证"),
    ("content/packs/compilers.llvm-ir-passes/manifest.json", "json", "LLVM IR 中间表示与经典优化 Pass知识包清单"),
    ("content/packs/compilers.llvm-ir-passes/content/topics.json", "json", "LLVM IR 中间表示与经典优化 Pass知识包主题"),
    ("content/packs/compilers.llvm-ir-passes/content/edges.json", "json", "LLVM IR 中间表示与经典优化 Pass知识包依赖边"),
    ("content/packs/compilers.llvm-ir-passes/content/terms.json", "json", "LLVM IR 中间表示与经典优化 Pass知识包术语"),
    ("content/packs/compilers.llvm-ir-passes/content/examples.json", "json", "LLVM IR 中间表示与经典优化 Pass知识包示例"),
    ("content/packs/compilers.llvm-ir-passes/content/paths.json", "json", "LLVM IR 中间表示与经典优化 Pass知识包学习路径"),
    ("content/packs/compilers.llvm-ir-passes/live-feed.json", "json", "LLVM IR 中间表示与经典优化 Pass知识包实时更新流清单"),
    ("content/seed/core.seed/LICENSE", "text", "种子包草稿许可声明"),
    ("design/graph/knowledge-cloud-expanded.svg", "svg", "知识云图展开态示意"),
    ("design/previews/app-home-light.svg", "svg", "学习首页浅色预览"),
    ("design/previews/app-home-dark.svg", "svg", "学习首页深色预览"),
    ("design/illustrations/empty-state-mono.svg", "svg", "品牌空状态单色插画"),
    ("design/previews/app-topic-detail-light.svg", "svg", "节点详情与双语语法浅色预览"),
    ("design/previews/app-terminal-dark.svg", "svg", "安全终端深色预览"),
    ("design/previews/app-dictionary-light.svg", "svg", "中英词典与模糊检索浅色预览"),
    ("design/previews/app-ai-assistant-light.svg", "svg", "AI 助手浅色预览"),
    ("design/illustrations/offline-state-mono.svg", "svg", "离线状态单色墨猫插画"),
    ("design/previews/app-onboarding-light.svg", "svg", "首次启动三段短引导浅色预览"),
    ("design/previews/app-packs-light.svg", "svg", "知识包与插件管理浅色预览"),
    ("design/previews/app-motion-cloud-states.svg", "svg", "知识云图四态动效与墨猫微交互预览"),
    ("design/previews/app-update-channel-light.svg", "svg", "App 内更新渠道浅色预览"),
    ("design/previews/app-achievements-light.svg", "svg", "墨迹成就与学习统计浅色预览"),
    ("design/illustrations/error-state-mono.svg", "svg", "错误与校验失败单色墨猫插画"),
    ("design/previews/app-splash-light.svg", "svg", "玄猫格致浅色开屏动画预览"),
    ("design/previews/app-splash-dark.svg", "svg", "玄猫格致深色开屏动画预览"),
    ("design/previews/app-live-sync-light.svg", "svg", "知识库实时更新浅色预览"),
    ("design/previews/app-tablet-split-light.svg", "svg", "平板大屏双栏布局浅色预览"),
    ("design/previews/app-terminal-diagnostics-dark.svg", "svg", "终端语法错误诊断深色预览"),
]

# 二进制预览只进入压缩包，不嵌入 Markdown 代码围栏。
BINARY_FILES = [
    "design/previews/icon-1024.png",
    "design/previews/icon-192.png",
    "design/previews/icon-48.png",
    "design/previews/knowledge-cloud.png",
    "design/previews/knowledge-cloud-expanded.png",
    "design/previews/app-home-light.png",
    "design/previews/app-home-dark.png",
    "design/previews/empty-state-mono.png",
    "design/previews/icon-512.png",
    "design/previews/icon-96.png",
    "design/previews/app-topic-detail-light.png",
    "design/previews/app-terminal-dark.png",
    "design/previews/app-dictionary-light.png",
    "design/previews/app-ai-assistant-light.png",
    "design/previews/offline-state-mono.png",
    "design/previews/app-onboarding-light.png",
    "design/previews/app-packs-light.png",
    "design/previews/app-motion-cloud-states.png",
    "design/previews/app-update-channel-light.png",
    "design/previews/app-achievements-light.png",
    "design/previews/error-state-mono.png",
    "design/previews/app-splash-light.png",
    "design/previews/app-splash-dark.png",
    "design/previews/app-live-sync-light.png",
    "design/previews/app-tablet-split-light.png",
    "design/previews/app-terminal-diagnostics-dark.png",
]

EXPECTED_VERSION = "v0.72.0"
EXPECTED_TASKS = 90
EXPECTED_SECTIONS = len(SOURCE_ORDER)

# 标记以拼接方式构造：附录会收录本脚本源码，完整字面量若出现在源码中，
# 会让「标记唯一」校验把源码字符串误当成第二个分隔符。
_MARK_PREFIX = "<!-- CODETREE-"
APPENDIX_START = _MARK_PREFIX + "APPENDIX:START -->"
APPENDIX_END = _MARK_PREFIX + "APPENDIX:END -->"
APPENDIX_TITLE = "附录 A. 工程与设计资产（按原样合并）"

LINK_RE = re.compile(r"\[([^\]]+)\]\(([^)]+)\)")
ANCHOR_ID_RE = re.compile(r'<a id="([^"]+)"></a>')
REF_RE = re.compile(r"\]\(#(src-[^)]+)\)")
TASK_ID_RE = re.compile(r"CT-\d{3}-\d{2}")
TASK_ROW_RE = re.compile(r"^\| (CT-\d{3}-\d{2}) \|", re.M)
RELATIVE_LINK_RE = re.compile(r"\]\((?!#|https?://|mailto:)[^)]+\)")

FORBIDDEN_PATTERNS = [
    ("动机条件式禁止", r"不得(?:为了|为).{0,20}而"),
    ("动机条件式禁止", r"不能(?:为了|为).{0,20}而"),
    ("动机条件式禁止", r"不为.{0,20}而"),
    ("理由条件式禁止", r"不得(?:以|借).{0,20}为由"),
    ("理由条件式禁止", r"不能(?:以|借).{0,20}为由"),
    ("开脱措辞", r"用户多半|省事心理|用户要求的审批闸"),
    (
        "延后转嫁措辞",
        r"若需要|如需|回头再说|这步看你|你定|待你|你告诉我|请你确认|你这边|要不要我|告诉我即可|不阻塞当前",
    ),
]


def slug(path_text: str) -> str:
    """把源文档路径转换成稳定的章节锚点。"""
    return "src-" + re.sub(r"[^a-z0-9]+", "-", path_text.lower()).strip("-")


def resolve_relative(source_path: str, target: str) -> str | None:
    """把 Markdown 链接目标解析为项目根目录内的相对路径。"""
    path_part = target.split("#")[0]
    if not path_part:
        return None
    candidate = (ROOT / Path(source_path).parent / path_part).resolve()
    try:
        return str(candidate.relative_to(ROOT))
    except ValueError:
        return None


def rewrite_links(source_path: str, text: str, anchors: dict[str, str]) -> str:
    """把跨文档相对链接重写为合集内锚点。"""
    def replace(match: re.Match[str]) -> str:
        label = match.group(1)
        target = match.group(2)
        if target.startswith(("http://", "https://", "mailto:", "#")):
            return match.group(0)
        relative = resolve_relative(source_path, target)
        if relative is None or relative not in anchors:
            return match.group(0)
        return "[" + label + "](#" + anchors[relative] + ")"

    return LINK_RE.sub(replace, text)


def lower_headings(text: str) -> str:
    """把源文档标题整体下移两级，代码块内的 # 保持原样。"""
    output: list[str] = []
    in_fence = False
    for line in text.splitlines():
        if line.startswith("```") or line.startswith("~~~"):
            in_fence = not in_fence
            output.append(line)
            continue
        match = re.match(r"^(#{1,6})(\s+)(.*)$", line) if not in_fence else None
        if match:
            level = min(len(match.group(1)) + 2, 6)
            output.append("#" * level + match.group(2) + match.group(3))
        else:
            output.append(line)
    return "\n".join(output)


def fence_for(content: str) -> str:
    """按内容中最长反引号串自适应选择围栏长度，至少四个反引号。"""
    longest = max((len(run) for run in re.findall(r"`+", content)), default=0)
    return "`" * max(4, longest + 1)


def appendix_block(rel_path: str, lang: str) -> str:
    """把单个工程文件按原样包裹成代码围栏块。"""
    content = (ROOT / rel_path).read_text()
    fence = fence_for(content)
    body = content if content.endswith("\n") else content + "\n"
    return f"{fence}{lang}\n{body}{fence}"


def build_appendix() -> str:
    """生成工程产物附录：收录清单 + 每个文件全文。"""
    parts = [
        APPENDIX_START,
        "",
        f"## {APPENDIX_TITLE}",
        "",
        "> 本节把仓库内的 GitHub 工作流、复合动作、协作配置、校验脚本、设计令牌、SVG 与 HTML 规范页按原样合并进单文件合集，便于一次评审全部文本产物。",
        "> 代码块内的示例字符串、正则表达式、占位符和约束用例属于工具或设计源码，不参与正文的锚点、任务编号与约束文本校验；事实来源仍是各源文件。PNG 预览作为二进制资产进入压缩包。", 
        "",
        "### A.1 收录清单",
        "",
        "| 序号 | 源文件 | 语言 | 作用 |",
        "| --- | --- | --- | --- |",
    ]
    for index, (rel_path, lang, desc) in enumerate(ENGINEERING_FILES, 1):
        parts.append(f"| A-{index} | `{rel_path}` | {lang} | {desc} |")
    parts += ["", "### A.2 文件全文", ""]
    for index, (rel_path, lang, desc) in enumerate(ENGINEERING_FILES, 1):
        parts += [
            f"#### A.2.{index} `{rel_path}`",
            "",
            f"> 作用：{desc}",
            "",
            appendix_block(rel_path, lang),
            "",
        ]
    parts += [APPENDIX_END, ""]
    return "\n".join(parts)


def header_counts() -> tuple[int, int, int]:
    """头部计数与清单同源，避免新增资产后计数漂移。"""
    return len(SOURCE_ORDER), len(ENGINEERING_FILES), len(BINARY_FILES)


def build_document() -> str:
    """按固定顺序生成单文件全量合集。"""
    anchors = {path_text: slug(path_text) for path_text, _ in SOURCE_ORDER}
    source_count, engineering_count, binary_count = header_counts()
    parts = [
        "# CodeTree 项目文档合集",
        "",
        f"> 本合集由 {source_count} 份源文档、{engineering_count} 份文本工程与设计资产完整合并而成：正文保留全部内容，跨文档链接转换为章节锚点；附录按原样收录工作流、脚本、设计令牌、SVG 和 HTML 规范页。{binary_count} 份 PNG 预览随压缩包交付。源文件是事实来源，合集由脚本生成，手工编辑会在下次生成时被覆盖。",
        "",
        "| 项目 | 内容 |",
        "| --- | --- |",
        f"| 文档版本 | {EXPECTED_VERSION} 墨猫视觉统一版 |",
        f"| 源文档 | {source_count} 份 |",
        f"| 工程与设计附录 | {engineering_count} 份文本文件（按原样合并） |",
        f"| 二进制视觉预览 | {binary_count} 份 PNG（随压缩包交付） |",
        "| WBS 任务 | 90 个唯一编号 |",
        "| 推荐阅读 | 执行摘要 → 视觉规范 → 更新条例 → 协作规范 → WBS → 工程与设计附录 |",
        "| 生成方式 | `python3 scripts/merge_docs.py` |",
        "| 校验方式 | `python3 scripts/merge_docs.py --check` |",
        "| 使用建议 | 把本文件作为单一评审入口；修改源文档或工程文件后同步更新并重生成 |",
        "",
        "## 目录",
        "",
    ]

    for index, (path_text, title) in enumerate(SOURCE_ORDER, 1):
        parts.append(f"{index}. [{path_text} — {title}](#{anchors[path_text]})")
    parts.append(
        f"{EXPECTED_SECTIONS + 1}. {APPENDIX_TITLE}（{len(ENGINEERING_FILES)} 份工程文件，见 A.2 全文）"
    )
    parts.append("")

    for index, (path_text, title) in enumerate(SOURCE_ORDER, 1):
        source = ROOT / path_text
        body = lower_headings(rewrite_links(path_text, source.read_text(), anchors))
        parts.extend(
            [
                f'<a id="{anchors[path_text]}"></a>',
                "",
                f"## {index}. {path_text} — {title}",
                "",
                f"> 源文件：`{path_text}`",
                "",
                body.strip(),
                "",
                "---",
                "",
            ]
        )

    parts.append(build_appendix())
    return "\n".join(parts).rstrip() + "\n"


def freshness_errors(expected: str, actual: str) -> list[str]:
    """比对内存重建的合集与磁盘文件，防止源文档或工程文件漂移形成假阴性。"""
    if expected == actual:
        return []
    return ["单文件合集与源文档或工程文件不一致：运行 python3 scripts/merge_docs.py 重新生成"]


def validate_text(
    text: str,
    expected_sections: int,
    expected_tasks: int,
    valid_anchors: set[str] | None = None,
) -> list[str]:
    """校验正文部分；工程附录在标记之后，按原样收录不参与正文规则。"""
    errors: list[str] = []
    anchors = valid_anchors or {slug(path_text) for path_text, _ in SOURCE_ORDER}
    body = text.split(APPENDIX_START, 1)[0]

    id_list = ANCHOR_ID_RE.findall(body)
    ids = set(id_list)
    duplicate_ids = [key for key, count in Counter(id_list).items() if count > 1]
    if len(id_list) != expected_sections:
        errors.append(f"章节锚点数量错误：期望 {expected_sections}，实际 {len(id_list)}")
    if len(ids) != expected_sections:
        errors.append(f"唯一章节锚点数量错误：期望 {expected_sections}，实际 {len(ids)}")
    if duplicate_ids:
        errors.append("重复章节锚点：" + ", ".join(duplicate_ids))
    missing_ids = anchors - ids
    if missing_ids:
        errors.append("缺失章节锚点：" + ", ".join(sorted(missing_ids)))

    refs = set(REF_RE.findall(body))
    missing_refs = refs - ids
    if missing_refs:
        errors.append("失效内部引用：" + ", ".join(sorted(missing_refs)))

    remaining_relative = RELATIVE_LINK_RE.findall(body)
    if remaining_relative:
        errors.append("未转换相对链接：" + ", ".join(remaining_relative[:5]))

    task_ids = set(TASK_ID_RE.findall(body))
    defined_rows = TASK_ROW_RE.findall(body)
    duplicate_rows = [key for key, count in Counter(defined_rows).items() if count > 1]
    if len(task_ids) != expected_tasks:
        errors.append(f"唯一任务编号数量错误：期望 {expected_tasks}，实际 {len(task_ids)}")
    if len(defined_rows) != expected_tasks:
        errors.append(f"任务定义行数量错误：期望 {expected_tasks}，实际 {len(defined_rows)}")
    if duplicate_rows:
        errors.append("重复任务定义：" + ", ".join(duplicate_rows))

    for label, pattern in FORBIDDEN_PATTERNS:
        for match in re.finditer(pattern, body):
            line_number = body.count("\n", 0, match.start()) + 1
            errors.append(f"约束文本命中 {label}：第 {line_number} 行")

    return errors


def validate_appendix(text: str, blocks: dict[str, str] | None = None) -> list[str]:
    """校验工程附录的标记、清单、文件标题与全文一致性。"""
    errors: list[str] = []
    if text.count(APPENDIX_START) != 1:
        errors.append("附录起始标记缺失或重复")
    if text.count(APPENDIX_END) != 1:
        errors.append("附录结束标记缺失或重复")
    if (
        APPENDIX_START in text
        and APPENDIX_END in text
        and text.index(APPENDIX_START) > text.index(APPENDIX_END)
    ):
        errors.append("附录标记顺序颠倒")
    if f"## {APPENDIX_TITLE}" not in text:
        errors.append("附录标题缺失")

    appendix = (
        text.split(APPENDIX_START, 1)[1].split(APPENDIX_END, 1)[0]
        if APPENDIX_START in text
        else ""
    )
    resolved = blocks or {
        rel_path: appendix_block(rel_path, lang)
        for rel_path, lang, _ in ENGINEERING_FILES
    }
    for index, (rel_path, _lang, _desc) in enumerate(ENGINEERING_FILES, 1):
        if f"#### A.2.{index} `{rel_path}`" not in appendix:
            errors.append(f"附录缺少文件标题：{rel_path}")
        if f"| A-{index} | `{rel_path}` |" not in appendix:
            errors.append(f"附录清单缺少条目：{rel_path}")
        if resolved[rel_path] not in appendix:
            errors.append(f"附录文件全文与源文件不一致：{rel_path}")
    return errors


def self_test() -> None:
    """用固定正反例验证纯函数与校验器。"""
    assert slug("docs/01-PRD.md") == "src-docs-01-prd-md"

    sample_anchors = {"docs/01-PRD.md": "src-docs-01-prd-md"}
    assert rewrite_links(
        "README.md", "[PRD](docs/01-PRD.md)", sample_anchors
    ) == "[PRD](#src-docs-01-prd-md)"
    assert rewrite_links(
        "README.md", "[X](missing.md)", sample_anchors
    ) == "[X](missing.md)"

    heading_input = "# Title\n```\n# inside\n```\n## Sub"
    heading_expected = "### Title\n```\n# inside\n```\n#### Sub"
    assert lower_headings(heading_input) == heading_expected

    assert fence_for("plain text") == "````"
    assert fence_for("has ``` inside") == "````"
    assert len(fence_for("has ````` inside")) == 6

    good = '<a id="src-a"></a>\n\n[Link](#src-a)\n\n| CT-000-01 | 示例 |\n'
    assert validate_text(good, 1, 1, {"src-a"}) == []
    assert freshness_errors("a", "a") == []
    assert any("不一致" in error for error in freshness_errors("a", "b"))

    bad_anchor = '<a id="src-a"></a>\n\n[Link](#src-missing)\n'
    assert any("失效内部引用" in error for error in validate_text(bad_anchor, 1, 0, {"src-a"}))

    bad_relative = '<a id="src-a"></a>\n\n[Link](docs/missing.md)\n'
    assert any("未转换相对链接" in error for error in validate_text(bad_relative, 1, 0, {"src-a"}))

    bad_escape = '<a id="src-a"></a>\n\n不得以里程碑压力为由绕过。\n'
    assert any("约束文本命中" in error for error in validate_text(bad_escape, 1, 0, {"src-a"}))

    # 附录里的工具源码字面量不得污染正文校验
    polluted = (
        good
        + APPENDIX_START
        + '\n<a id="src-a"></a> | CT-000-01 | 不得以里程碑压力为由绕过。 [X](docs/x.md)\n'
        + APPENDIX_END
    )
    assert validate_text(polluted, 1, 1, {"src-a"}) == []

    fake_blocks = {
        rel_path: f"BLOCK-{index}"
        for index, (rel_path, _, _) in enumerate(ENGINEERING_FILES, 1)
    }
    good_appendix = APPENDIX_START + "\n" + f"## {APPENDIX_TITLE}\n"
    for index, (rel_path, _, _) in enumerate(ENGINEERING_FILES, 1):
        good_appendix += (
            f"\n#### A.2.{index} `{rel_path}`\n"
            f"| A-{index} | `{rel_path}` |\n"
            f"{fake_blocks[rel_path]}\n"
        )
    good_appendix += APPENDIX_END
    assert validate_appendix(good_appendix, fake_blocks) == []
    assert any(
        "起始标记" in error
        for error in validate_appendix(good_appendix.replace(APPENDIX_START, "X"), fake_blocks)
    )
    first = ENGINEERING_FILES[0][0]
    assert any(
        "全文与源文件不一致" in error
        for error in validate_appendix(
            good_appendix.replace(fake_blocks[first], "TAMPERED"), fake_blocks
        )
    )

    # —— 加固新增：确定性压缩包与成员内容比对 ——
    import os
    import tempfile

    with tempfile.TemporaryDirectory() as tmp:
        tmp_path = Path(tmp)
        a = tmp_path / "a.txt"
        b = tmp_path / "b.txt"
        a.write_text("同一内容")
        b.write_text("同一内容")
        os.utime(a, (1000000, 1000000))
        os.utime(b, (2000000, 2000000))
        z1 = tmp_path / "1.zip"
        z2 = tmp_path / "2.zip"
        with zipfile.ZipFile(z1, "w") as arc:
            deterministic_write(arc, a, "x.txt")
        with zipfile.ZipFile(z2, "w") as arc:
            deterministic_write(arc, b, "x.txt")
        assert z1.read_bytes() == z2.read_bytes(), "同内容不同 mtime 应产出字节一致的压缩包"

        assert archive_content_errors(z1, {"x.txt": a}) == []
        a.write_text("磁盘已更新")
        assert any("内容不一致" in e for e in archive_content_errors(z1, {"x.txt": a}))
        assert any("缺失" in e for e in archive_content_errors(z1, {"y.txt": a}))
        assert any("不存在" in e for e in archive_content_errors(tmp_path / "ghost.zip", {"x.txt": a}))

    # —— v0.6 资产基线：版本、清单与动态计数 ——
    assert EXPECTED_VERSION == "v0.72.0"
    assert header_counts() == (len(SOURCE_ORDER), len(ENGINEERING_FILES), len(BINARY_FILES))
    assert (len(SOURCE_ORDER), len(ENGINEERING_FILES), len(BINARY_FILES)) == (31, 1695, 26)
    assert "docs/adr/ADR-2026-001-sdk-matrix.md" in dict(SOURCE_ORDER)
    assert "docs/adr/ADR-2026-007-termux-linux.md" in dict(SOURCE_ORDER)
    assert "docs/CHANGELOG.md" in dict(SOURCE_ORDER)
    assert "scripts/validate_content.py" in [p for p, _, _ in ENGINEERING_FILES]
    assert "content/schemas/topic.schema.json" in [p for p, _, _ in ENGINEERING_FILES]
    assert "design/previews/icon-512.png" in BINARY_FILES


def extra_files() -> list[tuple[Path, str]]:
    """列出压缩包中除源文档与合集之外的工程配置，与附录清单同源。"""
    items: list[tuple[Path, str]] = []
    for rel_path, _, _ in ENGINEERING_FILES:
        arcname = (
            "github/" + rel_path[len(".github/"):]
            if rel_path.startswith(".github/")
            else rel_path
        )
        items.append((ROOT / rel_path, arcname))
    items.extend((ROOT / rel_path, rel_path) for rel_path in BINARY_FILES)
    return items


ZIP_EPOCH = (1980, 1, 1, 0, 0, 0)


def deterministic_write(archive: zipfile.ZipFile, path: Path, arcname: str) -> None:
    """以固定时间戳与属性写入成员，保证同内容产出字节一致的压缩包。"""
    info = zipfile.ZipInfo(arcname, date_time=ZIP_EPOCH)
    info.compress_type = zipfile.ZIP_DEFLATED
    info.external_attr = 0o644 << 16
    archive.writestr(info, path.read_bytes())


def archive_content_errors(archive_path: Path, members: dict[str, Path]) -> list[str]:
    """逐成员比对压缩包内容与磁盘文件，堵住「名单齐全但内容过期」的假阴性。"""
    if not archive_path.exists():
        return [f"压缩包不存在：{archive_path}"]
    errors: list[str] = []
    with zipfile.ZipFile(archive_path) as archive:
        names = set(archive.namelist())
        for arcname, source in sorted(members.items()):
            if arcname not in names:
                errors.append(f"压缩包缺失成员：{arcname}")
                continue
            if archive.read(arcname) != source.read_bytes():
                errors.append(f"压缩包成员内容不一致：{arcname}")
    return errors


def write_archive() -> None:
    """生成包含合集、源文档、工作流与校验脚本的压缩包（确定性字节输出）。"""
    with zipfile.ZipFile(ARCHIVE, "w", zipfile.ZIP_DEFLATED) as archive:
        deterministic_write(archive, MERGED, MERGED.name)
        for path_text, _ in SOURCE_ORDER:
            deterministic_write(archive, ROOT / path_text, "sources/" + path_text)
        for source, arcname in extra_files():
            deterministic_write(archive, source, arcname)
    shutil.copy2(ARCHIVE, MIRROR_ARCHIVE)


def check_archive() -> list[str]:
    """校验压缩包完整性、成员名单与成员内容。"""
    if not ARCHIVE.exists():
        return [f"压缩包不存在：{ARCHIVE}"]

    errors: list[str] = []
    with zipfile.ZipFile(ARCHIVE) as archive:
        damaged = archive.testzip()
        if damaged:
            errors.append(f"压缩包成员损坏：{damaged}")

    if MIRROR_ARCHIVE.exists() and MIRROR_ARCHIVE.read_bytes() != ARCHIVE.read_bytes():
        errors.append("工作区副本与主压缩包内容不一致")

    members = {MERGED.name: MERGED}
    members.update({"sources/" + path_text: ROOT / path_text for path_text, _ in SOURCE_ORDER})
    members.update({arcname: source for source, arcname in extra_files()})
    errors.extend(archive_content_errors(ARCHIVE, members))
    return errors


def validate_version() -> list[str]:
    """锁定本轮文档、设计令牌和变更记录的版本一致性。"""
    errors: list[str] = []
    for rel_path in ("README.md", "docs/00-EXECUTIVE-SUMMARY.md"):
        if f"文档版本：{EXPECTED_VERSION}" not in (ROOT / rel_path).read_text():
            errors.append(f"{rel_path} 文档版本不是 {EXPECTED_VERSION}")
    summary = (ROOT / "docs/00-EXECUTIVE-SUMMARY.md").read_text()
    if f"| {EXPECTED_VERSION} |" not in summary:
        errors.append(f"执行摘要缺少 {EXPECTED_VERSION} 变更记录")
    return errors


def ensure_sources_exist() -> None:
    for path_text, _ in SOURCE_ORDER:
        source = ROOT / path_text
        if not source.is_file():
            raise FileNotFoundError(f"源文档不存在：{source}")
    for rel_path, _, _ in ENGINEERING_FILES:
        if not (ROOT / rel_path).is_file():
            raise FileNotFoundError(f"工程或设计文本文件不存在：{ROOT / rel_path}")
    for rel_path in BINARY_FILES:
        if not (ROOT / rel_path).is_file():
            raise FileNotFoundError(f"视觉预览文件不存在：{ROOT / rel_path}")


def main() -> int:
    parser = argparse.ArgumentParser(description="生成并校验 CodeTree 项目文档合集")
    parser.add_argument("--check", action="store_true", help="只校验现有合集和压缩包，不写入文件")
    parser.add_argument("--self-test", action="store_true", help="只运行脚本自测")
    args = parser.parse_args()

    self_test()
    print("Self-test: OK")
    if args.self_test:
        return 0

    ensure_sources_exist()

    if args.check:
        text = MERGED.read_text()
        errors = validate_version()
        errors.extend(validate_text(text, EXPECTED_SECTIONS, EXPECTED_TASKS))
        errors.extend(validate_appendix(text))
        errors.extend(freshness_errors(build_document(), text))
        errors.extend(check_archive())
        if errors:
            print("Validation: FAILED")
            for error in errors:
                print("- " + error)
            return 1
        print("Merged file:", MERGED)
        print("Archive:", ARCHIVE)
        print("Source docs:", EXPECTED_SECTIONS)
        print("Engineering appendix:", len(ENGINEERING_FILES))
        print("WBS tasks:", EXPECTED_TASKS)
        print("Validation: OK")
        return 0

    text = build_document()
    errors = validate_version()
    errors.extend(validate_text(text, EXPECTED_SECTIONS, EXPECTED_TASKS))
    errors.extend(validate_appendix(text))
    if errors:
        print("Validation: FAILED")
        for error in errors:
            print("- " + error)
        return 1

    MERGED.write_text(text)
    write_archive()
    errors = validate_version()
    errors.extend(validate_text(MERGED.read_text(), EXPECTED_SECTIONS, EXPECTED_TASKS))
    errors.extend(validate_appendix(MERGED.read_text()))
    errors.extend(check_archive())
    if errors:
        print("Validation: FAILED")
        for error in errors:
            print("- " + error)
        return 1

    print("Merged file:", MERGED)
    print("Merged lines:", len(text.splitlines()))
    print("Archive:", ARCHIVE, "bytes:", ARCHIVE.stat().st_size)
    print("Source docs:", EXPECTED_SECTIONS)
    print("Engineering appendix:", len(ENGINEERING_FILES))
    print("WBS tasks:", EXPECTED_TASKS)
    print("Validation: OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
