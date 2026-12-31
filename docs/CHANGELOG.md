# CodeTree（玄猫格致 · InkWeave）全量版本变更记录（CHANGELOG）

> 说明：自 **v0.67.0** 起，原分散的 `CHG-20261128-01` ~ `CHG-20261128-62` 变更单已合并归档至本文件，按版本号倒序排列，后续迭代直接在本文件顶部追加新版本条目。

## CHG-20261227-139（v2.3.37 -> v2.3.38）

- **迭代主题**：离线无障碍触控热区/对比度门禁、KV Cache INT4 分组量化、LRU 缓存与 6 套工程知识包扩展（全库达 **565** 套知识包、**3,400** 主题、**6,800** 双语示例、**487** 份 Kotlin/TOML 文件）。
- **构建与端侧能力**：
  - `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py` 新增 `offline-accessibility-audit-policy.json` 与 `--verify-offline-accessibility-audit` 校验开关，发布预检升至 **51/51**，版本号升至 `versionCode = 20338` / `versionName = "2.3.38"`。
  - 新增 4 份不重复 Kotlin 文件：`OfflineAccessibilityAuditGuard.kt`、`KvCacheInt4GroupQuantizer.kt`、`LruDoublyLinkedCache.kt`、`A11yInt4AndLruTest.kt`（已全部接入 `MODULE_MAP`）。
- **新增 6 套不重复知识包**（每包 6 主题、12 实测 Python 双语示例、6 术语，清单含 SHA-256 与字节大小）：
  - `devtools.android-offline-a11y-audit`、`ai.kv-cache-int4-group-quant`、`algorithms.lru-doubly-linked-cache`、`databases.sqlite-busy-timeout-retry`、`security.android-network-security-cleartext`、`systems.linux-timerfd-periodic-wake`。
- **文档与归档同步**：`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`content/catalog-index.json`、`scripts/validate_design.py`、`scripts/merge_docs.py`（附录增至 **5,085** 份）、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 同步至 `v2.3.38`。

## CHG-20261226-138（v2.3.36 -> v2.3.37）

- **迭代主题**：离线多语言回退链与缺失键门禁、投机解码 Draft-Verify 校验、Trie 自动补全与 6 套工程知识包扩展（全库达 **559** 套知识包、**3,364** 主题、**6,728** 双语示例、**483** 份 Kotlin/TOML 文件，文本附录突破 **5,033** 份）。
- **构建与端侧能力**：
  - `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py` 新增 `offline-locale-fallback-policy.json` 与 `--verify-offline-locale-fallback` 校验开关，发布预检达成 **50/50** 里程碑，版本号升至 `versionCode = 20337` / `versionName = "2.3.37"`。
  - 新增 4 份不重复 Kotlin 文件：`OfflineLocaleFallbackGuard.kt`、`SpeculativeDraftVerifier.kt`、`TriePrefixCompleter.kt`、`LocaleSpeculativeAndTrieTest.kt`（已全部接入 `MODULE_MAP`）。
- **新增 6 套不重复知识包**（每包 6 主题、12 实测 Python 双语示例、6 术语，清单含 SHA-256 与字节大小）：
  - `devtools.android-offline-locale-fallback`、`ai.speculative-decoding-draft-verify`、`algorithms.trie-prefix-autocomplete`、`databases.sqlite-json1-extract-index`、`security.android-flag-secure-screenshot`、`systems.linux-epoll-edge-triggered`。
- **文档与归档同步**：`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`content/catalog-index.json`、`scripts/validate_design.py`、`scripts/merge_docs.py`（附录增至 **5,033** 份）、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 同步至 `v2.3.37`。

## CHG-20261225-137（v2.3.35 -> v2.3.36）

- **迭代主题**：离线崩溃环形日志缓冲与脱敏门禁、GQA 映射、Manacher 回文扫描与 6 套工程知识包扩展（全库达 **553** 套知识包、**3,328** 主题、**6,656** 双语示例、**479** 份 Kotlin/TOML 文件）。
- **构建与端侧能力**：
  - `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py` 新增 `offline-crash-ringbuffer-policy.json` 与 `--verify-offline-crash-ringbuffer` 校验开关，发布预检升至 **49/49**，版本号升至 `versionCode = 20336` / `versionName = "2.3.36"`。
  - 新增 4 份不重复 Kotlin 文件：`OfflineCrashRingBufferGuard.kt`、`GroupedQueryAttentionMapper.kt`、`ManacherRadiusScanner.kt`、`CrashBufferGqaAndManacherTest.kt`（已全部接入 `MODULE_MAP`）。
- **新增 6 套不重复知识包**（每包 6 主题、12 实测 Python 双语示例、6 术语，清单含 SHA-256 与字节大小）：
  - `devtools.android-offline-crash-ringbuffer`、`ai.grouped-query-attention-kv-heads`、`algorithms.manacher-odd-even-palindrome`、`databases.sqlite-integrity-quick-check`、`security.android-clipboard-sensitive-extra`、`systems.linux-user-namespace-uid-map`。
- **文档与归档同步**：`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`content/catalog-index.json`、`scripts/validate_design.py`、`scripts/merge_docs.py`（附录增至 **4,981** 份）、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 同步至 `v2.3.36`。

## CHG-20261224-136（v2.3.34 -> v2.3.35）

- **迭代主题**：SQLite 离线库碎片整理与 VACUUM 预算门禁、RoPE/NTK 缩放、树状数组 BIT 与 6 套工程知识包扩展（全库达 **547** 套知识包、**3,292** 主题、**6,584** 双语示例、**475** 份 Kotlin/TOML 文件）。
- **构建与端侧能力**：
  - `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py` 新增 `offline-sqlite-vacuum-policy.json` 与 `--verify-offline-sqlite-vacuum` 校验开关，发布预检升至 **48/48**，版本号升至 `versionCode = 20335` / `versionName = "2.3.35"`。
  - 新增 4 份不重复 Kotlin 文件：`OfflineSqliteVacuumPolicyGuard.kt`、`RotaryEmbeddingFreqTable.kt`、`BinaryIndexedRangeQuery.kt`、`VacuumRopeAndBitTest.kt`（已全部接入 `MODULE_MAP`）。
- **新增 6 套不重复知识包**（每包 6 主题、12 实测 Python 双语示例、6 术语，清单含 SHA-256 与字节大小）：
  - `devtools.android-sqlite-vacuum-budget`、`ai.rope-ntk-scaling-context`、`algorithms.bit-inversion-count`、`databases.sqlite-auto-vacuum-incremental`、`security.android-keystore-strongbox-fallback`、`systems.linux-mount-namespace-pivot-root`。
- **文档与归档同步**：`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`content/catalog-index.json`、`scripts/validate_design.py`、`scripts/merge_docs.py`（附录增至 **4,929** 份）、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 同步至 `v2.3.35`。

## CHG-20261223-135（v2.3.33 -> v2.3.34）

- **迭代主题**：离线朗读语音缓存容量门禁、滑动窗口注意力与 Attention Sink、Kahn 拓扑排序与 6 套工程知识包扩展（全库达 **541** 套知识包、**3,256** 主题、**6,512** 双语示例、**471** 份 Kotlin/TOML 文件）。
- **构建与端侧能力**：
  - `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py` 新增 `offline-tts-cache-policy.json` 与 `--verify-offline-tts-cache` 校验开关，发布预检升至 **47/47**，版本号升至 `versionCode = 20334` / `versionName = "2.3.34"`。
  - 新增 4 份不重复 Kotlin 文件：`OfflineTtsCachePolicyGuard.kt`、`SlidingWindowAttentionMask.kt`、`KahnTopologicalSortSolver.kt`、`TtsCacheSwaAndKahnTest.kt`（已全部接入 `MODULE_MAP`）。
- **新增 6 套不重复知识包**（每包 6 主题、12 实测 Python 双语示例、6 术语，清单含 SHA-256 与字节大小）：
  - `devtools.android-offline-tts-cache`、`ai.sliding-window-attention-sink`、`algorithms.kahn-topological-sort-dag`、`databases.sqlite-covering-index-seek`、`security.android-pending-intent-immutable`、`systems.linux-pid-namespace-isolation`。
- **文档与归档同步**：`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`content/catalog-index.json`、`scripts/validate_design.py`、`scripts/merge_docs.py`（附录增至 **4,877** 份）、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 同步至 `v2.3.34`。

## CHG-20261222-134（v2.3.32 -> v2.3.33）

- **迭代主题**：离线字体子集化预算门禁、Flash-Decoding 分块 KV 合并、并查集按秩合并与 6 套工程知识包扩展（全库达 **535** 套知识包、**3,220** 主题、**6,440** 双语示例、**467** 份 Kotlin/TOML 文件）。
- **构建与端侧能力**：
  - `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py` 新增 `offline-font-subset-policy.json` 与 `--verify-offline-font-subset` 校验开关，发布预检升至 **46/46**，版本号升至 `versionCode = 20333` / `versionName = "2.3.33"`。
  - 新增 4 份不重复 Kotlin 文件：`OfflineFontSubsetPolicyGuard.kt`、`FlashDecodingSplitKvMerger.kt`、`DisjointSetUnionRankSolver.kt`、`FontSubsetFlashKvAndDsuTest.kt`（已全部接入 `MODULE_MAP`）。
- **新增 6 套不重复知识包**（每包 6 主题、12 实测 Python 双语示例、6 术语，清单含 SHA-256 与字节大小）：
  - `devtools.android-offline-font-subset`、`ai.flash-decoding-split-kv`、`algorithms.dsu-union-by-rank-path-comp`、`databases.sqlite-partial-index-planner`、`security.android-key-rotation-blocklist`、`systems.linux-cgroups-v2-memory-high`。
- **文档与归档同步**：`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`content/catalog-index.json`、`scripts/validate_design.py`、`scripts/merge_docs.py`（附录增至 **4,825** 份）、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 同步至 `v2.3.33`。

## CHG-20261221-133（v2.3.31 -> v2.3.32）

- **迭代主题**：离线知识包压缩率与解压预算门禁、前缀缓存驱逐、Sparse Table RMQ 与 6 套工程知识包扩展（全库达 **529** 套知识包、**3,184** 主题、**6,368** 双语示例、**463** 份 Kotlin/TOML 文件）。
- **构建与端侧能力**：
  - `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py` 新增 `pack-compression-budget-policy.json` 与 `--verify-pack-compression-budget` 校验开关，发布预检升至 **45/45**，资产校验和实测 **25/25**，版本号升至 `versionCode = 20332` / `versionName = "2.3.32"`。
  - 新增 4 份不重复 Kotlin 文件：`PackCompressionBudgetGuard.kt`、`PrefixCacheEvictionScorer.kt`、`SparseTableRmqSolver.kt`、`PackCompressionPrefixAndRmqTest.kt`（已全部接入 `MODULE_MAP`）。
- **新增 6 套不重复知识包**（每包 6 主题、12 实测 Python 双语示例、6 术语，清单含 SHA-256 与字节大小）：
  - `devtools.android-pack-compression-budget`、`ai.prefix-cache-radix-eviction`、`algorithms.sparse-table-rmq-idempotent`、`databases.sqlite-rtree-spatial-index`、`security.android-app-links-assetlinks`、`systems.linux-seccomp-bpf-syscall-filter`。
- **文档与归档同步**：`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`content/catalog-index.json`、`scripts/validate_design.py`、`scripts/merge_docs.py`（附录增至 **4,773** 份）、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 同步至 `v2.3.32`。

## CHG-20261221-132（v2.3.30 -> v2.3.31）

- **迭代主题**：批量翻卡、笔记角标提示、词典别名点击即搜与测验连胜重置。
- **端侧交互升级**（`InkWeaveAppShell.kt`）：
  - 「学习」页筛选栏新增「全部翻面 / 收起全部」芯片，方便快速通览或批量自测。
  - 「学习」页知识卡片正面新增「已记笔记」角标，直观提示哪些节点已有本地随手笔记。
  - 「词典」页别名标签由静态 `Surface` 升级为可点击 `FilterChip`，点击即可填入搜索框关联检索。
  - 「终端」页微测验新增连胜「重置」按钮（仅在 `quizStreak > 0` 时显示）。
- **版本同步**：文档版本、设计令牌与 Android 工程版本同步至 `v2.3.31`（`versionCode = 20331`）。

## CHG-20261221-131（v2.3.29 -> v2.3.30）

- **迭代主题**：学习节点检索、随机抽卡自测、空状态引导与词典释义复制。
- **端侧交互升级**（`InkWeaveAppShell.kt`）：
  - 「学习」页新增知识节点关键词搜索栏（支持按标题、摘要与节点 ID 过滤，含一键清除按钮）。
  - 「学习」页筛选栏新增「随机抽一节点」芯片，一键聚焦、翻面自测并弹出 `Snackbar` 提示。
  - 「学习」与「词典」页空筛选状态均增加友好引导卡片与「重置筛选 / 清除筛选」按钮。
  - 「词典」术语卡片新增「复制释义」按钮，一键复制「术语：释义」。
- **版本同步**：文档版本、设计令牌与 Android 工程版本同步至 `v2.3.30`（`versionCode = 20330`）。

## CHG-20261221-130（v2.3.28 -> v2.3.29）

- **迭代主题**：学习打卡闭环、终端输出复制与 AI 上下文快捷控制。
- **端侧交互升级**（`InkWeaveViewModel.kt`、`MainActivity.kt`、`InkWeaveAppShell.kt`）：
  - `InkWeaveUiState` 新增 `masteredTopicIds`，在 `completeExercise()` 与 `resetMasteredProgress()` 中同步维护。
  - 「学习」页翻面卡片新增「标为已掌握 / 已掌握 ✓」打卡按钮（联动 `masteredCount`、触感反馈、Snackbar 提示与 Inky `aha` 表情），并新增「未掌握」筛选芯片。
  - 「终端」页新增「复制输出」按钮，一键复制当前命令与输出结果。
  - 「AI 助手」页新增「全选上下文 / 清空引用 / 复制回复 / 清空对话」快捷操作栏。
- **版本同步**：文档版本、设计令牌与 Android 工程版本同步至 `v2.3.29`（`versionCode = 20329`）。

## CHG-20261221-129（v2.3.27 -> v2.3.28）

- **迭代主题**：端侧体验增强（收藏夹、随手笔记、每日目标、全局 Snackbar 反馈与重置确认）。
- **端侧交互升级**（`InkWeaveViewModel.kt`、`MainActivity.kt`、`InkWeaveAppShell.kt`）：
  - 新增 `bookmarkedTopicIds`、`bookmarkedTermIds` 与「仅收藏」筛选芯片，支持「学习」与「词典」一键收藏（附触感反馈）。
  - 新增 `topicNotes` 与翻面卡片内「随手笔记」输入框（支持本地保存与一键清空）。
  - 新增 `dailyGoalNodes`（3 / 5 / 8 / 12 节点可选）及「我的」页实时目标进度条与达成徽章。
  - 顶层 `Scaffold` 接入 `SnackbarHost`，切换、收藏、保存笔记、修改目标与重置进度均提供即时轻提示。
  - 「我的」页增加「重置已掌握进度」按钮与 `AlertDialog` 二次确认（保留收藏与笔记）。
- **版本同步**：文档版本、设计令牌与 Android 工程版本同步至 `v2.3.28`（`versionCode = 20328`）。

## CHG-20261221-128（v2.3.26 -> v2.3.27）

- **迭代主题**：离线搜索索引预算门禁、投机解码草稿接受率评分、Fenwick 树状数组与 6 套工程知识包扩展（全库达 **523** 套知识包、**3,148** 主题、**6,296** 双语示例、**459** 份 Kotlin/TOML 文件）。
- **构建与端侧能力**：
  - `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py` 新增 `search-index-budget-policy.json` 与 `--verify-search-index-budget` 校验开关，预检升至 **44/44**，资产校验和升至 **26/26**，版本号升至 `versionCode = 20327` / `versionName = "2.3.27"`。
  - 新增 4 份 Kotlin 文件：`SearchIndexBudgetGuard.kt`、`SpeculativeDraftAcceptanceScorer.kt`、`FenwickTreeRangeSolver.kt`、`SearchBudgetSpeculativeAndFenwickTest.kt`（已全部接入 `MODULE_MAP`）。
- **新增 6 套知识包**（每包 6 主题、12 实测 Python 双语示例、6 术语，清单含 SHA-256 与字节大小）：
  - `devtools.android-search-index-budget`、`ai.speculative-decoding-acceptance`、`algorithms.fenwick-tree-bit-range`、`databases.sqlite-fts5-bm25-ranking`、`security.android-biometric-crypto-object`、`systems.linux-io-uring-sqe-cqe`。
- **文档与归档同步**：`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`scripts/validate_design.py`、`scripts/merge_docs.py`（附录增至 **4,721** 份）、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 同步至 `v2.3.27`。

## CHG-20261221-127（v2.3.25 -> v2.3.26）

- **迭代主题**：ART/BaselineProfile 编译门禁、PagedAttention KV 块缓存、Tarjan SCC 图环检测与 6 套工程知识包扩展（全库达 **518** 套知识包、**6,111** 条实测 Python 示例、**455** 份 Kotlin/TOML 文件）。
- **构建与端侧能力**：
  - `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py` 新增 `art-profile-gate-policy.json` 与 `--verify-art-profile-gate` 校验开关，预检升至 **43/43**，版本号升至 `versionCode = 20326` / `versionName = "2.3.26"`。
  - 新增 4 份不重复 Kotlin 文件：`ArtProfileGateVerifier.kt`、`PagedKvAttentionCache.kt`、`TarjanSccGraphSolver.kt`、`ArtProfilePagedAndTarjanTest.kt`（已全部接入 `MODULE_MAP`）。
- **新增 6 套知识包**（每包 6 主题、12 实测 Python 双语示例、6 术语，清单含 SHA-256 与字节大小）：
  - `devtools.android-art-profile-gate`、`ai.paged-kv-cache-serving`、`algorithms.tarjan-scc-condensation`、`databases.postgres-vacuum-freeze-xid`、`security.android-keystore-attestation`、`systems.linux-ebpf-ringbuf-tracing`。
- **验证证据**：`validate_all.py` 11/11 passed；`build_android_apk.py --verify-assets --verify-art-profile-gate` 43/43 + 455/455 Kotlin 映射通过。

## CHG-20261220-126（v2.3.24 -> v2.3.25）

- **迭代主题**：交付压缩包解压即用修订、42 项预检口径校准与 13 号构建指南同步（文档修订版，不新增知识包与 Kotlin 模块）。
- **交付包修复**：
  - `scripts/merge_docs.py` 压缩包成员改为仓库根相对路径：源文档由 `sources/docs/...` 改为 `docs/...`，工作流与 GitHub 配置由 `github/...` 改为 `.github/...`；解压后即可直接运行 `python3 scripts/validate_all.py`（修复此前解压后 design 与 workflows 2 项门禁失败）。自测新增成员路径回归断言，禁止 `sources/`、`github/` 历史前缀回潮。
- **文档口径校准**：
  - `docs/13-AGENT-APK-BUILD-GUIDE.md`：预检口径 23 项 / 23/23 更新为 42 项 / 42/42（25 项策略开关 + 资产校验和 24/24），补全 Debug 与 Release 示例命令的全部 `--verify-*` 开关，注明压缩包成员按仓库根相对路径打包。
  - `README.md`：文档导航补充 `docs/13-AGENT-APK-BUILD-GUIDE.md` 入口。
- **版本同步**：文档版本、`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`scripts/bootstrap_android_project.py`（versionCode 20325 / versionName 2.3.25）、`scripts/validate_design.py` 与 `scripts/merge_docs.py` 同步至 v2.3.25。
- **验证证据**：`python3 scripts/validate_all.py` 11/11 passed；`python3 scripts/build_android_apk.py` 全量 `--verify-*` 预检 42/42 + 资产 24/24；`python3 scripts/merge_docs.py --check` OK（源文档 31、文本附录 4,625、PNG 26）。

## CHG-20261220-125（v2.3.23 -> v2.3.24）

- **迭代主题**：Macrobenchmark 回归门禁、Medusa 典型接受过滤、KMP 流式匹配、42 项 APK/AAB 发布预检与 6 套工程知识包扩展（全库突破 **512** 套知识包与 **6,000+** 条实测 Python 示例）。
- **Android 工程与预检升级**：
  - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：版本推进至 `versionCode = 20324` / `versionName = "2.3.24"`（`iterationId = "CHG-20261220-125"`），新增 `app/src/main/assets/macrobenchmark-gate-policy.json`（P90 回归上限 10%、60Hz 帧预算 16.6ms、120Hz 帧预算 8.3ms、JankStats 状态标签与 Perfetto 追踪打点启用）及 `--verify-macrobenchmark-gate` 校验开关，发布预检增至 **42/42**，资产校验和清单增至 **24/24**。
  - 新增 4 个 Kotlin 模块与单元测试文件（`design/android/` 共 **451** 份 Kotlin/TOML 文件）：
    - `MacrobenchmarkRegressionGate.kt`（`core.common`）：Macrobenchmark P90 冷启动与帧耗时回归阈值门禁判定器。
    - `MedusaTypicalAcceptFilter.kt`（`feature.ai`）：端侧 Medusa 投机解码的熵感知 Typical Acceptance 过滤与加速比计算器。
    - `KmpStreamingMatcher.kt`（`feature.learn`）：零回退流式 KMP 前缀函数构建与重叠模式匹配器。
    - `BenchmarkMedusaAndKmpTest.kt`（`app`）：覆盖性能回归门禁、Medusa 典型接受过滤与 KMP 流式匹配的单元测试。
- **知识包扩展（+6 包 / +36 节点 / +72 双语 Python 示例 / +36 术语）**：
  - 新增 `devtools.android-gradle-version-catalog-toml`、`systems.android-datastore-preferences-atomic`、`databases.sqlite-cte-recursive-graph-traversal`、`ai.mobile-kv-cache-quant-int8-per-group`、`security.android-tls-network-security-config-pin` 与 `algorithms.rabin-karp-rolling-hash-2d`。
  - 全库总计 **512** 套知识包、**3,082** 个知识点、**6,164** 条双语示例（含 **6,039** 条实测通过的 Python 示例）与 **3,084** 条术语。
- **文档与打包**：源文档保持 **31** 份，文本附录增至 **4,625** 份，二进制资产保持 **26** 份。

## CHG-20261219-124（v2.3.22 -> v2.3.23）

- **迭代主题**：AAB 分包交付策略、ViT 词元合并配对、Z 算法线性匹配、41 项 APK/AAB 发布预检与 6 套工程知识包扩展（全库突破 **506** 套知识包）。
- **Android 工程与预检升级**：
  - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：版本推进至 `versionCode = 20323` / `versionName = "2.3.23"`（`iterationId = "CHG-20261219-124"`），新增 `app/src/main/assets/aab-split-delivery-policy.json`（ABI/DPI/语言动态拆分启用、25.0 MB 基础分包预算与 150.0 MB Play 硬上限）及 `--verify-aab-splits` 校验开关，发布预检增至 **41/41**，资产校验和清单增至 **23/23**。
  - 新增 4 个 Kotlin 模块与单元测试文件（`design/android/` 共 **447** 份 Kotlin/TOML 文件）：
    - `AabSplitDeliveryPolicy.kt`（`core.common`）：Android App Bundle 分包开关、基础分包预算与节省比例校验器。
    - `TokenMergingPairSelector.kt`（`feature.ai`）：端侧视觉 ViT Token Merging（ToMe）二分软匹配余弦相似度配对选择器。
    - `ZAlgorithmPatternMatcher.kt`（`feature.learn`）：线性时间 Z 数组计算与哨兵分隔精确模式匹配器。
    - `AabTomeAndZAlgoTest.kt`（`app`）：覆盖 AAB 分包预算、ToMe 配对选择与 Z 算法模式匹配的单元测试。
- **知识包扩展（+6 包 / +36 节点 / +72 双语 Python 示例 / +36 术语）**：
  - 新增 `devtools.android-macrobenchmark-jankstats`、`systems.android-notification-channels-compat`、`databases.sqlite-foreign-keys-cascade-audit`、`ai.mobile-speculative-medusa-heads`、`security.android-safetynet-to-play-integrity-migration` 与 `algorithms.kmp-failure-automaton-stream`。
  - 全库总计 **506** 套知识包、**3,046** 个知识点、**6,092** 条双语示例（含 **5,967** 条实测通过的 Python 示例）与 **3,048** 条术语。
- **文档与打包**：源文档保持 **31** 份，文本附录增至 **4,573** 份，二进制资产保持 **26** 份。

## CHG-20261218-123（v2.3.21 -> v2.3.22）

- **迭代主题**：Compose 截图回归门禁、束搜索假说剪枝、单调队列滑窗求解、40 项 APK/AAB 发布预检与 6 套工程知识包扩展（全库突破 **500** 套知识包里程碑）。
- **Android 工程与预检升级**：
  - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：版本推进至 `versionCode = 20322` / `versionName = "2.3.22"`（`iterationId = "CHG-20261218-123"`），新增 `app/src/main/assets/compose-screenshot-policy.json`（0.5% 像素差异容忍阈值、无头 JVM LayoutLib 渲染、确定性时钟要求、失败输出差异叠加图与基准图更新审批）及 `--verify-screenshot-policy` 校验开关，发布预检增至 **40/40**，资产校验和清单增至 **22/22**。
  - 新增 4 个 Kotlin 模块与单元测试文件（`design/android/` 共 **443** 份 Kotlin/TOML 文件）：
    - `ComposeScreenshotDiffGate.kt`（`core.common`）：Compose 预览截图回归像素差异阈值判定与黄金图更新审批门禁。
    - `BeamSearchHypothesisPruner.kt`（`feature.ai`）：带 Wu 长度惩罚归一化的端侧束搜索 Top-K 假说剪枝器。
    - `MonotonicQueueWindowSolver.kt`（`feature.learn`）：均摊 O(N) 的单调双端队列滑动窗口最大值求解器。
    - `ScreenshotBeamAndQueueTest.kt`（`app`）：覆盖截图回归门禁、束搜索剪枝与单调队列滑动窗口的单元测试。
- **知识包扩展（+6 包 / +36 节点 / +72 双语 Python 示例 / +36 术语）**：
  - 新增 `devtools.android-aab-split-delivery`、`systems.android-shortcut-manager-dynamic`、`databases.sqlite-vacuum-into-online-compact`、`ai.mobile-token-merging-vision-vit`、`security.android-root-frida-integrity-signals` 与 `algorithms.z-algorithm-string-matching`。
  - 全库总计 **500** 套知识包、**3,010** 个知识点、**6,020** 条双语示例（含 **5,895** 条实测通过的 Python 示例）与 **3,012** 条术语。
- **文档与打包**：源文档保持 **31** 份，文本附录增至 **4,521** 份，二进制资产保持 **26** 份。

## CHG-20261217-122（v2.3.20 -> v2.3.21）

- **迭代主题**：R8 映射归档审计、受限文法词元掩码、SOS DP 子集变换、39 项 APK/AAB 发布预检与 6 套工程知识包扩展（全库突破 494 套知识包）。
- **Android 工程与预检升级**：
  - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：版本推进至 `versionCode = 20321` / `versionName = "2.3.21"`（`iterationId = "CHG-20261217-122"`），新增 `app/src/main/assets/r8-mapping-retention-policy.json`（R8 Full Mode 启用、Release `mapping.txt` 归档、行号表保留、AAB 内嵌原生调试符号与禁止宽泛 `-keep` 规则）及 `--verify-r8-mapping-policy` 校验开关，发布预检增至 **39/39**，资产校验和清单增至 **21/21**。
  - 新增 4 个 Kotlin 模块与单元测试文件（`design/android/` 共 **439** 份 Kotlin/TOML 文件）：
    - `R8MappingPolicyValidator.kt`（`core.common`）：R8 全量模式规则审计、禁止宽泛包级 `-keep` 检查与映射归档校验器。
    - `GrammarTokenMaskFilter.kt`（`feature.ai`）：端侧受限文法引导 JSON 解码器的合法词元掩码过滤与确定性前缀快进器。
    - `SosDpSubsetTransformer.kt`（`feature.learn`）：高维前缀和 SOS DP（子集和与莫比乌斯反演）变换器。
    - `R8GrammarAndSosDpTest.kt`（`app`）：覆盖 R8 规则审计、文法词元掩码与 SOS DP 变换/反演的单元测试。
- **知识包扩展（+6 包 / +36 节点 / +72 双语 Python 示例 / +36 术语）**：
  - 新增 `devtools.android-compose-preview-screenshot`、`systems.android-workmanager-periodic-constraints`、`databases.sqlite-pragma-integrity-quick-check`、`ai.mobile-beam-search-length-penalty`、`security.android-biometric-strong-auth-timeout` 与 `algorithms.monotonic-queue-sliding-window-dp`。
  - 全库总计 **494** 套知识包、**2,974** 个知识点、**5,948** 条双语示例（含 **5,823** 条实测通过的 Python 示例）与 **2,976** 条术语。
- **文档与打包**：源文档保持 **31** 份，文本附录增至 **4,469** 份，二进制资产保持 **26** 份。

## CHG-20261216-121（v2.3.19 -> v2.3.20）

- **迭代主题**：Gradle 构建缓存门禁、NF4 查表反量化、FHQ Treap 区间序列、38 项 APK/AAB 发布预检与 6 套工程知识包扩展（全库突破 488 套知识包）。
- **Android 工程与预检升级**：
  - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：版本推进至 `versionCode = 20320` / `versionName = "2.3.20"`（`iterationId = "CHG-20261216-121"`），新增 `app/src/main/assets/gradle-build-cache-policy.json`（构建缓存与配置缓存启用、仅 CI 推送远程缓存、RELATIVE 路径敏感度与可重现归档要求）及 `--verify-build-cache` 校验开关，发布预检增至 **38/38**，资产校验和清单增至 **20/20**。
  - 新增 4 个 Kotlin 模块与单元测试文件（`design/android/` 共 **435** 份 Kotlin/TOML 文件）：
    - `BuildCacheRelocatabilityGuard.kt`（`core.common`）：Gradle 任务路径敏感度、归档可重现性与仅 CI 推送远程缓存门禁校验器。
    - `Nf4BlockDequantizer.kt`（`feature.ai`）：端侧 QLoRA NF4 半字节解包、16 级正态分位码本查表与分组 Absmax 反量化器。
    - `FhqTreapIntervalSequence.kt`（`feature.learn`）：无旋 Treap（FHQ Treap）按排名分裂、合并与区间懒标记翻转序列容器。
    - `BuildCacheNf4AndTreapTest.kt`（`app`）：覆盖构建缓存门禁、NF4 分组反量化与 FHQ Treap 区间翻转的单元测试。
- **知识包扩展（+6 包 / +36 节点 / +72 双语 Python 示例 / +36 术语）**：
  - 新增 `devtools.android-baseline-proguard-r8-mapping`、`systems.android-memory-trim-callbacks`、`databases.sqlite-savepoint-nested-transactions`、`ai.mobile-grammar-constrained-json-decoding`、`security.android-webview-file-access-lock` 与 `algorithms.bitmask-sos-dp-subsets`。
  - 全库总计 **488** 套知识包、**2,938** 个知识点、**5,876** 条双语示例（含 **5,751** 条实测通过的 Python 示例）与 **2,940** 条术语。
- **文档与打包**：源文档保持 **31** 份，文本附录增至 **4,417** 份，二进制资产保持 **26** 份。

## CHG-20261215-120（v2.3.18 -> v2.3.19）

- **迭代主题**：SQLite WAL 检查点策略、PagedAttention 块表写时复制、重链剖分路径求解、37 项 APK/AAB 发布预检与 6 套工程知识包扩展（全库突破 482 套知识包）。
- **Android 工程与预检升级**：
  - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：版本推进至 `versionCode = 20319` / `versionName = "2.3.19"`（`iterationId = "CHG-20261215-120"`），新增 `app/src/main/assets/sqlite-wal-checkpoint-policy.json`（WAL 日志模式、NORMAL 同步级别、1000 页自动检查点、5000ms 忙等待超时与增量真空清理）及 `--verify-wal-policy` 校验开关，发布预检增至 **37/37**，资产校验和清单增至 **19/19**。
  - 新增 4 个 Kotlin 模块与单元测试文件（`design/android/` 共 **431** 份 Kotlin/TOML 文件）：
    - `SqliteWalCheckpointAdvisor.kt`（`core.common`）：SQLite WAL 日志页积压评估与 `PASSIVE`/`TRUNCATE` 检查点模式建议器。
    - `PagedKvBlockAllocator.kt`（`feature.ai`）：端侧 PagedAttention 物理 KV 块定长分配、引用计数共享与写时复制分配器。
    - `HeavyLightPathQuerySolver.kt`（`feature.learn`）：树链剖分（重链剖分）DFN 序映射与路径求和求解器。
    - `WalPagedKvAndHldTest.kt`（`app`）：覆盖 WAL 检查点策略、PagedAttention 写时复制与重链剖分路径查询的单元测试。
- **知识包扩展（+6 包 / +36 节点 / +72 双语 Python 示例 / +36 术语）**：
  - 新增 `devtools.android-lint-custom-detectors`、`systems.android-binder-ipc-parcel-budget`、`databases.sqlite-wal-checkpoint-concurrency`、`ai.mobile-qlora-nf4-dequant-kernel`、`security.android-clipboard-sensitive-timeout` 与 `algorithms.treap-randomized-bst-split-merge`。
  - 全库总计 **482** 套知识包、**2,902** 个知识点、**5,804** 条双语示例（含 **5,679** 条实测通过的 Python 示例）与 **2,904** 条术语。
- **文档与打包**：源文档保持 **31** 份，文本附录增至 **4,365** 份，二进制资产保持 **26** 份。

## CHG-20261214-119（v2.3.17 -> v2.3.18）

- **迭代主题**：端侧温控降频门控、RoPE YaRN 频带缩放、Aho-Corasick 多模式匹配、36 项 APK/AAB 发布预检与 6 套工程知识包扩展（全库突破 476 套知识包）。
- **Android 工程与预检升级**：
  - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：版本推进至 `versionCode = 20318` / `versionName = "2.3.18"`（`iterationId = "CHG-20261214-119"`），新增 `app/src/main/assets/thermal-throttling-policy.json`（机身温度 42.0°C 降频阈值、46.0°C 临界挂起阈值、省电模式旁路检查与 2000ms 采样周期）及 `--verify-thermal-policy` 校验开关，发布预检增至 **36/36**，资产校验和清单增至 **18/18**。
  - 新增 4 个 Kotlin 模块与单元测试文件（`design/android/` 共 **427** 份 Kotlin/TOML 文件）：
    - `ThermalThrottlingGovernor.kt`（`core.common`）：端侧热状态评估与线程/批大小降频门控器。
    - `RopeYarnFrequencyScaler.kt`（`feature.ai`）：端侧 RoPE YaRN 长上下文分段频带缩放与温度因子计算器。
    - `AhoCorasickMatcher.kt`（`feature.learn`）：基于 Trie 与 Fail 指针的 Aho-Corasick 多模式线性扫描匹配器。
    - `ThermalYarnAndAhoCorasickTest.kt`（`app`）：覆盖温控降频门控、YaRN 频率/温度缩放与 Aho-Corasick 多模式匹配的单元测试。
- **知识包扩展（+6 包 / +36 节点 / +72 双语 Python 示例 / +36 术语）**：
  - 新增 `devtools.android-gradle-build-cache-remote`、`systems.android-thermal-power-hint-api`、`databases.sqlite-fts5-bm25-tokenizer`、`ai.mobile-paged-attention-kv-blocks`、`security.android-tapjacking-overlay-guard` 与 `algorithms.heavy-light-decomposition-tree`。
  - 全库总计 **476** 套知识包、**2,866** 个知识点、**5,732** 条双语示例（含 **5,607** 条实测通过的 Python 示例）与 **2,868** 条术语。
- **文档与打包**：源文档保持 **31** 份，文本附录增至 **4,313** 份，二进制资产保持 **26** 份。

## CHG-20261213-118（v2.3.16 -> v2.3.17）

- **迭代主题**：MediaCodec 硬件并发守卫、FlashAttention 在线缩放、SPFA 最小费用最大流、35 项 APK/AAB 发布预检与 6 套工程知识包扩展（全库突破 470 套知识包）。
- **Android 工程与预检升级**：
  - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：版本推进至 `versionCode = 20317` / `versionName = "2.3.17"`（`iterationId = "CHG-20261213-118"`），新增 `app/src/main/assets/media-codec-hardware-policy.json`（硬件解码优先、允许 H.264/HEVC/AAC、并发上限 2 实例、低内存软件回退与 32ms 帧丢弃阈值）及 `--verify-codec-policy` 校验开关，发布预检增至 **35/35**，资产校验和清单增至 **17/17**。
  - 新增 4 个 Kotlin 模块与单元测试文件（`design/android/` 共 **423** 份 Kotlin/TOML 文件）：
    - `MediaCodecHardwareGuard.kt`（`core.common`）：硬件编解码实例并发限流、帧丢弃阈值检查与低内存软件回退决策。
    - `FlashAttentionOnlineScaler.kt`（`feature.ai`）：端侧 FlashAttention 分块 Online Softmax 运行时最大值与分母重缩放计算器。
    - `MinCostMaxFlowSpfaSolver.kt`（`feature.learn`）：基于 SPFA 增广路的最小费用最大流求解器。
    - `CodecFlashAndMcmfTest.kt`（`app`）：覆盖硬件编解码回退、Online Softmax 重缩放与最小费用最大流求解器的单元测试。
- **知识包扩展（+6 包 / +36 节点 / +72 双语 Python 示例 / +36 术语）**：
  - 新增 `devtools.android-baseline-profile-art`、`systems.android-mediacodec-surface-pipeline`、`databases.sqlite-partial-covering-indexes`、`ai.mobile-rope-yarn-context-ext`、`security.android-zip-path-traversal-guard` 与 `algorithms.aho-corasick-trie-automaton`。
  - 全库总计 **470** 套知识包、**2,830** 个知识点、**5,660** 条双语示例（含 **5,535** 条实测通过的 Python 示例）与 **2,832** 条术语。
- **文档与打包**：源文档保持 **31** 份，文本附录增至 **4,261** 份，二进制资产保持 **26** 份。

## CHG-20261213-117（v2.3.15 -> v2.3.16）

- **迭代主题**：APK 体积预算闸门、AWQ 通道缩放估算、Dinic 网络流求解、34 项 APK/AAB 发布预检与 6 套工程知识包扩展（全库突破 464 套知识包）。
- **Android 工程与预检升级**：
  - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：版本推进至 `versionCode = 20316` / `versionName = "2.3.16"`（`iterationId = "CHG-20261213-117"`），新增 `app/src/main/assets/apk-size-budget-policy.json`（25 MB 基础下载预算、R8 压缩与资源裁剪、双语本地化保留、Vector/WebP 优先）及 `--verify-size-budget` 校验开关，发布预检增至 **34/34**，资产校验和清单增至 **16/16**。
  - 新增 4 个 Kotlin 模块与单元测试文件（`design/android/` 共 **419** 份 Kotlin/TOML 文件）：
    - `ApkSizeBudgetGate.kt`（`core.common`）：APK/AAB 分包体积预算评估与 R8/资源裁剪门禁。
    - `AwqChannelScaleEstimator.kt`（`feature.ai`）：端侧 AWQ 激活感知权重量化通道缩放因子估算器。
    - `DinicFlowGraphSolver.kt`（`feature.learn`）：带当前弧优化的 Dinic 最大流求解器。
    - `SizeBudgetAwqAndDinicTest.kt`（`app`）：覆盖体积预算门禁、AWQ 缩放估算与 Dinic 最大流的单元测试。
- **知识包扩展（+6 包 / +36 节点 / +72 双语 Python 示例 / +36 术语）**：
  - 新增 `devtools.android-hilt-ksp-di`、`systems.android-datastore-proto-migration`、`databases.sqlite-json-schema-check-constraints`、`ai.mobile-flash-attention-tiling`、`security.android-safetynet-attestation-keys` 与 `algorithms.min-cost-max-flow-spfa`。
  - 全库总计 **464** 套知识包、**2,794** 个知识点、**5,588** 条双语示例（含 **5,463** 条实测通过的 Python 示例）与 **2,796** 条术语。
- **文档与打包**：源文档保持 **31** 份，文本附录增至 **4,209** 份，二进制资产保持 **26** 份。

## CHG-20261213-116（v2.3.14 -> v2.3.15）

- 变更单号：CHG-20261213-116
- 发布日期：2026-12-13
- 变更类型：增量能力扩展与知识包扩容
- 来源版本：v2.3.14
- 目标版本：v2.3.15
- 变更摘要：
  1. Android 工程引导与 APK/AAB 发布预检升级至 33 项：更新 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`，生成 `app/src/main/assets/exported-components-policy.json`（强制显式声明 `android:exported`、仅放行 `MainActivity` 导出、锁定 FileProvider 非导出、强制 `FLAG_IMMUTABLE` 与 `RECEIVER_NOT_EXPORTED`）并纳入 SHA-256 资产校验清单，新增 `--verify-exported-policy` 预检项；同步推进版本至 `versionCode = 20315` / `versionName = "2.3.15"`。
  2. 新增 4 份原生 Android Kotlin 工程文件与单元测试：`ExportedComponentPolicyAuditor.kt`、`NucleusTopPSampler.kt`、`TarjanDependencyCycleDetector.kt` 与 `ExportedSamplerAndTarjanTest.kt`（`design/android/` 总计 415 份 Kotlin/TOML 文件），并在 `MODULE_MAP` 中完成模块路径映射。
  3. 新增 6 套离线条目知识包（36 个主题、72 条双语 Python 示例、36 条核心术语）：`devtools.android-gradle-version-catalog`、`systems.android-workmanager-expedited`、`databases.sqlite-window-functions-rank`、`ai.mobile-awq-gptq-weight-quant`、`security.android-encrypted-shared-prefs` 与 `algorithms.edmonds-karp-dinic-flow`，全库规模达到 458 套知识包、2,758 个主题、5,516 条示例（其中 5,391 条可执行 Python 示例均已通过 `python3 -I -c` 实测校验）、2,760 条术语。
  4. 同步升级 `design/tokens.json`、`design/android/InkWeaveTokens.kt`、`scripts/validate_design.py`、`content/catalog-index.json`、`content/tech-hotspots-feed.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 与 `scripts/merge_docs.py`（源文档 31 份，文本附录 4,157 份，二进制资产 26 份）。

## CHG-20261213-115（v2.3.13 -> v2.3.14）

- 变更单号：CHG-20261213-115
- 发布日期：2026-12-13
- 变更类型：增量能力扩展与知识包扩容
- 来源版本：v2.3.13
- 目标版本：v2.3.14
- 变更摘要：
  1. Android 工程引导与 APK/AAB 发布预检升级至 32 项：更新 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`，生成 `app/src/main/assets/keystore-strongbox-policy.json`（优先 StrongBox 硬件隔离、允许 TEE 回退、强制 BIOMETRIC_STRONG 认证、新录入生物特征自动作废旧密钥且最低 2048 位 RSA 密钥）并纳入 SHA-256 资产校验清单，新增 `--verify-strongbox-policy` 预检项；同步推进版本至 `versionCode = 20314` / `versionName = "2.3.14"`。
  2. 新增 4 份原生 Android Kotlin 工程文件与单元测试：`StrongBoxKeyPolicyResolver.kt`、`TokenHealingPrefixMasker.kt`、`ManacherPalindromeScanner.kt` 与 `StrongBoxTokenHealingAndManacherTest.kt`（`design/android/` 总计 411 份 Kotlin/TOML 文件），并在 `MODULE_MAP` 中完成模块路径映射。
  3. 新增 6 套离线条目知识包（36 个主题、72 条双语 Python 示例、36 条核心术语）：`devtools.android-apk-size-analyzer`、`systems.android-looper-messagequeue-idle`、`databases.sqlite-cte-recursive-graph`、`ai.mobile-beam-search-topp-sampling`、`security.android-exported-components-audit` 与 `algorithms.tarjan-scc-bridges`，全库规模达到 452 套知识包、2,722 个主题、5,444 条示例（其中 5,319 条可执行 Python 示例均已通过 `python3 -I -c` 实测校验）、2,724 条术语。
  4. 同步升级 `design/tokens.json`、`design/android/InkWeaveTokens.kt`、`scripts/validate_design.py`、`content/catalog-index.json`、`content/tech-hotspots-feed.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 与 `scripts/merge_docs.py`（源文档 31 份，文本附录 4,105 份，二进制资产 26 份）。

## CHG-20261213-114（v2.3.12 -> v2.3.13）

- 变更单号：CHG-20261213-114
- 发布日期：2026-12-13
- 变更类型：增量能力扩展与知识包扩容
- 来源版本：v2.3.12
- 目标版本：v2.3.13
- 变更摘要：
  1. Android 工程引导与 APK/AAB 发布预检升级至 31 项：更新 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`，生成 `app/src/main/assets/tls-pinning-policy.json`（针对 `inkweave.ink` 强制 SPKI 指纹钉扎、至少 2 把主备指纹、要求备用指纹与 `2027-06-01` 过期时间控制）并纳入 SHA-256 资产校验清单，新增 `--verify-tls-pinning` 预检项；同步推进版本至 `versionCode = 20313` / `versionName = "2.3.13"`。
  2. 新增 4 份原生 Android Kotlin 工程文件与单元测试：`SpkiPinRotationValidator.kt`、`ExecuTorchMemoryArenaPlanner.kt`、`KmpZPrefixMatcher.kt` 与 `PinningArenaAndKmpTest.kt`（`design/android/` 总计 407 份 Kotlin/TOML 文件），并在 `MODULE_MAP` 中完成模块路径映射。
  3. 新增 6 套离线条目知识包（36 个主题、72 条双语 Python 示例、36 条核心术语）：`devtools.android-compose-metrics-compiler`、`systems.android-memory-oom-lmdk`、`databases.sqlite-fulltext-trigram-tokenizer`、`ai.mobile-token-healing-grammar`、`security.android-intent-redirection-audit` 与 `algorithms.manacher-palindrome-linear`，全库规模达到 446 套知识包、2,686 个主题、5,372 条示例（其中 5,247 条可执行 Python 示例均已通过 `python3 -I -c` 实测校验）、2,688 条术语。
  4. 同步升级 `design/tokens.json`、`design/android/InkWeaveTokens.kt`、`scripts/validate_design.py`、`content/catalog-index.json`、`content/tech-hotspots-feed.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 与 `scripts/merge_docs.py`（源文档 31 份，文本附录 4,053 份，二进制资产 26 份）。

## CHG-20261213-113（v2.3.11 -> v2.3.12）

- 变更单号：CHG-20261213-113
- 发布日期：2026-12-13
- 变更类型：增量能力扩展与知识包扩容
- 来源版本：v2.3.11
- 目标版本：v2.3.12
- 变更摘要：
  1. Android 工程引导与 APK/AAB 发布预检突破 30 项：更新 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`，生成 `app/src/main/assets/strictmode-audit-policy.json`（Debug 包启用主线程磁盘读取、未关闭资源、不安全 Intent 启动审计与日志惩罚，Release 包允许旁路免崩溃）并纳入 SHA-256 资产校验清单，新增 `--verify-strictmode-policy` 预检项；同步推进版本至 `versionCode = 20312` / `versionName = "2.3.12"`。
  2. 新增 4 份原生 Android Kotlin 工程文件与单元测试：`StrictModePolicyConfigurator.kt`、`LoraAdapterManifestVerifier.kt`、`SuffixArrayLcpIndex.kt` 与 `StrictModeLoraAndSuffixTest.kt`（`design/android/` 总计 403 份 Kotlin/TOML 文件），并在 `MODULE_MAP` 中完成模块路径映射。
  3. 新增 6 套离线条目知识包（36 个主题、72 条双语 Python 示例、36 条核心术语）：`devtools.android-strictmode-leakcanary`、`systems.android-perfetto-trace-profiling`、`databases.sqlite-query-planner-hints`、`ai.mobile-execu-torch-delegates`、`security.android-tls-certificate-pinning` 与 `algorithms.z-algorithm-kmp-prefix`，全库规模达到 440 套知识包、2,650 个主题、5,300 条示例（其中 5,175 条可执行 Python 示例均已通过 `python3 -I -c` 实测校验）、2,652 条术语。
  4. 同步升级 `design/tokens.json`、`design/android/InkWeaveTokens.kt`、`scripts/validate_design.py`、`content/catalog-index.json`、`content/tech-hotspots-feed.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 与 `scripts/merge_docs.py`（源文档 31 份，文本附录突破 4,001 份，二进制资产 26 份）。

## CHG-20261213-112（v2.3.10 -> v2.3.11）

- 变更单号：CHG-20261213-112
- 发布日期：2026-12-13
- 变更类型：增量能力扩展与知识包扩容
- 来源版本：v2.3.10
- 目标版本：v2.3.11
- 变更摘要：
  1. Android 工程引导与 APK/AAB 发布预检升级至 29 项：更新 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`，生成 `app/src/main/assets/app-startup-policy.json`（启用 AndroidX App Startup、禁用隐式 ContentProvider 自启、限定冷启动主线程 120ms 预算并划分首帧/延迟初始化器）并纳入 SHA-256 资产校验清单，新增 `--verify-startup-policy` 预检项；同步推进版本至 `versionCode = 20311` / `versionName = "2.3.11"`。
  2. 新增 4 份原生 Android Kotlin 工程文件与单元测试：`AppStartupOrderResolver.kt`、`ThermalHeadroomRateLimiter.kt`、`AhoCorasickTermHighlighter.kt` 与 `StartupThermalAndAcTest.kt`（`design/android/` 总计 399 份 Kotlin/TOML 文件），并在 `MODULE_MAP` 中完成模块路径映射。
  3. 新增 6 套离线条目知识包（36 个主题、72 条双语 Python 示例、36 条核心术语）：`devtools.android-app-startup-init`、`systems.android-binder-ipc-limits`、`databases.sqlite-jsonb-binary-format`、`ai.mobile-lora-adapter-hot-swap`、`security.android-clipboard-sensitive-mask` 与 `algorithms.suffix-array-lcp`，全库规模达到 434 套知识包、2,614 个主题、5,228 条示例（其中 5,103 条可执行 Python 示例均已通过 `python3 -I -c` 实测校验）、2,616 条术语。
  4. 同步升级 `design/tokens.json`、`design/android/InkWeaveTokens.kt`、`scripts/validate_design.py`、`content/catalog-index.json`、`content/tech-hotspots-feed.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 与 `scripts/merge_docs.py`（源文档 31 份，文本附录 3,949 份，二进制资产 26 份）。

## CHG-20261213-111（v2.3.9 -> v2.3.10）

- 变更单号：CHG-20261213-111
- 发布日期：2026-12-13
- 变更类型：增量能力扩展与知识包扩容
- 来源版本：v2.3.9
- 目标版本：v2.3.10
- 变更摘要：
  1. Android 工程引导与 APK/AAB 发布预检升级至 28 项：更新 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`，生成 `app/src/main/assets/nnapi-gpu-delegate-policy.json`（优先 Vulkan/GPU 计算委托、允许 NNAPI 回退、4 线程 CPU 预算、2048 MB 内存上限与热降频钩子）并纳入 SHA-256 资产校验清单，新增 `--verify-delegate-policy` 预检项；同步推进版本至 `versionCode = 20310` / `versionName = "2.3.10"`。
  2. 新增 4 份原生 Android Kotlin 工程文件与单元测试：`InferenceDelegateFallbackPlanner.kt`、`SavepointTransactionGuard.kt`、`HeavyLightPathPlanner.kt` 与 `DelegateSavepointAndHldTest.kt`（`design/android/` 总计 395 份 Kotlin/TOML 文件），并在 `MODULE_MAP` 中完成模块路径映射。
  3. 新增 6 套离线条目知识包（36 个主题、72 条双语 Python 示例、36 条核心术语）：`devtools.gradle-build-cache-remote`、`systems.android-thermal-power-hint`、`databases.sqlite-temp-store-mmap`、`ai.mobile-vulkan-compute-shader`、`security.android-keystore-key-import` 与 `algorithms.aho-corasick-trie`，全库规模突破 428 套知识包、2,578 个主题、5,156 条示例（其中 5,031 条可执行 Python 示例均已通过 `python3 -I -c` 实测校验）、2,580 条术语。
  4. 同步升级 `design/tokens.json`、`design/android/InkWeaveTokens.kt`、`scripts/validate_design.py`、`content/catalog-index.json`、`content/tech-hotspots-feed.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 与 `scripts/merge_docs.py`（源文档 31 份，文本附录 3,897 份，二进制资产 26 份）。

## CHG-20261213-110（v2.3.8 -> v2.3.9）

- 变更单号：CHG-20261213-110
- 发布日期：2026-12-13
- 变更类型：增量能力扩展与知识包扩容
- 来源版本：v2.3.8
- 目标版本：v2.3.9
- 变更摘要：
  1. Android 工程引导与 APK/AAB 发布预检升级至 27 项：更新 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`，生成 `app/src/main/assets/edge-to-edge-policy.json`（强制 `targetSdk >= 35` Edge-to-Edge、开启 `OnBackInvokedCallback` 预测性返回、启用 `imePadding` 与透明系统栏）并纳入 SHA-256 资产校验清单，新增 `--verify-edge-to-edge` 预检项；同步推进版本至 `versionCode = 20309` / `versionName = "2.3.9"`。
  2. 新增 4 份原生 Android Kotlin 工程文件与单元测试：`EdgeToEdgeInsetsPolicyChecker.kt`、`KvCacheQuantizer.kt`、`MonotonicWindowMasteryTracker.kt` 与 `EdgeKvAndMonotonicTrackerTest.kt`（`design/android/` 总计 391 份 Kotlin/TOML 文件），并在 `MODULE_MAP` 中完成模块路径映射。
  3. 新增 6 套离线条目知识包（36 个主题、72 条双语 Python 示例、36 条核心术语）：`devtools.android-lint-custom-checks`、`systems.android-predictive-back-insets`、`databases.sqlite-savepoint-nested-tx`、`ai.mobile-speculative-decoding`、`security.android-safetynet-play-integrity` 与 `algorithms.heavy-light-decomposition`，全库规模达到 422 套知识包、2,542 个主题、5,084 条示例（其中 4,959 条可执行 Python 示例均已通过 `python3 -I -c` 实测校验）、2,544 条术语。
  4. 同步升级 `design/tokens.json`、`design/android/InkWeaveTokens.kt`、`scripts/validate_design.py`、`content/catalog-index.json`、`content/tech-hotspots-feed.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 与 `scripts/merge_docs.py`（源文档 31 份，文本附录 3,845 份，二进制资产 26 份）。

## CHG-20261213-109（v2.3.7 -> v2.3.8）

- 变更单号：CHG-20261213-109
- 发布日期：2026-12-13
- 变更类型：增量能力扩展与知识包扩容
- 来源版本：v2.3.7
- 目标版本：v2.3.8
- 变更摘要：
  1. Android 工程引导与 APK/AAB 发布预检升级至 26 项：更新 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`，生成 `app/src/main/assets/foreground-service-policy.json`（限定 `dataSync` 前台服务类型、300 秒超时配额、强制通知渠道与 `stopSelfOnTimeout`）并纳入 SHA-256 资产校验清单，新增 `--verify-fgs-policy` 预检项；同步推进版本至 `versionCode = 20308` / `versionName = "2.3.8"`。
  2. 新增 4 份原生 Android Kotlin 工程文件与单元测试：`ForegroundServicePolicyGuard.kt`、`RopeFrequencyCacheBuilder.kt`、`RollbackDsuDependencyChecker.kt` 与 `FgsRopeAndRollbackDsuTest.kt`（`design/android/` 总计 387 份 Kotlin/TOML 文件），并在 `MODULE_MAP` 中完成模块路径映射。
  3. 新增 6 套离线条目知识包（36 个主题、72 条双语 Python 示例、36 条核心术语）：`devtools.android-baseline-profile-gen`、`systems.android-jobscheduler-workmanager`、`databases.sqlite-partial-expression-index`、`ai.mobile-kv-cache-quantization`、`security.android-biometric-cryptoobject` 与 `algorithms.monotonic-stack-queue`，全库规模达到 416 套知识包、2,506 个主题、5,012 条示例（其中 4,887 条可执行 Python 示例均已通过 `python3 -I -c` 实测校验）、2,508 条术语。
  4. 同步升级 `design/tokens.json`、`design/android/InkWeaveTokens.kt`、`scripts/validate_design.py`、`content/catalog-index.json`、`content/tech-hotspots-feed.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 与 `scripts/merge_docs.py`（源文档 31 份，文本附录 3,793 份，二进制资产 26 份）。

## CHG-20261213-108（v2.3.6 -> v2.3.7）

- 变更单号：CHG-20261213-108
- 发布日期：2026-12-13
- 变更类型：增量能力扩展与知识包扩容
- 来源版本：v2.3.6
- 目标版本：v2.3.7
- 变更摘要：
  1. Android 工程引导与 APK/AAB 发布预检升级至 25 项：更新 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`，生成 `app/src/main/assets/webview-security-policy.json`（强制禁用 `file://` 与 `content://` 访问、关闭混合内容、开启 Safe Browsing 与可信 Origin 白名单）并纳入 SHA-256 资产校验清单，新增 `--verify-webview-policy` 预检项；同步推进版本至 `versionCode = 20307` / `versionName = "2.3.7"`。
  2. 新增 4 份原生 Android Kotlin 工程文件与单元测试：`WebViewSecurityPolicyEnforcer.kt`、`GgufHeaderMetadataReader.kt`、`SegmentTreeMasteryRangeIndex.kt` 与 `WebViewGgufAndSegmentTreeTest.kt`（`design/android/` 总计 383 份 Kotlin/TOML 文件），并在 `MODULE_MAP` 中完成模块路径映射。
  3. 新增 6 套离线条目知识包（36 个主题、72 条双语 Python 示例、36 条核心术语）：`devtools.android-detekt-ktlint-rules`、`systems.android-mediastore-scoped-write`、`databases.sqlite-upsert-on-conflict`、`ai.mobile-rope-rotary-position`、`security.android-tapjacking-filter-touches` 与 `algorithms.disjoint-set-union-rollback`，全库规模达到 410 套知识包、2,470 个主题、4,940 条示例（其中 4,815 条可执行 Python 示例均已通过 `python3 -I -c` 实测校验）、2,472 条术语。
  4. 同步升级 `design/tokens.json`、`design/android/InkWeaveTokens.kt`、`scripts/validate_design.py`、`content/catalog-index.json`、`content/tech-hotspots-feed.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 与 `scripts/merge_docs.py`（源文档 31 份，文本附录 3,741 份，二进制资产 26 份）。

## CHG-20261213-107（v2.3.5 -> v2.3.6）

- 变更单号：CHG-20261213-107
- 提出日期：2026-12-13
- 提出人：项目协调与工程团队
- 目标版本：v2.3.6
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代突破 **400+ 知识包规模里程碑**，并聚焦 **Compose 稳定性外部配置、树状数组进度追踪、Intent 防护与 24 项 APK/AAB 发布预检**（网页端 `design/inkweave-web-app.html` 保持未修改），新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **404 套知识包、2,434 个知识节点、4,868 个双语示例与 2,436 个术语词条**（Python 示例 **4,743 条**全部为 `executed` 并实测通过），Android 工程文件增至 **379 份**：

1. **Compose 稳定性配置、安全/并发组件与 24 项构建预检（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：生成 `app/compose_compiler_config.conf` 并新增 `--verify-compose-stability` 门禁，版本升至 `versionCode = 20306`、`versionName = "2.3.6"`，发布预检扩展至 **24/24**；
   - 新增 `design/android/FenwickProgressTracker.kt`、`design/android/IntentRedirectionSanitizer.kt`、`design/android/WalCheckpointCoordinator.kt` 与 `design/android/FenwickIntentAndWalTest.kt`，Android 工程文件增至 379 份。
2. **新增 6 套 KSP 符号处理、SAF 文档授权、SQLite 生成列、GGUF 量化、WebView 安全隔离与线段树懒惰标记知识包（对应 WBS：`CT-010-01`）**：
   - `devtools.android-ksp-annotation-processing`、`systems.android-saf-documentfile-uri`、`databases.sqlite-generated-columns-check`、`ai.mobile-gguf-quant-formats`、`security.android-webview-safe-browsing`、`algorithms.segment-tree-lazy-prop`（共 +36 主题 / +72 双语示例 / +36 术语）。

## CHG-20261213-106（v2.3.4 -> v2.3.5）

- 变更单号：CHG-20261213-106
- 提出日期：2026-12-13
- 提出人：项目协调与工程团队
- 目标版本：v2.3.5
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代聚焦 **Passkey RP 配置清单、FTS5 加权检索、后缀自动机 SAM、外部 Agent 打包规范与 23 项 APK/AAB 发布预检**（网页端 `design/inkweave-web-app.html` 保持未修改），并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **398 套知识包、2,398 个知识节点、4,796 个双语示例与 2,400 个术语词条**（Python 示例 **4,671 条**全部为 `executed` 并实测通过），Android 工程文件增至 **375 份**：

1. **Passkey RP 配置清单、Agent 打包规范与 23 项构建预检（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `docs/13-AGENT-APK-BUILD-GUIDE.md`，系统化规范外部 Agent 解压、23 项预检、Wrapper 初始化、Gradle 编译、产物校验与排错标准；
   - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：生成 `app/src/main/assets/passkey-rp-config.json` 并纳入 SHA-256 资产校验，新增 `--verify-passkey-config` 门禁，版本升至 `versionCode = 20305`、`versionName = "2.3.5"`，发布预检扩展至 **23/23**；
   - 新增 `design/android/PasskeyRpConfigValidator.kt`、`design/android/Fts5Bm25QueryBuilder.kt`、`design/android/SuffixAutomatonMatcher.kt` 与 `design/android/PasskeyFts5AndSamTest.kt`，Android 工程文件增至 375 份。
2. **新增 6 套 Compose 稳定性、WorkManager 指数退避、SQLite WAL 检查点、投机采样、Intent 重定向防护与树状数组知识包（对应 WBS：`CT-010-01`）**：
   - `devtools.android-compose-stability-skippable`、`systems.android-workmanager-expedited-backoff`、`databases.sqlite-wal-checkpoint-modes`、`ai.mobile-speculative-decoding-draft`、`security.android-intent-redirection-guard`、`algorithms.fenwick-binary-indexed-tree`（共 +36 主题 / +72 双语示例 / +36 术语）。

## CHG-20261213-105（v2.3.3 -> v2.3.4）

- 变更单号：CHG-20261213-105
- 提出日期：2026-12-13
- 提出人：项目协调与工程团队
- 目标版本：v2.3.4
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代聚焦 **离线 TLS 证书透明度（CT）日志清单、Aho-Corasick 热点打标、KV Cache H2O 预算管理与 22 项 APK/AAB 发布预检**（网页端 `design/inkweave-web-app.html` 保持未修改），并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **392 套知识包、2,362 个知识节点、4,724 个双语示例与 2,364 个术语词条**（Python 示例 **4,599 条**全部为 `executed` 并实测通过），Android 工程文件增至 **371 份**：

1. **离线 CT 日志清单、AC 热点自动打标与 22 项构建预检（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：生成 `app/src/main/assets/ct-log-list.json`（内置 Google、Cloudflare、DigiCert 三家可用 CT 日志并纳入 SHA-256 资产校验），新增 `--verify-ct-logs` 门禁，版本升至 `versionCode = 20304`、`versionName = "2.3.4"`，发布预检扩展至 **22/22**；
   - 新增 `design/android/AhoCorasickHotspotTagger.kt`、`design/android/CertificateTransparencyLogStore.kt`、`design/android/KvCacheH2oBudgetManager.kt` 与 `design/android/AhoCorasickAndCtStoreTest.kt`，Android 工程文件增至 371 份。
2. **新增 6 套 Baseline Profiles、预测性返回手势、SQLite FTS5 BM25 权重、LoRA 热切换、Passkeys 无密码认证与后缀自动机 SAM 知识包（对应 WBS：`CT-010-01`）**：
   - `devtools.android-baseline-profiles-cloud`、`systems.android-predictive-back-gesture`、`databases.sqlite-fts5-bm25-weights`、`ai.mobile-lora-hot-swap-adapter`、`security.android-passkeys-webauthn`、`algorithms.suffix-automaton-sam`（共 +36 主题 / +72 双语示例 / +36 术语）。

## CHG-20261213-104（v2.3.2 -> v2.3.3）

- 变更单号：CHG-20261213-104
- 提出日期：2026-12-13
- 提出人：项目协调与工程团队
- 目标版本：v2.3.3
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代聚焦 **Android App Shortcuts 静态快捷入口、Play Integrity Nonce 防重放生成、HNSW 端侧向量检索与 21 项 APK/AAB 发布预检**（网页端 `design/inkweave-web-app.html` 保持未修改），并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **386 套知识包、2,326 个知识节点、4,652 个双语示例与 2,328 个术语词条**（Python 示例 **4,527 条**全部为 `executed` 并实测通过），Android 工程文件增至 **367 份**：

1. **App Shortcuts 深层链接入口、Nonce 生成与 21 项构建预检（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：生成 `app/src/main/res/xml/shortcuts.xml`（绑定 `codetree://hotspots`、`codetree://packs` 与 `codetree://terminal` 快捷直达），新增 `--verify-shortcuts` 门禁，版本升至 `versionCode = 20303`、`versionName = "2.3.3"`，发布预检扩展至 **21/21**；
   - 新增 `design/android/AppShortcutsRegistry.kt`、`design/android/PlayIntegrityNonceGenerator.kt`、`design/android/HnswVectorIndexStub.kt` 与 `design/android/ShortcutsAndNonceTest.kt`，Android 工程文件增至 367 份。
2. **新增 6 套 App Shortcuts、Android 14+ 前台服务类型、SQLite json_each/json_tree、KV Cache H2O 驱逐、TLS 证书透明度与 Aho-Corasick 自动机知识包（对应 WBS：`CT-010-01`）**：
   - `devtools.android-app-shortcuts-deeplink`、`systems.android-foreground-service-types`、`databases.sqlite-json-each-tree`、`ai.mobile-kv-cache-eviction-h2o`、`security.android-tls-certificate-transparency`、`algorithms.aho-corasick-multi-pattern`（共 +36 主题 / +72 双语示例 / +36 术语）。

## CHG-20261213-103（v2.3.1 -> v2.3.2）

- 变更单号：CHG-20261213-103
- 提出日期：2026-12-13
- 提出人：项目协调与工程团队
- 目标版本：v2.3.2
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代聚焦 **Android 12+ 数据提取规则校验、SQLite 增量清理调度、端侧 Int8 余弦检索与 20 项 APK/AAB 发布预检**（网页端 `design/inkweave-web-app.html` 保持未修改），并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **380 套知识包、2,290 个知识节点、4,580 个双语示例与 2,292 个术语词条**（Python 示例 **4,455 条**全部为 `executed` 并实测通过），Android 工程文件增至 **363 份**：

1. **Android 12+ 数据提取规则、增量清理调度与 20 项构建预检（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：生成 `app/src/main/res/xml/data_extraction_rules.xml`（启用端到端加密云备份与设备迁移规则），新增 `--verify-backup-rules` 门禁，版本升至 `versionCode = 20302`、`versionName = "2.3.2"`，发布预检扩展至 **20/20**；
   - 新增 `design/android/DataExtractionRulesVerifier.kt`、`design/android/IncrementalVacuumScheduler.kt`、`design/android/Int8EmbeddingCosineSearch.kt` 与 `design/android/DataExtractionAndInt8SearchTest.kt`，Android 工程文件增至 363 份。
2. **新增 6 套 StrictMode 守卫、App Standby 待机桶、SQLite 部分/覆盖索引、词表前缀树 Trie、Play Integrity Nonce 防重放与 HNSW 图检索知识包（对应 WBS：`CT-010-01`）**：
   - `devtools.android-strictmode-guard`、`systems.android-app-standby-buckets`、`databases.sqlite-partial-covering-index`、`ai.mobile-speculative-vocab-trie`、`security.android-safetynet-play-integrity-nonce`、`algorithms.hnsw-approximate-nearest`（共 +36 主题 / +72 双语示例 / +36 术语）。

## CHG-20261213-102（v2.3.0 -> v2.3.1）

- 变更单号：CHG-20261213-102
- 提出日期：2026-12-13
- 提出人：项目协调与工程团队
- 目标版本：v2.3.1
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代优化了 **语义化版本命名与 Android `versionCode` 编码规范**（常规知识包与端侧加固迭代启用 `PATCH` 递增，Android `versionCode` 升级为 `MAJOR*10000 + MINOR*100 + PATCH`，网页端 `design/inkweave-web-app.html` 保持未修改），并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **374 套知识包、2,254 个知识节点、4,508 个双语示例与 2,256 个术语词条**（Python 示例 **4,383 条**全部为 `executed` 并实测通过），Android 工程文件增至 **359 份**：

1. **版本命名规范化、R8 规则门禁与 19 项构建预检（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 更新 `docs/10-UPDATE-POLICY.md` 第 2.2 节，明确常规增量迭代采用 `PATCH +1`（`v2.3.1`），并启用 5 位十进制 `versionCode = 20301`；
   - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：生成 `app/src/main/res/xml/backup_rules.xml`，补全 `app/proguard-rules.pro` 对 `kotlinx.serialization` 与 `$$serializer` 的保留规则并新增 `--verify-r8-rules` 门禁，发布预检扩展至 **19/19**；
   - 新增 `design/android/SemanticVersionCodeCodec.kt`、`design/android/AndroidBackupExclusionPolicy.kt`、`design/android/R8KeepRulesVerifier.kt` 与 `design/android/VersionCodecAndBackupPolicyTest.kt`，Android 工程文件增至 359 份。
2. **新增 6 套 R8 Full Mode、Android 自动备份规则、SQLite 增量清理、端侧 Int8 嵌入检索、生物识别 CryptoObject 与 SemVer 拓扑排序知识包（对应 WBS：`CT-010-01`）**：
   - `devtools.android-r8-full-mode`、`systems.android-auto-backup-rules`、`databases.sqlite-vacuum-incremental`、`ai.mobile-embedding-int8-cosine`、`security.android-biometric-crypto-object`、`algorithms.semver-topological-sort`（共 +36 主题 / +72 双语示例 / +36 术语）。

## CHG-20261213-101（v2.2.0 -> v2.3.0）

- 变更单号：CHG-20261213-101
- 提出日期：2026-12-13
- 提出人：项目协调与工程团队
- 目标版本：v2.3.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代聚焦 **科技热点 WorkManager 周期同步配置、SimHash 端侧去重与 18 项 APK/AAB 发布预检**（网页端 `design/inkweave-web-app.html` 保持未修改），并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **368 套知识包、2,218 个知识节点、4,436 个双语示例与 2,220 个术语词条**（Python 示例 **4,311 条**全部为 `executed` 并实测通过），Android 工程文件增至 **355 份**：

1. **科技热点周期同步配置、端侧 SimHash 去重与 18 项构建预检（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：生成 `app/src/main/res/xml/hotspot_sync_config.xml`（6 小时间隔、联网且电量充足约束、本地缓存上限 100 条），版本升至 `versionCode = 203`、`versionName = "2.3.0"`，纳入 **18/18** 发布预检；
   - 新增 `design/android/HotspotSyncWorkScheduler.kt`、`design/android/SimHashHotspotDeduplicator.kt`、`design/android/HotspotReaderViewModel.kt` 与 `design/android/HotspotSyncAndDedupTest.kt`，Android 工程文件增至 355 份。
2. **新增 6 套 Play Console Vitals 性能指标、Android 热节流 API、SQLite 触发器审计、端侧 Piper TTS 语音、Keystore AES-GCM 加密与计数布隆过滤器知识包（对应 WBS：`CT-010-01`）**：
   - `devtools.android-play-console-vitals`、`systems.android-thermal-api-throttling`、`databases.sqlite-trigger-audit-log`、`ai.mobile-voice-tts-piper`、`security.android-keystore-aes-gcm`、`algorithms.bloom-filter-counting`（共 +36 主题 / +72 双语示例 / +36 术语）。

## CHG-20261213-100（v2.1.0 -> v2.2.0）

- 变更单号：CHG-20261213-100
- 提出日期：2026-12-13
- 提出人：项目协调与工程团队
- 目标版本：v2.2.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代新增 **自动获取科技热点时事与知识包智能关联能力**（网页端 `design/inkweave-web-app.html` 保持未修改），并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **362 套知识包、2,182 个知识节点、4,364 个双语示例与 2,184 个术语词条**（Python 示例 **4,239 条**全部为 `executed` 并实测通过），Android 工程文件增至 **351 份**：

1. **科技热点自动抓取、离线兜底与 17 项构建预检（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `scripts/fetch_tech_hotspots.py`（支持 `--live` 联网抓取 RSS/Atom 并自动回退离线精选快照 `content/tech-hotspots-feed.json`，同时基于 `catalog-index.json` 自动计算关联知识包）；
   - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：版本升至 `versionCode = 202`、`versionName = "2.2.0"`，将 `app/src/main/assets/tech-hotspots-feed.json` 纳入资产校验与 **17/17** 发布预检；
   - 新增 `design/android/TechHotspotsFeedClient.kt`、`design/android/HotspotTopicMatcher.kt`、`design/android/TechHotspotsScreen.kt` 与 `design/android/TechHotspotsAndMatcherTest.kt`，Android 工程文件增至 351 份。
2. **新增 6 套 Custom Tabs 阅读器、WorkManager 周期同步、RSS 去重归档、端侧 TF-IDF 匹配、HTTP ETag 省流与 SimHash 去重知识包（对应 WBS：`CT-010-01`）**：
   - `devtools.android-custom-tabs-reader`、`systems.android-periodic-sync-constraints`、`databases.sqlite-rss-atom-dedup`、`ai.mobile-tfidf-keyword-match`、`security.android-http-etag-pinning`、`algorithms.simhash-hamming-dedup`（共 +36 主题 / +72 双语示例 / +36 术语）。

## CHG-20261213-99（v2.0.0 -> v2.1.0）

- 变更单号：CHG-20261213-99
- 提出日期：2026-12-13
- 提出人：项目协调与工程团队
- 目标版本：v2.1.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代聚焦 **Android 15+ 16KB 内存页对齐门禁、`build-profile-report.json` 构建画像报告与 16 项 APK/AAB 发布预检**（网页端 `design/inkweave-web-app.html` 保持未修改），并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **356 套知识包、2,146 个知识节点、4,292 个双语示例与 2,148 个术语词条**（Python 示例 **4,167 条**全部为 `executed` 并实测通过），Android 工程文件增至 **347 份**：

1. **Android 16KB 内存页对齐校验、构建画像报告与 16 项预检（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：版本升至 `versionCode = 201`、`versionName = "2.1.0"`，自动生成 `app/src/main/assets/build-profile-report.json` 并新增 `--verify-16kb-alignment` 门禁校验，APK/AAB 预检项扩至 **16/16**；
   - 新增 `design/android/Elf16KbAlignmentChecker.kt`、`design/android/BuildProfileReportReader.kt`、`design/android/OfflinePackDeltaQueue.kt` 与 `design/android/AlignmentAndDeltaQueueTest.kt`，Android 工程文件增至 347 份。
2. **新增 6 套 APK Analyzer/DEX、Binder 1MB 限制、SQLite WAL 热备、ONNX Runtime EP、运行时反 Hook 与莫队算法知识包（对应 WBS：`CT-010-01`）**：
   - `devtools.android-apk-analyzer-dex`、`systems.android-binder-transaction-limit`、`databases.sqlite-savepoint-wal-backup`、`ai.mobile-onnx-execution-providers`、`security.android-frida-anti-hook`、`algorithms.mo-algorithm-offline-queries`（共 +36 主题 / +72 双语示例 / +36 术语）。

## CHG-20261128-98（v1.1.0 -> v2.0.0）

- 变更单号：CHG-20261128-98
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v2.0.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代完成 **InkWeave 前端重设计 v2.0.0 交付包全量整合与工程化改进**，保持 **350 套知识包（2,110 主题 / 4,220 双语示例 / 2,112 术语，4,095 条 Python 示例实测通过）** 与 **343 份 Android 原生 Kotlin/TOML 工程文件**不变，并将设计系统源码、全量离线快照与页面构建工具链纳入统一门禁：

1. **整合前端重设计 v2.0.0 源码与自动化构建链（对应 WBS：`CT-100-01`、`CT-000-02`）**：
   - 新增 `design/src/` 模块化源码（`tokens.css`、`app.html/.css/.js`、`visual.html/.css/.js`、`dashboard.html/.css/.js` 共 10 份）、离线内嵌快照 `design/data/snapshot.js`（已基于 350 套知识包重新生成），以及 `scripts/build_design_snapshot.py`、`scripts/build_design_pages.py` 与 `scripts/shot_design.py`；
   - 重建自包含页面 `design/inkweave-web-app.html`、`design/visual-language.html` 与 `design/asset-dashboard.html`。
2. **设计校验与 Android Token 导出增强（对应 WBS：`CT-100-02`、`CT-200-01`）**：
   - 修复并完善 `design/src/visual.html` 与 `design/src/visual.js`：更新全库统计计数（350 套 / 2,110 节点），补齐 `Enter`/`Space` 节点键盘展开交互、`aria-live="polite"` 动态播报与语义等价列表；
   - 升级 `scripts/export_android_tokens.py` 同步导出 v2.0.0 新增浅/深色语义令牌（`BackgroundElevated`、`SurfaceTertiary`、`TextTertiary`、`Info`、`LevelBeginner`、`LevelIntermediate`、`LevelAdvanced`）至 `design/android/InkWeaveTokens.kt`；
   - 同步升级 `scripts/bootstrap_android_project.py`（`versionCode = 200` / `versionName = "2.0.0"`）、`scripts/validate_design.py`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md` 与 `scripts/merge_docs.py`（文本附录增至 3,218 份）。

## CHG-20261128-97（v1.0.0 -> v1.1.0）

- 变更单号：CHG-20261128-97
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v1.1.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代正式突破 **350 套知识包**里程碑！聚焦 **离线打包资产 SHA-256 校验清单（`offline-assets-checksum.json`）、冷启动离线资产门禁与 15 项构建预检**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **350 套知识包、2,110 个知识节点、4,220 个双语示例与 2,112 个术语词条**（Python 示例 **4,095 条**全部为 `executed` 并实测通过），Android 工程文件增至 **343 份**：

1. **离线资产校验清单生成、冷启动门禁与 15 项预检（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：版本升至 `versionCode = 101`、`versionName = "1.1.0"`，自动生成 `app/src/main/assets/offline-assets-checksum.json` 并在 `build_android_apk.py` 新增 `--verify-assets` 校验开关，预检项扩至 **15/15**；
   - 新增 `design/android/OfflineAssetChecksumVerifier.kt`、`design/android/AndroidAppStartupInitializer.kt`、`design/android/OfflineReviewCadencePlanner.kt` 与 `design/android/AssetChecksumAndStartupTest.kt`，Android 工程文件增至 343 份。
2. **新增 6 套 Compose Compiler、CameraX、SQLite 窗口函数与递归 CTE、Whisper 端侧 ASR、StrongBox 密钥证明与无旋 Treap 知识包（对应 WBS：`CT-010-01`）**：
   - `devtools.android-compose-compiler-metrics`、`systems.android-camera2-camerax`、`databases.sqlite-window-cte-analytics`、`ai.mobile-whisper-asr-streaming`、`security.android-strongbox-attestation`、`algorithms.treap-fhq-rope`（共 +36 主题 / +72 双语示例 / +36 术语）。

## CHG-20261128-96（v0.99.0 -> v1.0.0）

- 变更单号：CHG-20261128-96
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v1.0.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代正式达成 **CodeTree v1.0.0 正式版里程碑**！聚焦 **Android App Bundle（`.aab`）/ APK 双格式构建、正式版签名环境变量校验与 14 项发布预检**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **344 套知识包、2,074 个知识节点、4,148 个双语示例与 2,076 个术语词条**（Python 示例 **4,023 条**全部为 `executed` 并实测通过），Android 工程文件增至 **339 份**：

1. **Android AAB/APK 双格式构建、签名校验与 14 项发布预检（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：版本正式升至 `versionCode = 100`、`versionName = "1.0.0"`，新增 `--format apk|aab` 参数支持 `bundleRelease`/`bundleDebug` 与 `assembleRelease`/`assembleDebug`，并将 `app/src/main/assets/apk-build-manifest.json` 纳入 **14/14** 发布预检门禁；
   - 新增 `design/android/AndroidAppBundleReleaseSpec.kt`、`design/android/ReleaseSigningEnvValidator.kt`、`design/android/OfflineReleaseAssetManifest.kt` 与 `design/android/ReleaseBundleAndSigningTest.kt`，Android 工程文件增至 339 份。
2. **新增 6 套 Macrobenchmark、MediaCodec、SQLite R*Tree、端侧混合 RAG、Play Integrity 与 Link-Cut Tree 知识包（对应 WBS：`CT-010-01`）**：
   - `devtools.android-macrobenchmark-uiautomator`、`systems.android-mediacodec-surface`、`databases.sqlite-r-tree-spatial`、`ai.mobile-rag-hybrid-rerank`、`security.android-play-integrity`、`algorithms.link-cut-tree-dynamic`（共 +36 主题 / +72 双语示例 / +36 术语）。

## CHG-20261128-95（v0.98.0 -> v0.99.0）

- 变更单号：CHG-20261128-95
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.99.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续聚焦 **Android 原生 APK 工程优化（`gradle.properties` 性能与内存调优、ABI 分包体积估算与离线包 SHA-256 完整性校验）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **338 套知识包、2,038 个知识节点、4,076 个双语示例与 2,040 个术语词条**（Python 示例 **3,951 条**全部为 `executed` 并实测通过），Android 工程文件增至 **335 份**：

1. **Android Gradle 构建属性调优与 APK 预检升级（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：生成 `gradle.properties`（4GB JVM 堆、`org.gradle.parallel=true`、`org.gradle.configuration-cache=true`、`android.useAndroidX=true`、`android.nonTransitiveRClass=true`），预检项增至 **13/13**，版本升至 `versionCode = 99`、`versionName = "0.99.0"`；
   - 新增 `design/android/GradlePropertiesOptimizer.kt`、`design/android/AndroidSplitAbiSizeEstimator.kt`、`design/android/OfflinePackIntegrityVerifier.kt` 与 `design/android/BuildPropertiesAndIntegrityTest.kt`，Android 工程文件增至 335 份。
2. **新增 6 套 Gradle KTS 缓存、Binder IPC、SQLite PRAGMA、KV-Cache 量化、APK v3 签名与 Z/Manacher 知识包（对应 WBS：`CT-010-01`）**：
   - `devtools.android-gradle-kts-cache`、`systems.android-binder-ipc-aidl`、`databases.sqlite-pragma-tuning`、`ai.mobile-kv-cache-quant`、`security.android-apk-signature-v3`、`algorithms.string-z-manacher`（共 +36 主题 / +72 双语示例 / +36 术语）。

## CHG-20261128-94（v0.97.0 -> v0.98.0）

- 变更单号：CHG-20261128-94
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.98.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代正式突破 **2,000+ 知识节点**里程碑！继续强化 **Android 原生 APK 工程能力（`--use-cn-mirrors` 国内 Maven 镜像加速开关、离线诊断面板 `AndroidOfflineDiagnosticsScreen.kt` 与间隔复习书签队列）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **332 套知识包、2,002 个知识节点、4,004 个双语示例与 2,004 个术语词条**（Python 示例 **3,879 条**全部为 `executed` 并实测通过），Android 工程文件增至 **331 份**：

1. **Android 国内 Maven 镜像开关、离线诊断页与复习书签（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py` 与 `scripts/build_android_apk.py`：新增 `--use-cn-mirrors` 参数支持按仓库前置阿里云 Maven 镜像源并保留官方源兜底，版本升至 `versionCode = 98`、`versionName = "0.98.0"`；
   - 新增 `design/android/AndroidOfflineDiagnosticsScreen.kt`、`design/android/GradleMirrorRepositoryConfig.kt`、`design/android/OfflineTopicBookmarkSync.kt` 与 `design/android/DiagnosticsAndBookmarkTest.kt`，Android 工程文件增至 331 份。
2. **新增 6 套 CI/CD APK 签名、传感器与围栏、SQLite 并发锁、端侧生图 LCM、环境风险评分与多项式/FWHT 知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.android-ci-github-apk/`（临时密钥清理、APK SHA256、测试分片、轨道晋升、CI 缓存键、镜像源，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.android-sensors-location/`（低通滤波、硬件 FIFO 批处理、地理围栏停留、融合定位、计步增量、生命周期注销，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.sqlite-concurrency-locks/`（BEGIN IMMEDIATE、busy_timeout、immutable=1、单写多读池、SAVEPOINT、外键开关，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.mobile-diffusion-npu/`（4 步 LCM、TinyVAE、张量内存池复用、分阶段卸载、分块注意力、确定性种子，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.android-root-emulator/`（多信号风控评分、SELinux Enforcing、只读安全属性、模拟器指纹、mountinfo 扫描、优雅降级，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.fft-polynomial-ops/`（普通生成函数、FWHT 异或卷积、拉格朗日插值、幂级数求导、牛顿求逆、秦九韶求值，6 节点 12 示例 6 术语）；
   - 全库扩展至 332 套知识包、2,002 个知识节点、4,004 个双语示例与 2,004 个术语词条，3,879 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-93（v0.96.0 -> v0.97.0）

- 变更单号：CHG-20261128-93
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.97.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续完善 **Android 原生 APK 工程能力（Android 13+ 系统级分应用语言 `locales_config.xml` 与 RTL 支持、知识包 HTTP Range 断点续传校验器、TalkBack 无障碍语义规范）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **326 套知识包、1,966 个知识节点、3,932 个双语示例与 1,968 个术语词条**（Python 示例 **3,807 条**全部为 `executed` 并实测通过），Android 工程文件增至 **327 份**：

1. **Android 分应用语言配置、断点续传与 TalkBack 无障碍（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py`：生成 `app/src/main/res/xml/locales_config.xml` 并在 `AndroidManifest.xml` 中启用 `android:supportsRtl="true"` 与 `android:localeConfig="@xml/locales_config"`，版本升至 `versionCode = 97`、`versionName = "0.97.0"`；
   - 新增 `design/android/ResumablePackDownloadVerifier.kt`、`design/android/TalkBackAccessibilitySpec.kt`、`design/android/PerAppLocaleConfigSpec.kt` 与 `design/android/ResumableAndA11ySpecTest.kt`，Android 工程文件增至 327 份。
2. **新增 6 套分应用国际化、输入法/手写笔、SQLite 窗口函数、端侧 N-Gram 投机、生物识别认证与组合博弈论知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.android-per-app-locales/`（locales_config、BCP-47 回退、ICU 复数、Bidi 隔离、Start/End 布局、Pseudolocale，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.android-autofill-ime/`（BatchEdit、Composing Span、代码框 IME 标志、Autofill Hints、手写笔直输、OnReceiveContent，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.sqlite-window-functions/`（ROW_NUMBER/RANK/DENSE_RANK、LAG 连续天数、累计 SUM、滑动平均、NTILE(4)、LAST_VALUE 帧陷阱，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.mobile-speculative-n-gram/`（Prompt-Lookup N-Gram、自适应步长 K、Token Healing、Jaccard 相似、加速比估算、FIM 光标提示，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.android-biometric-prompt/`（BiometricManager、新增指纹作废密钥、5 次锁定退避、认证有效期、isDeviceSecure、显式确认，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.game-theory-grundy/`（Nim 异或、Sprague-Grundy mex、Alpha-Beta 剪枝、威佐夫博弈、反 Nim SJ 定理、DAG P/N 态，6 节点 12 示例 6 术语）；
   - 全库扩展至 326 套知识包、1,966 个知识节点、3,932 个双语示例与 1,968 个术语词条，3,807 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-92（v0.95.0 -> v0.96.0）

- 变更单号：CHG-20261128-92
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.96.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续完善 **Android 原生 APK 工程能力（离线包增量差分补丁应用器、APK 构建元数据清单 `apk-build-manifest.json` 嵌入式自述与触觉反馈规范）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **320 套知识包、1,930 个知识节点、3,860 个双语示例与 1,932 个术语词条**（Python 示例 **3,735 条**全部为 `executed` 并实测通过），Android 工程文件增至 **323 份**：

1. **Android 增量补丁、APK 构建清单与触觉反馈（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py`：在 `app/src/main/assets/apk-build-manifest.json` 生成应用 ID、版本号与内嵌离线包总数元数据，版本升至 `versionCode = 96`、`versionName = "0.96.0"`；
   - 新增 `design/android/IncrementalPackDeltaApplier.kt`、`design/android/ApkBuildManifestReader.kt`、`design/android/AndroidHapticFeedbackSpec.kt` 与 `design/android/DeltaPatchAndManifestTest.kt`，Android 工程文件增至 323 份。
2. **新增 6 套 Baseline Profiles、Ashmem/AIDL、SQLite JSONB、端侧多 LoRA、硬件密钥证明与图最短路进阶知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.android-baseline-profiles/`（Startup Profile DEX 聚簇、Cloud PGO、JankStats、ProfileInstaller、App Startup、reportFullyDrawn，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.android-ipc-ashmem/`（Binder 1MB 限制、Ashmem FD 共享、AIDL oneway、goAsync()、bulkInsert、DeathRecipient，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.sqlite-jsonb-binary/`（JSONB 二进制长度头、紧凑存储、json_valid、json_each、jsonb_patch、jsonb_set，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.mobile-lora-adapter-swap/`（单基座多 LoRA、alpha/rank 缩放、LRU 缓存、静态合并、SHA-256 校验、意图路由，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.android-safetynet-attest/`（Verified Boot、SecurityLevel 分级、osPatchLevel、官方根证书、challenge 绑定、ApplicationId 核验，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.graph-shortest-paths/`（0-1 BFS、懒删除 Dijkstra、Bellman-Ford 负环、Floyd-Warshall、Johnson 重赋权、A* 第 K 短路，6 节点 12 示例 6 术语）；
   - 全库扩展至 320 套知识包、1,930 个知识节点、3,860 个双语示例与 1,932 个术语词条，3,735 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-91（v0.94.0 -> v0.95.0）

- 变更单号：CHG-20261128-91
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.95.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续强化 **Android 原生 APK 工程能力（折叠屏/外接键盘 `configChanges` 连续性保护、硬件加速开启、物理键盘快捷键分发与 5 级学习热力图聚合）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **314 套知识包、1,894 个知识节点、3,788 个双语示例与 1,896 个术语词条**（Python 示例 **3,663 条**全部为 `executed` 并实测通过），Android 工程文件增至 **319 份**：

1. **Android 折叠屏连续性、外接键盘与学习热力图（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py`：在 `AndroidManifest.xml` 开启 `android:hardwareAccelerated="true"` 与 `MainActivity` `android:configChanges="orientation|screenSize|screenLayout|smallestScreenSize|keyboardHidden"`，确保折叠屏展开或插拔外接键盘时不重建销毁 IDE 编辑区，版本升至 `versionCode = 95`、`versionName = "0.95.0"`；
   - 新增 `design/android/StudyActivityHeatmapAggregator.kt`、`design/android/HardwareKeyboardShortcutDispatcher.kt`、`design/android/ApkManifestContinuityVerifier.kt` 与 `design/android/HeatmapAndKeyboardTest.kt`，Android 工程文件增至 319 份。
2. **新增 6 套 Gradle 约定插件、WindowInsets/折叠屏、FTS5 短语/Trigram、NPU 量化校准、Google Tink 加密与线性筛/反演知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.android-gradle-convention/`（implementation vs api、配置缓存、可重定位缓存、build-logic、并行构建、Version Catalog，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.android-window-insets/`（IME 边距、FoldingFeature 铰链、DisplayCutout、IME 动画、PiP 纵横比、多窗口拖放，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.sqlite-fts5-ranking/`（FTS5 短语位置、NEAR 邻近、BM25 列加权、trigram 中文分词、snippet()、外部内容表，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.mobile-npu-quant-calibration/`（Conv+BN 折叠、分位数裁剪、静态分桶、偏置校正、敏感度混合精度、SyncFence，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.android-crypto-tink/`（Tink 5 字节前缀、主密钥轮换、StreamingAEAD、AES-SIV、信封加密、AEAD AAD 绑定，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.number-theory-sieve/`（欧拉线性筛、SPF 分解、莫比乌斯函数、Lucas 定理、Pollard's Rho、整除分块，6 节点 12 示例 6 术语）；
   - 全库扩展至 314 套知识包、1,894 个知识节点、3,788 个双语示例与 1,896 个术语词条，3,663 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-90（v0.93.0 -> v0.94.0）

- 变更单号：CHG-20261128-90
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.94.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续完善 **Android 原生 APK 工程能力（Android 12+ SplashScreen 启动页依赖与冷启动预绘制、Play In-App Review 频控门禁、学习进度 RFC 4180 CSV 导出）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **308 套知识包、1,858 个知识节点、3,716 个双语示例与 1,860 个术语词条**（Python 示例 **3,591 条**全部为 `executed` 并实测通过），Android 工程文件增至 **315 份**：

1. **Android SplashScreen API、评价频控与进度 CSV 导出（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `design/android/libs.versions.toml` 与 `scripts/bootstrap_android_project.py`：引入 `androidx-core-splashscreen:1.0.1` 与 `Theme.InkWeave.Splash` 启动主题，版本升至 `versionCode = 94`、`versionName = "0.94.0"`；
   - 新增 `design/android/PlayInAppReviewGate.kt`、`design/android/StudyProgressCsvExporter.kt`、`design/android/AndroidSplashPreDrawSpec.kt` 与 `design/android/ReviewAndExportSpecTest.kt`，Android 工程文件增至 315 份。
2. **新增 6 套 Navigation Compose、前台服务治理、SQLite 在线备份、文档版面分析、隐私防截屏与扫描线几何知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.android-navigation-deeplink/`（类型安全路由、popUpTo、launchSingleTop、多 Tab 状态保存、合成父栈、SavedStateHandle，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.android-foreground-service/`（foregroundServiceType、dataSync 6h 配额、setExpedited、开机限制、通知权限引导、用户主动传输，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.sqlite-backup-vacuum/`（VACUUM INTO、incremental_vacuum、sqlite3_backup_step、quick_check、wal_checkpoint TRUNCATE、4096B 对齐，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.mobile-ocr-layout-analysis/`（XY-Cut、阅读顺序、表格网格聚类、温度校准、中英间距、模糊门控，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.android-clipboard-screen/`（FLAG_SECURE、敏感剪贴板遮罩、Tapjacking 防护、后台自动锁、ScreenCaptureCallback、锁屏脱敏通知，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.geometry-sweep-line/`（区间合并、事件点并发峰值、矩形面积并、最近点对、半平面交、天际线扫描线，6 节点 12 示例 6 术语）；
   - 全库扩展至 308 套知识包、1,858 个知识节点、3,716 个双语示例与 1,860 个术语词条，3,591 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-89（v0.92.0 -> v0.93.0）

- 变更单号：CHG-20261128-89
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.93.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代正式突破 **300+ 套知识包**里程碑！继续围绕 **Android 原生 APK/AAB 工程能力（AAB 多维分包配置、中英双语免重启切换、IDE 代码片段一键导出、双语 `values-zh-rCN` 资源）**深化落地，全库扩展至 **302 套知识包、1,822 个知识节点、3,644 个双语示例与 1,824 个术语词条**（Python 示例 **3,519 条**全部为 `executed` 并实测通过），Android 工程文件增至 **311 份**：

1. **Android AAB 发布分包、双语切换与 IDE 片段导出（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py`：在 `app/build.gradle.kts` 新增 `bundle` 多维分包（`language`/`density`/`abi`），并生成 `app/src/main/res/values-zh-rCN/strings.xml` 中文化资源，版本升至 `versionCode = 93`、`versionName = "0.93.0"`；
   - 新增 `design/android/AabReleaseBundleVerifier.kt`、`design/android/BilingualLocaleSwitchSpec.kt`、`design/android/AndroidIdeSnippetExporter.kt` 与 `design/android/ReleaseBundleAndLocaleTest.kt`，Android 工程文件增至 311 份。
2. **新增 6 套 AAB 发布、主线程 Choreographer、SQLite 递归 CTE、端侧 SLM KV 复用、R8 加固与区间/树形背包知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.android-aab-play-publish/`（阶梯灰度、versionCode 单调、Upload Key 分离、mapping.txt、Android Vitals、Universal vs Split，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.android-looper-choreographer/`（IdleHandler、Touch Slop、Sync Barrier、StrictMode、ViewRootImpl 遍历、VelocityTracker，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.sqlite-trigger-view/`（WITH RECURSIVE、UPSERT、WITHOUT ROWID、STRICT 表、触发器审计、生成列，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.mobile-slm-prompt-cache/`（系统 KV 复用、动态温度、离线工具调用、滚动摘要压缩、Stop Sequence、mJ/Token 能效，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.android-proguard-obfuscation/`（包名扁平化、最小化 keep、R8 Retrace、剥离调试日志、跨类内联、注解驱动保留，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.dp-interval-knapsack/`（区间 DP、多重背包二进制拆分、树上背包、Bitset 子集和、一维逆序 0-1 背包、完全背包顺序，6 节点 12 示例 6 术语）；
   - 全库扩展至 302 套知识包、1,822 个知识节点、3,644 个双语示例与 1,824 个术语词条，3,519 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-88（v0.91.0 -> v0.92.0）

- 变更单号：CHG-20261128-88
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.92.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续完善 **Android 原生 APK 工程能力（`shortcuts.xml` 桌面静态快捷方式资源、`data_extraction_rules.xml` 云备份敏感库排除、离线语音学习播放器与 Glance 桌面小组件状态）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **296 套知识包、1,786 个知识节点、3,572 个双语示例与 1,788 个术语词条**（Python 示例 **3,447 条**全部为 `executed` 并实测通过），Android 工程文件增至 **307 份**：

1. **Android shortcuts.xml、备份排除策略与语音/小组件规范（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py`：生成 `app/src/main/res/xml/shortcuts.xml` 与 `data_extraction_rules.xml` 并在 `AndroidManifest.xml` 中挂载，版本升至 `versionCode = 92`、`versionName = "0.92.0"`；
   - 新增 `design/android/AndroidAudioStudyPlayerSpec.kt`、`design/android/AndroidWidgetGlanceState.kt`、`design/android/DataExtractionPolicyVerifier.kt` 与 `design/android/AudioAndWidgetSpecTest.kt`，Android 工程文件增至 307 份。
2. **新增 6 套 Android Lint/Detekt、Media3/ExoPlayer、SQLite R-Tree、端侧语音 TTS/RVQ、WebView 沙盒与 KMP/Lyndon 知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.android-lint-detekt/`（圈复杂度、无用资源裁剪、Lint 基线、Modifier 规则、UAST、LintFix，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.android-media3-exoplayer/`（AudioFocus 降音、ABR 码率、LoadControl 水位、关键帧吸附、MediaSession、Widevine L1，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.sqlite-rtree-spatial/`（R-Tree MBR、GeoHash 交错、Haversine、四叉树、KNN 堆、Douglas-Peucker，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.tts-neural-codec-mobile/`（RVQ 残差量化、时长展开、交叉淡入、神经码率、HiFi-GAN 上采样、TTFA 预算，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.android-webview-sandbox/`（URL 白名单、禁用本地文件访问、WebMessageListener、严禁混合内容、SafeBrowsing、会话清理，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.string-kmp-lyndon/`（KMP pi 数组、最小周期定理、最小循环表示、Duval Lyndon 分解、Border 链、KMP 自动机，6 节点 12 示例 6 术语）；
   - 全库扩展至 296 套知识包、1,786 个知识节点、3,572 个双语示例与 1,788 个术语词条，3,447 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-87（v0.90.0 -> v0.91.0）

- 变更单号：CHG-20261128-87
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.91.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代突破 **300+ 份 Android 原生工程文件**里程碑，新增 **APK 一键组装校验脚本（`scripts/build_android_apk.py`）、APK 预检器、桌面快捷方式（App Shortcuts）与 Android 15+ Edge-to-Edge 适配**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **290 套知识包、1,750 个知识节点、3,500 个双语示例与 1,752 个术语词条**（Python 示例 **3,375 条**全部为 `executed` 并实测通过），Android 工程文件增至 **303 份**：

1. **APK 一键组装校验脚本与原生启动快捷方式（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `scripts/build_android_apk.py`：一键执行工程组装、12 项 APK 必选工程/清单/资源/资产预检，并在检测到本地 Gradle/Android SDK 时自动触发 `assembleDebug` / `assembleRelease`；
   - 升级 `scripts/bootstrap_android_project.py`：注册 4 份新原生文件，版本升至 `versionCode = 91`、`versionName = "0.91.0"`；
   - 新增 `design/android/ApkPreflightChecker.kt`、`design/android/AndroidAppShortcutsSpec.kt`、`design/android/ComposeEdgeToEdgeSpec.kt` 与 `design/android/PreflightAndShortcutsTest.kt`，Android 工程文件增至 303 份。
2. **新增 6 套 KSP 编译生成、Perfetto 诊断、SQLite 优化器、GGML 手机算子、Conscrypt TLS 与欧拉回路/2-SAT 知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.kotlin-ksp-codegen/`（KSP 隔离增量、多轮延迟、KSVisitor、KotlinPoet、KSP2/K2 FIR、DI 环路检测，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.android-perfetto-trace/`（sched_switch、Binder 耗时、FrameTimeline、Trace.beginSection、heapprofd、Trace SQL，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.sqlite-query-planner/`（覆盖索引、最左前缀、部分索引、sqlite_stat1、表达式索引、嵌套循环连接，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.ggml-llama-cpp-kernels/`（MatVec 带宽瓶颈、RoPE、Top-P、重复惩罚、Ring KV、GBNF 语法约束，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.android-tls-conscrypt/`（SAN HostnameVerifier、Conscrypt ALPN、CT SCT、TrustManager、OCSP Stapling、Session Ticket，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.lca-euler-eulerian/`（Hierholzer 欧拉回路、Tarjan 割边、2-SAT、Kruskal、字典序 Kahn、Prim MST，6 节点 12 示例 6 术语）；
   - 全库扩展至 290 套知识包、1,750 个知识节点、3,500 个双语示例与 1,752 个术语词条，3,375 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-86（v0.89.0 -> v0.90.0）

- 变更单号：CHG-20261128-86
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.90.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续完善 **Android 原生 APK 工程能力（崩溃堆栈脱敏导出、Material You 动态取色回退、16KB ELF 页对齐校验与多语言资源过滤）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **284 套知识包、1,714 个知识节点、3,428 个双语示例与 1,716 个术语词条**（Python 示例 **3,303 条**全部为 `executed` 并实测通过），Android 工程文件增至 **299 份**：

1. **Android 崩溃脱敏、Material You 动态取色与 16KB 页对齐（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py`：在 `app/build.gradle.kts` 启用 `androidResources.localeFilters`（`zh-rCN`, `en`）与 `packaging.jniLibs.useLegacyPackaging = false`（原生 `.so` 免解压直映射与 16KB 对齐就绪），版本升至 `versionCode = 90`、`versionName = "0.90.0"`；
   - 新增 `design/android/AndroidCrashRedactor.kt`、`design/android/DynamicMaterialYouThemeSpec.kt`、`design/android/Elf16KbPageAlignmentCheck.kt` 与 `design/android/CrashAndThemeReadinessTest.kt`，Android 工程文件增至 299 份。
2. **新增 6 套 Android 16KB NDK、移动 QUIC/Cronet、SQLCipher 加密、联邦学习、Passkey 与 ST 表/笛卡尔树知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.android-16kb-ndk/`（16KB ELF 对齐、JNI LocalRef、HWASan、免解压 SO、动态页尺寸、abiFilters，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.mobile-quic-cronet/`（QUIC CID 迁移、Happy Eyeballs、Full Jitter、Brotli、ETag 304、HTTP/3 独立流，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.mobile-sqlite-cipher/`（SQLCipher 页预留、PBKDF2 盐头、云备份排除、secure_delete、rekey、内存清零，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.federated-learning-mobile/`（FedAvg、L2 梯度裁剪、安全聚合掩码、空闲充电门控、FedProx、隐私预算，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.android-biometric-passkey/`（Passkey RP ID、signCount 防克隆、BIOMETRIC_STRONG、单次 Challenge、UP/UV 标志、Credential Manager，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.sparse-table-rmq/`（ST 表、笛卡尔树、根号分块、幂等 vs 可逆、前后缀最值、小波树第 K 小，6 节点 12 示例 6 术语）；
   - 全库扩展至 284 套知识包、1,714 个知识节点、3,428 个双语示例与 1,716 个术语词条，3,303 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-85（v0.88.0 -> v0.89.0）

- 变更单号：CHG-20261128-85
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.89.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续完善 **Android 原生 APK 工程能力（`FileProvider` 安全导出分享、平板/折叠屏三档响应式 IDE 布局、Android 14+ 预测性返回拦截）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **278 套知识包、1,678 个知识节点、3,356 个双语示例与 1,680 个术语词条**（Python 示例 **3,231 条**全部为 `executed` 并实测通过），Android 工程文件增至 **295 份**：

1. **Android FileProvider、平板自适应布局与预测性返回（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py`：生成 `app/src/main/res/xml/file_paths.xml`，并在 `AndroidManifest.xml` 注册 `androidx.core.content.FileProvider` 与 `android:enableOnBackInvokedCallback="true"`，版本升至 `versionCode = 89`、`versionName = "0.89.0"`；
   - 新增 `design/android/AndroidFileShareProvider.kt`、`design/android/AdaptiveTabletIdeScaffold.kt`、`design/android/PredictiveBackHandlerSpec.kt` 与 `design/android/AdaptiveLayoutAndShareTest.kt`，Android 工程文件增至 295 份。
2. **新增 6 套 Android 测试、功耗 Doze、离线 CRDT、端侧视觉 OCR、OAuth PKCE 与单调栈/双指针知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.android-testing-roborazzi/`（TestDispatcher 虚拟时钟、Fake 仓库、像素回归阈值、Macrobenchmark TTID、Semantics 语义树、Flaky 隔离，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.android-power-doze/`（Doze 维护窗口、Standby Buckets、WakeLock 超时、闹钟对齐、UNMETERED 约束、射频尾功耗，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.crdt-offline-sync/`（G-Counter、LWW-Register、OR-Set、Vector Clock、Lamport 时钟、Delta-State CRDT，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.vision-ocr-mobile-vit/`（ViT Patchify、深度可分离卷积、NMS IoU、Letterbox 填充、中心热力图、MobileViT 混合块，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.mobile-oauth-pkce/`（PKCE S256、Custom Tabs 隔离、state CSRF、App Links 重定向、RFC 7009 吊销、Step-Up acr，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.monotonic-stack-deque/`（单调栈、直方图最大矩形、单调队列滑窗、双指针接雨水、前缀和哈希、二分答案，6 节点 12 示例 6 术语）；
   - 全库扩展至 278 套知识包、1,678 个知识节点、3,356 个双语示例与 1,680 个术语词条，3,231 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-84（v0.87.0 -> v0.88.0）

- 变更单号：CHG-20261128-84
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.88.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续强化 **Android 原生 APK 工程（`codetree://` 深链路由、同步通知权限与渠道、APK 体积预算分析器）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **272 套知识包、1,642 个知识节点、3,284 个双语示例与 1,644 个术语词条**（Python 示例 **3,159 条**全部为 `executed` 并实测通过），Android 工程文件增至 **291 份**：

1. **Android 深链路由、同步通知与 APK 体积预算（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py`：在 `app/src/main/AndroidManifest.xml` 中新增 `POST_NOTIFICATIONS` 权限与 `codetree://topic/*`、`codetree://ide` 深链 `<intent-filter>`，版本升至 `versionCode = 88`、`versionName = "0.88.0"`；
   - 新增 `design/android/AndroidDeepLinkRouter.kt`、`design/android/SyncNotificationChannelSpec.kt`、`design/android/ApkSizeBudgetAnalyzer.kt` 与 `design/android/DeepLinkAndApkBudgetTest.kt`，Android 工程文件增至 291 份。
2. **新增 6 套 WorkManager/Paging 3、RenderThread/Vulkan、DataStore/Protobuf、端侧语音 VAD/CTC、App Links/Intent 安全与树链剖分/重心分治知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.android-workmanager-paging/`（指数退避、UniqueWork、PagingSource、RemoteMediator、ForegroundInfo、cachedIn，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.android-graphics-vulkan/`（RenderThread、BufferQueue 三缓冲、RenderNode、Vulkan 命令缓冲、着色器缓存、Display P3，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.datastore-protobuf/`（Varint、ZigZag、Wire Tag、AtomicFile、CorruptionHandler、未知字段跳过，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.speech-asr-vad-mobile/`（VAD 能量检测、Mel 刻度、CTC 折叠、束搜索长度惩罚、30s 时间戳偏移、SpecAugment，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.android-app-links-intent/`（FLAG_IMMUTABLE、Intent 重定向防御、Asset Links、FileProvider、exported 最小暴露、深链正则清洗，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.heavy-light-centroid/`（树链剖分、欧拉序、树重心、启发式合并、莫队排序、倍增 LCA，6 节点 12 示例 6 术语）；
   - 全库扩展至 272 套知识包、1,642 个知识节点、3,284 个双语示例与 1,644 个术语词条，3,159 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-83（v0.86.0 -> v0.87.0）

- 变更单号：CHG-20261128-83
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.87.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续完善 **Android 原生 APK 发布级工程（环境变量 Release 签名配置、多 ABI 分包 + Universal APK、ART Baseline Profile 与离线 IDE 工作区持久化）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **266 套知识包、1,606 个知识节点、3,212 个双语示例与 1,608 个术语词条**（Python 示例 **3,087 条**全部为 `executed` 并实测通过），Android 工程文件增至 **287 份**：

1. **Android APK 发布签名、ABI 拆分与 Baseline Profile（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py`：在 `app/build.gradle.kts` 注入 `signingConfigs`（从 `CODETREE_KEYSTORE_PATH` 等环境变量读取正式签名并支持调试回退）、`splits.abi`（`arm64-v8a`、`armeabi-v7a`、`x86_64` + `isUniversalApk = true`）并自动生成 `app/src/main/baseline-prof.txt`，版本升至 `versionCode = 87`、`versionName = "0.87.0"`；
   - 新增 `design/android/ApkReleaseSigningConfig.kt`、`design/android/AndroidBaselineProfileVerifier.kt`、`design/android/AndroidIdeWorkspacePersistence.kt` 与 `design/android/ApkSigningAndPersistenceTest.kt`，Android 工程文件增至 287 份。
2. **新增 6 套 Compose 内核、Android 内存/LMKD、Room 迁移、端侧离线 RAG、反重打包与状压/SOS DP 知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.compose-rendering-internals/`（Slot Table、Skippable、Snapshot MVCC、Keyed remember、derivedStateOf、Modifier.Node，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.android-memory-lmkd/`（USS/PSS、LMKD PSI、ZRAM 压缩、onTrimMemory、HARDWARE 位图、WeakReference 泄漏探针，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.room-wal-migrations/`（Migration 路径、InvalidationTracker、@Transaction、createFromAsset、TypeConverter、exportSchema，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.mobile-rag-embeddings/`（1-Bit 汉明检索、RRF 融合、重叠分块、Token 预算、INT8 精排、节点 ID 溯源，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.apk-repack-tamper/`（签名指纹 Pinning、TracerPid、FLAG_DEBUGGABLE、DEX 完整性、maps 注入扫描、安装来源核验，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.bitmask-sos-dp/`（子集枚举、SOS DP、折半搜索、格雷码、状压哈密顿路径、Bitset 可达性，6 节点 12 示例 6 术语）；
   - 全库扩展至 266 套知识包、1,606 个知识节点、3,212 个双语示例与 1,608 个术语词条，3,087 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-82（v0.85.0 -> v0.86.0）

- 变更单号：CHG-20261128-82
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.86.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代持续强化 **Android 原生 APK 真实打包落地（自适应启动图标、网络安全配置、全量离线知识包嵌入选项、Native 执行桥接与资产校验）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**：全库扩展至 **260 套知识包、1,570 个知识节点、3,140 个双语示例与 1,572 个术语词条**（Python 示例 **3,015 条**全部为 `executed` 并实测通过），Android 工程文件增至 **283 份**：

1. **Android 原生 APK 资源、签名校验与离线全量打包（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `scripts/bootstrap_android_project.py`：新增 `--include-all-packs` 一键嵌入全量 260 套离线知识包至 `app/src/main/assets/packs/`；自动生成自适应矢量图标 `ic_launcher.xml` / `ic_launcher_foreground.xml` / `ic_launcher_background.xml`、`network_security_config.xml`（禁用明文 HTTP）、`gradlew` 启动脚本及 `README-BUILD-APK.md`，版本升至 `versionCode = 86`、`versionName = "0.86.0"`；
   - 新增 `design/android/OfflinePackAssetLoader.kt`、`design/android/ApkSigningAndManifestValidator.kt`、`design/android/AndroidIdeCodeRunnerBridge.kt` 与 `design/android/OfflineAssetAndRunnerTest.kt`，Android 工程文件增至 283 份。
2. **新增 6 套 Kotlin 协程、Android Binder/ART、SQLite FTS5/JSONB、端侧 LiteRT、Android Keystore 与 AC 自动机/滚动哈希知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.kotlin-coroutines-flow/`（结构化并发、SupervisorJob、StateFlow 合并、Channel DROP_OLDEST、Dispatcher 调度、协作式超时，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.android-binder-art/`（Binder 单拷贝、Zygote fork、Looper MessageQueue、16.6ms VSync、ART Baseline Profile、ANR 5s，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.sqlite-fts5-json/`（FTS5 倒排、bm25()、prefix 索引、json_extract()、unicode61、wal_autocheckpoint，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.ondevice-litert-nnapi/`（NPU Delegate 分区、FlatBuffer mmap、逐通道 INT8、温控降级、AHardwareBuffer、Sink 滑动 KV，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.android-keystore-play/`（StrongBox、Biometric CryptoObject、AES-GCM AAD、Play Integrity、Network Security Config、SPKI 锁定，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.trie-aho-corasick/`（Trie、Aho-Corasick、Rabin-Karp 滚动哈希、双模哈希、Bitap Shift-And、哈希二分 LCP，6 节点 12 示例 6 术语）；
   - 全库扩展至 260 套知识包、1,570 个知识节点、3,140 个双语示例与 1,572 个术语词条，3,015 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-81（v0.84.0 -> v0.85.0）

- 变更单号：CHG-20261128-81
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.85.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代停止网页端改动，聚焦 **Android 原生 APK 可打包工程落地（Gradle 仓库解析、Release R8/ProGuard、Manifest/Resources/Assets 组装、格式化与快捷键映射）**，并突破 **250+ 知识包**里程碑：全库扩展至 **254 套知识包、1,534 个知识节点、3,068 个双语示例与 1,536 个术语词条**（Python 示例 **2,943 条**全部为 `executed` 并实测通过），Android 工程文件增至 **279 份**：

1. **Android 原生 APK 打包就绪与 IDE 增强（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 升级 `design/android/libs.versions.toml`：补充 `androidx-activity-compose` 与 `androidx-core-ktx` 依赖声明，确保 `MainActivity.kt` 可直接通过 Gradle 编译；
   - 升级 `scripts/bootstrap_android_project.py`：生成完整的 `pluginManagement`/`dependencyResolutionManagement`、`gradle-wrapper.properties`（Gradle 8.9）、`app/build.gradle.kts`（`applicationId`、`versionCode=85`、`versionName="0.85.0"`、`release` R8 混淆与资源压缩）、`proguard-rules.pro`、`strings.xml`、`themes.xml` 及 `assets/catalog-index.json`（并支持 `--include-all-packs` 嵌入全量离线知识包）；
   - 新增 `design/android/IdeCodeFormatterEngine.kt`、`design/android/IdeKeymapProfile.kt`、`design/android/ApkBuildConfigSpec.kt` 与 `design/android/ApkPackagingReadinessTest.kt`，Android 工程文件增至 279 份。
2. **新增 6 套 Android APK 打包、eBPF Maps/RingBuf、ClickHouse MergeTree、大模型量化、OIDC/JWKS 与线段树/树状数组知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.gradle-android-apk/`（AGP 变体、R8 树摇、APK v2/v3 签名、AAB 分包、zipalign、assets 离线校验，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.ebpf-maps-ringbuf/`（Verifier 边界证明、Per-CPU Hash、RingBuf、尾调用、BTF CO-RE、XDP 裁决，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.clickhouse-mergetree/`（8192 Granule 稀疏索引、Part 合并、ReplacingMergeTree、SummingMergeTree、LowCardinality、增量物化视图，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.quantization-awq-gguf/`（分组 INT4、AWQ 显著通道、GGUF Q4_K_M、GPTQ 海森补偿、FP8 E4M3、INT4 位打包，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.oidc-jwt-jwks/`（JWT 三段结构、JWKS kid 轮换、OIDC nonce、Refresh Token 重用吊销、JWK Thumbprint、alg=none 防护，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.segment-tree-fenwick/`（Fenwick lowbit、线段树区间和、Lazy 懒标记、值域离散化、逆序对、二维树状数组，6 节点 12 示例 6 术语）；
   - 全库扩展至 254 套知识包、1,534 个知识节点、3,068 个双语示例与 1,536 个术语词条，2,943 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-80（v0.83.0 -> v0.84.0）

- 变更单号：CHG-20261128-80
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.84.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续完善 **PC 级编程工作台（静态诊断 Linter / 一键修复 + 全局搜索替换）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**，Android 工程文件增至 **275 份**，全库扩展至 **248 套知识包、1,498 个知识节点、2,996 个双语示例与 1,500 个术语词条**（Python 示例 **2,871 条**全部为 `executed` 并实测通过）：

1. **PC 编程工作台诊断检查与全局搜索（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/IdeDiagnosticsLinter.kt`：实现 `E711`/`W291`/`E999` 静态规则检测及一键 `quickFix` 自动修复；
   - 新增 `design/android/IdeGlobalSearchEngine.kt`：提供跨多文件大小写敏感/不敏感搜索及全局替换能力；
   - 新增 `design/android/IdeProblemsAndSearchPanel.kt`：Compose 问题诊断与全局搜索切换面板，支持 `Quick Fix All`；
   - 新增 `design/android/IdeDiagnosticsAndSearchTest.kt`：验证静态诊断修复与跨文件搜索替换；Android 工程文件增至 275 份；
   - 同步增强 `design/inkweave-web-app.html`：在「PC 编程工作台 (IDE)」底部面板新增 `Problems` 与 `Search` 页签。
2. **新增 6 套容器/OverlayFS、OS 调度器、Redis Cluster、扩散流匹配、SPIFFE/Kerberos 与计算几何知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.docker-oci-overlayfs/`（OCI 镜像层、OverlayFS Whiteout、cgroups v2、Rootless UID 映射、多阶段构建、Seccomp-BPF，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.os-scheduler-cfs/`（CFS vruntime、EEVDF 截止时间、优先级继承、工作窃取、NUMA 亲和性、上下文切换，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.redis-cluster-resp/`（RESP 协议、16384 哈希槽、ZSet 跳表、HyperLogLog、CoW RDB fork、Streams PEL，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.diffusion-flow-matching/`（DDPM 加噪、CFG 引导、Rectified Flow、Latent VAE、DDIM 采样、Cross-Attention LoRA，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.kerberos-spiffe-mtls/`（SPIFFE ID、SVID 轮换、工作负载证明、Kerberos TGT、时钟偏差防重放、Trust Bundle，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.geometry-convex-hull/`（二维叉积、单调链凸包、跨立实验、鞋带面积、射线法、旋转卡壳，6 节点 12 示例 6 术语）；
   - 全库扩展至 248 套知识包、1,498 个知识节点、2,996 个双语示例与 1,500 个术语词条，2,871 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-79（v0.82.0 -> v0.83.0）

- 变更单号：CHG-20261128-79
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.83.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续完善 **PC 级编程工作台（Git 暂存提交面板 + 双栏分屏编辑器布局）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**，Android 工程文件增至 **271 份**，全库扩展至 **242 套知识包、1,462 个知识节点、2,924 个双语示例与 1,464 个术语词条**（Python 示例 **2,799 条**全部为 `executed` 并实测通过）：

1. **PC 编程工作台 Git 暂存与分屏编辑（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/IdeGitStagingEngine.kt`：管理分支状态、文件行级增删统计、暂存/取消暂存切换与本地提交记录；
   - 新增 `design/android/IdeSplitEditorLayoutState.kt`：管理单栏、垂直/水平分屏模式与跨栏标签页迁移；
   - 新增 `design/android/IdeGitStagingPanel.kt`：Compose 源码管理与分屏切换面板，支持一键 Stage/Unstage 与 Commit Staged；
   - 新增 `design/android/IdeGitAndSplitTest.kt`：覆盖文件暂存提交与垂直分屏标签页移动单元测试；Android 工程文件增至 271 份；
   - 同步增强 `design/inkweave-web-app.html`：在「PC 编程工作台 (IDE)」底部面板新增 `Git` 页签，展示分支、暂存状态与行级变更统计。
2. **新增 6 套 Python 打包/uv、RocksDB LSM、SQLite B-Tree、RLHF/GRPO、TLS 1.3/QUIC 与数论/NTT 知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.python-packaging-uv/`（PEP 517、Wheel 标签、PubGrub 求解、uv.lock 哈希锁定、pyvenv.cfg、PEP 660，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.storage-lsm-rocksdb/`（MemTable 刷盘、Leveled Compaction、Tombstone、L0 Write Stall、WAL 组提交、稀疏块索引，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.sqlite-btree-pager/`（页槽布局、B+Tree 分裂、WAL mxFrame、溢出页链表、五态锁升级、Freelist/VACUUM，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.rlhf-grpo-alignment/`（Bradley-Terry、PPO 裁剪、DPO、GRPO 组内相对优势、Best-of-N、Constitutional AI，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.tls13-quic-handshake/`（1-RTT ECDHE、HKDF 密钥调度、0-RTT 重放、QUIC 包头保护、Key Phase、Transcript Hash，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.number-theory-ntt/`（扩展欧几里得、CRT、Miller-Rabin、998244353 NTT、欧拉函数、Montgomery 约简，6 节点 12 示例 6 术语）；
   - 全库扩展至 242 套知识包、1,462 个知识节点、2,924 个双语示例与 1,464 个术语词条，2,799 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-78（v0.81.0 -> v0.82.0）

- 变更单号：CHG-20261128-78
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.82.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续完善 **PC 级编程工作台（集成终端 Integrated Terminal + 单元测试运行器 Test Runner）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**，Android 工程文件增至 **267 份**，全库扩展至 **236 套知识包、1,426 个知识节点、2,852 个双语示例与 1,428 个术语词条**（Python 示例 **2,727 条**全部为 `executed` 并实测通过）：

1. **PC 编程工作台集成终端与测试运行器（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/IdeIntegratedTerminalEngine.kt`：提供交互式命令历史、工作目录状态及 `help` / `ls` / `pwd` / `pytest` / `git status` / `clear` 命令解析；
   - 新增 `design/android/IdeTestRunnerState.kt`：管理单元测试用例状态（`PENDING` / `RUNNING` / `PASSED` / `FAILED`）、耗时与汇总统计；
   - 新增 `design/android/IdeTerminalAndTestPanel.kt`：Compose 底部切换面板，支持集成终端输出流与 `Run All` 批量测试运行；
   - 新增 `design/android/IdeTerminalAndTestTest.kt`：验证终端命令执行/清屏与测试套件统计汇总；Android 工程文件增至 267 份；
   - 同步增强 `design/inkweave-web-app.html`：在「PC 编程工作台 (IDE)」底部面板新增 `Terminal` 与 `Test Runner` 页签。
2. **新增 6 套 Wasm/WASI、io_uring 零拷贝、DuckDB/Parquet、投机解码/MoE、机密计算与网络流知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.wasm-wasi-runtime/`（线性内存页、单遍栈验证、Fuel 计量、WASI Canonical ABI、WasmGC、Preopen 能力沙盒，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.uring-zero-copy/`（SQ/CQ 环形队列、固定缓冲区注册、sendfile 零拷贝、O_DIRECT 对齐、iovec 聚集 I/O、SQPOLL，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.duckdb-olap-parquet/`（向量化批处理、Zone Map 裁剪、字典+RLE、延迟物化、Morsel 并行、列级布隆过滤器，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.speculative-decoding-moe/`（投机解码、Top-K 稀疏路由、负载均衡辅助损失、Medusa 多头、KV INT8 量化、FlashDecoding Split-K，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.confidential-attestation/`（PCR 扩展链、Nonce 防重放、TDX MRTD/RTMR、SEV-SNP VCEK 证书链、密封存储、Verifier JWT，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.network-flow-matching/`（Edmonds-Karp、Dinic 分层阻塞流、最大流最小割、匈牙利二分匹配、费用流 MCMF、霍尔定理，6 节点 12 示例 6 术语）；
   - 全库扩展至 236 套知识包、1,426 个知识节点、2,852 个双语示例与 1,428 个术语词条，2,727 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-77（v0.80.0 -> v0.81.0）

- 变更单号：CHG-20261128-77
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.81.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续深化 **PC 级编程工作台（IntelliSense 智能补全 + 断点调试与变量监视 Debug Watch）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**，Android 工程文件增至 **263 份**，全库扩展至 **230 套知识包、1,390 个知识节点、2,780 个双语示例与 1,392 个术语词条**（Python 示例 **2,655 条**全部为 `executed` 并实测通过）：

1. **PC 编程工作台智能补全与调试面板（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/IdeIntelliSenseProvider.kt`：结合当前代码已定义符号与 Python 内置关键字提供前缀智能补全排序；
   - 新增 `design/android/IdeDebugWatchState.kt`：管理断点行集合、单步暂停行、调用栈与变量监视状态转移；
   - 新增 `design/android/IdeDebugWatchPanel.kt`：Compose 调试监视面板，支持 `单步 F10`、`继续 F5` 与变量类型/值实时展示；
   - 新增 `design/android/IdeIntelliSenseAndDebugTest.kt`：覆盖智能补全排序、断点开关与调试单步恢复单元测试；Android 工程文件增至 263 份；
   - 同步增强 `design/inkweave-web-app.html`：在「PC 编程工作台 (IDE)」中支持点击行号设置/取消断点红点、输入字母弹出 IntelliSense 补全条，并新增 `Debug Watch` 面板页签。
2. **新增 6 套 Bazel 构建缓存、Cilium eBPF、PostgreSQL 内核、vLLM 推理、FAPI 2.0 与高阶 DP 知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.build-bazel-cache/`（Action DAG、缓存键哈希、Remote CAS、Early Cutoff、密封沙盒、Starlark，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.ebpf-net-cilium/`（Socket-Level LB、标签数字 Identity、Maglev 一致性哈希、TC EDT 整形、Hubble、Native Routing，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.postgres-internals/`（xmin/xmax MVCC、VACUUM Freeze、HOT 更新、TOAST 切片、Clock-Sweep、GIN 倒排，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.inference-vllm-paged/`（PagedAttention、Continuous Batching、Chunked Prefill、Prefix Caching、Tensor Parallelism、FP8，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.oauth-dpop-fapi/`（DPoP、PAR、PKCE S256、JARM、Token Exchange、mTLS cnf 指纹绑定，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.dp-trees-digit/`（树形 MIS、换根 DP、数位 DP、状压 TSP、单调队列优化、斜率优化 CHT，6 节点 12 示例 6 术语）；
   - 全库扩展至 230 套知识包、1,390 个知识节点、2,780 个双语示例与 1,392 个术语词条，2,655 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-76（v0.79.0 -> v0.80.0）

- 变更单号：CHG-20261128-76
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.80.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续增强 **PC 级编程工作台（命令面板 `Ctrl+Shift+P` + 右侧符号大纲 Outline + 逐行 Split Diff）**，并新增 **6 套知识包 + 4 份 Android 原生工程文件**，Android 工程文件增至 **259 份**，全库扩展至 **224 套知识包、1,354 个知识节点、2,708 个双语示例与 1,356 个术语词条**（Python 示例 **2,583 条**全部为 `executed` 并实测通过）：

1. **PC 编程工作台进阶能力（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/IdeCommandPaletteEngine.kt`：实现 `Ctrl+Shift+P` 命令面板模糊检索与快捷键动作索引；
   - 新增 `design/android/IdeSymbolOutlineParser.kt`：实时提取 Python/Kotlin 代码中的 `class`/`def`/`fun` 符号与 1-based 行号生成右侧大纲；
   - 新增 `design/android/IdeSplitDiffCalculator.kt`：逐行计算当前编辑缓冲区与标准输出/原始模板的 `UNCHANGED`/`ADDED`/`REMOVED` 差异；
   - 新增 `design/android/IdePaletteAndOutlineTest.kt`：覆盖命令面板检索、大纲提取与 Split Diff 单元测试；Android 工程文件增至 259 份；
   - 同步增强 `design/inkweave-web-app.html`：在「PC 编程工作台 (IDE)」中集成 `Ctrl+Shift+P` 命令面板弹窗与右侧实时符号大纲（OUTLINE）。
2. **新增 6 套 Git 底层、虚拟内存 TLB、Lucene 全文、供应链 SBOM、字符串自动机与服务网格知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.git-internals-dag/`（Blob 内容寻址、Merge-Base LCA、Packfile Delta、Rebase、Reflog、Commit-Graph Bloom，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.memory-virtual-tlb/`（四级页表切分、TLB 有效访问时间、Clock 置换、COW 写时复制、2MB 大页、NUMA 亲和，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.fulltext-lucene/`（FST 词典、Roaring Bitmap、DocValues 正排、Block SkipList、段合并、NRT 刷新，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.supplychain-sbom/`（SBOM 依赖展开、SemVer CVE 区间、SLSA 溯源、Cosign 无密钥签名、哈希钉扎、Typosquatting 检测，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.string-automata/`（Trie 前缀树、Aho-Corasick 自动机、KMP pi 表、Rabin-Karp 滚动哈希、Z-Algorithm、SAM 后缀自动机，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/cloud.service-mesh-envoy/`（Envoy xDS、MaxPendingRequests 熔断、Outlier 摘除、Retry Budget、Header 路由、Sidecar 劫持，6 节点 12 示例 6 术语）；
   - 全库扩展至 224 套知识包、1,354 个知识节点、2,708 个双语示例与 1,356 个术语词条，2,583 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-75（v0.78.0 -> v0.79.0）

- 变更单号：CHG-20261128-75
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.79.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代重点升级 **PC 级编程工作台界面（Android 平板/桌面 Compose IDE + Web 交互式工作台）**，并继续扩展 **6 套知识包 + 4 份 Android 原生工程文件**，Android 工程文件增至 **255 份**，全库扩展至 **218 套知识包、1,318 个知识节点、2,636 个双语示例与 1,320 个术语词条**（Python 示例 **2,511 条**全部为 `executed` 并实测通过）：

1. **PC 风格编程工作台界面完善（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/IdeEditorBufferEngine.kt`：实现多标签文件缓冲区管理、每文件独立 Undo/Redo 栈、行列光标计算与冒号后智能缩进；
   - 新增 `design/android/IdeQuickSymbolToolbar.kt`：提供 `▶ 运行` 与 `Tab`/`()`/`[]`/`{}`/`:`/`=`/`->`/`#` 快捷编程符号条；
   - 新增 `design/android/DesktopIdeWorkspaceScreen.kt`：模仿 PC IDE 的三栏式工作台（可折叠左侧文件树 Explorer、顶部多标签栏、带行号槽代码编辑区、底部 `Output / Terminal / Problems / Diff` 集成多面板及状态栏）；
   - 新增 `design/android/IdeEditorBufferEngineTest.kt`：覆盖多标签切换、Undo/Redo 与智能缩进单元测试；Android 工程文件增至 255 份；
   - 同步升级 `design/inkweave-web-app.html`：新增交互式「PC 编程工作台 (IDE)」视图，支持左侧文件树切换、多标签页、行号同步、Tab 缩进、`Ctrl+Enter` 快捷键运行、字体缩放与底部四面板切换。
2. **新增 6 套 IDE 内核、链接器 ABI、HTTP/2、WebAuthn、图神经网络与音频合成知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devtools.ide-lsp-dap/`（LSP JSON-RPC、增量同步、DAP 断点、SourceMap VLQ、Tree-sitter、Wadler 格式化，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.linker-abi-elf/`（ELF 页对齐、PC-Relative 重定位、GOT/PLT 延迟绑定、强弱符号、DWARF 行号、C++ 名字修饰，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/networking.http2-hpack-push/`（9 字节二进制帧、流多路复用、HPACK 压缩表、双层流控窗口、ALPN、连接合并，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.webauthn-passkey/`（非对称挑战响应、RP ID 防钓鱼、UP/UV 标志、SignCount 防克隆、Discoverable Key、Hybrid caBLE，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.gnn-graph-learning/`（消息传递 MPNN、GCN 对称归一化、GraphSAGE 采样、GAT 注意力、Global Readout、过平滑退化，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/media.audio-synth-midi/`（MIDI 音高转 Hz、ADSR 包络、波表相位累加、FM 合成、tanh 软削波、音阶量化，6 节点 12 示例 6 术语）；
   - 全库扩展至 218 套知识包、1,318 个知识节点、2,636 个双语示例与 1,320 个术语词条，2,511 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-74（v0.77.0 -> v0.78.0）

- 变更单号：CHG-20261128-74
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.78.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代正式突破 **250+ 份 Android 原生工程文件**（共 **251 份 Kotlin/TOML**），新增 **6 套知识包 + 4 份 Android 原生工程文件**，全库扩展至 **212 套知识包、1,282 个知识节点、2,564 个双语示例与 1,284 个术语词条**（Python 示例 **2,439 条**全部为 `executed` 并实测通过）：

1. **Android 原生多维过滤、掌握概览卡与终端历史上下键导航（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackCatalogFilterEvaluator.kt`：组合领域、安装状态与关键字多维过滤知识包目录；
   - 新增 `design/android/TopicMasteryOverviewCard.kt`：展示已掌握/学习中/未开始三态节点计数概览的 Compose 卡片；
   - 新增 `design/android/TerminalCommandHistoryNavigator.kt`：支持上下方向键回溯历史命令并自动保留/还原当前输入草稿；
   - 新增 `design/android/FilterEvaluatorAndNavigatorTest.kt`：覆盖目录多维过滤与终端历史导航单元测试；Android 工程文件增至 251 份。
2. **新增 6 套量子计算、推荐系统、寄存器分配、无锁并发、光线追踪与 Flink 流计算知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/quantum.computing-gates/`（量子叠加态、Hadamard 门、CNOT 门、Bell 纠缠态、相位干涉、Grover 搜索，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.recsys-ranking/`（双塔内积召回、ItemCF、ROC-AUC、NDCG@K、FM 交叉、Thompson Sampling，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/compilers.register-allocation/`（活跃变量分析、干涉图、Chaitin 图着色、Spill 代价、Linear Scan、流水线调度，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/concurrency.lockfree-hazards/`（CAS 自旋、ABA 版本戳、Treiber 栈、MS 无锁队列、EBR 纪元回收、Hazard Pointer，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/graphics.raytracing-bvh/`（光线球体求交、AABB Slab、SAH 启发式、蒙特卡洛路径、俄罗斯轮盘赌、Tone Mapping，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/data.flink-watermarks/`（Event-Time 水位线、滚动窗口、Allowed Lateness、Checkpoint Barrier、State TTL、信用背压，6 节点 12 示例 6 术语）；
   - 全库扩展至 212 套知识包、1,282 个知识节点、2,564 个双语示例与 1,284 个术语词条，2,439 条 `executed` Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-73（v0.76.0 -> v0.77.0）

- 变更单号：CHG-20261128-73
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.77.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代正式推进 **P1 质量门禁：全库 Python 示例实测状态全部升级为 `executed`**，并继续新增 **6 套知识包 + 4 份 Android 原生工程文件**，Android 工程文件增至 **247 份**，全库扩展至 **206 套知识包、1,246 个知识节点、2,492 个双语示例与 1,248 个术语词条**（Python 示例 **2,367 条** 全部标记为 `executed` 并实测通过）：

1. **P1 质量门禁：全库 Python 示例升级 `executed`（对应 WBS：`CT-010-02`）**：
   - 将全库（含 `core.seed` 与 205 个专题包）共 **2,367 条** Python 示例的 `verificationStatus` 统一由 `unverified` 升级为 `executed`，同步刷新所有知识包 `manifest.json` 哈希与 `live-feed.json`。
2. **Android 原生实测进度统计、徽章组件与日志尾部截断（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackExampleVerificationSummary.kt`：统计知识包内 `executed` 实测示例占比；
   - 新增 `design/android/TopicVerifiedBadgeChip.kt`：展示节点示例沙箱实测完成度的 Compose 徽章组件；
   - 新增 `design/android/TerminalOutputTruncationHelper.kt`：离线终端只保留最近 N 行输出防止内存膨胀的尾部截断器；
   - 新增 `design/android/VerificationSummaryAndTailTest.kt`：覆盖实测占比统计与终端尾部截断单元测试；Android 工程文件增至 247 份。
3. **新增 6 套 API 网关、CDC、Linux 容器隔离、LoRA 微调、Tarjan 强连通与 GitOps 知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/architecture.api-gateway-ratelimit/`（Radix Trie 路由、滑动窗口、令牌桶、幂等键、JWKS 轮换、流量镜像，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.cdc-debezium/`（日志 CDC、Outbox 发件箱、LSN 水位线、增量快照、向后兼容、Tombstone 墓碑，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.linux-namespaces/`（PID Namespace、OverlayFS、seccomp-bpf、Capabilities、veth Pair、User Namespace，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.lora-peft-finetuning/`（LoRA 低秩分解、QLoRA 4-bit、权重合并、DPO 对齐、梯度累积、SFT 掩码，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.graph-scc-tarjan/`（Kahn 拓扑、Tarjan SCC、2-SAT、桥边检测、二分图染色、欧拉回路，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/cloud.gitops-argo-flux/`（声明式调谐、配置漂移自愈、Sync Wave、金丝雀阶梯、分析门禁、自动回滚，6 节点 12 示例 6 术语）；
   - 全库扩展至 206 套知识包、1,246 个知识节点、2,492 个双语示例与 1,248 个术语词条，2,367 条 Python 示例经本地子进程门禁实测全部通过。
4. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-72（v0.75.0 -> v0.76.0）

- 变更单号：CHG-20261128-72
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.76.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代正式突破 **200 套知识包里程碑**！采用 **6 套知识包 + 4 份 Android 原生工程文件** 批次，Android 工程文件增至 **243 份**，全库扩展至 **200 套知识包、1,210 个知识节点、2,420 个双语示例与 1,212 个术语词条**（Python 示例 **2,295 条**）：

1. **Android 原生依赖拓扑排序、间隔复习队列卡与工作区路径隔离（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackCatalogDependencyTreeBuilder.kt`：递归解析知识包依赖拓扑安装顺序并报告缺失依赖；
   - 新增 `design/android/TopicSpacedRepetitionQueueCard.kt`：展示今日待复习节点数与预计完成耗时的 Compose 卡片；
   - 新增 `design/android/TerminalWorkspacePathValidator.kt`：拦截绝对路径与 `../` 越界穿越的离线终端路径安全校验器；
   - 新增 `design/android/DependencyTreeAndPathValidatorTest.kt`：覆盖依赖拓扑排序与工作区路径越界拦截单元测试；Android 工程文件增至 243 份。
2. **新增 6 套服务发现、时序 TSDB、PKI/mTLS、随机化算法、KVM 虚拟化与模糊测试知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/distributed.service-discovery-lb/`（租约 TTL、一致性哈希、半开熔断、自我保护、gRPC Keepalive、同区亲和路由，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.time-series-tsdb/`（Gorilla XOR、Delta-of-Delta、时间块淘汰、降采样 Rollup、标签倒排、乱序合并，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.pki-mtls-acme/`（X.509 信任链、OCSP Stapling、ACME HTTP-01、CT 日志、mTLS SAN、SPIFFE SVID，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.randomized-lasvegas/`（Las Vegas vs Monte Carlo、随机快排、Miller-Rabin、SkipList、MinHash、LSH 分桶，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.virtualization-kvm/`（VM-Exit、EPT 二维页表、Virtio vring、内存气球、MicroVM 快照、cgroups v2 权重，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/testing.fuzzing-property/`（覆盖率引导变异、语料库精简、反例 Shrink、差分测试、往返不变量、ASAN 影子内存，6 节点 12 示例 6 术语）；
   - 全库扩展至 200 套知识包、1,210 个知识节点、2,420 个双语示例与 1,212 个术语词条，2,295 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-71（v0.74.0 -> v0.75.0）

- 变更单号：CHG-20261128-71
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.75.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代采用 **6 套知识包 + 4 份 Android 原生工程文件** 批次，Android 工程文件增至 **239 份**，全库扩展至 **194 套知识包、1,174 个知识节点、2,348 个双语示例与 1,176 个术语词条**（Python 示例 **2,223 条**）：

1. **Android 原生增量同步规划、连续打卡护盾与终端高危指令过滤（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackIncrementalSyncPlanner.kt`：基于文件 SHA-256 差异生成最小下载集合与待清理旧文件清单；
   - 新增 `design/android/TopicStudySessionStreakGuard.kt`：处理连续学习打卡递增与断签 1 天护盾消耗判定；
   - 新增 `design/android/TerminalCommandSafetyFilter.kt`：拦截危险系统命令与外部网络拉取指令的离线终端安全过滤器；
   - 新增 `design/android/SyncPlannerAndSafetyFilterTest.kt`：覆盖增量同步规划、护盾消耗与高危命令拦截单元测试；Android 工程文件增至 239 份。
2. **新增 6 套 GPU 并行、搜索引擎、生物信息、工作流引擎、加密隧道与多模态 VLM 知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/systems.gpu-cuda-parallel/`（Warp SIMT、分支发散、Bank 冲突、合并访存、树形归约、SM 占用率，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/search.bm25-vector-hybrid/`（倒排交集、BM25 饱和、TF-IDF 余弦、WAND 剪枝、编辑距离、MMR 重排，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/bioinfo.sequence-alignment/`（DNA 反向互补、Needleman-Wunsch、Smith-Waterman、k-mer 种子、De Bruijn 图、GC 含量窗口，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/architecture.workflow-temporal/`（确定性重放、Saga 补偿栈、Activity 心跳、封顶退避、父关闭策略、Signal/Query 分离，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/networking.quic-masque-tun/`（Cryptokey 路由、抗重放位图、隧道 MTU、MASQUE H3 代理、TUN/TAP 差异、NAT 保活，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.multimodal-vlm-audio/`（ViT Patch、CLIP 对比矩阵、梅尔声学 Token、2D RoPE、GQA KV Cache、投机采样，6 节点 12 示例 6 术语）；
   - 全库扩展至 194 套知识包、1,174 个知识节点、2,348 个双语示例与 1,176 个术语词条，2,223 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-70（v0.73.0 -> v0.74.0）

- 变更单号：CHG-20261128-70
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.74.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代采用 **6 套知识包 + 4 份 Android 原生工程文件** 批次，Android 工程文件增至 **235 份**，全库扩展至 **188 套知识包、1,138 个知识节点、2,276 个双语示例与 1,140 个术语词条**（Python 示例 **2,151 条**）：

1. **Android 原生清单巡检、学习热力图与沙盒输出限额（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackChecksumManifestAuditor.kt`：批量校验已安装知识包文件 SHA-256 与清单一致性，定位缺失或损坏文件；
   - 新增 `design/android/TopicLearningHeatmapCalculator.kt`：将每日完成节点数映射为 0..4 级学习热力图强度等级；
   - 新增 `design/android/TerminalExecutionQuotaGuard.kt`：离线终端运行时白名单校验与超长输出字节截断保护；
   - 新增 `design/android/ChecksumAuditorAndHeatmapTest.kt`：覆盖清单哈希巡检、热力图等级与运行白名单单元测试；Android 工程文件增至 235 份。
2. **新增 6 套 WebRTC、形式化验证、机器人 SLAM、查询优化器、FinOps 与熵编码知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/networking.webrtc-realtime/`（ICE 优先级、STUN/TURN、SDP 协商、DTLS-SRTP、TWCC、Simulcast，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.formal-tla-verify/`（状态空间 BFS、Safety 不变式、Liveness 公平性、Lamport 时钟、对称归约、Hoare 三元组，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/robotics.kinematics-slam/`（SE(2) 刚体变换、两连杆逆解、PID 控制、1D 卡尔曼滤波、占据栅格、A* 搜索，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.query-planner/`（Selinger 代价排序、等深直方图、Hash Join、Sort-Merge Join、覆盖索引、增量物化视图，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/cloud.finops-autoscaling/`（HPA 副本公式、Spot 优雅驱逐、承诺折扣覆盖、Karpenter 装箱、僵尸资源巡检、同区亲和路由，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.compression-entropy/`（香农熵、Huffman 前缀树、LZ77 窗口、BWT 块排序、MTF 变换、算术编码，6 节点 12 示例 6 术语）；
   - 全库扩展至 188 套知识包、1,138 个知识节点、2,276 个双语示例与 1,140 个术语词条，2,151 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-69（v0.72.0 -> v0.73.0）

- 变更单号：CHG-20261128-69
- 提出日期：2026-12-06
- 提出人：项目协调与工程团队
- 目标版本：v0.73.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代采用 **6 套知识包 + 4 份 Android 原生工程文件** 批次，Android 工程文件增至 **231 份**，全库扩展至 **182 套知识包、1,102 个知识节点、2,204 个双语示例与 1,104 个术语词条**（Python 示例 **2,079 条**）：

1. **Android 原生目录差异检测、复习间隔计算与终端软换行（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackCatalogDiffDetector.kt`：比对本地已安装与远程目录版本，识别新增、可升级与已下架知识包；
   - 新增 `design/android/TopicReviewScheduleCalculator.kt`：依据记忆评分计算下次复习间隔天数；
   - 新增 `design/android/TerminalOutputLineWrapper.kt`：离线终端超长文本按固定列宽软换行切分器；
   - 新增 `design/android/CatalogDiffAndWrapperTest.kt`：覆盖目录差异检测与终端软换行单元测试；Android 工程文件增至 231 份。
2. **新增 6 套浏览器安全、物理仿真、量化风控、流式 Sketch、多租户 SaaS 与 RAG 护栏知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/web.browser-security/`（同源三元组 SOP、CORS 预检、CSP Nonce、SameSite、CSRF Token、SRI 校验，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/physics.simulation-verlet/`（Verlet 积分、AABB 粗筛、SAT 分离轴、恢复系数冲量、阻尼弹簧、固定步长，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/quant.risk-pricing/`（夏普比率、最大回撤、EWMA 波动率、95% VaR、Kelly 准则、Delta 中性对冲，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.streaming-sketch/`（蓄水池抽样、Count-Min Sketch、HyperLogLog、Misra-Gries、Bloom 误判率、指数衰减窗口，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/architecture.multitenant-saas/`（行级 RLS 隔离、连接池状态重置、租户令牌桶、公平队列、BYOK 信封密钥、审计哈希链，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.evals-rag-guardrails/`（RRF 融合排序、忠实度核查、PII 脱敏、语义缓存、Top-P 核采样、受限 JSON 解码，6 节点 12 示例 6 术语）；
   - 全库扩展至 182 套知识包、1,102 个知识节点、2,204 个双语示例与 1,104 个术语词条，2,079 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-68（v0.71.0 -> v0.72.0）

- 变更单号：CHG-20261128-68
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.72.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代采用 **6 套知识包 + 4 份 Android 原生工程文件** 批次，Android 工程文件增至 **227 份**，全库扩展至 **176 套知识包、1,066 个知识节点、2,132 个双语示例与 1,068 个术语词条**（Python 示例 **2,007 条**）：

1. **Android 原生存储预算规划、测验难度徽章与退出码诊断（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackStorageBudgetPlanner.kt`：结合可用空间与安全保留阈值规划离线知识包批量下载；
   - 新增 `design/android/TopicQuizDifficultyBadge.kt`：展示难度等级与预计耗时的 Compose 胶囊徽章组件；
   - 新增 `design/android/TerminalExitCodeFormatter.kt`：将离线沙盒进程退出码（0/124/137 等）映射为中文可读诊断提示；
   - 新增 `design/android/StorageBudgetAndExitCodeTest.kt`：覆盖存储预算安全余量与终端退出码格式化单元测试；Android 工程文件增至 227 份。
2. **新增 6 套数值计算、区块链、DSP、空间索引、列存向量化与 LLVM 优化知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/math.numerical-methods/`（牛顿法、辛普森积分、列主元消元、Jacobi 迭代、中心差分、RK4，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/distributed.blockchain-merkle/`（UTXO、Merkle Proof、EIP-1559 BaseFee、PoS Slashing、状态通道、二分欺诈证明，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/media.dsp-audio-fft/`（Nyquist 采样、Hann 窗、DFT、FIR 滤波、IIR 平滑、dBFS 响度，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.spatial-geohash/`（Geohash 编码、Quadtree 分裂、R-Tree MBR、Haversine 距离、KD-Tree 剪枝、九宫格检索，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.columnar-vectorized/`（字典编码、RLE、Bit-Packing、向量化执行、延迟物化、ZoneMap，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/compilers.llvm-ir-passes/`（DCE、常量折叠、LICM、内联阈值、CSE、尾调用优化 TCO，6 节点 12 示例 6 术语）；
   - 全库扩展至 176 套知识包、1,066 个知识节点、2,132 个双语示例与 1,068 个术语词条，2,007 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-67（v0.70.0 -> v0.71.0）

- 变更单号：CHG-20261128-67
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.71.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代正式突破 **1,000+ 知识节点里程碑**！采用 **6 套知识包 + 4 份 Android 原生工程文件** 批次，Android 工程文件增至 **223 份**，全库扩展至 **170 套知识包、1,030 个知识节点、2,060 个双语示例与 1,032 个术语词条**（Python 示例 **1,935 条**）：

1. **Android 原生推荐打分、学习速率横幅与环形历史缓冲区（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackCatalogRecommendationScorer.kt`：基于领域匹配度、前置覆盖率与预估学时排序推荐未安装知识包；
   - 新增 `design/android/TopicLearningVelocityBanner.kt`：展示本周完成节点数与达成下一阶段里程碑所需周数的 Compose 横幅；
   - 新增 `design/android/TerminalSnippetHistoryRing.kt`：支持连续去重与容量上限控制的离线沙盒终端环形历史缓冲区；
   - 新增 `design/android/RecommendationAndHistoryRingTest.kt`：覆盖知识包推荐排序与终端环形历史去重单元测试；Android 工程文件增至 223 份。
2. **新增 6 套函数式、CRDT、优化器、Android 性能、存储与机密计算知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/functional.types-monads/`（ADT、Functor、Applicative、Monad bind、Trampoline、结构共享路径拷贝，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/distributed.crdt-gossip/`（G-Counter、PN-Counter、LWW-Element-Set、OR-Set、Epidemic Gossip、Merkle 反熵，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ml.optimizers-training/`（Momentum、AdamW、Cosine Annealing、梯度裁剪、Loss Scaling、激活检查点，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/android.performance-baseline/`（App Startup DAG、Baseline Profiles、R8 裁剪、Compose 稳定性、JankStats、StrictMode，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/storage.nvme-io-uring/`（SSD 擦除块 GC、写放大 WAF、NVMe SQ/CQ、O_DIRECT 对齐、ZNS、TRIM，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.hardware-tee/`（TPM PCR 链、远程证明、飞地内存加密、防回滚计数器、StrongBox Keystore、恒定时间比较，6 节点 12 示例 6 术语）；
   - 全库扩展至 170 套知识包、1,030 个知识节点、2,060 个双语示例与 1,032 个术语词条，1,935 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-66（v0.69.0 -> v0.70.0）

- 变更单号：CHG-20261128-66
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.70.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续按 **6 套知识包 + 4 份 Android 原生工程文件** 批次补齐 KMP 跨端、Python 异步与自由线程、TypeScript 类型体操、零知识证明/MPC、AI Agent 评测与 eBPF/XDP 内核领域，Android 工程文件增至 **219 份**，全库扩展至 **164 套知识包、994 个知识节点、1,988 个双语示例与 996 个术语词条**（Python 示例 **1,863 条**）：

1. **Android 原生依赖环检测、里程碑进度卡与终端别名解析（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackDependencyCycleDetector.kt`：基于三色 DFS 检测知识包依赖环，防止离线导入器陷入死循环；
   - 新增 `design/android/TopicMasteryMilestoneCard.kt`：展示已掌握节点数与下一里程碑目标进度的 Compose 卡片组件；
   - 新增 `design/android/TerminalCommandAliasResolver.kt`：离线沙盒终端短命令别名展开器（支持保留参数）；
   - 新增 `design/android/CycleDetectorAndAliasTest.kt`：覆盖有环/无环依赖判定与终端别名展开单元测试；Android 工程文件增至 219 份。
2. **新增 6 套跨端/语言深度/隐私计算/智能体/内核知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/kotlin.multiplatform-kmp/`（expect/actual、StateFlow、Ktor、SQLDelight、K/N ARC、XCFramework，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/python.async-typing-gil/`（TaskGroup、Protocol、ParamSpec、PEP 703 No-GIL、__slots__、描述符协议，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ts.type-gymnastics/`（条件类型分配、infer 提取、键重映射、模板字面量、never 穷尽性、satisfies，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.zero-knowledge-mpc/`（Commit-Reveal、Schnorr ZKP、Fiat-Shamir、Shamir 秘密共享、OT、加法同态，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.agents-mcp-evals/`（ReAct 循环、Tool Schema、上下文压缩、沙盒路径隔离、Pass@k、外发护栏，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.ebpf-xdp-tracing/`（eBPF 验证器、XDP_DROP、Per-CPU Map、Tracepoint、RingBuffer、CO-RE BTF，6 节点 12 示例 6 术语）；
   - 全库扩展至 164 套知识包、994 个知识节点、1,988 个双语示例与 996 个术语词条，1,863 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-65（v0.68.0 -> v0.69.0）

- 变更单号：CHG-20261128-65
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.69.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续按 **6 套知识包 + 4 份 Android 原生工程文件** 批次补齐前端 CSS/WASM、图形学、JVM、C++、音视频流媒体与嵌入式 IoT 领域，Android 工程文件增至 **215 份**，全库扩展至 **158 套知识包、958 个知识节点、1,916 个双语示例与 960 个术语词条**（Python 示例 **1,791 条**）：

1. **Android 原生批量选包、笔记联合检索与终端环境脱敏（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackCatalogBatchSelector.kt`：知识包批量勾选与总下载体积实时预估状态管理器；
   - 新增 `design/android/TopicStudyNoteSearchEngine.kt`：本地学习笔记关键字与标签联合检索引擎；
   - 新增 `design/android/TerminalEnvironmentSanitizer.kt`：离线沙盒终端环境变量白名单过滤与密钥脱敏工具；
   - 新增 `design/android/NoteSearchAndSanitizerTest.kt`：覆盖笔记联合检索与环境变量白名单脱敏单元测试；Android 工程文件增至 215 份。
2. **新增 6 套空白/薄弱领域知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/frontend.css-layout-wasm/`（Flexbox、Grid fr、选择器权重、容器查询、WASM 线性内存页、v128 SIMD，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/graphics.shaders-pipeline/`（MVP 变换、重心坐标、Z-Buffer、Blinn-Phong、Schlick Fresnel、Mipmap，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.jvm-bytecode-gc/`（操作数栈、vtable 分派、三色标记、G1 Region、JIT 标量替换、JMM Happens-Before，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.cpp-raii-move/`（RAII 析构、std::move、unique/shared_ptr、vptr 布局、constexpr、SSO 优化，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/media.video-codecs-hls/`（GOP 帧组、YUV 4:2:0、PCM 码率、HLS ABR、Jitter Buffer、XOR FEC，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/iot.embedded-mqtt-rtos/`（RMS 调度、优先级继承、MQTT QoS、通配符路由、I2C/SPI、低功耗占空比，6 节点 12 示例 6 术语）；
   - 全库扩展至 158 套知识包、958 个知识节点、1,916 个双语示例与 960 个术语词条，1,791 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-64（v0.67.0 -> v0.68.0）

- 变更单号：CHG-20261128-64
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.68.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代采用 **6 套知识包 + 4 份 Android 原生工程文件** 的高密度扩展批次，Android 工程文件增至 **211 份**，全库扩展至 **152 套知识包、922 个知识节点、1,844 个双语示例与 924 个术语词条**（Python 示例 **1,719 条**）：

1. **Android 原生无障碍语义、增量摘要弹窗与输出过滤（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicAccessibilityLabelBuilder.kt`：生成符合 TalkBack 无障碍朗读规范的节点掌握度与收藏语义描述；
   - 新增 `design/android/PackDiffSummarySheet.kt`：展示知识包增量更新节点增删数量与体积变化的 Compose 摘要弹窗；
   - 新增 `design/android/TerminalOutputSearchFilter.kt`：离线沙盒终端输出关键字高亮过滤与 1-based 行号保留工具；
   - 新增 `design/android/AccessibilityAndOutputFilterTest.kt`：覆盖无障碍语义拼接与终端输出过滤单元测试；Android 工程文件增至 211 份。
2. **新增 6 套前端/Go/Rust/云原生/混沌测试/数据湖仓知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/frontend.browser-eventloop/`（宏微任务队列、CRP 渲染树、回流重绘、合成层显存、IntersectionObserver、Web Worker Transferable，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/go.concurrency-gmp/`（Goroutine 动态栈、Channel 同步语义、Select 多路复用、GMP 工作窃取、Context 取消树、ErrGroup，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/rust.lifetimes-async/`（显式生命周期 `'a`、NLL、Pin 自引用、Future 轮询、Send/Sync、Arc<Mutex<T>>，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/cloud.observability-tracing/`（Trace/Span 树、W3C traceparent、尾部采样、Baggage、日志关联、SLO 燃烧率，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/testing.mutation-chaos/`（变异得分、等价变异体、稳态假设、故障注入、爆炸半径、Kill Switch，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/data.lakehouse-iceberg/`（快照时间旅行、Manifest 裁剪、隐藏分区、COW/MOR、小文件 Compaction、Z-Order 聚簇，6 节点 12 示例 6 术语）；
   - 全库扩展至 152 套知识包、922 个知识节点、1,844 个双语示例与 924 个术语词条，1,719 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-63（v0.66.0 -> v0.67.0）

- 变更单号：CHG-20261128-63
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.67.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代完成 **全量变更记录合并归档（62 份分散 CHG 合并为 `docs/CHANGELOG.md`）**，并将工程扩展至 **207 份 Android 原生工程文件**、**146 套知识包、886 个知识节点、1,772 个双语示例与 888 个术语词条**（Python 示例 **1,647 条**）：

1. **全量变更日志合并归档（对应 WBS：`CT-000-02`）**：
   - 将 `docs/CHG-20261128-01.md` ~ `docs/CHG-20261128-62.md` 全部合并为单一 `docs/CHANGELOG.md`（倒序编排），移除 62 个冗余变更单文件；
   - 同步精简 `README.md` 导航索引与 `scripts/merge_docs.py` 的 `SOURCE_ORDER`（源文档由 92 份精简至 31 份），大幅降低后续维护与合集生成开销。
2. **Android 原生镜像评分、连胜徽章与终端补全（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackMirrorLatencyComparator.kt`：综合 RTT 与错误率计算镜像健康评分并排序；
   - 新增 `design/android/TopicStudyStreakBadge.kt`：展示连续学习天数与护盾守护状态的 Compose 徽章组件；
   - 新增 `design/android/TerminalCommandAutoCompleter.kt`：离线沙盒终端命令前缀智能补全引擎；
   - 新增 `design/android/MirrorLatencyAndAutoCompleteTest.kt`：覆盖镜像评分排序与大小写无关前缀补全单元测试；Android 工程文件增至 207 份。
3. **新增 3 套词法/语法解析、WAL/ARIES 恢复与 TCP 拥塞控制知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/compilers.lexer-parser/`（DFA 最长匹配、递归下降左递归消除、Pratt 绑定力、AST 求值、恐慌同步恢复、LL(1) FIRST/FOLLOW，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.wal-recovery/`（WAL LSN 黄金法则、模糊检查点、ARIES 分析/重做/撤销 CLR、组提交批处理，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/networking.congestion-tcp/`（慢启动、AIMD、快速重传 3 DupACK、BBR BDP、ECN 标记、发包平滑 Pacing，6 节点 12 示例 6 术语）；
   - 全库扩展至 146 套知识包、886 个知识节点、1,772 个双语示例与 888 个术语词条，1,647 条 Python 示例经本地子进程门禁实测全部通过。
4. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-62（v0.65.0 -> v0.66.0）

- 变更单号：CHG-20261128-62
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.66.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代正式突破 **200+ 份 Android 原生工程文件**（共 **203 份 Kotlin/TOML**），知识库扩展至 **143 套知识包、868 个知识节点、1,736 个双语示例与 870 个术语词条**（Python 示例 **1,611 条**），新增包完成反馈横幅、记忆保留率估算器、终端字号控制条及 3 套负载均衡代理/后缀数组/RAG 评估知识包：

1. **Android 原生反馈横幅、记忆保留估算与终端字号条（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackFeedbackPromptBanner.kt`：在完成知识包后展示非侵入式反馈引导入口；
   - 新增 `design/android/TopicMasteryDecayEstimator.kt`：基于指数遗忘曲线估算距离上次复习后的记忆保留率；
   - 新增 `design/android/TerminalFontScaleControls.kt`：提供 `11sp..20sp` 步进式离线终端字体大小调节条；
   - 新增 `design/android/MasteryDecayEstimatorTest.kt`：覆盖记忆保留率单调衰减与高稳定性慢衰减单元测试；Android 工程文件增至 203 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套负载均衡代理、后缀数组与 RAG 检索评估知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/networking.loadbalance-proxy/`（平滑加权轮询 WRR、最少连接数路由、IP Hash 会话保持、被动熔断摘除、连接池复用率、XFF 可信代理剥离，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.strings-trie-suffix/`（后缀数组 SA 构建、LCP 公共前缀、Manacher 回文半径、编辑脚本对齐、多敏感词替换、滚动哈希重复子串，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.rag-chunking-eval/`（段落边界分块、Recall@K、MRR 倒数排名、NDCG@K 折损增益、冗余句子压缩、Grounding 引用核查，6 节点 12 示例 6 术语）；
   - 全库扩展至 143 套知识包、868 个知识节点、1,736 个双语示例与 870 个术语词条，1,611 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-61（v0.64.0 -> v0.65.0）

- 变更单号：CHG-20261128-61
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.65.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代达成 **140 套知识包**里程碑（全库达 **140 套知识包、850 个知识节点、1,700 个双语示例与 852 个术语词条**，Python 示例 **1,575 条**，原生工程文件 **199 份 Kotlin/TOML**），新增目录状态徽章栏、测验连击倍率追踪器、终端清屏二次确认横幅及 3 套 PostgreSQL GIN/图最短路/无锁原子操作知识包：

1. **Android 原生状态徽章、连击倍率与终端确认横幅（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackCatalogBadgeRow.kt`：在知识包卡片展示领域、节点数量与已离线绿色徽章；
   - 新增 `design/android/TopicQuizStreakTracker.kt`：按 3+（1.25x）与 5+（1.5x）连对倍率实时计算测验 XP；
   - 新增 `design/android/OfflineTerminalClearConfirmBar.kt`：提供清空终端与重置沙盒的防误触二次确认条；
   - 新增 `design/android/QuizStreakTrackerTest.kt`：覆盖连击倍率阶梯加成与答错重置单元测试；Android 工程文件增至 199 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套 PostgreSQL GIN/GiST、图论最短路与无锁原子操作知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/databases.indexes-gin-gist/`（GIN 倒排包含、Trigram 模糊三元组、BRIN 块范围极值、部分索引省空间、覆盖索引 INCLUDE、表达式索引规范化，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.graphs-shortest-path/`（Dijkstra 堆优化、Bellman-Ford 负环检测、Floyd-Warshall 全源最短路、Kahn 拓扑排序、0-1 BFS 双端队列、DAG 关键路径，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.concurrency-atomics/`（CAS 重试循环、ABA 版本号标签、SeqLock 乐观校验、RCU 宽限期替换、伪共享缓存行对齐、SPSC 无锁环形队列，6 节点 12 示例 6 术语）；
   - 全库扩展至 140 套知识包、850 个知识节点、1,700 个双语示例与 852 个术语词条，1,575 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-60（v0.63.0 -> v0.64.0）

- 变更单号：CHG-20261128-60
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.64.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代将原生工程文件扩展至 **195 份 Kotlin/TOML**，知识库扩展至 **137 套知识包、832 个知识节点、1,664 个双语示例与 834 个术语词条**（Python 示例 **1,539 条**），新增目录多维排序器、笔记 Markdown 导出器、AI 沙盒验证提示横幅及 3 套 WebSocket-SSE/回溯剪枝/性能火焰图知识包：

1. **Android 原生目录排序、笔记导出与 AI 沙盒提示横幅（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackCatalogSortOrderPicker.kt`：提供推荐、节点最多、体积最小、名称排序四种排序器及筛选条；
   - 新增 `design/android/TopicNoteExportFormatter.kt`：将离线学习笔记连同提取的 `#标签` 与 `[[节点引用]]` 格式化为便携 Markdown 文档；
   - 新增 `design/android/AiSafetyDisclaimerBanner.kt`：在 AI 助教界面提醒并引导用户在本地沙盒实测代码；
   - 新增 `design/android/CatalogSortAndNoteExportTest.kt`：覆盖目录排序器与笔记 Markdown 导出单元测试；Android 工程文件增至 195 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套 WebSocket-SSE、回溯剪枝与性能火焰图知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/networking.websockets-sse/`（Upgrade 握手 Key 摘要、帧掩码 XOR 解码、SSE 重连 ID、Ping/Pong 心跳探测、慢消费者丢弃背压、房间订阅广播，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.backtrack-search/`（全排列回溯、组合总和去重剪枝、N 皇后位掩码冲突、数独宫格约束、网格单词搜索、子集选与不选树，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.debugging-profiling/`（折叠栈帧统计、CPU vs Wall-Clock 阻塞差、分配热点归因、strace 系统调用耗时、CPI 指标计算、火焰图宽度排序，6 节点 12 示例 6 术语）；
   - 全库扩展至 137 套知识包、832 个知识节点、1,664 个双语示例与 834 个术语词条，1,539 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-59（v0.62.0 -> v0.63.0）

- 变更单号：CHG-20261128-59
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.63.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代正式突破 **1,500+ 条可运行 Python 示例**（全库达 **134 套知识包、814 个知识节点、1,628 个双语示例与 816 个术语词条**，Python 示例 **1,503 条**）及 **191 份 Android 原生工程文件**，新增免打扰复习提醒调度器、镜像延迟微图、输出对比视图及 3 套 NVMe-RAID 存储/堆 Top-K/AI 安全护栏知识包：

1. **Android 原生复习调度、镜像延迟微图与输出对比视图（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicStudyReminderPlanner.kt`：结合夜间免打扰时段与到期节点数生成通知决策；
   - 新增 `design/android/PackMirrorLatencySparkline.kt`：使用 Compose Canvas 绘制镜像最近延迟走势微图；
   - 新增 `design/android/CodeExampleOutputDiffView.kt`：等宽对比展示预期输出与实际沙盒运行输出；
   - 新增 `design/android/StudyReminderPlannerTest.kt`：覆盖跨夜免打扰时段抑制与零到期静默单元测试；Android 工程文件增至 191 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套 NVMe-RAID 存储、堆 Top-K 与 AI 安全护栏知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/systems.storage-raid-nvme/`（RAID 0/1/5/6 容量容错、RAID-5 XOR 恢复、NVMe 多核队列、FTL 写放大、TRIM 块回收、CRC32 静默损坏校验，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.heaps-top-k/`（最小堆 Top-K、双堆流式中位数、合并 K 个有序表、前 K 高频词、滑动窗口双堆中位数、延迟到期调度堆，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.guardrails-safety/`（PII 邮箱手机脱敏、注入分隔符隔离、JSON 字段模式校验、重复循环熔断、敏感词前缀拦截、工具调用参数白名单，6 节点 12 示例 6 术语）；
   - 全库扩展至 134 套知识包、814 个知识节点、1,628 个双语示例与 816 个术语词条，1,503 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-58（v0.61.0 -> v0.62.0）

- 变更单号：CHG-20261128-58
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.62.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代将原生工程文件扩展至 **187 份 Kotlin/TOML**，知识库扩展至 **131 套知识包、796 个知识节点、1,592 个双语示例与 798 个术语词条**（Python 示例 **1,467 条**），新增知识包卸载依赖规划器、节点快速跳转底栏、每日 XP 目标进度条及 3 套 OpenTelemetry 指标/经典背包 DP/Saga 长事务知识包：

1. **Android 原生卸载规划、快速跳转底栏与每日目标条（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackUninstallCleanupPlanner.kt`：卸载前检出依赖阻塞包列表并计算可回收字节数；
   - 新增 `design/android/TopicQuickJumpBottomSheet.kt`：在包内展示带完成勾选与耗时标识的快速跳转列表；
   - 新增 `design/android/InkyDailyGoalProgressBar.kt`：展示今日已获 XP 与每日目标进度并在达标时切换成功色；
   - 新增 `design/android/UninstallCleanupPlannerTest.kt`：覆盖依赖阻塞拦截与强制卸载空间回收单元测试；Android 工程文件增至 187 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套 OpenTelemetry 指标、经典背包 DP 与 Saga 长事务知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/observability.otel-metrics/`（Histogram 分桶、P99 分位数插值、Head 采样、Tail 异常采样、Counter 重置率、Span 时钟偏斜修正，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.dp-knapsack-paths/`（0-1 背包一维逆序、完全背包组合数、多重背包二进制拆分、LCS、编辑距离、网格最小路径和，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/architecture.event-driven-saga/`（Saga 补偿逆序回滚、Outbox 本地消息表、Idempotency Key 去重、死信退避重试、状态机非法流转拦截、事件溯源快照重放，6 节点 12 示例 6 术语）；
   - 全库扩展至 131 套知识包、796 个知识节点、1,592 个双语示例与 798 个术语词条，1,467 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-57（v0.60.0 -> v0.61.0）

- 变更单号：CHG-20261128-57
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.61.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代将原生工程文件扩展至 **183 份 Kotlin/TOML**，知识库扩展至 **128 套知识包、778 个知识节点、1,556 个双语示例与 780 个术语词条**（Python 示例 **1,431 条**），新增掌握度环形进度指示器、结构迁移规划器、AI Token 估算器及 3 套内核 CFS 调度/计算几何凸包/KMS 信封加密知识包：

1. **Android 原生环形掌握度、迁移规划与 Token 估算（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicMasteryProgressRing.kt`：展示节点掌握百分比与已完成比值的环形进度组件；
   - 新增 `design/android/OfflinePackMigrationPlan.kt`：校检 `pluginApiVersion` 并生成有序 `schemaVersion` 迁移步骤；
   - 新增 `design/android/AiTokenCostEstimator.kt`：离线按 CJK 与 ASCII 权重估算提示词 Token 消耗与预算；
   - 新增 `design/android/MigrationAndTokenEstimatorTest.kt`：覆盖迁移步骤生成、不兼容拦截与中英 Token 预算单元测试；Android 工程文件增至 183 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套内核 CFS 调度、计算几何凸包与 KMS 信封加密知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/systems.kernel-scheduling/`（CFS 虚拟运行时间、时间片轮转 RR、MLFQ 队列降级、优先级继承 PIP、多核负载均衡、EDF 截止期调度，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.geometry-convex-hull/`（叉积左右转向、Andrew 单调链凸包、线段相交跨立、鞋带多边形面积、旋转卡壳直径、凸多边形点包含，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.secrets-kms/`（信封加密 DEK/KEK、密钥版本前缀路由、Shamir 秘密分享阈值、敏感日志脱敏掩码、密钥零化清理、KMS IAM 最小授权，6 节点 12 示例 6 术语）；
   - 全库扩展至 128 套知识包、778 个知识节点、1,556 个双语示例与 780 个术语词条，1,431 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-56（v0.59.0 -> v0.60.0）

- 变更单号：CHG-20261128-56
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.60.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代达成 **v0.60.0 里程碑**：原生工程文件增至 **179 份 Kotlin/TOML**，全库扩展至 **125 套知识包、760 个知识节点、1,520 个双语示例与 762 个术语词条**（Python 示例 **1,395 条**），新增同步 ETag 水位线存储、收藏筛选栏、沙盒历史卡片及 3 套分布式 SQL/KMP-AC 自动机/LoRA 量化知识包：

1. **Android 原生 ETag 水位线、收藏筛选栏与沙盒历史卡（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackSyncWatermarkStore.kt`：记录每套知识包的 ETag 与同步时间戳，避免重复拉取未变更的 `live-feed.json`；
   - 新增 `design/android/TopicBookmarkFilterBar.kt`：提供全部收藏、含笔记与待复习三态筛选标签及数量角标；
   - 新增 `design/android/CodeSandboxHistoryEntryCard.kt`：展示历史代码片段预览、退出码、耗时与一键重跑入口；
   - 新增 `design/android/SyncWatermarkStoreTest.kt`：覆盖 ETag 命中跳过、强制刷新与水位线清理单元测试；Android 工程文件增至 179 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套分布式 SQL、KMP-AC 自动机与 LoRA 量化知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/databases.distributed-sql/`（2PC 投票提交、Percolator 预写主锁、范围分片路由、跨分片锁超时、Raft 组多副本状态、HLC 混合逻辑时钟，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.kmp-aho-corasick/`（KMP 前缀函数、KMP 线性匹配、Rabin-Karp 滚动哈希、Z-Algorithm 扩展、Trie 词典插入、AC 失配指针跳转，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.lora-quantization/`（LoRA 低秩参数量、INT8 对称量化、INT4 非对称零点、梯度累积等效、余弦退火学习率、混合精度 Loss Scaling，6 节点 12 示例 6 术语）；
   - 全库扩展至 125 套知识包、760 个知识节点、1,520 个双语示例与 762 个术语词条，1,395 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-55（v0.58.0 -> v0.59.0）

- 变更单号：CHG-20261128-55
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.59.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代将原生工程文件扩展至 **175 份 Kotlin/TOML**，知识库扩展至 **122 套知识包、742 个知识节点、1,484 个双语示例与 744 个术语词条**（Python 示例 **1,359 条**），新增领域分组折叠标题栏、到期复习排序器、AI 快捷提问模板栏及 3 套 K8s 调度治理/分治快选/API 防刷安全知识包：

1. **Android 原生领域分组栏、到期复习排序与 AI 模板选择器（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackCategorySectionHeader.kt`：展示领域标题、知识包数量与展开/收起状态；
   - 新增 `design/android/TopicReviewDueFilter.kt`：过滤到期节点并按逾期天数降序、难度系数升序排列；
   - 新增 `design/android/AiPromptTemplatePicker.kt`：提供 AI 导师常用提问模板横向快捷选择条；
   - 新增 `design/android/ReviewDueFilterTest.kt`：覆盖未到期过滤与逾期/低易度优先排序单元测试；Android 工程文件增至 175 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套 K8s 调度治理、分治快选与 API 防刷安全知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/cloud.terraform-k8s-ops/`（QoS 分级、污点与容忍、HPA 副本公式、PDB 中断预算、反亲和拓扑域、探针阈值状态机，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.divide-conquer/`（归并统计逆序、QuickSelect 第 K 大、二分答案最小化最大值、矩阵快速幂、最近点对带宽剪枝、Karatsuba 拆分乘法，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.api-rate-abuse/`（滑动日志精确限流、漏桶匀速整形、HMAC 防篡改签名、时间戳防重放、CIDR 黑名单封禁、CSRF 同步令牌校验，6 节点 12 示例 6 术语）；
   - 全库扩展至 122 套知识包、742 个知识节点、1,484 个双语示例与 744 个术语词条，1,359 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-54（v0.57.0 -> v0.58.0）

- 变更单号：CHG-20261128-54
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.58.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代将原生工程文件扩展至 **171 份 Kotlin/TOML**，知识库扩展至 **119 套知识包、724 个知识节点、1,448 个双语示例与 726 个术语词条**（Python 示例 **1,323 条**），新增镜像健康 EWMA 存储、学习会话汇总卡、终端快捷片段选择器及 3 套 JIT 即时编译/混合检索 RRF/树上 LCA 与欧拉序知识包：

1. **Android 原生镜像健康存储、会话汇总与终端片段栏（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackMirrorHealthStore.kt`：以 EWMA 平滑延迟与连续失败阈值追踪镜像节点健康度；
   - 新增 `design/android/TopicStudySessionSummaryCard.kt`：展示本轮学习完成节点数、耗时、XP 与连续打卡天数；
   - 新增 `design/android/TerminalSnippetPresetSelector.kt`：提供离线终端常用 Python 片段一键插入标签栏；
   - 新增 `design/android/MirrorHealthStoreTest.kt`：覆盖 EWMA 延迟更新、阈值降级与成功恢复单元测试；Android 工程文件增至 171 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套 JIT 即时编译、混合检索 RRF 与树上 LCA 知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/systems.compilers-jit/`（热点计数 OSR、单态/多态内联缓存、逃逸分析标量替换、Trace JIT、Deopt 守卫回退、分代写屏障 Card Table，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.vector-hybrid-rag/`（TF-IDF 权重、BM25 饱和归一化、RRF 倒数排名融合、前置与后置过滤、滑动重叠分块、交叉编码分数归一化，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.trees-lca-euler/`（欧拉序拍平子树、倍增 Binary Lifting LCA、树上两点距离、树形 DP 最大独立集、树的重心划分、树上差分路径累加，6 节点 12 示例 6 术语）；
   - 全库扩展至 119 套知识包、724 个知识节点、1,448 个双语示例与 726 个术语词条，1,323 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-53（v0.56.0 -> v0.57.0）

- 变更单号：CHG-20261128-53
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.57.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代将原生工程文件扩展至 **167 份 Kotlin/TOML**，知识库扩展至 **116 套知识包、706 个知识节点、1,412 个双语示例与 708 个术语词条**（Python 示例 **1,287 条**），新增并发下载队列管理器、学习节奏估算器、词典详情卡片及 3 套强化学习/零信任 mTLS/随机化算法知识包：

1. **Android 原生下载队列控制、节奏估算与词典详情卡（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackDownloadQueueManager.kt`：维护有界并发下载槽位与失败重试状态流转；
   - 新增 `design/android/TopicStudyTimeEstimator.kt`：按每日学习预算精确估算剩余节点所需天数；
   - 新增 `design/android/DictionaryTermDetailCard.kt`：展示中英术语详情及可点击关联知识节点标签；
   - 新增 `design/android/QueueManagerAndEstimatorTest.kt`：覆盖并发槽位晋升与学习天数向上取整单元测试；Android 工程文件增至 167 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套强化学习、零信任 mTLS 与随机化算法知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/ai.rl-bandits/`（Epsilon-Greedy、UCB1 置信上界、Thompson Beta 均值、Q-Learning TD 更新、折扣回报 G_t、Softmax 温度策略，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/networking.tls-mtls-mesh/`（mTLS 双向校验、SPIFFE ID 解析、证书过期预警、CRL 序列号拦截、SNI 选证、票据密钥轮换，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.probability-randomized/`（蓄水池抽样、Fisher-Yates 洗牌、蒙特卡洛估算、Count-Min Sketch、SkipList 层高、随机化枢轴划分，6 节点 12 示例 6 术语）；
   - 全库扩展至 116 套知识包、706 个知识节点、1,412 个双语示例与 708 个术语词条，1,287 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-52（v0.55.0 -> v0.56.0）

- 变更单号：CHG-20261128-52
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.56.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代将原生工程文件扩展至 **163 份 Kotlin/TOML**，知识库扩展至 **113 套知识包、688 个知识节点、1,376 个双语示例与 690 个术语词条**（Python 示例 **1,251 条**），新增难度统计筛选栏、备份清单序列化器、AI 引用解析器及 3 套 OAuth 2.1/数论基础/高并发缓存架构知识包：

1. **Android 原生难度筛选栏、备份清单与 AI 引用解析（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicDifficultyFilterChips.kt`：展示各难度分桶数量并支持快速过滤；
   - 新增 `design/android/PackBackupArchiveManifest.kt`：实现离线知识包备份清单的确定性编码与容错解码；
   - 新增 `design/android/AiResponseCitationParser.kt`：提取 AI 导师回复中的 `[[topicId]]` 与 `[term:termId]` 可点击引用；
   - 新增 `design/android/BackupManifestAndCitationTest.kt`：覆盖备份往返编解码与 AI 引用去重解析单元测试；Android 工程文件增至 163 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套 OAuth 2.1/OIDC、数论基础与高并发缓存架构知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/security.oauth-oidc/`（PKCE S256 挑战码校验、Auth Code 防重放、JWT 签名与过期校验、Refresh Token 轮换吊销、Scope 最小授权、Nonce 防重放，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.number-theory/`（欧几里得 GCD、扩展欧几里得逆元、快速幂取模、埃氏筛法素数、费马小定理逆元、中国剩余定理 CRT，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/architecture.caching-patterns/`（Cache-Aside 旁路失效、Write-Through 与 Write-Behind、布隆防穿透、互斥锁防击穿、TTL 抖动防雪崩、一致性哈希热点分片，6 节点 12 示例 6 术语）；
   - 全库扩展至 113 套知识包、688 个知识节点、1,376 个双语示例与 690 个术语词条，1,251 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-51（v0.54.0 -> v0.55.0）

- 变更单号：CHG-20261128-51
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.55.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代达成 **110 套知识包与 1,215 条 Python 示例** 里程碑（全库达 **110 套知识包、670 个知识节点、1,340 个双语示例与 672 个术语词条**，原生工程文件 **159 份 Kotlin/TOML**），新增前置节点掌握栏、词典前缀倒排索引、增量差异规划器及 3 套 Transformer 注意力/高并发 I/O/Parquet 向量化知识包：

1. **Android 原生前置标签栏、词典分桶索引与增量更新规划（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicPrerequisitesChipRow.kt`：展示当前节点的前置知识点已掌握/未掌握状态并支持点击跳转；
   - 新增 `design/android/OfflineGlossaryIndexBuilder.kt`：构建 1~2 字符前缀倒排分桶索引加速离线双语词典检索；
   - 新增 `design/android/PackFeedDeltaPlanner.kt`：逐文件比对本地与远端 SHA-256 及字节数，计算最小下载与待清理列表；
   - 新增 `design/android/GlossaryIndexAndDeltaPlannerTest.kt`：覆盖双语前缀索引检索与增量更新差异计算单元测试；Android 工程文件增至 159 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套 Transformer 注意力、高并发 I/O 与 Parquet 向量化知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/ai.transformer-attention/`（缩放点积注意力、因果掩码、RoPE 旋转位置编码、KV Cache 增量复用、Top-p Nucleus 采样、BPE 字节对合并，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.io-uring-epoll/`（epoll LT/ET 触发、Reactor 事件循环、io_uring SQ/CQ 环形队列、sendfile 零拷贝、mmap 页缓存映射、SO_REUSEPORT 核间分流，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.duckdb-parquet/`（Parquet 行组裁剪、ZoneMap Min-Max 过滤、字典编码压缩、位图向量化过滤、Hash Join 探测构建选侧、SIMD 批量列聚合，6 节点 12 示例 6 术语）；
   - 全库扩展至 110 套知识包、670 个知识节点、1,340 个双语示例与 672 个术语词条，1,215 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-50（v0.53.0 -> v0.54.0）

- 变更单号：CHG-20261128-50
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.54.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代将原生工程文件扩展至 **155 份 Kotlin/TOML**，知识库扩展至 **107 套知识包、652 个知识节点、1,304 个双语示例与 654 个术语词条**（Python 示例 **1,179 条**），新增学习路径进度条、SemVer 版本兼容性校验器、沙盒超时输出保护器及 3 套分布式时钟一致性/网络流匹配/ELF 链接装载知识包：

1. **Android 原生路径进度条、SemVer 校验与沙盒超时保护（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicLearningPathProgressBar.kt`：展示学习路径标题、已完成/总节点数与预计剩余学习分钟数；
   - 新增 `design/android/PackManifestVersionComparator.kt`：解析 `major.minor.patch` 语义化版本并校验 `minAppVersion` 兼容性与升级可用性；
   - 新增 `design/android/SandboxExecutionTimeoutGuard.kt`：对离线终端超时（124 退出码）与超长输出执行安全截断保护；
   - 新增 `design/android/VersionComparatorAndGuardTest.kt`：覆盖 SemVer 比较与沙盒超时截断单元测试；Android 工程文件增至 155 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套分布式时钟一致性、网络流匹配与 ELF 链接装载知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/distributed.clock-consistency/`（Lamport 逻辑时钟、Vector Clock 并发判定、线性一致性读、因果读己之所写、TrueTime 区间等待、CRDT G-Counter 合并，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.network-flow/`（残量图增广路、Edmonds-Karp 最短增广路、最大流最小割验证、匈牙利二分图匹配、费用流势能、超级源汇建模，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.elf-linking/`（ELF 魔数端序解析、强弱符号决议、GOT/PLT 延迟绑定、ASLR 随机化偏移、RPATH 搜索优先级、静态库按需提取，6 节点 12 示例 6 术语）；
   - 全库扩展至 107 套知识包、652 个知识节点、1,304 个双语示例与 654 个术语词条，1,179 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-49（v0.52.0 -> v0.53.0）

- 变更单号：CHG-20261128-49
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.53.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代将原生工程文件扩展至 **151 份 Kotlin/TOML**，知识库扩展至 **104 套知识包、634 个知识节点、1,268 个双语示例与 636 个术语词条**（Python 示例 **1,143 条**），新增离线存储占用卡、笔记标签双链提取器、测验选项组及 3 套 BGP 路由/线段树与树状数组/大模型评测知识包：

1. **Android 原生存储统计、笔记双链提取与测验选项组（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackStorageFootprintCard.kt`：展示知识包与临时缓存字节占比及一键清理入口；
   - 新增 `design/android/TopicNoteTagExtractor.kt`：离线提取笔记中的 `#标签` 与 `[[节点引用]]` 并去重归一化；
   - 新增 `design/android/QuizOptionButtonGroup.kt`：提供选中、正确、错误三态边框高亮的选择题选项组；
   - 新增 `design/android/NoteTagExtractorTest.kt`：覆盖标签去重、双链提取与空笔记边界单元测试；Android 工程文件增至 151 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套 BGP 路由、线段树与树状数组、大模型评测知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/networking.bgp-routing/`（AS-Path 环路检测、最长前缀匹配 LPM、LocalPref 选路、MED 度量比较、CIDR 路由聚合、RPKI ROA 起源校验，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.segment-fenwick/`（Fenwick 前缀和、单点更新、线段树区间最值、懒惰标记区间加、坐标离散化、逆序对统计，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.evals-benchmarks/`（Pass@k 无偏估计、Exact Match 归一化、N-gram 精确率、精确率与召回率、Judge 位置去偏、ECE 校准误差分桶，6 节点 12 示例 6 术语）；
   - 全库扩展至 104 套知识包、634 个知识节点、1,268 个双语示例与 636 个术语词条，1,143 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-48（v0.51.0 -> v0.52.0）

- 变更单号：CHG-20261128-48
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.52.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代正式突破 **100+ 套知识包**（全库达 **101 套知识包、616 个知识节点、1,232 个双语示例与 618 个术语词条**，Python 示例 **1,107 条**）及 **147 份 Android 原生工程文件**，新增版本更新差异横幅、SM-2 间隔重复调度器、代码操作栏及 3 套容器隔离/状压 DP/时序 OLAP 知识包：

1. **Android 原生更新横幅、SM-2 调度与代码操作栏（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackUpdateDiffBanner.kt`：展示已装版本与最新版本差异及新增节点数并支持一键更新；
   - 新增 `design/android/SpacedRepetitionScheduler.kt`：实现 SM-2 间隔重复调度，计算下次复习天数与难度系数下界夹紧；
   - 新增 `design/android/CodeSnippetCopyAndShareBar.kt`：提供示例语言标识与复制、沙盒运行、分享快捷操作栏；
   - 新增 `design/android/SpacedRepetitionSchedulerTest.kt`：覆盖间隔递增、遗忘重置与难度系数下界单元测试；Android 工程文件增至 147 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套容器隔离、状态压缩 DP 与时序 OLAP 知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/systems.virtualization-containers/`（Namespace 隔离视图、Cgroups 内存硬限、OverlayFS 写时复制、Seccomp 白名单、Capabilities 最小权限、KVM 内存气球，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.bitmask-dp/`（子集掩码枚举、TSP 状压转移、集合覆盖最小代价、二分图匹配状压、棋盘铺砖轮廓线、SOS 子集和累加，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/databases.timeseries-olap/`（Gorilla 二阶差分压缩、列式 RLE 游程编码、Z-Order 空间编码、HyperLogLog 基数估算、时间窗口降采样、倒排标签集合交集，6 节点 12 示例 6 术语）；
   - 全库扩展至 101 套知识包、616 个知识节点、1,232 个双语示例与 618 个术语词条，1,107 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-47（v0.50.0 -> v0.51.0）

- 变更单号：CHG-20261128-47
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.51.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代将原生工程文件扩展至 **143 份 Kotlin/TOML**，知识库扩展至 **98 套知识包、598 个知识节点、1,196 个双语示例与 600 个术语词条**（Python 示例 **1,071 条**），新增镜像故障切换选择器、词典模糊匹配器、墨迹学习提示横幅及 3 套 Actor-CSP/服务网格/单调栈知识包：

1. **Android 原生镜像切换、词典模糊检索与墨迹提示横幅（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackMirrorFailoverSelector.kt`：基于健康冷却时间窗口与延迟排序自动切换可用知识包镜像源；
   - 新增 `design/android/DictionaryFuzzyMatcher.kt`：结合前缀命中与 Levenshtein 编辑距离容错检索双语术语词条；
   - 新增 `design/android/InkyStudyTipBanner.kt`：展示墨迹 Inky 状态提示与快捷复习入口；
   - 新增 `design/android/MirrorAndDictionaryTest.kt`：覆盖镜像冷却剔除与拼写容错检索单元测试；Android 工程文件增至 143 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套 Actor-CSP、服务网格与单调栈知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/concurrency.actors-csp/`（有界邮箱背压、Actor 串行状态机、CSP Select、监督者重启、死信队列、工作窃取双端队列，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/cloud.service-mesh/`（Sidecar 拦截、金丝雀灰度路由、熔断器三态流转、指数退避抖动、令牌桶限流、Traceparent 上下文透传，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.monotonic-stack/`（每日温度下一个更大元素、柱状图最大矩形、滑动窗口最大值单调队列、接雨水单调栈、去除重复字母、股票价格跨度，6 节点 12 示例 6 术语）；
   - 全库扩展至 98 套知识包、598 个知识节点、1,196 个双语示例与 600 个术语词条，1,071 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-46（v0.49.0 -> v0.50.0）

- 变更单号：CHG-20261128-46
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.50.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代达成 **v0.50.0 里程碑**：原生工程文件增至 **139 份 Kotlin/TOML**，全库扩展至 **95 套知识包、580 个知识节点、1,160 个双语示例与 582 个术语词条**（Python 示例 **1,035 条**），新增离线搜索排序器、终端命令解析器、学习目标清单卡及 3 套 Raft 共识/DNS-CDN/滑动窗口知识包：

1. **Android 原生搜索排序、终端命令解析与目标清单卡（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackSearchRanker.kt`：综合 ID 精确/前缀命中、中英双语标题与已安装权重进行离线排序；
   - 新增 `design/android/TerminalInputCommandParser.kt`：解析 `python -c`、`run`、`reset`、`clear` 并在离线环境下拦截 `curl`/`wget`/`pip` 等联网命令；
   - 新增 `design/android/TopicObjectiveChecklistCard.kt`：展示节点学习目标复选清单与完成进度；
   - 新增 `design/android/RankerAndTerminalParserTest.kt`：覆盖搜索排序优先级与终端离线联网拦截单元测试；Android 工程文件增至 139 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套 Raft 共识、DNS/CDN 与滑动窗口知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/distributed.raft-consensus/`（任期与单任期一票、心跳重置超时、Log Matching 匹配、过半 CommitIndex 推进、Snapshot 截断安装、成员变更联合共识，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/networking.dns-cdn/`（递归与迭代查询、TTL 缓存淘汰、CNAME 深度限制、Anycast 最近 POP、一致性哈希回源、Cache-Control 边缘命中，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.sliding-window/`（定长子数组最大和、无重复最长子串、最小覆盖子串、有序两数之和、接雨水双指针、三数之和去重剪枝，6 节点 12 示例 6 术语）；
   - 全库扩展至 95 套知识包、580 个知识节点、1,160 个双语示例与 582 个术语词条，1,035 条 Python 示例经本地子进程门禁实测全部通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-45（v0.48.0 -> v0.49.0）

- 变更单号：CHG-20261128-45
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.49.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代将原生工程文件扩展至 **135 份 Kotlin/TOML**，知识库扩展至 **92 套知识包、562 个知识节点、1,124 个双语示例与 564 个术语词条**，新增 AI 导师上下文构建器、知识包 SHA-256 校验器、云图悬浮控制栏及 3 套密码学 TLS 1.3/内存分配器/并查集最小生成树知识包：

1. **Android 原生 AI 导师上下文、SHA-256 校验与云图控制栏（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/AiTutorContextBuilder.kt`：按字符预算安全裁剪节点摘要、终端报错与词典提示；
   - 新增 `design/android/PackIntegrityVerifier.kt`：对离线知识包执行字节长度与 SHA-256 摘要逐项校验；
   - 新增 `design/android/KnowledgeCloudToolbarOverlay.kt`：提供知识云图缩放比例、相机归位与标签显隐悬浮条；
   - 新增 `design/android/TutorContextAndIntegrityTest.kt`：覆盖上下文预算截断与 SHA-256 篡改/缺失检测单元测试；Android 工程文件增至 135 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套密码学 TLS 1.3、内存分配器与并查集最小生成树知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/security.cryptography-tls/`（HKDF 密钥派生、AEAD 标签校验、DH 共享密钥、SAN 域名匹配、TLS 1.3 1-RTT 密钥调度、OCSP 装订状态检查，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.memory-allocators/`（Buddy 伙伴块分裂、Slab 对象缓存、Arena 线性分配、两级页表地址翻译、Clock 页面置换、结构体对齐填充计算，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.unionfind-mst/`（路径压缩与按秩合并、连通分量计数、Kruskal 最小生成树、Prim 优先队列 MST、冗余环边识别、账户邮箱归并，6 节点 12 示例 6 术语）；
   - 全库扩展至 92 套知识包、562 个知识节点、1,124 个双语示例与 564 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-44（v0.47.0 -> v0.48.0）

- 变更单号：CHG-20261128-44
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.48.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代将原生工程文件扩展至 **131 份 Kotlin/TOML**，知识库扩展至 **89 套知识包、544 个知识节点、1,088 个双语示例与 546 个术语词条**，新增目录多维筛选栏、连续打卡与冻结日计算器、测验得分汇总卡及 3 套编译器 SSA/存储引擎 LSM/向量检索知识包：

1. **Android 原生目录筛选栏、打卡计算与测验得分卡（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackCatalogFilterChipBar.kt`：支持按领域、难度与已离线安装状态多维过滤；
   - 新增 `design/android/OfflineReviewCadencePlanner.kt`：基于 UTC Epoch Day 去重并计算当前连续打卡、最长纪录与冻结日桥接；
   - 新增 `design/android/TopicQuizScoreSummaryCard.kt`：展示测验正确率、获得 XP 与薄弱知识点复习入口；
   - 新增 `design/android/StudyStreakAndFilterTest.kt`：覆盖连续打卡去重、冻结日桥接与空历史边界单元测试；Android 工程文件增至 131 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套编译器 SSA、存储引擎与向量检索知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/compilers.ssa-codegen/`（三地址码生成、支配边界与 Phi 节点、常量折叠、死代码消除 DCE、活跃区间分析、线性扫描寄存器分配，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/storage.lsm-btree/`（MemTable 有序插入、SSTable 稀疏索引二分、布隆过滤器误判率、Leveled Compaction 去重、B+ 树分裂、Slotted Page 槽位目录，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.vector-search/`（余弦相似度、欧氏距离与点积排序、IVF-Flat 倒排粗排、PQ 乘积量化、HNSW 分层贪心跳转、MMR 多样性重排，6 节点 12 示例 6 术语）；
   - 全库扩展至 89 套知识包、544 个知识节点、1,088 个双语示例与 546 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-43（v0.46.0 -> v0.47.0）

- 变更单号：CHG-20261128-43
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.47.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代将原生工程文件扩展至 **127 份 Kotlin/TOML**，知识库扩展至 **86 套知识包、526 个知识节点、1,052 个双语示例与 528 个术语词条**，新增下载进度卡片、DAG 环路校验器、终端输出高亮器及 3 套数据库事务/HTTP3-QUIC/贪心区间调度知识包：

1. **Android 原生下载进度卡片、DAG 校验与终端高亮器（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackDownloadProgressCard.kt`：展示排队、字节进度、SHA-256 校验、就绪与失败重试状态；
   - 新增 `design/android/TopicDependencyGraphValidator.kt`：实现 Kahn 拓扑排序、缺失前置节点排查与有向环节点识别；
   - 新增 `design/android/TerminalOutputHighlighter.kt`：对离线沙盒输出进行错误堆栈/警告/成功分类并提取源行号；
   - 新增 `design/android/GraphValidatorAndHighlighterTest.kt`：覆盖 DAG 环路检测与终端报错行号提取单元测试；Android 工程文件增至 127 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套数据库事务 MVCC、HTTP/3 QUIC 与贪心区间调度知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/databases.transactions-mvcc/`（ACID 原子回滚、MVCC 快照读、乐观锁 CAS、2PL 等待图死锁环检测、WAL 重放、Write Skew 写偏斜检测，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/networking.http3-quic/`（QUIC 连接 ID 路由、0-RTT 防重放窗口、独立流消除 HOL 阻塞、QPACK 静态表编码、AIMD 拥塞控制、PATH_CHALLENGE 迁移验证，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.greedy-intervals/`（最多不重叠区间、合并重叠区间、最少会议室最小堆、任务冷却调度、跳跃游戏最远可达、环形加油站起点判定，6 节点 12 示例 6 术语）；
   - 全库扩展至 86 套知识包、526 个知识节点、1,052 个双语示例与 528 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-42（v0.45.0 -> v0.46.0）

- 变更单号：CHG-20261128-42
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.46.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代正式突破 **500+ 知识节点与 1,000+ 双语示例**（全库达 **83 套知识包、508 个知识节点、1,016 个双语示例**）及 **123 份 Android 原生工程文件**，新增代码对比卡片、偏好设置存储、目录内存缓存及 3 套 OWASP 安全/提示词工程/共识进阶知识包：

1. **Android 原生代码对比卡片、偏好持久化与目录缓存（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicExampleComparisonCard.kt`：展示双示例行号高亮对比并支持一键沙盒运行；
   - 新增 `design/android/UserPreferenceStore.kt`：带边界夹紧（`dailyXpGoal` 10..500）与损坏回退的偏好设置序列化工具；
   - 新增 `design/android/OfflinePackCatalogCache.kt`：按 `packId` 与 `domain` 原子建立内存目录索引；
   - 新增 `design/android/PreferenceAndCatalogCacheTest.kt`：覆盖偏好边界夹紧与目录缓存原子刷新单元测试；Android 工程文件增至 123 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套 OWASP Top 10、提示词工程与分布式共识进阶知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/security.owasp-top10/`（OWASP Top 10 防御：SQLite 参数化防注入、SSRF 私网拦截、IDOR 归属校验、禁用 XML 外部实体、JSON 安全反序列化、魔数文件头校验，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.prompt-engineering/`（提示词工程与护栏：Few-Shot 示例模板、JSON 输出模式校验、分隔符防注入、分步数学验算、评分 Rubric 门禁、低置信度拒答，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.consensus-paxos/`（分布式共识进阶：Raft 日志匹配校验、过半 CommitIndex 推进、Paxos 提案编号、向量时钟因果判定、Gossip 传播轮次、Chandy-Lamport 快照标记，6 节点 12 示例 6 术语）；
   - 全库扩展至 83 套知识包、508 个知识节点、1,016 个双语示例与 510 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-41（v0.44.0 -> v0.45.0）

- 变更单号：CHG-20261128-41
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.45.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代达成 **80 套知识库、490 个知识节点、980 个双语示例** 与 **119 份 Android 原生工程文件** 里程碑，新增难度胶囊组件、离线存储配额管理器、领域总览页面及 3 套实时流计算/Android 模块化 DI/回溯算法知识包：

1. **Android 原生难度标签、存储配额管理与领域总览页面（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicDifficultyBadge.kt`：统一难度等级与预计学时胶囊展示；
   - 新增 `design/android/OfflineStorageQuotaManager.kt`：统计本地包体积并在超预算时按 LRU 建议清理非核心包（永不驱逐 `core.seed`）；
   - 新增 `design/android/DomainOverviewScreen.kt`：按工程领域聚合展示包数量与掌握进度条；
   - 新增 `design/android/QuotaAndDomainOverviewTest.kt`：覆盖存储配额驱逐保护与难度标签单元测试；Android 工程文件增至 119 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套实时流计算、Android 模块化 DI 与回溯剪枝知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/data.streaming-kafka/`（实时流计算与 Kafka：消费者组再平衡、处理后提交 Offset、滚动时间窗口、双流区间 Join、精确一次幂等事务、消费滞后告警，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/android.modular-di/`（Android 模块化与依赖注入：构造器注入、接口绑定注册表、单例与作用域、api/impl 模块边界、测试 Fake 替换、依赖环拦截，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.backtracking/`（回溯搜索与约束剪枝：子集幂集、全排列去重、N 皇后对角线冲突、限界剪枝、网格 DFS 搜词、数独位掩码约束传播，6 节点 12 示例 6 术语）；
   - 全库扩展至 80 套知识包、490 个知识节点、980 个双语示例与 492 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-40（v0.43.0 -> v0.44.0）

- 变更单号：CHG-20261128-40
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.44.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续扩充 Android 原生进度条组件、Feed 签名信封校验器与搜索历史 LRU 存储，并新增 3 套 SQL 优化器、Linux 内核观测与高可用韧性架构知识包：

1. **Android 原生进度行组件、Feed 签名预检与搜索历史（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicProgressBarRow.kt`：通用领域/路径进度条行 Compose 组件；
   - 新增 `design/android/PackFeedSignatureVerifier.kt`：校验固定公钥编号 `kid`、签名有效期与载荷 SHA-256；
   - 新增 `design/android/SearchHistoryStore.kt`：LRU 去重保留最近 15 条搜索词并拒绝记录凭据片段；
   - 新增 `design/android/SignatureAndHistoryStoreTest.kt`：覆盖签名过期/公钥校验与 LRU 历史去重单元测试；Android 工程文件增至 115 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套 SQL 查询优化、Linux 进程调度与韧性架构知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/databases.query-opt/`（SQL 优化器：索引选择性、覆盖索引、归并连接、直方图基数估计、谓词下推、Top-N 堆排序，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/linux.ebpf-proc/`（Linux 进程与资源隔离：cgroups CPU 配额、命名空间隔离、/proc/meminfo 估算、OOM 评分排序、SIGTERM/SIGKILL 升级、epoll 就绪事件分发，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/architecture.resilience/`（韧性架构：舱壁隔离池、优先级负载丢弃、优雅降级、全抖动退避、多跳重试放大拦截、单元化故障域隔离，6 节点 12 示例 6 术语）；
   - 全库扩展至 77 套知识包、472 个知识节点、944 个双语示例与 474 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-39（v0.42.0 -> v0.43.0）

- 变更单号：CHG-20261128-39
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.43.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续扩充 Android 原生子图聚焦提取、下载重试策略、有效学时统计，并新增 3 套 NoSQL/图数据库、LLM 推理服务与契约测试知识包：

1. **Android 原生子图提取、下载退避与有效学时统计（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicGraphSubtreeExtractor.kt`：提取选中节点的 k-hop 有界邻域子图以优化移动端画布聚焦渲染；
   - 新增 `design/android/PackDownloadRetryPolicy.kt`：区分 429/5xx 瞬态退避重试与 4xx 永久失败；
   - 新增 `design/android/StudySessionTimerTracker.kt`：过滤超过 5 分钟的挂机空闲间隔以准确记录有效学习时长；
   - 新增 `design/android/SubtreeAndRetryTest.kt`：覆盖 k-hop 子图提取、指数退避与空闲过滤单元测试；Android 工程文件增至 111 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套 NoSQL/图数据库、LLM 推理服务与契约测试知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/databases.nosql-graph/`（NoSQL 与图数据库：宽列聚簇键排序、内嵌 vs 引用权衡、两跳图遍历、时序桶压缩、G-Counter CRDT 合并、SSTable 布隆预检，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.llm-serving/`（大模型推理服务：Paged KV-Cache 块分配、Continuous Batching 槽位填充、投机采样校验、INT8 量化误差、SSE 流帧解析、前缀缓存命中，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/testing.contract-e2e/`（契约测试与工程测试：消费者契约校验、内存 Fake 仓库、确定性时钟注入、Flaky 用例隔离评分、Golden 快照比对、分支覆盖率统计，6 节点 12 示例 6 术语）；
   - 全库扩展至 74 套知识包、454 个知识节点、908 个双语示例与 456 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-38（v0.41.0 -> v0.42.0）

- 变更单号：CHG-20261128-38
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.42.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续扩充 Android 原生测验历史 DAO、启动编排器、双语格式化工具，并新增 3 套数据库分片复制、Compose 动画与零信任安全知识包：

1. **Android 原生测验历史 DAO、启动编排与双语格式化（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicQuizHistoryDao.kt`：持久化随堂测验历史并提供作答次数与平均正确率聚合查询；
   - 新增 `design/android/AppStartupOrchestrator.kt`：严格隔离主线程 16ms 帧预算内关键任务与后台预热任务；
   - 新增 `design/android/LocaleFormattingHelper.kt`：统一中英双语学时、XP 与节点计数格式；
   - 新增 `design/android/StartupAndFormattingTest.kt`：覆盖启动帧预算与双语格式化单元测试；Android 工程文件增至 107 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套分片复制、Compose 动画与零信任架构知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/databases.sharding-rep/`（数据库分片与复制：主从复制延迟、读写己写路由、范围/哈希分片、虚拟节点再平衡、Fencing 令牌防脑裂、CDC Binlog 应用，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/android.compose-anim/`（Compose 动画与手势数学：阻尼弹簧步进、状态驱动过渡、平移缩放夹紧、`derivedStateOf` 阈值防抖、避免过时闭包、画布坐标变换，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.zero-trust/`（零信任架构与微隔离：永不信任持续校验、mTLS 身份绑定、限时 JIT 提权、策略即代码、微隔离出口白名单、哈希链不可变审计日志，6 节点 12 示例 6 术语）；
   - 全库扩展至 71 套知识包、436 个知识节点、872 个双语示例与 438 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-37（v0.40.0 -> v0.41.0）

- 变更单号：CHG-20261128-37
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.41.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代突破 **103 份 Android 原生工程文件** 与 **68 套知识库**，新增节点分享格式化、沙盒运行历史 DAO、通用空状态卡片及 3 套负载均衡/RAG 评测/协程并发知识包：

1. **Android 原生分享卡片、沙盒历史 DAO 与空状态卡片（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicShareCardFormatter.kt`：生成含 `inkweave://topic/<id>` 的分享卡片并自动脱敏误入凭证；
   - 新增 `design/android/PracticeSandboxHistoryDao.kt`：持久化近期沙盒运行记录并在事务中自动裁剪保留最近 50 条；
   - 新增 `design/android/UiEmptyStateCard.kt`：通用空状态引导卡片组件（强制 48dp 触控热区）；
   - 新增 `design/android/ShareAndHistoryTest.kt`：覆盖分享脱敏与沙盒历史实体单元测试；Android 工程文件增至 103 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套负载均衡、RAG 评测与协程流知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/networking.loadbalance/`（负载均衡与流量调度：平滑加权轮询、最少连接、EWMA 延迟打分、被动异常摘除、反向代理头链、滑动日志限流，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.rag-evaluation/`（RAG 检索与评测体系：BM25+向量混合融合、交叉重排、引用溯源核验、幻觉声明拦截、冗余片段去重、MRR@K 指标，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/kotlin.coroutines-flow/`（Kotlin 协程与 Flow 模型：结构化父子作用域、IO/CPU 调度器隔离、冷热流订阅、StateFlow 状态合并、协作式取消检查、Supervisor 故障隔离，6 节点 12 示例 6 术语）；
   - 全库扩展至 68 套知识包、418 个知识节点、836 个双语示例与 420 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-36（v0.39.0 -> v0.40.0）

- 变更单号：CHG-20261128-36
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.40.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代达成 **65 套知识库、400 个知识节点、800 个双语示例** 与 **99 份 Android 工程文件** 里程碑，新增 Room 掌握度 DAO、快捷命令面板、新手引导状态机及 3 套无锁并发/无服务器/属性测试知识包：

1. **Android 原生掌握度 DAO、快捷跳转面板与新手引导状态机（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicMasteryDao.kt`：提供 Room 掌握度表 `topic_mastery` 与事务级备份恢复接口；
   - 新增 `design/android/QuickJumpCommandPalette.kt`：实现跨节点/词条/知识包的快捷搜索直达面板；
   - 新增 `design/android/OnboardingChecklistState.kt`：跟踪首次选包、运行示例与设定每日目标的引导进度；
   - 新增 `design/android/MasteryDaoAndOnboardingTest.kt`：覆盖引导清单流转与掌握度实体单元测试；Android 工程文件增至 99 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套无锁并发、无服务器计算与属性模糊测试知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/concurrency.lockfree/`（无锁并发与原子原语：CAS 重试循环、带版本号防 ABA、SPSC 环形缓冲、SeqLock 顺序锁、自旋退避、风险指针延迟回收，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/cloud.serverless-edge/`（无服务器与边缘函数：预热并发池、外部化无状态会话、事件幂等去重、扇出扇入并行、超时余量守卫、就近边缘节点路由，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/testing.property-fuzz/`（属性测试与模糊测试：编解码往返不变量、幂等律验证、差分预言机、反例最小化收缩、语料变异、边界值向量生成，6 节点 12 示例 6 术语）；
   - 全库扩展至 65 套知识包、400 个知识节点、800 个双语示例与 402 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-35（v0.38.0 -> v0.39.0）

- 变更单号：CHG-20261128-35
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.39.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续扩充 Android 原生闪卡复习、知识云小地图数学与版本说明注册表，并新增 3 套 IaC 基础设施、计算几何与 Python 运行时内幕知识包：

1. **Android 原生闪卡复习、小地图导航与版本说明（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicFlashcardScreen.kt`：实现闪卡翻面揭晓与生疏/模糊/掌握自评界面；
   - 新增 `design/android/KnowledgeCloudMinimapMath.kt`：提供知识云世界坐标与缩略小地图归一化双向映射；
   - 新增 `design/android/AppReleaseNotesRegistry.kt`：结构化提供最近版本迭代摘要供设置页展示；
   - 新增 `design/android/FlashcardAndMinimapTest.kt`：覆盖小地图坐标边界夹紧与版本说明顺序单元测试；Android 工程文件增至 95 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套 IaC、计算几何与 Python 运行时内幕知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/devops.iac-terraform/`（基础设施即代码：Plan/Apply 差异对比、状态漂移检测、幂等收敛、远程状态锁租约、密钥引用分离、模块输出编排，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.geometry/`（计算几何与空间索引：AABB 矩形相交、射线法点在多边形内、叉积逆时针判定、四叉树象限路由、Haversine 球面距离、扫描线最大重叠，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/python.internals/`（Python 运行时内幕：描述符协议、contextmanager 资源清理、C3 MRO 继承序、生成器协程 send、frozen dataclass 值对象、WeakValueDictionary 缓存，6 节点 12 示例 6 术语）；
   - 全库扩展至 62 套知识包、382 个知识节点、764 个双语示例与 384 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-34（v0.37.0 -> v0.38.0）

- 变更单号：CHG-20261128-34
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.38.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续扩充 Android 原生 LWW 笔记合并、增量包差异计算与墨猫状态映射，并新增 3 套 RPC 治理、供应链安全与高级字符串算法知识包：

1. **Android 原生 LWW 合并、增量同步差异与墨猫语义映射（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicBookmarkSyncAdapter.kt`：实现基于时间戳的 LWW 笔记合并与墓碑清理；
   - 新增 `design/android/InkyMascotMoodMapper.kt`：将同步/离线/测验/连胜状态映射为墨猫「墨迹（Inky）」文案与无障碍描述；
   - 新增 `design/android/OfflinePackDiffCalculator.kt`：对比本地与远端清单哈希，仅下载变更文件以节省流量；
   - 新增 `design/android/SyncAdapterAndDiffTest.kt`：覆盖 LWW 合并、增量差异与墨猫映射单元测试；Android 工程文件增至 91 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套 gRPC 治理、供应链安全与字符串算法知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/networking.grpc-rpc/`（gRPC 与 RPC 治理：截止时间传播、对冲请求、流控背压、标准状态码、健康探针、洋葱拦截器链，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/security.supply-chain/`（供应链安全与 SBOM：SBOM 清单、Action Commit SHA 固定、锁文件哈希校验、SLSA 来源证明、香农熵密钥扫描、CVSS 严重度分级，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/algorithms.strings/`（高级字符串算法：KMP 前缀表、Rabin-Karp 滚动哈希、Z 函数、回文中心扩展、多关键词匹配、RLE 游程编码，6 节点 12 示例 6 术语）；
   - 全库扩展至 59 套知识包、364 个知识节点、728 个双语示例与 366 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-33（v0.36.0 -> v0.37.0）

- 变更单号：CHG-20261128-33
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.37.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续扩充 Android 原生判题桥接、完整性巡检、无障碍横幅组件，并新增 3 套事件溯源、数据管道与计算机组成原理知识包：

1. **Android 原生判题桥接、完整性巡检与通用状态横幅（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicExampleRunnerBridge.kt`：规范化 CRLF 与行尾空白后比对代码练习输出；
   - 新增 `design/android/PackIntegrityAuditWorker.kt`：巡检已安装知识包文件 SHA-256 摘要并标记异常包待自动修复；
   - 新增 `design/android/AppErrorBanner.kt`：统一离线、流量提示与同步异常横幅组件（强制 48dp 触控热区）；
   - 新增 `design/android/RunnerAndAuditTest.kt`：覆盖输出规范化判题与完整性巡检单元测试；Android 工程文件增至 87 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套事件溯源、ETL 管道与硬件架构知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/event.sourcing-cqrs/`（事件溯源与 CQRS：只追加事件日志、读模型投影、快照+增量重放、读写分离、Saga 补偿回滚、序号幂等去重，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/data.pipelines-etl/`（数据管道与 ETL：模式强转校验、滚动窗口去重、事件时间水位线、幂等日期回填、脏数据隔离、分区路径生成，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/systems.hardware-cpu/`（CPU 缓存与组成原理：缓存行空间局部性、伪共享填充、分支预测、向量化批处理、结构体对齐填充、IEEE-754 浮点容差，6 节点 12 示例 6 术语）；
   - 全库扩展至 56 套知识包、346 个知识节点、692 个双语示例与 348 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-32（v0.35.0 -> v0.36.0）

- 变更单号：CHG-20261128-32
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.36.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续扩充 Android 原生学习热力图、AI 提示词预算脱敏与流量感知同步策略，并新增 3 套缓存架构、文件系统与前端渲染知识包：

1. **Android 原生热力图、提示词预算保护与网络策略门控（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicMasteryHeatmapScreen.kt`：展示近 7 日学习活跃度热力图与各领域掌握进度条；
   - 新增 `design/android/AiPromptBudgetManager.kt`：在发送外部 AI 请求前强制脱敏凭证并按字符/Token 上限截断上下文；
   - 新增 `design/android/NetworkConnectivityMonitor.kt`：感知离线、计费蜂窝与 Wi-Fi 状态以智能延后大知识包下载；
   - 新增 `design/android/BudgetAndConnectivityTest.kt`：覆盖提示词脱敏截断与计费网络策略单元测试；Android 工程文件增至 83 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套缓存架构、文件系统与前端渲染知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/caching.redis-cdn/`（缓存架构与 CDN：Cache-Aside 旁路缓存、空值防穿透、TTL 随机抖动防雪崩、先更新后删缓存、Stale-While-Revalidate、一致性哈希环，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/storage.filesystems/`（文件系统与持久化：inode 硬链接计数、mmap 内存映射、文件建议锁、fsync 落盘语义、稀疏偏移映射、Merkle 哈希校验树，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/frontend.state-render/`（前端状态与渲染：Keyed 列表 Diff、纯函数 Reducer、防抖与节流、虚拟滚动可见窗口、乐观更新回滚、XSS 转义与 CSP 策略，6 节点 12 示例 6 术语）；
   - 全库扩展至 53 套知识包、328 个知识节点、656 个双语示例与 330 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-31（v0.34.0 -> v0.35.0）

- 变更单号：CHG-20261128-31
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.35.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代达成 **50 套知识库** 与 **79 份 Android 原生工程文件** 里程碑，新增个性化推荐、离线归档清单构建、无障碍动效策略及 3 套网络协议/AI Agent/Android 性能知识包：

1. **Android 原生推荐引擎、离线归档构建与无障碍动效策略（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicRecommendationEngine.kt`：综合逾期复习、前置解锁与同领域延续计算下一推荐节点；
   - 新增 `design/android/OfflineBundleExporter.kt`：生成按路径排序的确定性 `.ctpack` 清单与 SHA-256 摘要；
   - 新增 `design/android/AccessibilityAndMotionPolicy.kt`：在减弱动效模式下将动画时长归零并强制 48dp 最小触控热区；
   - 新增 `design/android/RecommendationAndMotionTest.kt`：覆盖推荐排序、确定性导出与无障碍动效单元测试；Android 工程文件增至 79 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套底层网络、AI Agent 护栏与 Android 性能调优知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/networking.sockets/`（底层网络编程：TCP 握手状态机、UDP 数据报定界、DNS TTL 缓存、ALPN 协议协商、连接池复用、连接与读写超时预算，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ai.agents-tools/`（AI Agent 工具调用与护栏：工具 Schema 校验、有界 ReAct 循环、白名单与路径防穿越、上下文摘要压缩、结构化重试解析、评测基准，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/android.performance/`（Android 性能调优：Compose 稳定跳过比对、Baseline Profile 热路径、懒加载启动预算、Bitmap 2 次幂降采样、SQLite WAL 检查点、生命周期防泄漏，6 节点 12 示例 6 术语）；
   - 全库扩展至 50 套知识包、310 个知识节点、620 个双语示例与 312 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-30（v0.33.0 -> v0.34.0）

- 变更单号：CHG-20261128-30
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.34.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续扩充 Android 原生间隔重复复习队列、JSON 契约预检器，并新增 3 套树与堆结构、CLI 工具链与 Web 认证安全知识包：

1. **Android 原生复习队列、复习页面与 JSON 契约预检（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/ReviewQueueEngine.kt`：按逾期天数优先排序待复习节点并限制每日复习上限；
   - 新增 `design/android/DailyReviewScreen.kt`：展示逾期统计、预计时长与一键开始复习卡片；
   - 新增 `design/android/JsonSchemaLiteValidator.kt`：在 Room 入库前预检清单 JSON 必需字段与数组结构；
   - 新增 `design/android/ReviewQueueAndValidatorTest.kt`：覆盖逾期排序、每日上限截断与清单字段校验单元测试；Android 工程文件增至 75 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套树与堆、CLI 工程与 Web 认证安全知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/trees.tries-heaps/`（树与堆结构：BST 中序遍历、Top-K 最小堆、线段树区间查询、Fenwick 树状数组、最近公共祖先 LCA、BFS 树序列化，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/cli.tooling/`（CLI 工具设计：子命令分发、POSIX 退出码、stdin/stdout 管道过滤、CLI>ENV>默认配置优先级、原子写文件重命名、Dry-Run Diff 预览，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/web.security-auth/`（Web 认证与授权：JWT Claims 校验、OAuth2 PKCE S256、RBAC 权限判定、CORS 源站白名单、SameSite 与 CSRF 防护、会话标识轮换，6 节点 12 示例 6 术语）；
   - 全库扩展至 47 套知识包、292 个知识节点、584 个双语示例与 294 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-29（v0.32.0 -> v0.33.0）

- 变更单号：CHG-20261128-29
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.33.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续扩充 Android 原生安全 Deep Link 路由、Markdown 笔记导出、知识云物理碰撞解算器，并新增 3 套检索、消息队列与自动机知识包：

1. **Android 原生路由、笔记导出与知识云物理引擎（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/StudyNoteMarkdownExporter.kt`：将离线学习笔记与收藏节点排序汇编为可移植 Markdown 档案；
   - 新增 `design/android/DeepLinkRouter.kt`：安全解析 `inkweave://topic|term|pack|path/<id>` 路由并拦截外部域名与路径穿越；
   - 新增 `design/android/KnowledgeCloudPhysicsStep.kt`：实现知识云节点重叠推斥分离与视口安全边界约束；
   - 新增 `design/android/DeepLinkAndPhysicsTest.kt`：覆盖 Deep Link 安全拦截、Markdown 导出顺序与碰撞分离单元测试；Android 工程文件增至 71 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套全文检索、消息队列与自动机知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/search.indexing/`（全文检索与倒排索引：倒排索引交并集、TF-IDF 权重、Trie 前缀补全、Levenshtein 编辑距离、N-Gram 模糊匹配、RRF 倒数排名融合，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/messaging.queues/`（消息队列与事件架构：ACK 至少一次投递、死信队列 DLQ、分区键哈希路由、事务发件箱 Outbox、背压丢弃策略、日志压缩，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/compiler.regex-fsm/`（自动机与正则引擎：确定性有限自动机 DFA、NFA 集合状态转移、ReDoS 回溯防御、Glob 通配符匹配、词法状态机、微型正则引擎，6 节点 12 示例 6 术语）；
   - 全库扩展至 44 套知识包、274 个知识节点、548 个双语示例与 276 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-28（v0.31.0 -> v0.32.0）

- 变更单号：CHG-20261128-28
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.32.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续扩充 Android 原生书签/离线笔记、知识包依赖拓扑解析器，并新增 3 套内存管理、API 契约与统计数学知识包：

1. **Android 原生书签笔记、依赖拓扑校验与单测（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicBookmarkDao.kt`：提供 Room 书签表 `topic_bookmarks` 与个人笔记表 `topic_notes` 的持久化 DAO；
   - 新增 `design/android/StudyNotesAndBookmarksScreen.kt`：实现离线收藏列表、Markdown 笔记编辑与导出入口；
   - 新增 `design/android/PackDependencyResolver.kt`：在安装 `.ctpack` 前执行 Kahn 拓扑排序，拦截缺失依赖与循环依赖；
   - 新增 `design/android/BookmarkAndDependencyTest.kt`：覆盖拓扑安装序、缺失/循环依赖拦截与书签实体单元测试；Android 工程文件增至 67 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套内存管理、API 设计与线性统计知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/memory.gc/`（内存管理与 GC：引用计数、弱引用破环、对象池复用、字符串驻留、`__slots__` 内存布局、闭包捕获陷阱，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/api.rest-graphql/`（API 契约设计：游标分页、ETag 条件缓存、Webhook HMAC 验签、版本协商、RFC 9457 错误详情、N+1 批量合并，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/math.linear-stats/`（线性代数与统计直觉：方差计算、贝叶斯后验更新、蒙特卡洛估算、矩阵转置与点积、皮尔逊相关系数、蓄水池抽样，6 节点 12 示例 6 术语）；
   - 全库扩展至 41 套知识包、256 个知识节点、512 个双语示例与 258 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-27（v0.30.0 -> v0.31.0）

- 变更单号：CHG-20261128-27
- 提出日期：2026-11-29
- 提出人：项目协调与工程团队
- 目标版本：v0.31.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续扩充 Android 原生词条卡片、同步冲突裁决与免打扰提醒调度模块，并新增 3 套底层编码与算法思维知识包：

1. **Android 原生词条详情卡片、同步冲突裁决与提醒调度器（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TermDetailSheet.kt`：实现中英双语词条详情卡片、别名展示、关联节点快捷跳转与收起交互；
   - 新增 `design/android/SyncConflictResolver.kt`：实现 ETag 一致跳过、SemVer 降级拒绝与保留本地进度的远程升级裁决；
   - 新增 `design/android/StudyReminderScheduler.kt`：结合用户免打扰时段（Quiet Hours）计算 WorkManager 下次提醒延迟分钟数；
   - 新增 `design/android/ConflictAndReminderTest.kt`：覆盖同步冲突裁决与免打扰延后调度单元测试；Android 工程文件增至 63 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套协议编码、位运算与编码面试模式知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/protocols.serialization/`（协议编码与序列化：Varint LEB128、TLV 帧定界、NDJSON 流式行协议、紧凑标签编码、Schema 前后兼容、CRC32 帧校验，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/bitops.encoding/`（位运算与文本编码：位掩码权限、异或校验、UTF-8 字节与字符长度、Base64 URL 安全编码、大小端字节序、汉明距离 popcount，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/interview.patterns/`（高频编码面试模板：有序双指针、滑动窗口、单调栈、前缀和、答案空间二分、区间合并，6 节点 12 示例 6 术语）；
   - 全库扩展至 38 套知识包、238 个知识节点、476 个双语示例与 240 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-26（v0.29.0 -> v0.30.0）

- 变更单号：CHG-20261128-26
- 提出日期：2026-11-28
- 提出人：项目协调与工程团队
- 目标版本：v0.30.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续加量扩充 Android 原生学习路线/终端沙盒页面与目录检索引擎，并新增 3 套云原生、数据库内核与 SRE 可观测性知识包：

1. **Android 原生路线图、离线终端沙盒与目录检索引擎（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/LearningPathScreen.kt`：实现学习路径节点解锁徽章、剩余学时统计与“继续下一节”直达卡片；
   - 新增 `design/android/OfflineTerminalSandboxScreen.kt`：集成行号语法高亮与安全教学指令运行界面；
   - 新增 `design/android/PackCatalogSearchEngine.kt`：实现知识包目录中英双语模糊检索、领域过滤与已安装优先排序；
   - 新增 `design/android/CatalogAndPathUiTest.kt`：覆盖目录双语排序、字节格式化与全掌握路径边界单元测试；Android 工程文件增至 59 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套数据库内核、云原生与 SRE 知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/databases.internals/`（数据库内核：B-Tree 页分裂、LSM MemTable 合并、WAL 日志回放、MVCC 快照可见性、两阶段锁冲突、Grace 哈希连接，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/cloud.kubernetes/`（Kubernetes 编排：Pod 重启退避、Deployment 滚动更新、Service 标签选择器、HPA 副本扩缩容、就绪与存活探针、ConfigMap/Secret 注入，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/observability.sre/`（可观测性与 SRE：SLI/SLO 可用性、错误预算燃尽率、分布式链路 Span 树、P95/P99 分位数、结构化 JSON 日志、混沌故障注入，6 节点 12 示例 6 术语）；
   - 全库扩展至 35 套知识包、220 个知识节点、440 个双语示例与 222 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-25（v0.28.0 -> v0.29.0）

- 变更单号：CHG-20261128-25
- 提出日期：2026-11-28
- 提出人：项目协调与工程团队
- 目标版本：v0.29.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续扩充 Android 原生筛选交互、连胜激励与快照回滚引擎，并新增 3 套高密度算法与工程设计知识包：

1. **Android 原生知识云筛选栏、连胜目标引擎与快照回滚器（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/KnowledgeCloudFilterBar.kt`：实现知识云按关键字、领域标签与“仅看未掌握”过滤的 Compose 组件；
   - 新增 `design/android/StreakAndGoalEngine.kt`：基于 EpochDay 无时区漂移算法计算连续学习天数、每日 XP 目标达成与里程碑徽章；
   - 新增 `design/android/PackRollbackManager.kt`：维护每个知识包的历史稳定快照，在更新验签失败时自动回滚至最近可用版本；
   - 新增 `design/android/StreakAndRollbackTest.kt`：覆盖连胜天数、里程碑解锁与快照上限/自动回滚单元测试；Android 工程文件增至 55 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套动态规划、设计模式与性能工程知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/dynamic.programming/`（动态规划与状态转移：记忆化递归、0-1 背包、零钱兑换、最长递增子序列 LIS、最长公共子序列 LCS、网格路径计数，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/design.patterns/`（经典设计模式：策略模式、观察者发布订阅、装饰器、工厂注册表、适配器、命令与撤销栈，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/performance.profiling/`（性能剖析与缓存：渐近复杂度、LRU/LFU 缓存、布隆过滤器、令牌桶限流、请求合并批处理、memoryview 零拷贝切片，6 节点 12 示例 6 术语）；
   - 全库扩展至 32 套知识包、202 个知识节点、404 个双语示例与 204 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-24（v0.27.0 -> v0.28.0）

- 变更单号：CHG-20261128-24
- 提出日期：2026-11-28
- 提出人：项目协调与工程团队
- 目标版本：v0.28.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续加量扩充 Android 原生交互页面、路径规划与代码高亮引擎，并新增 3 套高密度算法与安全知识包：

1. **Android 原生测验界面、语法高亮分词器与路径规划引擎（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicQuizScreen.kt`：实现随堂测验交互卡片、即时提交评分与间隔重复复习周期提示；
   - 新增 `design/android/CodeSandboxHighlightEngine.kt`：零外部依赖实现 Python/Kotlin/SQL/Bash 词法高亮分词与行号排版；
   - 新增 `design/android/LearningPathPlanner.kt`：基于前置关系边计算学习路径各节点的完成/解锁/锁定状态、推荐下一节点与剩余学时；
   - 新增 `design/android/PlannerAndHighlightTest.kt`：覆盖前置依赖解锁、剩余学时统计与代码分词高亮单元测试；Android 工程文件增至 51 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套算法、密码学与机器学习基础包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/crypto.applied/`（应用密码学：SHA-256 摘要、HMAC 认证、AEAD 对称加密直觉、Ed25519 验签模型、PBKDF2 密钥派生、TLS 握手流程，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/graphs.algorithms/`（图论与路径搜索：BFS 最短路径、DFS 环检测、Kahn 拓扑排序、Dijkstra 最短路、并查集 DSU、Kruskal 最小生成树，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/ml.foundations/`（机器学习与向量检索：余弦相似度、K 近邻分类、一维梯度下降、数值稳定 Softmax、精确率/召回率/F1、RAG 滑动窗口切块，6 节点 12 示例 6 术语）；
   - 全库扩展至 29 套知识包、184 个知识节点、368 个双语示例与 186 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-23（v0.26.0 -> v0.27.0）

- 变更单号：CHG-20261128-23
- 提出日期：2026-11-28
- 提出人：项目协调与工程团队
- 目标版本：v0.27.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续扩充 Android 原生业务引擎与系统底层知识库，新增 4 份 Kotlin 工程文件与 3 套计算机核心系统知识包：

1. **Android 原生测验引擎、离线包校验器与脱敏诊断服务（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/TopicQuizEngine.kt`：实现交互测验评分、经验值激励与间隔重复（Spaced Repetition）复习周期计算；
   - 新增 `design/android/OfflinePackImporter.kt`：实现 `.ctpack` SAF 离线包导入前的 Zip-Slip 路径穿越拦截、必需文件检查与 SHA-256 校验；
   - 新增 `design/android/DiagnosticExportService.kt`：构建本地诊断 JSON 快照并自动脱敏 `sk-...` 与 `Bearer ...` 令牌；
   - 新增 `design/android/QuizAndImporterTest.kt`：覆盖路径穿越拦截、SHA-256 核验、测验掌握度与日志脱敏单元测试；Android 工程文件增至 47 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套底层系统知识包（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/os.processes-threads/`（操作系统：PCB 进程控制块、线程模型、CPU 调度、Coffman 死锁四条件、虚拟内存与分页、管道与共享内存，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/compilers.basics/`（编译原理入门：词法分析、递归下降解析、AST 抽象语法树、环境求值器、静态类型检查、栈式字节码虚拟机，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/distributed.systems/`（分布式系统原语：CAP/PACELC、Lamport 逻辑时钟、Raft 共识直觉、Quorum 读写法定人数、幂等键、熔断器状态机，6 节点 12 示例 6 术语）；
   - 全库扩展至 26 套知识包、166 个知识节点、332 个双语示例与 168 个术语词条，所有 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-22（v0.25.0 -> v0.26.0）

- 变更单号：CHG-20261128-22
- 提出日期：2026-11-28
- 提出人：项目协调与工程团队
- 目标版本：v0.26.0
- 审批状态：已实施并完成本地门禁自检

### 1. 变更摘要

本次迭代继续扩充 Android 原生工程页面与数据层实现，并新增 3 套高密度工程与计算机基础主题知识包：

1. **Android 原生知识包中心、设置页与 FTS4 全文检索（对应 WBS：`CT-200-01`、`CT-300-01`）**：
   - 新增 `design/android/PackManagerScreen.kt`：实现知识包列表、下载/断点续传进度条、SHA-256 校验徽章与 `.ctpack` SAF 导入入口；
   - 新增 `design/android/SettingsAndUpdateScreen.kt`：实现玄墨深色主题开关、减弱知识云动效开关、`ReleaseChannel` 双轨更新选择与 SAF 进度快照导出/恢复入口；
   - 新增 `design/android/TermDictionaryFtsDao.kt`：提供 Room `@Fts4` 实体 `TermFtsEntity`、`TermDictionaryFtsDao` 与 `FtsQuerySanitizer` 查询归一化及分页偏移计算工具；
   - 新增 `design/android/PackAndFtsTest.kt`：覆盖 `PlayInAppUpdateCoordinator` 降级/离线拒绝策略、新版本放行及 `FtsQuerySanitizer` 单元测试；Android 工程文件增至 43 份（`bootstrap_android_project.py` 同步映射）。
2. **新增 3 套主题知识包与实时清单（对应 WBS：`CT-010-01`）**：
   - 新增 `content/packs/functional.fp/`（函数式编程范式：纯函数、不可变状态、高阶函数、柯里化与组合、函子/单子直觉、惰性求值与生成器，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/math.cs-foundations/`（计算机数学基础：布尔代数、集合与关系、图论基础、递归与归纳、模运算、概率与贝叶斯直觉，6 节点 12 示例 6 术语）；
   - 新增 `content/packs/devops.ci-cd/`（持续集成与交付：CI 流水线、制品与版本、环境隔离、灰度发布、可观测性三支柱、事故复盘文化，6 节点 12 示例 6 术语）；
   - 全库扩展至 23 套知识包、148 个知识节点、296 个双语示例与 150 个术语词条，所有可运行 Python 示例经本地子进程门禁实测通过。
3. **版本同步与文档编排（对应 WBS：`CT-000-02`）**：
   - 同步更新 `design/tokens.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`content/catalog-index.json`、`README.md`、`docs/00-EXECUTIVE-SUMMARY.md`、`scripts/validate_design.py`、`scripts/bootstrap_android_project.py` 与 `scripts/merge_docs.py`。

## CHG-20261128-21：Room DAO、HTTP 实时传输、引导成就页与 20 套知识库（v0.24.0 → v0.25.0）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-21 |
| 任务 ID | CT-000-02、CT-300-01、CT-700-01、CT-010-01 |
| 版本 | v0.24.0 → v0.25.0 |
| 变更类型 | 兼容增强 |
| 用户价值 | 补齐 Room `@Transaction` DAO 接口、HTTPS ETag 304 传输实现、首次三段引导页与墨迹成就墙（全工程达 **39 份 Kotlin 文件**），并将知识库扩展至 **20 套专题包、130 个节点、260 个双语示例、132 个中英术语** |
| 权威来源 | [02 技术架构](02-ARCHITECTURE.md)、[05 数据、内容与插件规范](05-DATA-CONTENT-PLUGIN.md)、[09 视觉与美术设计规范](09-VISUAL-DESIGN.md) |

### 变更范围

- **五份 Android 原生实现与单测**：
  - `design/android/InkWeaveDao.kt`：Room `TopicDao` 与 `@Transaction replacePackAtomically`。
  - `design/android/HttpLiveFeedTransport.kt`：`LiveFeedTransport` 真实 HTTPS + `If-None-Match` 304 实现。
  - `design/android/OnboardingScreen.kt`：首次启动三段非轮播引导页。
  - `design/android/AchievementsScreen.kt`：墨迹成就统计与徽章墙。
  - `design/android/LiveFeedTransportTest.kt`：明文 HTTP 拦截与 SHA-256 篡改自动回滚单测。
- **第 19、20 套压轴知识包**：
  - `content/packs/system.design/`（LRU 缓存、令牌桶、幂等键、断路器、背压、一致性哈希，12/12 Python 实测通过）。
  - `content/packs/clean.code/`（语义命名、卫语句、纯函数、单一职责、组合与快速失败，12/12 Python 实测通过）。
- **版本与清单同步**：`scripts/bootstrap_android_project.py` 同步映射全部 39 份 Kotlin 文件；`design/tokens.json`、`InkWeaveTokens.kt`、`catalog-index.json`、`asset-dashboard.html`、`visual-language.html`、`validate_design.py`、`merge_docs.py`、`README.md` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md) 统一升级至 v0.25.0（51 份源文档、259 份文本工程与设计资产、26 份 PNG 预览）。

### 非目标

- 不在无联网的沙箱中下载 Gradle Wrapper 或生成 APK。

### 前后差异

- v0.24.0：50 份源文档、238 份文本工程与设计资产、26 份 PNG；18 个知识包（118 节点/236 示例），34 份 Kotlin 文件。
- v0.25.0：51 份源文档、259 份文本工程与设计资产、26 份 PNG；20 个知识包（130 节点/260 示例），39 份 Kotlin 文件。

### 影响模块

学习 / 词典 / 内容 / 下载 / 设计 / 测试 / 发布。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.25.0`；同步重生成 `InkWeaveTokens.kt` 与 `catalog-index.json`。

### 兼容与迁移

- 纯兼容增强，无破坏性变更。

### 可访问性

- `OnboardingScreen.kt` 按钮保持 `minHeight = 48.dp` 且不使用自动轮播；真机 TalkBack 待实机阶段验证。

### 验证证据

- `python3 scripts/validate_all.py`：11/11 步全部通过（`Packs: 20`、`Verified Python examples across 20 packs: 141/141`、`Source docs: 51`、`Engineering appendix: 259`）。
- `python3 scripts/bootstrap_android_project.py`：成功组装 10 模块、39 份 Kotlin 文件的 Gradle 工程骨架。

### 未验证事项

- Android Gradle 工程尚未在联网环境执行 `./gradlew assembleDebug` 与 `./gradlew test`。

### 回退方式

- 回退至 v0.24.0 提交并运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：在本地联网环境运行 `python3 scripts/bootstrap_android_project.py` 后即可直接导入 Android Studio 编译并跑通全部 7 组 JUnit4 测试。

## CHG-20261128-20：Android 入口/后台同步/流式 AI 实现与 18 套知识库（v0.23.0 → v0.24.0）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-20 |
| 任务 ID | CT-000-02、CT-300-01、CT-500-01、CT-010-01 |
| 版本 | v0.23.0 → v0.24.0 |
| 变更类型 | 兼容增强 |
| 用户价值 | 补齐 Android 入口 `MainActivity.kt`、`InkWeaveApplication.kt`、后台 `LiveSyncWorker.kt`、HTTPS 流式客户端 `OpenAiSseClient.kt` 与单测（全工程达 **34 份 Kotlin 文件**），并扩充正则与并发异步两套知识包（全库达 **18 包 118 节点 236 示例 120 术语**，116/116 Python 示例沙箱实测通过） |
| 权威来源 | [02 技术架构](02-ARCHITECTURE.md)、[07 安全、隐私与发布](07-SECURITY-RELEASE.md)、[11 行业对标与演进路线](11-ROADMAP-AND-UPDATE-CHANNEL.md) |

### 变更范围

- **五份 Android 入口与运行时代码**：
  - `design/android/MainActivity.kt`：接入 `InkWeaveViewModel` 与 `InkWeaveAppShell`。
  - `design/android/InkWeaveApplication.kt`：注册仅 Wi-Fi 约束的 `WorkManager` 周期实时同步。
  - `design/android/LiveSyncWorker.kt`：`CoroutineWorker` 后台增量同步任务。
  - `design/android/OpenAiSseClient.kt`：强制 `https://` 与 `Authorization: Bearer` 隔离的 SSE 流式客户端。
  - `design/android/AndroidAppBuildTest.kt`：SSE 安全边界与导航栈单测。
- **两套硬核实用知识包**：
  - `content/packs/regex.text/`（正则字符类、懒惰量词、词边界、命名分组、前瞻与替换，12/12 Python 实测通过）。
  - `content/packs/concurrency.async/`（进程/线程/协程、Mutex 锁、`asyncio.gather`、线程池、超时取消与死锁避免，含 6 个 Python 实测示例）。
- **版本与清单同步**：`scripts/bootstrap_android_project.py` 同步映射全部 34 份 Kotlin 文件与 `InkWeaveApplication` 清单；`design/tokens.json`、`InkWeaveTokens.kt`、`catalog-index.json`、`asset-dashboard.html`、`visual-language.html`、`validate_design.py`、`merge_docs.py`、`README.md` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md) 统一升级至 v0.24.0（50 份源文档、238 份文本工程与设计资产、26 份 PNG 预览）。

### 非目标

- 不在无联网的沙箱中下载 Gradle Wrapper 或生成 APK。

### 前后差异

- v0.23.0：49 份源文档、217 份文本工程与设计资产、26 份 PNG；16 个知识包（106 节点/212 示例），29 份 Kotlin 文件。
- v0.24.0：50 份源文档、238 份文本工程与设计资产、26 份 PNG；18 个知识包（118 节点/236 示例），34 份 Kotlin 文件。

### 影响模块

学习 / 词典 / 终端 / AI / 内容 / 下载 / 安全 / 测试 / 发布。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.24.0`；同步重生成 `InkWeaveTokens.kt` 与 `catalog-index.json`。

### 兼容与迁移

- 纯兼容增强，无破坏性变更。

### 可访问性

- 沿用既有 48dp 触控与对比度基线；真机 TalkBack 待实机阶段验证。

### 验证证据

- `python3 scripts/validate_all.py`：11/11 步全部通过（`Packs: 18`、`Verified Python examples across 18 packs: 116/116`、`Source docs: 50`、`Engineering appendix: 238`）。
- `python3 scripts/bootstrap_android_project.py`：成功组装 10 模块、34 份 Kotlin 文件的 Gradle 工程骨架。

### 未验证事项

- Android Gradle 工程尚未在联网环境执行 `./gradlew assembleDebug` 与 `./gradlew test`。

### 回退方式

- 回退至 v0.23.0 提交并运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：在本地联网环境运行 `python3 scripts/bootstrap_android_project.py` 即可得到含 `MainActivity`、`Application`、`Worker`、`SSE` 与 6 组单测的完整 Gradle 多模块工程。

## CHG-20261128-19：全栈 Android 架构闭环与 16 套知识库（v0.22.0 → v0.23.0）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-19 |
| 任务 ID | CT-000-02、CT-010-01、CT-300-01、CT-800-02 |
| 版本 | v0.22.0 → v0.23.0 |
| 变更类型 | 兼容增强 |
| 用户价值 | 补齐 Android 统一状态容器、密钥隔离库、双轨应用内更新协调器、导航路由表、本地进度备份与端到端闭环冒烟测试（全工程达 **29 份 Kotlin 文件**），并扩充至 **16 套知识包、106 个节点、212 个双语示例、108 个术语** |
| 权威来源 | [02 技术架构](02-ARCHITECTURE.md)、[07 安全、隐私与发布](07-SECURITY-RELEASE.md)、[11 行业对标与演进路线](11-ROADMAP-AND-UPDATE-CHANNEL.md) |

### 变更范围

- **六份 Android 基础设施与闭环测试**：
  - `design/android/InkWeaveViewModel.kt`：UDF `StateFlow` 状态容器。
  - `design/android/SecureKeystoreVault.kt`：Keystore 隔离接口与日志脱敏。
  - `design/android/PlayInAppUpdateCoordinator.kt`：Play / 直装双轨更新协调器。
  - `design/android/AppNavigationGraph.kt`：全页面导航路由表与回退栈。
  - `design/android/InkWeaveStorageBackup.kt`：学习进度 JSON 导出与 SAF 恢复。
  - `design/android/EndToEndSmokeTest.kt`：MVP 端到端闭环冒烟测试。
- **两套硬核专题知识包**：
  - `content/packs/android.architecture/`（UDF/StateFlow/Dispatchers/WorkManager/Room/DI）。
  - `content/packs/data.structures/`（栈/队列/最小堆/二叉树/Trie/并查集，12/12 Python 示例沙箱实测通过）。
- **版本与清单同步**：`scripts/bootstrap_android_project.py` 同步映射全部 29 份 Kotlin 文件；`design/tokens.json`、`InkWeaveTokens.kt`、`catalog-index.json`、`asset-dashboard.html`、`visual-language.html`、`validate_design.py`、`merge_docs.py`、`README.md` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md) 统一升级至 v0.23.0（49 份源文档、217 份文本工程与设计资产、26 份 PNG 预览）。

### 非目标

- 不在无联网的沙箱中下载 Maven 依赖或生成 APK。

### 前后差异

- v0.22.0：48 份源文档、195 份文本工程与设计资产、26 份 PNG；14 个知识包（94 节点/188 示例），23 份 Kotlin 文件。
- v0.23.0：49 份源文档、217 份文本工程与设计资产、26 份 PNG；16 个知识包（106 节点/212 示例），29 份 Kotlin 文件。

### 影响模块

学习 / 词典 / 终端 / AI / 内容 / 下载 / 安全 / 测试 / 发布。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.23.0`；同步重生成 `InkWeaveTokens.kt` 与 `catalog-index.json`。

### 兼容与迁移

- 纯兼容增强，无破坏性变更。

### 可访问性

- 沿用既有 48dp 触控与对比度基线；真机 TalkBack 待实机阶段验证。

### 验证证据

- `python3 scripts/validate_all.py`：11/11 步全部通过（`Packs: 16`、`Verified Python examples across 16 packs: 98/98`、`Source docs: 49`、`Engineering appendix: 217`）。
- `python3 scripts/bootstrap_android_project.py`：成功组装 10 模块、29 份 Kotlin 文件的 Gradle 工程骨架。

### 未验证事项

- Android Gradle 工程尚未在联网环境执行 `./gradlew assembleDebug` 与 `./gradlew test`。

### 回退方式

- 回退至 v0.22.0 提交并运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：在本地联网环境运行 `python3 scripts/bootstrap_android_project.py` 后直接导入 Android Studio 编译并跑通 5 组 JUnit4 测试。

## CHG-20261128-18：全套 Android 业务界面/数据层 Kotlin 代码与三套高实用知识包（v0.21.0 → v0.22.0）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-18 |
| 任务 ID | CT-010-01、CT-100-01、CT-200-01、CT-400-01、CT-500-01 |
| 版本 | v0.21.0 → v0.22.0 |
| 变更类型 | 兼容增强 |
| 用户价值 | 聚焦原生 Android 工程与核心知识库实战落地：一次补齐 JSON 加载器、学习进度状态机、节点详情/终端/词典/AI/知识包更新五大 Compose 界面及单测（全工程骨架达 23 份 Kotlin 文件），并将知识库扩充至 **14 套专题包、94 个节点、188 个双语示例、96 个中英术语** |
| 权威来源 | [01 产品需求](01-PRD.md)、[02 技术架构](02-ARCHITECTURE.md)、[05 数据、内容与插件规范](05-DATA-CONTENT-PLUGIN.md) |

### 变更范围

- **六份实用 Android Kotlin 模块与测试**：
  - `design/android/PackJsonLoader.kt`：基于 `kotlinx.serialization` 的本地/沙箱知识包全量加载器。
  - `design/android/LearningProgressTracker.kt` & `LearningProgressTrackerTest.kt`：掌握度状态机与前置拓扑顺序推荐引擎。
  - `design/android/TopicDetailScreen.kt`：节点详情、双语代码卡片与 48dp 终端/AI 联动按钮。
  - `design/android/TerminalAndDictScreens.kt`：安全终端输入/输出页与 `LazyColumn` 词典模糊检索页。
  - `design/android/AiAndPacksScreens.kt`：显式上下文 AI 提问页与 ETag 增量更新页。
- **三套高实用度新知识包**：
  - `content/packs/python.stdlib/`（`pathlib`/`collections`/`dataclass`/`itertools`/`functools`/`re`，12/12 Python 沙箱实测通过）。
  - `content/packs/ts.types/`（TypeScript 接口、联合收窄、泛型、工具类型与严格空检查）。
  - `content/packs/testing.qa/`（AAA 单测、边界反例、Fake 替身、TDD、CI 门禁与对比度验收，含 6 个 Python `unittest` 实测示例）。
- **脚手架与清单同步**：`scripts/bootstrap_android_project.py` 同步映射全部 23 份 Kotlin 文件；`design/tokens.json`、`InkWeaveTokens.kt`、`catalog-index.json`、`asset-dashboard.html`、`visual-language.html`、`validate_design.py`、`merge_docs.py`、`README.md` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md) 统一升级至 v0.22.0（48 份源文档、195 份文本工程与设计资产、26 份 PNG 预览）。

### 非目标

- 不再扩展 Web 演示端，所有新增工程代码均面向原生 Android Kotlin / Jetpack Compose。

### 前后差异

- v0.21.0：47 份源文档、165 份文本工程与设计资产、26 份 PNG；11 个知识包（76 节点/152 示例），17 份 Kotlin 文件。
- v0.22.0：48 份源文档、195 份文本工程与设计资产、26 份 PNG；14 个知识包（94 节点/188 示例），23 份 Kotlin 文件（覆盖数据加载、状态机、五大业务 Compose 界面与单测）。

### 影响模块

学习 / 词典 / 终端 / AI / 内容 / 下载 / 测试 / 发布。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.22.0`；同步重生成 `InkWeaveTokens.kt` 与 `catalog-index.json`。

### 兼容与迁移

- 纯兼容增强，无破坏性变更。

### 可访问性

- `TopicDetailScreen.kt` 按钮保持 `minHeight = 48.dp`；真机 TalkBack 待实机阶段验证。

### 验证证据

- `python3 scripts/validate_all.py`：11/11 步全部通过（`Packs: 14`、`Verified Python examples across 14 packs: 86/86`、`Source docs: 48`、`Engineering appendix: 195`）。
- `python3 scripts/bootstrap_android_project.py`：成功组装 10 模块、23 份 Kotlin 文件的 Gradle 工程骨架。

### 未验证事项

- Android Gradle 工程尚未在联网环境执行 `./gradlew assembleDebug` 与真机测试。

### 回退方式

- 回退至 v0.21.0 提交并运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：在本地联网环境解压并运行 `python3 scripts/bootstrap_android_project.py`，即可将 23 份 Kotlin 文件与 `core.seed` 直接导入 Android Studio 编译。

## CHG-20261128-17：Compose 专题知识包、环形 Web 云图与健康/离线工具（v0.20.0 → v0.21.0）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-17 |
| 任务 ID | CT-010-01、CT-100-01、CT-700-01 |
| 版本 | v0.20.0 → v0.21.0 |
| 变更类型 | 兼容增强 |
| 用户价值 | 新增 Jetpack Compose 专题知识包 `android.compose`（全库达 **11 包 76 节点 152 示例 78 术语**），将 `inkweave-web-app.html` 升级为可点击重心的真实环形 SVG 云图与 `live-feed.json` 检测，并新增知识库健康报告与离线 Web 导出工具 |
| 权威来源 | [05 数据、内容与插件规范](05-DATA-CONTENT-PLUGIN.md)、[09 视觉与美术设计规范](09-VISUAL-DESIGN.md)、[12 知识库编撰指南](12-KNOWLEDGE-CURATION-GUIDE.md) |

### 变更范围

- **第十一套知识包**：新增 `content/packs/android.compose/`（6 节点、7 边、6 术语、12 示例、1 路径、`manifest.json`、`live-feed.json`、`LICENSE`）。
- **Web 环形云图升级**：`design/inkweave-web-app.html` 升级为真实 SVG 环形云图（点击任意外环节点即刻重定中心并重绘关联边），并新增 `live-feed.json` 实时 ETag 检测按钮。
- **开发者效率工具**：新增 `scripts/check_pack_health.py`（全库节点/边/语言健康度报告）与 `scripts/export_offline_bundle.py`（一键导出独立离线 Web 学习包）。
- **版本与清单同步**：`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`content/catalog-index.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`scripts/validate_design.py`、`scripts/merge_docs.py`、`README.md` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md) 统一升级至 v0.21.0（47 份源文档、165 份文本工程与设计资产、26 份 PNG 预览）。

### 非目标

- 不在合并包内嵌入冗余离线导出构建物。

### 前后差异

- v0.20.0：46 份源文档、155 份文本工程与设计资产、26 份 PNG；10 个知识包，Web 体验版为列表按钮形式。
- v0.21.0：47 份源文档、165 份文本工程与设计资产、26 份 PNG；11 个知识包（76 节点/152 示例），Web 体验版支持真实环形 SVG 云图与 LiveSync 检测。

### 影响模块

学习 / 词典 / 内容 / 设计 / 发布。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.21.0`；同步重生成 `InkWeaveTokens.kt` 与 `catalog-index.json`。

### 兼容与迁移

- 纯兼容增强，无破坏性变更。

### 可访问性

- Web 环形云图支持键盘焦点环、浅/深色切换与 `reduceMotion` 降级；真机 TalkBack 待实机阶段验证。

### 验证证据

- `python3 scripts/check_pack_health.py` 与 `python3 scripts/validate_all.py`：11/11 步全部通过（`Packs: 11`、`Verified Python examples across 11 packs: 68/68`、`Source docs: 47`、`Engineering appendix: 165`）。

### 未验证事项

- Android Gradle 工程尚未在联网环境编译运行；Web 环形云图尚未在真机移动浏览器实测。

### 回退方式

- 回退至 v0.20.0 提交并运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：可运行 `python3 scripts/check_pack_health.py` 查看全库统计，或运行 `python3 scripts/export_offline_bundle.py` 导出独立 Web 学习站压缩包。

## CHG-20261128-16：十大知识体系全覆盖与交互式 Web 体验版（v0.19.0 → v0.20.0）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-16 |
| 任务 ID | CT-010-01、CT-100-01、CT-400-01 |
| 版本 | v0.19.0 → v0.20.0 |
| 变更类型 | 兼容增强 |
| 用户价值 | 新增容器化与安全防御两套压轴知识包（达成 **10 套知识包、70 节点、140 示例、72 术语、12 条路径**，62/62 Python 示例沙箱实测通过），并交付可直接在浏览器体验全库 70 节点、72 术语、安全终端与墨猫眨眼彩蛋的 `inkweave-web-app.html` |
| 权威来源 | [05 数据、内容与插件规范](05-DATA-CONTENT-PLUGIN.md)、[07 安全、隐私与发布](07-SECURITY-RELEASE.md)、[09 视觉与美术设计规范](09-VISUAL-DESIGN.md) |

### 变更范围

- **第九、十套压轴知识包**：
  - `content/packs/docker.containers/`（6 节点、7 边、6 术语、12 示例、1 路径、`manifest.json`、`live-feed.json`）。
  - `content/packs/security.appsec/`（6 节点、7 边、6 术语、12 示例，含 6 个参数化防注入/HTML 转义/SHA-256 沙箱实测示例）。
- **交互式 Web 学习体验版**：新增 `design/inkweave-web-app.html`，配合 `scripts/preview_docs.py` 可直接在浏览器实时加载全部 10 套知识包，体验云图节点切换、中英词典检索、安全终端白名单与墨迹三连击眨眼彩蛋。
- **版本与清单同步**：`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`content/catalog-index.json`、`design/visual-language.html`、`design/asset-dashboard.html`、`scripts/validate_design.py`、`scripts/merge_docs.py`、`README.md` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md) 统一升级至 v0.20.0（46 份源文档、155 份文本工程与设计资产、26 份 PNG 预览）。

### 非目标

- 不在合并包内嵌入浏览器运行时或联网依赖；`inkweave-web-app.html` 为零外部依赖纯本地前端页面。

### 前后差异

- v0.19.0：45 份源文档、138 份文本工程与设计资产、26 份 PNG；8 个知识包（58 节点/116 示例），无交互式 Web 学习体验版。
- v0.20.0：46 份源文档、155 份文本工程与设计资产、26 份 PNG；10 个知识包（70 节点/140 示例），具备可直接在浏览器体验全库的 `inkweave-web-app.html`。

### 影响模块

学习 / 词典 / 终端 / 内容 / 安全 / 设计 / 发布。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.20.0`；同步重生成 `design/android/InkWeaveTokens.kt` 与 `content/catalog-index.json`。

### 兼容与迁移

- 纯兼容增强，无破坏性变更。

### 可访问性

- `inkweave-web-app.html` 内置浅/深色切换、`reduceMotion` 开关与 `:focus-visible` 焦点环；真机 TalkBack 待实机阶段验证。

### 验证证据

- `python3 scripts/validate_all.py`：11/11 步全部通过（`Packs: 10`、`Verified Python examples across 10 packs: 62/62`、`Catalog index OK`、`Token sync OK`、`Source docs: 46`、`Engineering appendix: 155`、`PNG previews: 26`）。

### 未验证事项

- Android Gradle 工程尚未在联网环境编译运行；`inkweave-web-app.html` 尚未在真机浏览器实测。

### 回退方式

- 回退至 v0.19.0 提交并运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：解压后运行 `python3 scripts/preview_docs.py` 即可在浏览器体验 `inkweave-web-app.html` 与 `asset-dashboard.html`，运行 `python3 scripts/bootstrap_android_project.py` 即可生成完整 Android 多模块工程。

## CHG-20261128-15：第八知识包、全库目录索引与完整 Gradle 工程生成（v0.18.0 → v0.19.0）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-15 |
| 任务 ID | CT-000-02、CT-010-01、CT-300-01 |
| 版本 | v0.18.0 → v0.19.0 |
| 变更类型 | 兼容增强 |
| 用户价值 | 新增第八套知识包 `http.networking`（全库达 **8 包 58 节点 116 示例**，52/52 Python 示例实测通过），新增统一目录索引 `content/catalog-index.json` 与校验门禁，并将 `bootstrap_android_project.py` 升级为生成完整 Gradle 多模块 `build.gradle.kts` 与 `AndroidManifest.xml` |
| 权威来源 | [02 技术架构](02-ARCHITECTURE.md)、[11 行业对标与演进路线](11-ROADMAP-AND-UPDATE-CHANNEL.md)、[模块脚手架指南](templates/MODULE_SCAFFOLD_GUIDE.md) |

### 变更范围

- **第八套知识包**：新增 `content/packs/http.networking/`（6 节点、7 边、6 术语、12 示例、1 路径、`manifest.json`、`live-feed.json`、`LICENSE`）。
- **统一目录索引**：新增 `scripts/generate_catalog_index.py` 与 `content/catalog-index.json`，并接入 `scripts/validate_all.py`（升级至 11 项全量门禁）。
- **Gradle 工程生成器升级**：`scripts/bootstrap_android_project.py` 现可自动生成根 `build.gradle.kts`、`gradle.properties`、全部 10 个子模块 `build.gradle.kts` 与 `AndroidManifest.xml`。
- **版本与清单同步**：`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`design/visual-language.html`、`design/asset-dashboard.html`、`scripts/validate_design.py`、`scripts/merge_docs.py`、`README.md` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md) 统一升级至 v0.19.0（45 份源文档、138 份文本工程与设计资产、26 份 PNG 预览）。

### 非目标

- 不在本地生成二进制 `gradle-wrapper.jar` 或运行远端 Maven 依赖下载。

### 前后差异

- v0.18.0：44 份源文档、128 份文本工程与设计资产、26 份 PNG；7 个知识包，无统一目录索引与子模块 `build.gradle.kts` 生成。
- v0.19.0：45 份源文档、138 份文本工程与设计资产、26 份 PNG；8 个知识包（58 节点/116 示例），具备统一目录索引与完整 10 模块 Gradle 构建脚本生成器。

### 影响模块

学习 / 内容 / 下载 / 设计 / 发布。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.19.0`；同步重生成 `design/android/InkWeaveTokens.kt`。

### 兼容与迁移

- 纯兼容增强，无破坏性变更。

### 可访问性

- 沿用既有 48dp 触控与对比度基线；真机 TalkBack 待实机阶段验证。

### 验证证据

- `python3 scripts/validate_all.py`：11/11 步全部通过（`Packs: 8`、`Verified Python examples across 8 packs: 52/52`、`Catalog index OK`、`Source docs: 45`、`Engineering appendix: 138`、`PNG previews: 26`）。

### 未验证事项

- 生成的 Android 多模块 Gradle 工程尚未在联网环境执行 `./gradlew assembleDebug`。

### 回退方式

- 回退至 v0.18.0 提交并运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：在本地联网环境解压并运行 `python3 scripts/bootstrap_android_project.py` 后即可直接导入 Android Studio 编译。

## CHG-20261128-14：七套知识包基线、Compose 云图画布与工程脚手架生成器（v0.17.0 → v0.18.0）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-14 |
| 任务 ID | CT-000-02、CT-100-01、CT-010-01 |
| 版本 | v0.17.0 → v0.18.0 |
| 变更类型 | 兼容增强 |
| 用户价值 | 新增 Rust 所有权与 Linux 命令行两套专题知识包（全库达 **7 包 52 节点 104 示例**），补齐 Compose 五入口导航外壳与云图画布手势组件，并提供一键生成完整多模块 Gradle 目录的 `bootstrap_android_project.py` |
| 权威来源 | [02 技术架构](02-ARCHITECTURE.md)、[模块脚手架指南](templates/MODULE_SCAFFOLD_GUIDE.md)、[09 视觉与美术设计规范](09-VISUAL-DESIGN.md) |

### 变更范围

- **两套新专题知识包**：
  - `content/packs/rust.ownership/`（6 节点、7 边、6 术语、12 示例、1 路径、`manifest.json`、`live-feed.json`）。
  - `content/packs/linux.shell-basics/`（6 节点、7 边、6 术语、12 示例、1 路径，含 6 个 Python 沙箱实测命令行等价示例）。
- **Compose UI 骨架与一键脚手架生成器**：
  - `design/android/InkWeaveAppShell.kt`：五入口底部导航与主题外壳。
  - `design/android/KnowledgeCloudCanvas.kt`：消费 `KnowledgeCloudLayout` 的 `Canvas` 与 `0.65x–2.5x` 缩放手势画布。
  - `scripts/bootstrap_android_project.py`：一键将 `design/android/` 与 `core.seed` 组装为标准 Android 多模块 Gradle 工程目录。
- **版本与清单同步**：`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`design/visual-language.html`、`design/asset-dashboard.html`、`scripts/validate_design.py`、`scripts/merge_docs.py`、`README.md` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md) 统一升级至 v0.18.0（44 份源文档、128 份文本工程与设计资产、26 份 PNG 预览）。

### 非目标

- 不在合并包内嵌入冗余构建产物目录（`bootstrap_android_project.py` 仅在本地执行时输出至 `build/android-scaffold`）。

### 前后差异

- v0.17.0：43 份源文档、109 份文本工程与设计资产、26 份 PNG；5 个知识包（40 节点/80 示例），缺少 Compose 导航外壳、云图画布与自动脚手架生成脚本。
- v0.18.0：44 份源文档、128 份文本工程与设计资产、26 份 PNG；7 个知识包（52 节点/104 示例），具备完整 UI 骨架与一键 Gradle 多模块组装脚本。

### 影响模块

学习 / 词典 / 终端 / AI / 内容 / 设计 / 发布。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.18.0`；同步重生成 `design/android/InkWeaveTokens.kt`。

### 兼容与迁移

- 纯兼容增强，无破坏性变更。

### 可访问性

- `KnowledgeCloudCanvas.kt` 严格读取 `InkWeaveTokens.Cloud` 缩放范围与触控预算；真机 TalkBack 待实机阶段验证。

### 验证证据

- `python3 scripts/validate_all.py`：10/10 步全部通过（`Packs: 7`、`Verified Python examples across 7 packs: 46/46`、`Source docs: 44`、`Engineering appendix: 128`、`PNG previews: 26`）。

### 未验证事项

- `design/android/*.kt` 尚未在 Android Studio / Gradle 环境编译运行。

### 回退方式

- 回退至 v0.17.0 提交并运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：解压后运行 `python3 scripts/bootstrap_android_project.py` 即可生成完整 Gradle 多模块工程骨架并导入 Android Studio。

## CHG-20261128-13：Gradle 版本目录、插件安全门禁、SQL 知识包与资产看板（v0.16.0 → v0.17.0）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-13 |
| 任务 ID | CT-000-02、CT-300-01、CT-600-01、CT-010-01 |
| 版本 | v0.16.0 → v0.17.0 |
| 变更类型 | 兼容增强 |
| 用户价值 | 补齐 Gradle 版本目录 `libs.versions.toml`、声明式插件安全门禁 `DeclarativePluginValidator.kt`、第五套知识包 `sql.databases`（含 6 个 SQLite 内存库实测示例）与一页式资产总览看板 `asset-dashboard.html` |
| 权威来源 | [ADR-2026-001](adr/ADR-2026-001-sdk-matrix.md)、[05 数据、内容与插件规范](05-DATA-CONTENT-PLUGIN.md)、[07 安全、隐私与发布](07-SECURITY-RELEASE.md) |

### 变更范围

- **Gradle 与插件安全骨架**：新增 `design/android/libs.versions.toml`、`design/android/DeclarativePluginValidator.kt` 与 `design/android/DeclarativePluginValidatorTest.kt`。
- **第五套完整知识包**：新增 `content/packs/sql.databases/`（6 节点、7 边、6 术语、12 示例、1 条学习路径、`manifest.json`、`live-feed.json`、`LICENSE`），全库达到 **5 套知识包、40 节点、80 示例、42 术语、7 条路径**，其中 **40/40 Python（含 SQLite 内存库）示例沙箱实测通过**。
- **工程与资产总览看板**：新增 `design/asset-dashboard.html` 离线一页式看板，汇总全部知识包、Android 骨架、视觉预览与门禁命令。
- **版本与清单同步**：`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`design/visual-language.html`、`scripts/validate_design.py`、`scripts/merge_docs.py`、`README.md` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md) 统一升级至 v0.17.0（43 份源文档、109 份文本工程与设计资产、26 份 PNG 预览）。

### 非目标

- 不在本地生成 Android `gradlew` 二进制或执行 APK 构建。

### 前后差异

- v0.16.0：42 份源文档、97 份文本工程与设计资产、26 份 PNG；4 个知识包，无 Gradle Version Catalog 与声明式插件 Kotlin 校验器。
- v0.17.0：43 份源文档、109 份文本工程与设计资产、26 份 PNG；5 个知识包、14 份 Android/Gradle 工程文件与一页式资产总览看板。

### 影响模块

学习 / 内容 / 插件 / 设计 / 测试 / 发布。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.17.0`；同步重生成 `design/android/InkWeaveTokens.kt`。

### 兼容与迁移

- 纯兼容增强，无破坏性变更。

### 可访问性

- `asset-dashboard.html` 使用高对比度中性色板与语义标签；真机验证待实机阶段执行。

### 验证证据

- `python3 scripts/validate_all.py`：10/10 步全部通过（`Packs: 5`、`Verified Python examples across 5 packs: 40/40`、`Source docs: 43`、`Engineering appendix: 109`、`PNG previews: 26`）。

### 未验证事项

- `design/android/*.kt` 尚未在 Android Studio / Gradle 环境编译运行。

### 回退方式

- 回退至 v0.16.0 提交并运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：开发 Agent 将 `design/android/libs.versions.toml` 与 `*.kt` 移入正式 Gradle 工程；CONTENT 依 `CONTENT_REVIEW.md` 审查 5 套知识包。

## CHG-20261128-12：全模块 Kotlin 骨架、第四知识包与平板/诊断预览（v0.15.1 → v0.16.0）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-12 |
| 任务 ID | CT-200-01、CT-400-01、CT-500-01、CT-010-01 |
| 版本 | v0.15.1 → v0.16.0 |
| 变更类型 | 兼容增强 |
| 用户价值 | 一次性补齐安全终端、中英词典、AI 上下文构造与 Room 迁移四大核心 Kotlin 模块及单测骨架，扩充第四套知识包 `git.algorithms`（全库共 4 包 34 节点 68 示例），并新增平板双栏与终端诊断视觉预览 |
| 权威来源 | [02 技术架构](02-ARCHITECTURE.md)、[07 安全、隐私与发布](07-SECURITY-RELEASE.md)、[09 视觉与美术设计规范](09-VISUAL-DESIGN.md) |

### 变更范围

- **五大 Android Kotlin 核心模块骨架**：
  - `design/android/SafeTerminalEngine.kt`：白名单命令与沙箱路径越权拦截。
  - `design/android/DictionarySearchEngine.kt`：中英别名加权模糊检索引擎。
  - `design/android/AiAssistantClient.kt`：显式勾选上下文构造器。
  - `design/android/InkWeaveDatabase.kt`：Room 实体、FTS 索引与 `MIGRATION_1_2` 骨架。
  - `design/android/SafeTerminalAndDictTest.kt`：对应 JUnit4 单元测试。
- **第四套完整知识包**：新增 `content/packs/git.algorithms/`（6 节点、7 边、6 术语、12 双语示例与练习、1 条路径、`manifest.json`、`live-feed.json`、`LICENSE`），并更新 `scripts/verify_seed_examples.py` 扫描全量知识包（共 34/34 Python 示例沙箱实测通过）。
- **平板与终端诊断预览**：新增 `design/previews/app-tablet-split-light.svg/.png`（`1024×768`）与 `design/previews/app-terminal-diagnostics-dark.svg/.png`（`390×844`），同步纳入 `design/visual-language.html` 与 `scripts/validate_design.py`。
- **版本与清单同步**：`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`scripts/merge_docs.py`、`README.md` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md) 统一升级至 v0.16.0（42 份源文档、97 份文本工程与设计资产、26 份 PNG 预览）。

### 非目标

- 不在本仓库初始化 Gradle Wrapper 或运行 Android 真实 APK 构建。

### 前后差异

- v0.15.1：41 份源文档、82 份文本工程与设计资产、24 份 PNG；3 个知识包，缺少终端/词典/AI/Room Kotlin 模块骨架与平板双栏预览。
- v0.16.0：42 份源文档、97 份文本工程与设计资产、26 份 PNG；覆盖学习、词典、终端、AI、Room、LiveSync 全部核心 Kotlin 骨架与 4 套知识包。

### 影响模块

学习 / 词典 / 终端 / AI / 内容 / 设计 / 测试。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.16.0`；同步重生成 `design/android/InkWeaveTokens.kt`。
- 新增 2 份 SVG 与 2 份 PNG 预览。

### 兼容与迁移

- 纯兼容增强，无破坏性字段变更。

### 可访问性

- 终端诊断页使用红底语义图标与清晰中文解释（非仅靠颜色），按钮高度保持 48dp；平板双栏保持 24dp 安全边距。

### 验证证据

- `python3 scripts/validate_all.py`：10/10 步全部通过（`Packs: 4`、`Verified Python examples: 34/34`、`SVG assets: 24`、`PNG previews: 26`、`Source docs: 42`、`Engineering appendix: 97`）。

### 未验证事项

- `design/android/*.kt` 尚未在 Android Studio / Gradle 环境编译运行；真机 TalkBack 与冷启动待实机阶段验证。

### 回退方式

- 回退至 v0.15.1 提交并运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：开发 Agent 按 `MODULE_SCAFFOLD_GUIDE.md` 创建多模块 Gradle 工程并直接移入 `design/android/*.kt`。

## CHG-20261128-11：云图稳定布局算法与单测补齐（v0.15 → v0.15.1）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-11 |
| 任务 ID | CT-100-01、CT-100-02 |
| 版本 | v0.15 → v0.15.1 |
| 变更类型 | 修订（增量工程补齐） |
| 用户价值 | 按「按变更大小递增」规范以补丁版本号 `v0.15.1` 交付知识云图确定性 BFS 布局算法 `KnowledgeCloudLayout.kt` 与对应 JUnit4 单测 `KnowledgeCloudLayoutTest.kt` |
| 权威来源 | [09 视觉与美术设计规范](09-VISUAL-DESIGN.md)、[10 每次更新条例](10-UPDATE-POLICY.md) |

### 变更范围

- **云图布局算法**：新增 `design/android/KnowledgeCloudLayout.kt`，严格实现有界 BFS、`visited` 环路防护、`0.26`/`0.43` 半径系数、`19` 节点预算与 `+N` 聚合节点。
- **布局单测骨架**：新增 `design/android/KnowledgeCloudLayoutTest.kt`，覆盖重复进入坐标一致性与超出 6 个第一环节点时的 `+2` 聚合验证。
- **版本与清单同步**：采用小步补丁版本号 `v0.15.1` 同步 `design/tokens.json`、`design/android/InkWeaveTokens.kt`、`design/visual-language.html`、`scripts/validate_design.py`、`scripts/merge_docs.py`、`README.md` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md)（41 份源文档、82 份文本工程与设计资产、24 份 PNG 预览）。

### 非目标

- 不改动已有 3 套知识包内容与 24 份 PNG 预览。

### 前后差异

- v0.15：40 份源文档、80 份文本工程与设计资产、24 份 PNG；云图布局算法仅停留在设计规范文字描述。
- v0.15.1：41 份源文档、82 份文本工程与设计资产、24 份 PNG；云图确定性布局算法已落地为可直接移入 `feature:learn` 的 Kotlin 代码与单测。

### 影响模块

学习 / 设计 / 测试。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.15.1`；同步重生成 `design/android/InkWeaveTokens.kt`。

### 兼容与迁移

- 纯补丁增量新增，无任何破坏性变更。

### 可访问性

- 布局预算与 `19` 节点上限保障了 48dp 触控与防重叠基线；真机验证待实机阶段执行。

### 验证证据

- `python3 scripts/validate_all.py`：10/10 步全部通过（含 `android-tokens-sync`、`Packs: 3`、`core.seed: 26/26`、`Source docs: 41`、`Engineering appendix: 82`）。

### 未验证事项

- `KnowledgeCloudLayout.kt` 与 `KnowledgeCloudLayoutTest.kt` 尚未在 Android Studio / Gradle 环境编译运行。

### 回退方式

- 回退至 v0.15 提交并运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：开发 Agent 将 `KnowledgeCloudLayout.kt` 合入 `feature:learn` 并执行单元测试。

## CHG-20261128-10：Compose 主题、实时更新仓储与测试骨架（v0.14 → v0.15）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-10 |
| 任务 ID | CT-000-02、CT-300-01、CT-700-01 |
| 版本 | v0.14 → v0.15 |
| 变更类型 | 兼容增强 |
| 用户价值 | 补齐 Jetpack Compose 主题与开屏动效骨架 `InkWeaveTheme.kt`、知识库实时更新仓储 `LiveSyncRepository.kt` 及契约单测 `InkWeaveContractTest.kt`，并在全量校验中加入 Kotlin 令牌同步检查 |
| 权威来源 | [02 技术架构](02-ARCHITECTURE.md)、[模块脚手架指南](templates/MODULE_SCAFFOLD_GUIDE.md)、[知识库实时更新规格](templates/LIVE_SYNC_SPEC.md) |

### 变更范围

- **Compose 主题与开屏骨架**：新增 `design/android/InkWeaveTheme.kt`，映射浅/深色 `MaterialTheme` 与 `LocalReduceMotion`，并提供 680ms / 120ms 开屏渐变进度钩子 `rememberSplashAlphaProgress()`。
- **实时更新仓储与单测骨架**：新增 `design/android/LiveSyncRepository.kt`（实现 `ETag` 304 跳过、增量校验与失败回滚状态机）与 `design/android/InkWeaveContractTest.kt`（JUnit4 路径穿越与差分单测）。
- **令牌同步门禁**：为 `scripts/export_android_tokens.py` 增加 `--check` 模式并接入 `scripts/validate_all.py`（共 10 项门禁），防止 `tokens.json` 与 `InkWeaveTokens.kt` 漂移。
- **文档与清单同步**：`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`design/visual-language.html`、`scripts/validate_design.py`、`scripts/merge_docs.py`、`README.md` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md) 统一升级至 v0.15（40 份源文档、80 份文本工程与设计资产、24 份 PNG 预览）。

### 非目标

- 不在本仓库初始化完整 Gradle Wrapper 或执行真机 APK 打包。

### 前后差异

- v0.14：39 份源文档、77 份文本工程与设计资产、24 份 PNG；仅提供 Kotlin 令牌与领域模型。
- v0.15：40 份源文档、80 份文本工程与设计资产、24 份 PNG；具备 Compose 主题、实时更新仓储与 JUnit4 单测骨架，且令牌同步进入全量门禁。

### 影响模块

学习 / 下载 / 设计 / 测试 / 发布。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.15`；同步重生成 `design/android/InkWeaveTokens.kt`。

### 兼容与迁移

- 纯兼容增强，无旧数据或 Schema 破坏性变更。

### 可访问性

- `InkWeaveTheme.kt` 内置 `LocalReduceMotion` 上下文供全端动画统一降级；真机 TalkBack 待实机阶段验证。

### 验证证据

- `python3 scripts/validate_all.py`：10/10 步全部通过（含 `android-tokens-sync`、`Packs: 3`、`core.seed: 26/26`、`Source docs: 40`、`Engineering appendix: 80`）。

### 未验证事项

- `design/android/*.kt` 尚未在 Android Studio / Gradle 环境中实际编译与运行 JUnit4 测试。

### 回退方式

- 回退至 v0.14 提交并运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：开发 Agent 按 `MODULE_SCAFFOLD_GUIDE.md` 将 `design/android/*.kt` 合入对应 Gradle 模块并执行 `./gradlew test`。

## CHG-20261128-09：三语专题知识包、Kotlin 领域骨架与本地预览服务（v0.13 → v0.14）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-09 |
| 任务 ID | CT-010-03、CT-300-01、CT-700-01 |
| 版本 | v0.13 → v0.14 |
| 变更类型 | 兼容增强 |
| 用户价值 | 落地第三套完整专题包 `js.web-basics`（形成 Python + Kotlin + JS 三语基线）、可直接编译移入工程的 `InkWeaveModels.kt` 与 `LiveSyncVerifier.kt`，以及本地一键预览服务器 `preview_docs.py` |
| 权威来源 | [05 数据、内容与插件规范](05-DATA-CONTENT-PLUGIN.md)、[模块脚手架指南](templates/MODULE_SCAFFOLD_GUIDE.md)、[知识库实时更新规格](templates/LIVE_SYNC_SPEC.md) |

### 变更范围

- **第三套专题知识包**：新增 `content/packs/js.web-basics/`（6 节点、7 边、6 术语、12 示例、1 条学习路径、`manifest.json`、`live-feed.json`、`LICENSE`），知识库全量扩展至 **3 个完整知识包（28 节点 / 56 示例 / 30 术语 / 5 条路径）**。
- **Android 可用代码骨架**：新增 `design/android/InkWeaveModels.kt`（对齐 7 份 JSON Schema）与 `design/android/LiveSyncVerifier.kt`（安全相对路径校验、文件差分计算与流式 SHA-256 校验）。
- **本地开箱预览脚本**：新增 `scripts/preview_docs.py`，仅绑定 `127.0.0.1` 提供只读本地静态预览，方便直接审阅 `visual-language.html` 与 `live-feed.json`。
- **文档与清单同步**：`design/tokens.json`、`design/android/InkWeaveTokens.kt`、`design/visual-language.html`、`scripts/validate_design.py`、`scripts/merge_docs.py`、`README.md` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md) 统一升级至 v0.14（39 份源文档、77 份文本工程与设计资产、24 份 PNG 预览）。

### 非目标

- 不在无浏览器显示环境的沙箱中运行持久守护服务，不在本仓库初始化完整 Gradle Wrapper。

### 前后差异

- v0.13：38 份源文档、66 份文本工程与设计资产、24 份 PNG；2 个知识包，仅导出设计令牌 Kotlin 文件。
- v0.14：39 份源文档、77 份文本工程与设计资产、24 份 PNG；3 个完整知识包（Python/Kotlin/JS），具备模型/实时校验 Kotlin 骨架与本地预览服务脚本。

### 影响模块

学习 / 内容 / 下载 / 设计 / 发布。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.14`；同步重生成 `design/android/InkWeaveTokens.kt`。

### 兼容与迁移

- 纯兼容增强，无旧数据或 Schema 破坏性变更。

### 可访问性

- 沿用既有 48dp 触控与对比度基线；真机与 TalkBack 验证待实机阶段执行。

### 验证证据

- `python3 scripts/validate_all.py`：9/9 步全部通过（`Schema files: 7`、`Packs: 3`、`Verified Python examples in core.seed: 26/26`、`Source docs: 39`、`Engineering appendix: 77`）。

### 未验证事项

- `js.web-basics` JS 示例、`InkWeaveModels.kt` 与 `LiveSyncVerifier.kt` 尚未在真实 Android Studio / Node 运行时执行编译与单测。

### 回退方式

- 回退至 v0.13 提交并运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：开发 Agent 将 `design/android/*.kt` 移入 `core:model`、`core:common` 与 `core:designsystem`；CONTENT 审查 3 套知识包并签署 `CONTENT_REVIEW.md`。

## CHG-20261128-08：多知识包扩展、示例沙箱实测与 Kotlin 令牌导出（v0.12 → v0.13）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-08 |
| 任务 ID | CT-010-02、CT-300-03、CT-700-06 |
| 版本 | v0.12 → v0.13 |
| 变更类型 | 兼容增强 |
| 用户价值 | 落地第二套完整专题知识包 `kotlin.basics`、可实测 Python 示例沙箱脚本 `verify_seed_examples.py` 与直接编译可用的 Jetpack Compose 令牌产物 `InkWeaveTokens.kt`，进一步缩短进入 Android 编码的路径 |
| 权威来源 | [05 数据、内容与插件规范](05-DATA-CONTENT-PLUGIN.md)、[09 视觉与美术设计规范](09-VISUAL-DESIGN.md)、[12 知识库编撰指南](12-KNOWLEDGE-CURATION-GUIDE.md) |

### 变更范围

- **第二套完整专题知识包**：新增 `content/packs/kotlin.basics/`（6 节点、7 边、6 术语、12 双语示例与练习、1 条学习路径、`manifest.json`、`live-feed.json`、`LICENSE`），并更新 `scripts/validate_content.py` 同时扫描 `content/seed/` 与 `content/packs/`（`Packs: 2`）。
- **示例沙箱实测脚本**：新增 `scripts/verify_seed_examples.py`，在隔离子进程中实测 `core.seed` 全部 26 条 Python 示例与 `expectedOutput` 匹配，并接入 `scripts/validate_all.py`。
- **Android 令牌代码导出**：新增 `scripts/export_android_tokens.py` 与自动生成的 `design/android/InkWeaveTokens.kt`，把 `design/tokens.json` 映射为 Compose 可直接引用的 Kotlin 常量。
- **文档与清单同步**：`design/tokens.json`、`design/visual-language.html`、`scripts/validate_design.py`、`scripts/merge_docs.py`、`README.md` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md) 统一升级至 v0.13（38 份源文档、66 份文本工程与设计资产、24 份 PNG 预览）。

### 非目标

- 不引入完整 Kotlin 编译器到沙箱；`kotlin.basics` 示例输出待 Kotlin/Android 工程阶段实测。

### 前后差异

- v0.12：37 份源文档、55 份文本工程与设计资产、24 份 PNG；仅 1 个种子知识包，示例输出未自动化执行校验，缺少 Kotlin 令牌导出。
- v0.13：38 份源文档、66 份文本工程与设计资产、24 份 PNG；扩展至 2 个完整知识包，26/26 Python 示例已沙箱执行匹配，且提供可直接编译引用的 `InkWeaveTokens.kt`。

### 影响模块

学习 / 内容 / 下载 / 设计 / 发布。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.13`。
- 新增 `design/android/InkWeaveTokens.kt` 派生 Kotlin 文件（由 `export_android_tokens.py` 生成）。

### 兼容与迁移

- 纯兼容增强，无旧数据或 Schema 破坏性变更。

### 可访问性

- 沿用既有 48dp 触控与对比度令牌，`InkWeaveTokens.kt` 完整保留最小触控与减少动效时长常量。

### 验证证据

- `python3 scripts/verify_seed_examples.py`：`Verified Python examples in core.seed: 26/26`。
- `python3 scripts/validate_all.py`：9/9 步全部通过（`Schema files: 7`、`Packs: 2`、`SVG assets: 22`、`PNG previews: 24`、`Source docs: 38`、`Engineering appendix: 66`）。

### 未验证事项

- `kotlin.basics` 内 Kotlin 示例与 `InkWeaveTokens.kt` 的 Gradle 编译尚未在 Android Studio / 真机环境执行。

### 回退方式

- 回退至 v0.12 提交并运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：开发 Agent 将 `design/android/InkWeaveTokens.kt` 直接合入 `core:designsystem`；CONTENT 审查 `core.seed` 与 `kotlin.basics` 并签署 `CONTENT_REVIEW.md`。

## CHG-20261128-07：知识库实时更新功能与可部署资产落地（v0.11 → v0.12）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-07 |
| 任务 ID | CT-300-01、CT-300-02、CT-010-01 |
| 版本 | v0.11 → v0.12 |
| 变更类型 | 兼容增强 |
| 用户价值 | 为「玄猫格致 · InkWeave」补齐知识库实时增量更新能力（Schema 契约、一键生成脚本、实时订阅清单样例、UI 预览与客户端落地规格），可直接用于静态托管与客户端对接 |
| 权威来源 | [11 行业对标与演进路线](11-ROADMAP-AND-UPDATE-CHANNEL.md)、[05 数据、内容与插件规范](05-DATA-CONTENT-PLUGIN.md)、[09 视觉与美术设计规范](09-VISUAL-DESIGN.md) |

### 变更范围

- **实时更新契约与清单**：新增 `content/schemas/live-sync-feed.schema.json` 与 `content/seed/core.seed/live-feed.json`（含真实文件 SHA-256、ETag 与轮询间隔），并在 `scripts/validate_content.py` 中纳入 `live-feed.json` 校验。
- **开箱即用构建脚本**：新增 `scripts/build_live_feed.py`，支持从任意知识包自动生成 `live-feed.json` 并计算 ETag 与逐文件摘要。
- **实时更新 UI 预览**：新增 `design/previews/app-live-sync-light.svg/.png`（`390×844`），同步纳入 `design/visual-language.html` 与 `scripts/validate_design.py`。
- **客户端与协作规格**：新增 [知识库实时更新落地规格](templates/LIVE_SYNC_SPEC.md)，同步更新 [11 行业对标与演进路线](11-ROADMAP-AND-UPDATE-CHANNEL.md)、`README.md`、[00 执行摘要](00-EXECUTIVE-SUMMARY.md) 与 `scripts/merge_docs.py` 至 v0.12（37 份源文档、55 份文本工程与设计资产、24 份 PNG 预览）。

### 非目标

- 不搭建远端 CDN 服务器或修改 Android 源码（工程尚未初始化）。

### 前后差异

- v0.11：35 份源文档、51 份文本工程与设计资产、23 份 PNG；仅规划了应用内更新渠道概念，缺少实时更新订阅清单契约与生成脚本。
- v0.12：37 份源文档、55 份文本工程与设计资产、24 份 PNG；具备可直接生成、校验并托管的 `live-feed.json` 实时更新闭环资产。

### 影响模块

内容 / 下载 / 插件 / 设计 / 发布。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.12`。
- 新增 1 份界面预览 SVG 与 1 份 PNG（`390×844`）。

### 兼容与迁移

- `live-feed.json` 与 `live-sync-feed.schema.json` 为独立新增资产，不影响已有离线包消费。

### 可访问性

- 实时更新面板保持 48dp 触控与高对比度标签；真机 TalkBack 与后台 WorkManager 实测待实机阶段验证。

### 验证证据

- `python3 scripts/build_live_feed.py`：成功生成 `core.seed/live-feed.json`。
- `python3 scripts/validate_all.py`：8/8 步全部通过（`SVG assets: 22`、`PNG previews: 24`、`Schema files: 7`、`Source docs: 37`、`Engineering appendix: 55`）。

### 未验证事项

- 真实 CDN/GitHub Pages ETag 304 轮询与 Android WorkManager 事务切换尚未在真机运行。

### 回退方式

- 回退至 v0.11 提交并运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：客户端开发按 `LIVE_SYNC_SPEC.md` 实现 WorkManager + Room 事务切换；发布前在 CI 中接入 `build_live_feed.py`。

## CHG-20261128-06：品牌重塑「玄猫格致 InkWeave」、开屏动画与全面结构优化（v0.10 → v0.11）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-06 |
| 任务 ID | CT-000-01、CT-010-01、CT-700-01 |
| 版本 | v0.10 → v0.11 |
| 变更类型 | 兼容增强 |
| 用户价值 | 确立更有文化意蕴且不含「树」字的品牌名「玄猫格致 · InkWeave」，设计极简 680ms 开屏动画并支持交互重播，扩充知识库至 16 节点并新增面向开发与内容 Agent 的编撰/脚手架指南 |
| 权威来源 | [09 视觉与美术设计规范](09-VISUAL-DESIGN.md)、[10 每次更新条例](10-UPDATE-POLICY.md)、[12 知识库编撰指南](12-KNOWLEDGE-CURATION-GUIDE.md) |

### 变更范围

- **品牌重塑（去「树」字、重文化）**：正式采用 **「玄猫格致 · InkWeave」**（典出「玄猫」与《礼记》「格物致知」，英文 `InkWeave` 意为以墨猫之脉络编织知识；吉祥物「墨迹 Inky」，保留 `CodeTree` 为底层工程代号）。
- **极简开屏动画资产**：新增 `design/previews/app-splash-light.svg/.png` 与 `design/previews/app-splash-dark.svg/.png`（`390×844`），并在 `design/visual-language.html` 中内置可点击重播的 680ms 呼吸开屏动画原型（支持减少动效 120ms 淡入）。
- **知识库全面扩充**：`content/seed/core.seed/` 从 10 节点扩充至 **16 节点、22 边、18 术语、32 示例、3 条学习路径**，新增条件分支、列表与字典、递归、异常处理、Git 存档与大 O 复杂度入门，全部采用生动生活类比，更新 `manifest.json`（v0.3.0）SHA-256。
- **Agent 协作与逻辑排布优化**：新增 [12 知识库编撰指南](12-KNOWLEDGE-CURATION-GUIDE.md) 与 [Android 模块脚手架指南](templates/MODULE_SCAFFOLD_GUIDE.md)；重构 `README.md` 文档导航为五大逻辑分组；同步 `design/tokens.json`、`scripts/validate_design.py`、`scripts/merge_docs.py` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md) 至 v0.11（35 份源文档、51 份文本工程与设计资产、23 份 PNG 预览）。

### 非目标

- 不更改既有 `CodeTree` 工程文件名、Schema `$id` 与已有 WBS 任务编号。
- 不新增 Android Gradle 源码工程。

### 前后差异

- v0.10：32 份源文档、49 份文本工程与设计资产、21 份 PNG；种子库 10 节点；无开屏动画预览与模块脚手架指南。
- v0.11：35 份源文档、51 份文本工程与设计资产、23 份 PNG；确立「玄猫格致 · InkWeave」品牌，种子库扩充至 16 节点/3 路径，补齐浅/深色开屏动画、内容编撰指南与工程脚手架指南。

### 影响模块

学习 / 词典 / 内容 / 设计 / 协作 / 发布。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.11`，`meta.brandName` 更新为 `玄猫格致 InkWeave`，新增 `motion.splashTotalMs: 680`。
- 新增 2 份开屏 SVG 与 2 份 PNG 预览（`390×844`）。

### 兼容与迁移

- 保留 `CodeTree` 作为底层技术代号与包名后缀，无任何破坏性迁移。

### 可访问性

- 浅/深色开屏均遵循品牌图标不反相原则，交互式规范页开屏演示支持系统与手动「减少动效」切换（`120ms` 纯淡入）。

### 验证证据

- `python3 scripts/validate_all.py`：8/8 步全部通过（`SVG assets: 21`、`PNG previews: 23`、`Schema files: 6`、`Source docs: 35`、`Engineering appendix: 51`）。

### 未验证事项

- 新增 PNG 为本地 Pillow 派生预览；Android 真机冷启动耗时、TalkBack 与远端 CI 尚未运行。

### 回退方式

- 回退至 v0.10 提交并运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：ARCH 组织 ADR 评审；CONTENT 依 `CONTENT_REVIEW.md` 与第 12 章指南审查 `core.seed` v0.3.0；开发 Agent 依 `MODULE_SCAFFOLD_GUIDE.md` 启动 M1 工程。

## CHG-20261128-05：品牌命名「喵码树 MeowTree」、新资产与可靠性加固（v0.9 → v0.10）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-05 |
| 任务 ID | CT-000-09、CT-010-08、CT-700-04 |
| 版本 | v0.9 → v0.10 |
| 变更类型 | 兼容增强 |
| 用户价值 | 确立以猫为主题的中英文品牌名「喵码树 · MeowTree」与墨猫「墨迹（Inky）」，补齐成就徽章与错误校验状态资产，并提供一键全量校验与更严格的内容图谱连通性检查 |
| 权威来源 | [09 视觉与美术设计规范](09-VISUAL-DESIGN.md)、[10 每次更新条例](10-UPDATE-POLICY.md)、[05 数据、内容与插件规范](05-DATA-CONTENT-PLUGIN.md) |

### 变更范围

- **品牌命名**：正式启用「喵码树 · MeowTree」作为应用品牌名、墨猫吉祥物命名为「墨迹（Inky）」，保留 `CodeTree` 作为内部工程代号与包名语义，同步至 `README.md`、[00 执行摘要](00-EXECUTIVE-SUMMARY.md)、[09 视觉规范](09-VISUAL-DESIGN.md)、`design/tokens.json` 与 `design/visual-language.html`。
- **新增视觉资产**：`design/previews/app-achievements-light.*`（墨迹成就与单色徽章墙，`390×844`）与 `design/illustrations/error-state-mono.svg` / `design/previews/error-state-mono.png`（校验失败单色墨猫插画，`480×320`）。
- **可靠性加固**：
  - 新增 `scripts/validate_all.py`（支持 `--fast`），一键串行运行全部校验与自测并汇总退出码。
  - `scripts/validate_content.py` 新增孤立节点连通性检测（既无边关联又不在任何学习路径的节点将报错）、示例语言/代码非空校验与 `paths.json` 负例自测。
  - `scripts/validate_design.py` 纳入成就页与错误状态单色插画检查（透明镂空 + 无渐变），并禁止 SVG 内嵌 `<image>` 外部位图。
- **打包同步**：`scripts/merge_docs.py` 与各文档同步至 v0.10（32 份源文档、49 份文本工程与设计资产、21 份 PNG 预览）。

### 非目标

- 不更改既有 `CodeTree` 工程包名、Schema `$id` 与目录结构。
- 不新增 Android 源码或发布正式版 `v1.0.0`。

### 前后差异

- v0.9：31 份源文档、46 份文本工程与设计资产、19 份 PNG；缺少错误状态单色插画、成就页预览与一键全量校验脚本。
- v0.10：32 份源文档、49 份文本工程与设计资产、21 份 PNG；确立「喵码树 · MeowTree」品牌与「墨迹」吉祥物，校验覆盖图谱连通性与一键汇总门禁。

### 影响模块

学习 / 内容 / 设计 / 协作 / 发布。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.10`，`meta` 新增 `brandName`（`喵码树 MeowTree`）与 `mascotName`（`墨迹 Inky`）。
- 新增 2 份 SVG 与 2 份 PNG 预览；既有资产保持不变。

### 兼容与迁移

- 保留 `CodeTree` 技术代号与已有文件路径，无任何破坏性迁移。

### 可访问性

- `error-state-mono.svg` 采用透明镂空与单一实色；成就页徽章卡片保持 48dp 触控与高对比度标签；真机 TalkBack 待实机阶段验证。

### 验证证据

- `python3 scripts/validate_all.py`：8/8 步全部通过（`SVG assets: 17 → 19`、`PNG previews: 21`、`Schema files: 6`、`Source docs: 32`、`Engineering appendix: 49`）。

### 未验证事项

- 新增 2 份 PNG 为本地 Pillow 派生预览；Android 真机视觉、TalkBack 与远端 GitHub Actions 尚未运行。

### 回退方式

- 回退至 v0.9 提交并删除新增的 2 份预览、`validate_all.py` 及本变更记录，运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：ARCH 评审 ADR-2026-001～007；CONTENT 依 `CONTENT_REVIEW.md` 完成 `core.seed` 人工审查；COORD 推进 M1 Android 工程初始化。

## CHG-20261128-04：动效云图、生动知识库、版本命名与更新渠道（v0.8 → v0.9）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-04 |
| 任务 ID | CT-000-08、CT-010-07、CT-700-03、CT-800-02 |
| 版本 | v0.8 → v0.9 |
| 变更类型 | 兼容增强 |
| 用户价值 | 细化云图与 UI 动效参数及墨猫微交互彩蛋，让知识库解释更生动通俗，建立按变更大小与类型区分的版本号命名规范，并补齐 App 内更新渠道与演进路线 |
| 权威来源 | [09 视觉与美术设计规范](09-VISUAL-DESIGN.md)、[10 每次更新条例](10-UPDATE-POLICY.md)、[11 行业对标与演进路线](11-ROADMAP-AND-UPDATE-CHANNEL.md) |

### 变更范围

- **动效与趣味小设计**：`design/tokens.json` 新增弹簧物理与聚焦缩放令牌；`docs/09-VISUAL-DESIGN.md` 补充动效曲线、云图聚焦降噪与墨猫微交互彩蛋；新增 `design/previews/app-motion-cloud-states.svg/.png`（`1200×760`）。
- **知识库生动化**：重写 `content/seed/core.seed/content/topics.json` 全部 10 个节点的双语摘要为生活化类比表达，同步更新 `manifest.json`（v0.2.1）SHA-256 与字节数。
- **版本号命名规范**：扩展 [10 每次更新条例](10-UPDATE-POLICY.md) 第 2 节，定义 `MAJOR.MINOR.PATCH`、预发布后缀、四条独立版本线与 Git 分支/Tag 命名规范。
- **行业对标、App 内更新渠道与规划**：新增 [11 行业对标与演进路线](11-ROADMAP-AND-UPDATE-CHANNEL.md) 与 `design/previews/app-update-channel-light.svg/.png`（`390×844`）。
- **画廊与脚本同步**：`design/visual-language.html`、`scripts/validate_design.py`、`scripts/merge_docs.py`、`README.md` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md) 统一升级至 v0.9（31 份源文档、46 份文本工程与设计资产、19 份 PNG 预览）。

### 非目标

- 不新增 Android 源码或真实后端更新服务器。
- 不改变既有主图标三版本与内容 Schema 兼容性。

### 前后差异

- v0.8：29 份源文档、44 份文本工程与设计资产、17 份 PNG；无弹簧动效令牌、无细分版本命名规范、无 App 内更新渠道预览与长期规划文档。
- v0.9：31 份源文档、46 份文本工程与设计资产、19 份 PNG；覆盖动效四态与墨猫彩蛋、生动化种子知识库、完整版本命名规范与 App 内更新渠道及演进路线。

### 影响模块

学习 / 词典 / 内容 / 设计 / 发布。

### 令牌与资产影响

- `design/tokens.json`：`meta.documentVersion` 升至 `v0.9`，`motion` 新增 `springStiffness`、`springDamping`、`nodeFocusScale` 等兼容字段。
- 新增 2 份 SVG 与 2 份 PNG 预览；既有资产保持不变。

### 兼容与迁移

- 纯兼容增强，无破坏性字段变更或旧数据迁移。

### 可访问性

- 新增动效四态图明确标注「减少动效下取消位移与缩放、保留 ≤120ms 淡入」；墨猫彩蛋仅出现在非正文区且遵循减少动效设置。

### 验证证据

- `python3 scripts/validate_design.py --self-test` 与 `python3 scripts/validate_design.py`：SVG assets: 17，PNG previews: 19，Validation: OK。
- `python3 scripts/validate_content.py --self-test` 与 `python3 scripts/validate_content.py`：Schema files: 6，Packs: 1，Validation: OK。
- `python3 scripts/validate_workflows.py --self-test` 与 `python3 scripts/validate_workflows.py`：Validation: OK。
- `python3 scripts/merge_docs.py` 与 `python3 scripts/merge_docs.py --check`：31 份源文档、46 份工程与设计文本资产、90 项 WBS 任务全部通过。

### 未验证事项

- 新增 2 份 PNG 为本地 Pillow 派生预览；Android 真机动效帧率、Play In-App Updates 联调与 TalkBack 尚未实测。

### 回退方式

- 回退至 v0.8 提交并删除本次新增的 2 份文档、2 份预览 SVG/PNG，运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：ARCH 评审 ADR-2026-001～007；CONTENT 审查 `core.seed` v0.2.1；RELEASE 在搭建工程时按第 11 章落地 `release-manifest.json` 校验。

## CHG-20261128-03：审美预览、知识库与 Agent 协作指导完善（v0.7 → v0.8）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-03 |
| 任务 ID | CT-000-07、CT-010-06、CT-700-02 |
| 版本 | v0.7 → v0.8 |
| 变更类型 | 兼容增强 |
| 用户价值 | 补齐首次引导与知识包管理视觉预览，扩展种子知识库至 10 节点并引入学习路径契约，同时补充内容审查与 PR 门禁协作模板 |
| 权威来源 | [03 AI Agent 协作规范](03-AGENT-COLLABORATION.md)、[05 数据、内容与插件规范](05-DATA-CONTENT-PLUGIN.md)、[09 视觉与美术设计规范](09-VISUAL-DESIGN.md)、[10 每次更新条例](10-UPDATE-POLICY.md) |

### 变更范围

- **审美设计**：新增 `design/previews/app-onboarding-light.*`（首次启动三段短引导）与 `design/previews/app-packs-light.*`（知识包校验、断点续传与声明式插件管理），并同步收录进 `design/visual-language.html` 画廊与 `scripts/validate_design.py` 门禁。
- **知识库**：新增 `content/schemas/learning-path.schema.json` 与 `content/seed/core.seed/content/paths.json`（2 条学习路径）；将 `core.seed` 扩充至 10 节点、13 边、11 术语、20 示例（含练习），更新 `manifest.json`（v0.2.0）真实 SHA-256 与字节数，并在 `scripts/validate_content.py` 中增加学习路径结构与节点引用校验。
- **Agent 协作指导**：新增 [内容审查清单模板](templates/CONTENT_REVIEW.md) 与 [Agent 评审门禁清单模板](templates/PR_REVIEW_CHECKLIST.md)，同步更新 `AGENTS.md`、`README.md` 与 [00 执行摘要](00-EXECUTIVE-SUMMARY.md)。
- **打包与版本同步**：`design/tokens.json`、`scripts/merge_docs.py` 与各文档版本统一升至 v0.8（29 份源文档、44 份文本工程与设计资产、17 份 PNG 预览）。

### 非目标

- 不新增 Android 源码、Gradle 工程或真实设备测试记录。
- 不改变既有主图标三版本与已定义字段的向后兼容语义。

### 前后差异

- v0.7：26 份源文档、40 份文本工程与设计资产、15 份 PNG；种子包为 6 节点/7 边/7 术语/12 示例，无学习路径 Schema 与内容/评审模板。
- v0.8：29 份源文档、44 份文本工程与设计资产、17 份 PNG；种子包扩充至 10 节点/13 边/11 术语/20 示例并新增 2 条学习路径，协作模板覆盖内容审查与 PR 门禁。

### 影响模块

学习 / 词典 / 内容 / 设计 / 协作 / 发布。

### 令牌与资产影响

- `design/tokens.json` 仅 `meta.documentVersion` 升至 `v0.8`，色板、字阶、间距、动效与云图参数不变。
- 新增 2 份界面预览 SVG 与 2 份 PNG（`390×844`），既有 13 份 SVG 与 15 份 PNG 保持原样。

### 兼容与迁移

- `LearningPath` 与 `paths.json` 为向后兼容新增契约，不影响已有 `Topic`/`Term`/`SyntaxExample` 消费端。

### 可访问性

- 首次引导与知识包管理预览均保持 48dp 触控目标、高对比度文字与不自动轮播约束；真机 TalkBack 与字体缩放待实机阶段验证。

### 验证证据

- `python3 scripts/validate_design.py --self-test` 与 `python3 scripts/validate_design.py`：SVG assets: 15，PNG previews: 17，Validation: OK。
- `python3 scripts/validate_content.py --self-test` 与 `python3 scripts/validate_content.py`：Schema files: 6，Packs: 1，Validation: OK。
- `python3 scripts/validate_workflows.py --self-test` 与 `python3 scripts/validate_workflows.py`：Validation: OK。
- `python3 scripts/merge_docs.py` 与 `python3 scripts/merge_docs.py --check`：29 份源文档、44 份工程与设计文本资产、90 项 WBS 任务全部通过。

### 未验证事项

- 新增 2 份 PNG 为本地 Pillow 派生预览；`core.seed` 仍为 `aiDraft` 且 `verificationStatus=unverified`，需经 `CONTENT` 依 `CONTENT_REVIEW.md` 完成人工审查与沙箱实测。
- 真机视觉、TalkBack、性能与 GitHub Actions 远端执行尚未运行。

### 回退方式

- 回退至 v0.7 提交并删除本次新增的 2 份预览资产、2 份协作模板、`learning-path.schema.json`、`paths.json` 及本变更记录，运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：ARCH 组织 ADR-2026-001～007 评审；CONTENT 按 `CONTENT_REVIEW.md` 审查 `core.seed`；COORD 依据 `PR_REVIEW_CHECKLIST.md` 推进 M1 工程搭建。

## CHG-20261128-02：核心界面资产补齐与视觉规范页优化（v0.6 → v0.7）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-02 |
| 任务 ID | CT-000-06、CT-700-01 |
| 版本 | v0.6 → v0.7 |
| 变更类型 | 兼容增强 |
| 用户价值 | 补齐学习节点详情、安全终端、中英词典、AI 助手与离线状态资产，并在交互式视觉规范页统一审阅全部资产 |
| 权威来源 | [09 视觉与美术设计规范](09-VISUAL-DESIGN.md)、[10 每次更新条例](10-UPDATE-POLICY.md)、[01 产品需求](01-PRD.md) |

### 变更范围

- 新增 4 组核心功能界面预览 SVG 与对应 PNG（`390×844`）：`design/previews/app-topic-detail-light.*`、`design/previews/app-terminal-dark.*`、`design/previews/app-dictionary-light.*`、`design/previews/app-ai-assistant-light.*`。
- 新增离线状态单色墨猫插画 SVG 与 PNG（`480×320`）：`design/illustrations/offline-state-mono.svg`、`design/previews/offline-state-mono.png`。
- 优化 `design/visual-language.html`：新增「核心界面与状态资产」画廊区块，纳入 v0.6 展开态云图、首页浅深色、空状态及本次新增的 5 组资产，版本标识同步为 v0.7。
- 优化 `scripts/validate_design.py`：动态输出 SVG 与 PNG 数量，新增节点详情、安全终端、词典、AI 助手与离线单色插画的结构与反例自测。
- 同步 `design/tokens.json`、`README.md`、[00 执行摘要](00-EXECUTIVE-SUMMARY.md) 与 `scripts/merge_docs.py` 版本与资产清单（26 份源文档、40 份文本工程与设计资产、15 份 PNG 预览）。

### 非目标

- 不新增 Android 源码、Gradle 工程或真实课程内容。
- 不修改既有主图标三版本与 1024/512/192/96/48 预览尺寸。
- 不改变知识包 Schema 语义与已有公开接口契约。

### 前后差异

- v0.6：25 份源文档、35 份文本工程与设计资产、10 份 PNG；规范页未展示首页与扩展预览。
- v0.7：26 份源文档（新增本记录）、40 份文本工程与设计资产、15 份 PNG；覆盖学习闭环全部核心界面的静态预览与规范页画廊。

### 影响模块

学习 / 词典 / 终端 / AI / 设计 / 发布。既有内容 Schema 与工作流门禁保持兼容。

### 令牌与资产影响

- `design/tokens.json` 仅 `meta.documentVersion` 升至 `v0.7`，色板、字阶、间距、动效与云图参数不变。
- 新增 SVG 母版 5 份与 PNG 预览 5 份；既有 8 份 SVG 与 10 份 PNG 保持原样。

### 兼容与迁移

- 属于纯兼容增强，无旧数据或 Schema 迁移。

### 可访问性

- 新增浅/深色界面沿用 `#1D1D1F`/`#F5F5F7` 高对比度与 `#0A84FF`/`#64D2FF` 焦点描边，交互按钮高度不小于 48dp。
- `offline-state-mono.svg` 使用透明镂空与单一实色，不含渐变；真机 TalkBack 与字体缩放仍待实机阶段验证。

### 验证证据

- `python3 scripts/validate_design.py --self-test` 与 `python3 scripts/validate_design.py`：Self-test OK，SVG assets: 13，PNG previews: 15，Validation: OK。
- `python3 scripts/validate_content.py --self-test` 与 `python3 scripts/validate_content.py`：Validation: OK。
- `python3 scripts/validate_workflows.py --self-test` 与 `python3 scripts/validate_workflows.py`：Validation: OK。
- `python3 scripts/merge_docs.py` 与 `python3 scripts/merge_docs.py --check`：26 份源文档、40 份工程与设计文本资产、90 项 WBS 任务全部校验通过。

### 未验证事项

- 新增 5 份 PNG 为本地 Pillow 基于同一令牌与字体渲染的派生预览，非设计工具原始导出二进制；后续可整组替换。
- 真机 TalkBack、系统字体缩放、云图交互帧率与 GitHub Actions 远端执行尚未运行。

### 回退方式

- 回退至 v0.6 提交并删除本次新增的 5 份 SVG、5 份 PNG 与本变更记录，再运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。

### 交接记录

- 剩余事项：ADR-2026-001～007 架构评审（ARCH）、`core.seed` 人工内容审查（CONTENT）、真机视觉与 TalkBack 验证（DESIGN/QA）。
- 建议下一负责人：COORD 组织 M0 ADR 评审并推进 M1 基础工程搭建。

## CHG-20261128-01：M0 资产基线补齐（v0.5 → v0.6）

| 字段 | 内容 |
| --- | --- |
| 变更编号 | CHG-20261128-01 |
| 任务 ID | CT-010-01、CT-010-04、CT-010-05、CT-000-05；ADR 对应决策索引 D-001～D-007 |
| 版本 | v0.5 → v0.6 |
| 变更类型 | 兼容增强 |
| 用户价值 | 内容契约可执行、架构决策可追踪、视觉资产可审阅，M0 规划基线具备进入实现的条件 |
| 权威来源 | 05 数据规范、ADR 模板、09 视觉规范、10 更新条例 |

### 变更范围

- 新增 `content/schemas/` 五份 JSON Schema：Topic、TopicEdge、Term、SyntaxExample、Manifest。
- 新增 `content/seed/core.seed/` 最小种子知识包：6 节点、7 边、7 术语、12 示例（含练习），清单含真实 SHA-256 与文件大小。
- 新增 `scripts/validate_content.py`：清单契约、结构、引用一致性、前置环、哈希与路径安全校验，含正反例自测；接入 ci.yml 的 verify 作业。
- 新增 `docs/adr/` 七份 ADR（Proposed）：SDK 矩阵、图谱渲染、受控运行时、AI 模式、插件签名、Room 迁移、Termux 路线。
- 新增视觉资产：展开态云图 SVG、浅色/深色首页预览 SVG、品牌空状态 SVG，及对应 PNG 派生预览；新增 icon-512、icon-96 两档图标预览。
- 版本同步：README、执行摘要、设计令牌 documentVersion、规范页版本标识统一为 v0.6；执行摘要决策索引更新为「Proposed 已起草，待评审」。
- merge_docs.py：附录与压缩包清单纳入新资产，头部计数改为按清单动态生成；validate_design.py：新增资产门禁与 v0.6 版本校验。

### 非目标

- 不新增 Android 源码、Gradle 工程与真实课程内容审查结论。
- 不改变 P0 需求范围、WBS 任务编号与既有公开契约语义。
- 不开放可执行插件、运行时或完整 Linux 能力。

### 前后差异

- v0.5：17 份源文档、19 份文本工程与设计资产、4 份 PNG；无 Schema、无种子内容、无 ADR。
- v0.6：25 份源文档（新增 7 ADR + 本记录）、35 份文本工程与设计资产、10 份 PNG；内容契约与种子包可脚本验证。

### 影响模块

学习 / 词典 / 内容 / 设计 / 发布。终端、AI、插件的公开契约不变。

### 令牌与资产影响

- `design/tokens.json` 仅 meta.documentVersion 升至 v0.6，色值、字阶、间距、动效与云图参数不变。
- 新增派生资产：knowledge-cloud-expanded、app-home-light、app-home-dark、empty-state-mono 的 SVG 与 PNG；icon-512.png、icon-96.png。
- 既有图标三版本与 1024/192/48 预览不变。

### 兼容与迁移

- Schema 为新增契约，无旧数据迁移。
- Topic.exerciseIds 与 SyntaxExample.purpose 为可选扩展字段，旧消费端按 Schema 规则忽略，不改变原字段语义。
- 种子包 reviewStatus 全部为 aiDraft：进入正式内置知识库前必须完成人工审查与示例执行验证。

### 可访问性

- 新增预览资产使用令牌色板，正文对比度沿用 4.5:1 规则；首页预览标注 48dp 触控与五入口语义。
- 真机 TalkBack、字体缩放与帧率验证未执行，保持未验证标记。

### 验证证据

- `python3 scripts/validate_content.py --self-test` 与全量扫描：Self-test OK，Validation OK（1 包、5 Schema）。
- `python3 scripts/merge_docs.py` 重生成合集与压缩包；`--check` 通过（25 章、34 附录、90 任务）。
- `python3 scripts/validate_workflows.py`、`python3 scripts/validate_design.py` 及各自 `--self-test` 通过。
- 环境：Linux x64，Python 3.13，PyYAML 6.0.4（仓库 CI 锁定 6.0.3，关键行为一致）。

### 未验证事项

- 七份 ADR 均为 Proposed 草稿，未经架构评审，不构成正式选型。
- 种子内容为 AI 草稿，示例预期输出未执行验证（verificationStatus=unverified）。
- 新增 PNG 为本地 cairosvg 渲染的派生版，非原始设计二进制；原始预览可整组替换。
- GitHub Actions 未在真实仓库运行；真机视觉、TalkBack、性能与真实 AI 联调未执行。

### 回退方式

- git revert 本次提交后运行 `python3 scripts/merge_docs.py` 重生成合集与压缩包。
- 视觉资产按整组恢复 v0.5 版本；令牌 documentVersion 与文档版本同步回退。
- 新增 Schema 与种子包为独立目录，删除不影响既有功能契约。

### 交接记录

- 剩余事项：ADR 评审（ARCH）、种子内容人工审查（CONTENT）、原始 PNG 替换（DESIGN）、CI 真实运行记录（RELEASE）。
- 风险：ADR 未评审前对应实现任务维持 Backlog；aiDraft 内容不得作为已审内容分发。
- 建议下一负责人：COORD 组织 ADR 评审与内容审查排期。
