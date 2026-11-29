# 知识库实时更新（Live Sync）落地规格

> 本规格供 `DATA`、`PLUGIN` 与 `feature:packs` 开发 Agent 直接实现知识库实时增量更新，对应 `content/schemas/live-sync-feed.schema.json` 与 `scripts/build_live_feed.py`。

## 1. 服务端 / 静态托管产物

每次知识包发布或修订时，CI 调用以下脚本生成 `live-feed.json` 并随知识包文件一起托管到静态 CDN / GitHub Pages：

```bash
python3 scripts/build_live_feed.py --pack content/seed/core.seed --channel stable
```

## 2. 客户端实时同步状态机

1. **轻量轮询（WorkManager + ETag）**：按 `pollIntervalSeconds`（最小 300s，默认 3600s）携带 `If-None-Match: <etag>` 请求 `live-feed.json`；命中 `304 Not Modified` 直接结束，零流量消耗。
2. **文件级差分比对**：逐一比对 `live-feed.json` 的 `files[].sha256` 与本地已安装清单，仅下载摘要变化的文件到临时沙箱目录。
3. **完整性与版本校验**：校验 `minAppVersion`、SHA-256 及 `validate_content` 语义规则（无孤立节点、无前置环、双向引用一致）。
4. **Room 事务原子切换与回滚**：在单一数据库事务内写入新版本并保留上一快照指针；若任意校验失败则立即丢弃临时文件并维持原版本。
