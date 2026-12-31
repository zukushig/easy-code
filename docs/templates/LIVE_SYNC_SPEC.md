# 知识库实时更新（Live Sync）落地规格

> 本规格供 `DATA`、`PLUGIN` 与 `feature:packs` 开发 Agent 直接实现知识库实时增量更新，默认上游知识库仓库为 **`https://github.com/zukushig/easy-code`**，对应 `content/schemas/live-sync-feed.schema.json`、`scripts/build_live_feed.py`、`HttpLiveFeedTransport.kt` 与 `PackMirrorFailoverSelector.kt`。

## 1. GitHub 上游源与回退链路

- **主源（Raw 单文件增量）**：`https://raw.githubusercontent.com/zukushig/easy-code/main`
- **发布资产源（Latest Release）**：`https://github.com/zukushig/easy-code/releases/latest/download`
- **整库归档源（Archive Fallback）**：`https://github.com/zukushig/easy-code/archive/refs/heads/main.zip`
- **目录索引**：`https://raw.githubusercontent.com/zukushig/easy-code/main/content/catalog-index.json`
- **科技热点订阅流**：`https://raw.githubusercontent.com/zukushig/easy-code/main/content/tech-hotspots-feed.json`

每次知识包发布或修订时，CI 调用以下脚本生成 `live-feed.json`（默认注入 `sourceRepo`、`rawBaseUrl`、`archiveUrl` 与逐文件 `rawUrl`）：

```bash
python3 scripts/build_live_feed.py --pack content/seed/core.seed --channel stable
```

## 2. 客户端实时同步状态机

1. **轻量轮询（WorkManager + ETag 归一化）**：按 `pollIntervalSeconds`（最小 `300s`，默认 `3600s`）携带归一化后的 `If-None-Match: "<etag>"` 与 `User-Agent: InkWeave-CodeTree-Android` 请求 `live-feed.json` 或 `tech-hotspots-feed.json`；命中 `304 Not Modified` 直接结束，零流量消耗。
2. **文件级差分与路径安全校验**：逐一比对 `live-feed.json` 的 `files[].sha256` 与本地已安装清单，拒绝含 `..` 的相对路径，仅通过 HTTPS 下载摘要变化的文件到临时沙箱目录。
3. **完整性与版本校验**：校验 `minAppVersion`、SHA-256 及 `validate_content` 语义规则（无孤立节点、无前置环、双向引用一致）。
4. **Room 事务原子切换与离线兜底**：在单一数据库事务内写入新版本并保留上一快照指针；若网络异常或校验失败，立即丢弃临时文件并回退至本地离线快照。
