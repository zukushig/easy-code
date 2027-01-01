#!/usr/bin/env python3
"""Validate all compiled CodeTree v2 packs (manifest SHA-256, schema, prereq DAG)."""
import hashlib
import json
import sys
from pathlib import Path


def check_dag(edges):
    graph = {}
    for e in edges:
        graph.setdefault(e["source"], []).append(e["target"])
    visiting, visited = set(), set()

    def dfs(node):
        if node in visiting:
            raise ValueError(f"Cycle detected in prereq DAG at {node}")
        if node in visited:
            return
        visiting.add(node)
        for nxt in graph.get(node, []):
            dfs(nxt)
        visiting.remove(node)
        visited.add(node)

    for n in list(graph.keys()):
        dfs(n)


def main():
    compiled_root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("compiled")
    pack_dirs = sorted(d for d in compiled_root.iterdir() if d.is_dir() and (d / "manifest.json").exists())
    seen_ids = set()
    total_lessons = 0

    for pd in pack_dirs:
        manifest = json.loads((pd / "manifest.json").read_text(encoding="utf-8"))
        pid = manifest["packId"]
        if pid in seen_ids:
            raise ValueError(f"Duplicate packId: {pid}")
        seen_ids.add(pid)
        if manifest.get("schemaVersion") != 2:
            raise ValueError(f"{pid}: expected schemaVersion 2")

        for fobj in manifest["files"]:
            fp = pd / fobj["path"]
            raw = fp.read_bytes()
            if len(raw) != fobj["sizeBytes"]:
                raise ValueError(f"{pid}/{fobj['path']}: sizeBytes mismatch")
            if hashlib.sha256(raw).hexdigest() != fobj["sha256"]:
                raise ValueError(f"{pid}/{fobj['path']}: sha256 mismatch")

        lessons = json.loads((pd / "content/lessons.json").read_text(encoding="utf-8"))
        edges = json.loads((pd / "content/edges.json").read_text(encoding="utf-8"))
        check_dag(edges)

        for l in lessons:
            opts = l["predict"]["options"]
            if len(opts) < 2 or not any(o["isCorrect"] for o in opts):
                raise ValueError(f"{pid}/{l['id']}: invalid predict options")
            drill = l["drill"]
            if not drill.get("language") or drill.get("validationMode") not in ("exact", "contains", "regex"):
                raise ValueError(f"{pid}/{l['id']}: invalid drill metadata")
            if not drill.get("expectedOutput", "").strip() or not drill.get("hints"):
                raise ValueError(f"{pid}/{l['id']}: missing drill expectedOutput/hints")
            total_lessons += 1

    print(f"VALIDATED OK: {len(pack_dirs)} packs, {total_lessons} lessons (SHA-256 + DAG + schema)")


if __name__ == "__main__":
    main()
