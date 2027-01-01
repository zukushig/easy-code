#!/usr/bin/env python3
"""Scaffold v2 knowledge pack skeletons from catalog-index.json.

Usage:
  python3 scripts/scaffold_v2_packs.py --status
  python3 scripts/scaffold_v2_packs.py --domain distributed --limit 5
  python3 scripts/scaffold_v2_packs.py --ids distributed.crdt-gossip,architecture.caching-patterns
  python3 scripts/scaffold_v2_packs.py --ids foo.bar --dry-run
"""
from __future__ import annotations

import argparse
import json
import pathlib
from collections import Counter

DEFAULT_CATALOG = (
    pathlib.Path(__file__).resolve().parents[2]
    / "inspect_v2349/flutter_app/assets/data/catalog-index.json"
)
DEFAULT_SRC_ROOT = pathlib.Path("content-src/packs")
DEFAULT_COMPILED_ROOT = pathlib.Path("compiled")


def load_catalog(path: pathlib.Path) -> list[dict]:
    data = json.loads(path.read_text(encoding="utf-8"))
    return data.get("packs", [])


def migrated_ids(src_root: pathlib.Path, compiled_root: pathlib.Path) -> set[str]:
    ids: set[str] = set()
    if src_root.exists():
        ids.update(p.name for p in src_root.iterdir() if p.is_dir())
    if compiled_root.exists():
        ids.update(p.name for p in compiled_root.iterdir() if p.is_dir())
    return ids


def print_status(packs: list[dict], done: set[str]) -> None:
    total_by_dom = Counter()
    done_by_dom = Counter()
    for p in packs:
        pid = p["packId"]
        dom = pid.split(".", 1)[0]
        total_by_dom[dom] += 1
        if pid in done:
            done_by_dom[dom] += 1

    print(f"Catalog total: {len(packs)} | Migrated: {len(done)} | Remaining: {len(packs) - len([p for p in packs if p['packId'] in done])}")
    print(f"{'Domain':<16} {'Done':>6} {'Total':>6} {'Remain':>7}")
    for dom in sorted(total_by_dom, key=lambda d: -(total_by_dom[d] - done_by_dom[d])):
        tot = total_by_dom[dom]
        dn = done_by_dom[dom]
        print(f"{dom:<16} {dn:>6} {tot:>6} {tot - dn:>7}")


def scaffold_pack(meta: dict, src_root: pathlib.Path, dry_run: bool = False) -> None:
    pid = meta["packId"]
    title_obj = meta.get("title", {})
    zh = title_obj.get("zh-CN") or pid
    en = title_obj.get("en") or pid
    safe_path = pid.replace(".", "-")
    pdir = src_root / pid
    ldir = pdir / "lessons"

    pack_yaml = f"""packId: {pid}
version: 2.0.0
title:
  zh-CN: "{zh}"
  en: "{en}"
defaultLocale: zh-CN
path:
  id: path.{safe_path}-v2
  title: "{zh}"
  estimatedMinutes: 9
"""

    lessons = [
        ("01-core-model.md", f"{pid}.core-model", f"{zh}：核心心智模型", "beginner", "[]"),
        ("02-mechanism.md", f"{pid}.mechanism", f"{zh}：关键机制与实现", "intermediate", f"[{pid}.core-model]"),
        ("03-tradeoffs.md", f"{pid}.tradeoffs", f"{zh}：工程权衡与避坑", "intermediate", f"[{pid}.mechanism]"),
    ]

    if dry_run:
        print(f"[DRY-RUN] would create {pdir} ({zh})")
        return

    ldir.mkdir(parents=True, exist_ok=True)
    (pdir / "pack.yaml").write_text(pack_yaml, encoding="utf-8")

    for fname, lid, ltitle, diff, prereq in lessons:
        md = f"""---
id: {lid}
title: "{ltitle}"
difficulty: {diff}
prereq: {prereq}
terms:
  - TODO术语1
  - TODO术语2
---

## hook
TODO：用 1-2 句话交代「{ltitle}」解决的实际问题与核心直觉。

## predict
```python
value = 1 + 1
print(value)
```
- [x] 2 | TODO：替换为本题正确输出的解析说明。
- [ ] 3 | TODO：替换为常见误解选项与原因。

## pitfall
TODO：指出工程落地中最容易踩的 1 个坑与规避方法。

## drill
TODO：编写可独立运行验证的最小练习题。
```python
ans = 0
print(ans)
```
```python
ans = 2
print(ans)
```
Expected: 2
Validation: exact
Hint: TODO：给出渐进提示。

## review
Q: TODO：写 1 个检验理解的复习问题？
A: TODO：给出精炼答案。
"""
        (ldir / fname).write_text(md, encoding="utf-8")

    print(f"SCAFFOLDED {pdir} (3 lessons)")


def main() -> None:
    parser = argparse.ArgumentParser(description="Scaffold CodeTree v2 packs from catalog-index.json")
    parser.add_argument("--catalog", type=pathlib.Path, default=DEFAULT_CATALOG)
    parser.add_argument("--src-root", type=pathlib.Path, default=DEFAULT_SRC_ROOT)
    parser.add_argument("--compiled-root", type=pathlib.Path, default=DEFAULT_COMPILED_ROOT)
    parser.add_argument("--status", action="store_true", help="Print migration status by domain")
    parser.add_argument("--domain", type=str, help="Filter remaining packs by domain prefix (e.g. distributed)")
    parser.add_argument("--ids", type=str, help="Comma-separated exact pack IDs to scaffold")
    parser.add_argument("--limit", type=int, default=15, help="Max packs to scaffold when using --domain")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    packs = load_catalog(args.catalog)
    done = migrated_ids(args.src_root, args.compiled_root)

    if args.status or (not args.domain and not args.ids):
        print_status(packs, done)
        return

    by_id = {p["packId"]: p for p in packs}
    selected: list[dict] = []

    if args.ids:
        for raw in args.ids.split(","):
            pid = raw.strip()
            if not pid:
                continue
            if pid not in by_id:
                raise SystemExit(f"ERROR: packId not found in catalog-index.json: {pid}")
            if pid in done:
                print(f"SKIP already migrated: {pid}")
                continue
            selected.append(by_id[pid])
    elif args.domain:
        prefix = args.domain.rstrip(".") + "."
        for p in sorted(packs, key=lambda x: x["packId"]):
            pid = p["packId"]
            if pid.startswith(prefix) and pid not in done:
                selected.append(p)
                if len(selected) >= args.limit:
                    break

    if not selected:
        print("No matching unmigrated packs found.")
        return

    for meta in selected:
        scaffold_pack(meta, args.src_root, dry_run=args.dry_run)


if __name__ == "__main__":
    main()
