#!/usr/bin/env python3
"""构建内嵌数据快照，使重设计后的前端在 file:// 下也能直接打开。

输出 design/data/snapshot.js：
  window.__INKWEAVE_SNAPSHOT__ = { catalog, packs, generatedAt }
catalog 为全量 350 套知识包的精简索引；packs 为精选知识包的完整内容。
"""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "design" / "data" / "snapshot.js"

# 精选知识包：覆盖仪表盘列出的 20 套，跨语言、跨难度
CURATED = [
    "core.seed",
    "kotlin.basics",
    "js.web-basics",
    "git.algorithms",
    "sql.databases",
    "rust.ownership",
    "linux.shell-basics",
    "http.networking",
    "docker.containers",
    "security.appsec",
    "android.compose",
    "python.stdlib",
    "ts.types",
    "testing.qa",
    "android.architecture",
    "data.structures",
    "regex.text",
    "concurrency.async",
    "system.design",
    "clean.code",
]


def pack_dir(pack_id: str) -> Path:
    if pack_id == "core.seed":
        return ROOT / "content" / "seed" / "core.seed"
    return ROOT / "content" / "packs" / pack_id


def load(pack_id: str, name: str):
    p = pack_dir(pack_id) / "content" / f"{name}.json"
    if not p.exists():
        return []
    return json.loads(p.read_text(encoding="utf-8"))


def slim_topic(t: dict) -> dict:
    return {
        "id": t["id"],
        "domain": t.get("domain", ""),
        "difficulty": t.get("difficulty", "beginner"),
        "title": {"zh-CN": t["title"]["zh-CN"], "en": t["title"].get("en", "")},
        "summary": {"zh-CN": t["summary"]["zh-CN"], "en": t["summary"].get("en", "")},
        "objectives": [o["zh-CN"] for o in t.get("objectives", [])],
        "termIds": t.get("termIds", []),
        "exampleIds": t.get("exampleIds", []),
        "exerciseIds": t.get("exerciseIds", []),
        "estimatedMinutes": t.get("estimatedMinutes", 10),
    }


def slim_example(e: dict) -> dict:
    return {
        "id": e["id"],
        "topicId": e.get("topicId", ""),
        "language": e.get("language", "python"),
        "purpose": e.get("purpose", "demo"),
        "title": {"zh-CN": e["title"]["zh-CN"], "en": e["title"].get("en", "")},
        "explanation": {"zh-CN": e["explanation"]["zh-CN"], "en": e["explanation"].get("en", "")},
        "code": e.get("code", ""),
        "expectedOutput": e.get("expectedOutput", ""),
        "annotations": [
            {"start": a.get("start", 0), "end": a.get("end", 0), "zh": a.get("zh", "")}
            for a in e.get("annotations", [])
        ],
    }


def slim_term(t: dict) -> dict:
    return {
        "id": t["id"],
        "termType": t.get("termType", "concept"),
        "displayName": t.get("displayName", ""),
        "aliases": [a.get("text", "") for a in t.get("aliases", [])],
        "definition": {
            "zh-CN": t.get("localizedDefinitions", {}).get("zh-CN", ""),
            "en": t.get("localizedDefinitions", {}).get("en", ""),
        },
        "topicIds": t.get("topicIds", []),
    }


def slim_path(p: dict) -> dict:
    return {
        "id": p["id"],
        "difficulty": p.get("difficulty", "beginner"),
        "title": {"zh-CN": p["title"]["zh-CN"], "en": p["title"].get("en", "")},
        "summary": {"zh-CN": p["summary"]["zh-CN"], "en": p["summary"].get("en", "")},
        "topicIds": p.get("topicIds", []),
        "estimatedMinutes": p.get("estimatedMinutes", 0),
    }


def main() -> int:
    index = json.loads((ROOT / "content" / "catalog-index.json").read_text(encoding="utf-8"))

    catalog = {
        "catalogVersion": index.get("catalogVersion", 1),
        "totals": index.get("totals", {}),
        "packs": [
            {
                "packId": p["packId"],
                "version": p.get("version", ""),
                "etag": p.get("etag", ""),
                "title": {"zh-CN": p["title"]["zh-CN"], "en": p["title"].get("en", "")},
                "counts": p.get("counts", {}),
                "paths": [
                    {
                        "id": q["id"],
                        "title": {"zh-CN": q["title"]["zh-CN"], "en": q["title"].get("en", "")},
                        "estimatedMinutes": q.get("estimatedMinutes", 0),
                    }
                    for q in p.get("paths", [])
                ],
            }
            for p in index["packs"]
        ],
    }

    packs = {}
    for pid in CURATED:
        d = pack_dir(pid)
        if not d.exists():
            print(f"  ! 跳过缺失知识包 {pid}")
            continue
        feed_path = d / "live-feed.json"
        feed = json.loads(feed_path.read_text(encoding="utf-8")) if feed_path.exists() else {}
        manifest_path = d / "manifest.json"
        manifest = json.loads(manifest_path.read_text(encoding="utf-8")) if manifest_path.exists() else {}
        packs[pid] = {
            "packId": pid,
            "version": manifest.get("version", ""),
            "topics": [slim_topic(t) for t in load(pid, "topics")],
            "edges": [
                {"type": e["type"], "source": e["source"], "target": e["target"]}
                for e in load(pid, "edges")
            ],
            "examples": [slim_example(e) for e in load(pid, "examples")],
            "terms": [slim_term(t) for t in load(pid, "terms")],
            "paths": [slim_path(p) for p in load(pid, "paths")],
            "feed": {
                "latestVersion": feed.get("latestVersion", ""),
                "publishedAt": feed.get("publishedAt", ""),
                "etag": feed.get("etag", ""),
                "channel": feed.get("channel", "stable"),
                "fileCount": len(feed.get("files", [])),
                "totalBytes": sum(f.get("sizeBytes", 0) for f in feed.get("files", [])),
            },
        }

    payload = {
        "generatedAt": index.get("generatedAt", ""),
        "curated": [p for p in CURATED if p in packs],
        "catalog": catalog,
        "packs": packs,
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(
        "/* 自动生成：scripts/build_design_snapshot.py — 请勿手改 */\n"
        "window.__INKWEAVE_SNAPSHOT__ = "
        + json.dumps(payload, ensure_ascii=False, separators=(",", ":"))
        + ";\n",
        encoding="utf-8",
    )
    size = OUT.stat().st_size
    print(f"写入 {OUT.relative_to(ROOT)}  {size/1024:.0f} KB")
    print(f"  目录索引 {len(catalog['packs'])} 套 · 内嵌完整内容 {len(packs)} 套")
    for pid, p in packs.items():
        print(f"  - {pid}: {len(p['topics'])} 节点 / {len(p['edges'])} 边 / "
              f"{len(p['terms'])} 术语 / {len(p['examples'])} 示例 / {len(p['paths'])} 路径")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
