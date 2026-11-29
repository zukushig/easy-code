#!/usr/bin/env python3
"""统计并检查全库知识包的节点、边类型分布、术语与双语完整度健康报告。"""

from __future__ import annotations

import json
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main() -> int:
    packs = []
    for parent in (ROOT / "content/seed", ROOT / "content/packs"):
        if parent.is_dir():
            packs.extend(sorted(p for p in parent.iterdir() if (p / "manifest.json").is_file()))

    total_topics = 0
    total_examples = 0
    edge_dist: Counter[str] = Counter()
    lang_dist: Counter[str] = Counter()

    print(f"{'Pack ID':<22} {'Topics':>6} {'Edges':>6} {'Terms':>6} {'Examples':>8} {'Paths':>6}")
    print("-" * 60)
    for pack_dir in packs:
        cdir = pack_dir / "content"
        topics = json.loads((cdir / "topics.json").read_text())
        edges = json.loads((cdir / "edges.json").read_text())
        terms = json.loads((cdir / "terms.json").read_text())
        examples = json.loads((cdir / "examples.json").read_text())
        paths = json.loads((cdir / "paths.json").read_text()) if (cdir / "paths.json").is_file() else []
        total_topics += len(topics)
        total_examples += len(examples)
        for e in edges:
            edge_dist[e["type"]] += 1
        for ex in examples:
            lang_dist[ex["language"]] += 1
        print(f"{pack_dir.name:<22} {len(topics):>6} {len(edges):>6} {len(terms):>6} {len(examples):>8} {len(paths):>6}")

    print("-" * 60)
    print(f"Total Packs: {len(packs)}, Topics: {total_topics}, Examples: {total_examples}")
    print("Edge types:", dict(edge_dist))
    print("Example languages:", dict(lang_dist))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
