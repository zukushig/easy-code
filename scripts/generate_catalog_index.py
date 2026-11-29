#!/usr/bin/env python3
"""扫描全部知识包并生成统一的 content/catalog-index.json 总目录，支持 --check 防漂移校验。"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "content/catalog-index.json"


def build_catalog() -> dict:
    packs = []
    for parent in (ROOT / "content/seed", ROOT / "content/packs"):
        if not parent.is_dir():
            continue
        for pack_dir in sorted(p for p in parent.iterdir() if (p / "manifest.json").is_file()):
            manifest = json.loads((pack_dir / "manifest.json").read_text())
            feed_path = pack_dir / "live-feed.json"
            feed = json.loads(feed_path.read_text()) if feed_path.is_file() else {}
            cdir = pack_dir / "content"
            topics = json.loads((cdir / "topics.json").read_text())
            edges = json.loads((cdir / "edges.json").read_text())
            terms = json.loads((cdir / "terms.json").read_text())
            examples = json.loads((cdir / "examples.json").read_text())
            paths = json.loads((cdir / "paths.json").read_text()) if (cdir / "paths.json").is_file() else []

            packs.append({
                "packId": manifest["packId"],
                "version": manifest["version"],
                "title": manifest["title"],
                "etag": feed.get("etag", ""),
                "counts": {
                    "topics": len(topics),
                    "edges": len(edges),
                    "terms": len(terms),
                    "examples": len(examples),
                    "paths": len(paths),
                },
                "paths": [{"id": lp["id"], "title": lp["title"], "estimatedMinutes": lp.get("estimatedMinutes", 0)} for lp in paths],
            })

    totals = {
        "packs": len(packs),
        "topics": sum(p["counts"]["topics"] for p in packs),
        "edges": sum(p["counts"]["edges"] for p in packs),
        "terms": sum(p["counts"]["terms"] for p in packs),
        "examples": sum(p["counts"]["examples"] for p in packs),
        "paths": sum(p["counts"]["paths"] for p in packs),
    }
    return {"catalogVersion": 1, "totals": totals, "packs": packs}


def main() -> int:
    parser = argparse.ArgumentParser(description="生成或校验知识库总目录 catalog-index.json")
    parser.add_argument("--check", action="store_true", help="只校验 catalog-index.json 是否最新")
    args = parser.parse_args()

    rendered = json.dumps(build_catalog(), ensure_ascii=False, indent=2) + "\n"
    if args.check:
        if not OUT.is_file() or OUT.read_text() != rendered:
            print(f"Catalog index FAILED: {OUT} 与当前知识包不一致")
            return 1
        print(f"Catalog index OK: {OUT}")
        return 0
    OUT.write_text(rendered)
    print(f"Generated: {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
