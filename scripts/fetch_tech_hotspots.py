#!/usr/bin/env python3
"""自动抓取或离线构建科技热点时事资讯流，并与 CodeTree 知识包目录自动关联。"""

from __future__ import annotations

import argparse
import hashlib
import json
import urllib.request
import xml.etree.ElementTree as ET
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG_PATH = ROOT / "content/catalog-index.json"
DEFAULT_OUT = ROOT / "content/tech-hotspots-feed.json"

RSS_SOURCES = [
    ("Android Developers Blog", "https://android-developers.googleblog.com/feeds/posts/default?alt=rss", "android"),
    ("Kotlin Blog", "https://blog.jetbrains.com/kotlin/feed/", "devtools"),
    ("SQLite News", "https://www.sqlite.org/news.html", "databases"),
]

OFFLINE_SEED_ITEMS = [
    {
        "id": "hotspot-android-16kb-page-size",
        "title": "Android 15+ 16KB 内存页对齐与 Google Play 合规要求",
        "source": "Android Developers Blog",
        "category": "systems",
        "publishedAt": "2026-12-12T08:00:00Z",
        "url": "https://developer.android.com/guide/practices/page-sizes",
        "summary": "面向 ARM64 设备推广 16KB 内存页以提升冷启动与系统吞吐，原生 .so 需启用 16KB ELF 对齐并关闭 legacy jniLibs 打包。",
        "tags": ["android", "16kb", "ndk", "elf", "aab"],
    },
    {
        "id": "hotspot-kotlin-compose-strong-skipping",
        "title": "Kotlin 2.x Compose Compiler Strong Skipping 与稳定性优化实践",
        "source": "Kotlin Blog",
        "category": "devtools",
        "publishedAt": "2026-12-11T10:30:00Z",
        "url": "https://developer.android.com/develop/ui/compose/performance/stability/strongskipping",
        "summary": "强跳过模式通过实例引用比较减少无效重组并自动记忆化 Lambda，显著提升复杂列表与知识图谱帧率。",
        "tags": ["compose", "kotlin", "compiler", "strong-skipping", "macrobenchmark"],
    },
    {
        "id": "hotspot-sqlite-jsonb-fts5-mobile",
        "title": "SQLite JSONB 二进制格式与 FTS5 端侧混合检索演进",
        "source": "SQLite Release Notes",
        "category": "databases",
        "publishedAt": "2026-12-10T14:00:00Z",
        "url": "https://www.sqlite.org/jsonb.html",
        "summary": "端侧嵌入式数据库通过 JSONB 跳过重复解析，结合 FTS5 BM25 与 R*Tree 实现毫秒级离线检索。",
        "tags": ["sqlite", "fts5", "jsonb", "wal", "r-tree"],
    },
    {
        "id": "hotspot-on-device-rag-onnx-npu",
        "title": "端侧 NPU 混合 RAG：ONNX Runtime EP 与 Int8 量化推理",
        "source": "Edge AI Weekly",
        "category": "ai",
        "publishedAt": "2026-12-09T09:15:00Z",
        "url": "https://onnxruntime.ai/docs/execution-providers/",
        "summary": "移动端大模型结合 QNN/NNAPI 执行提供器、Int8 向量量化与 RRF 重排，实现断网可用的个人知识问答。",
        "tags": ["onnx", "rag", "npu", "quantization", "whisper"],
    },
    {
        "id": "hotspot-play-integrity-strongbox",
        "title": "Play Integrity Standard 模式与 StrongBox 硬件密钥证明",
        "source": "Android Security Bulletin",
        "category": "security",
        "publishedAt": "2026-12-08T16:45:00Z",
        "url": "https://developer.android.com/google/play/integrity/overview",
        "summary": "通过预热 StandardIntegrityTokenProvider 与 StrongBox RootOfTrust 校验，有效防范重打包与运行时 Hook。",
        "tags": ["play-integrity", "strongbox", "frida", "security", "attestation"],
    },
    {
        "id": "hotspot-dynamic-graph-algorithms",
        "title": "大规模知识图谱中的动态连通性与离线区间查询算法",
        "source": "Algorithms Digest",
        "category": "algorithms",
        "publishedAt": "2026-12-07T11:20:00Z",
        "url": "https://cp-algorithms.com/",
        "summary": "Link-Cut Tree、无旋 Treap 与莫队分块算法在动态依赖图维护与离线学习行为统计中的工程应用。",
        "tags": ["link-cut-tree", "treap", "mo-algorithm", "simhash", "graph"],
    },
]


def load_catalog_packs() -> list[dict]:
    if not CATALOG_PATH.is_file():
        return []
    data = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
    return data.get("packs", [])


def match_packs_for_item(item: dict, packs: list[dict], limit: int = 3) -> list[str]:
    text_blob = " ".join([
        item.get("title", ""),
        item.get("summary", ""),
        " ".join(item.get("tags", [])),
    ]).lower()
    scored: list[tuple[int, str]] = []
    for p in packs:
        pid = p.get("packId", "")
        if not pid:
            continue
        score = 0
        for token in pid.replace(".", " ").replace("-", " ").split():
            if len(token) >= 3 and token in text_blob:
                score += 2
        title_en = p.get("title", {}).get("en", "").lower()
        for tag in item.get("tags", []):
            if tag.lower() in pid or tag.lower() in title_en:
                score += 3
        if score > 0:
            scored.append((score, pid))
    scored.sort(key=lambda x: (-x[0], x[1]))
    return [pid for _, pid in scored[:limit]]


def fetch_live_rss(limit_per_source: int = 3) -> list[dict]:
    collected: list[dict] = []
    for source_name, url, category in RSS_SOURCES:
        if not url.endswith(("rss", "feed/")):
            continue
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "CodeTree-HotspotFetcher/2.2"})
            with urllib.request.urlopen(req, timeout=5) as resp:
                xml_bytes = resp.read()
            root = ET.fromstring(xml_bytes)
            items = root.findall(".//item")[:limit_per_source]
            for idx, node in enumerate(items):
                title = (node.findtext("title") or "").strip()
                link = (node.findtext("link") or "").strip()
                pub = (node.findtext("pubDate") or "").strip()
                desc = (node.findtext("description") or "").strip()[:180]
                if not title or not link:
                    continue
                hid = "live-" + hashlib.sha256(link.encode("utf-8")).hexdigest()[:12]
                collected.append({
                    "id": hid,
                    "title": title,
                    "source": source_name,
                    "category": category,
                    "publishedAt": pub or datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
                    "url": link,
                    "summary": desc,
                    "tags": [category, source_name.split()[0].lower()],
                })
        except Exception:
            continue
    return collected


def build_feed(live: bool = False) -> dict:
    packs = load_catalog_packs()
    items = fetch_live_rss() if live else []
    mode = "live-rss" if items else "offline-curated"
    if not items:
        items = [dict(x) for x in OFFLINE_SEED_ITEMS]
    for item in items:
        item["matchedPackIds"] = match_packs_for_item(item, packs)
    payload_bytes = json.dumps(items, ensure_ascii=False, sort_keys=True).encode("utf-8")
    etag = hashlib.sha256(payload_bytes).hexdigest()[:16]
    return {
        "feedVersion": 1,
        "mode": mode,
        "etag": etag,
        "pollIntervalSeconds": 3600,
        "itemCount": len(items),
        "items": items,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="抓取并生成 CodeTree 科技热点时事流")
    parser.add_argument("--live", action="store_true", help="尝试联网抓取 RSS 源，离线或超时自动回退内置精选")
    parser.add_argument("--out", default=str(DEFAULT_OUT), help="输出 JSON 路径")
    args = parser.parse_args()

    feed = build_feed(live=args.live)
    out_path = Path(args.out)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(feed, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Generated tech hotspots feed: {out_path} (mode={feed['mode']}, items={feed['itemCount']}, etag={feed['etag']})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
