#!/usr/bin/env python3
"""在受限子进程中本地验证知识包 Python 示例的实际输出是否与 expectedOutput 一致。"""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def verify_pack(pack_dir: Path) -> tuple[int, int, list[str]]:
    ex_file = pack_dir / "content/examples.json"
    if not ex_file.is_file():
        return 0, 0, []
    examples = json.loads(ex_file.read_text())
    passed = 0
    total = 0
    errors: list[str] = []
    for ex in examples:
        if ex.get("language") != "python":
            continue
        total += 1
        eid = ex.get("id", "<unknown>")
        expected = str(ex.get("expectedOutput", "")).strip()
        try:
            proc = subprocess.run(
                [sys.executable, "-I", "-c", ex["code"]],
                capture_output=True,
                text=True,
                timeout=2,
                cwd=ROOT,
            )
            actual = proc.stdout.strip()
            if proc.returncode != 0:
                errors.append(f"{eid}: 执行失败 (exit {proc.returncode}): {proc.stderr.strip()}")
            elif actual != expected:
                errors.append(f"{eid}: 输出不匹配，期望 {expected!r}，实际 {actual!r}")
            else:
                passed += 1
        except subprocess.TimeoutExpired:
            errors.append(f"{eid}: 执行超时 (>2s)")
    return passed, total, errors


def main() -> int:
    parser = argparse.ArgumentParser(description="沙箱验证知识包 Python 示例输出")
    parser.add_argument("--pack", default="", help="指定单个知识包目录；留空则扫描全部知识包")
    args = parser.parse_args()
    if args.pack:
        packs = [(ROOT / args.pack).resolve()]
    else:
        packs = []
        for parent in (ROOT / "content/seed", ROOT / "content/packs"):
            if parent.is_dir():
                packs.extend(sorted(p for p in parent.iterdir() if (p / "manifest.json").is_file()))
    total_passed = 0
    total_all = 0
    all_errors: list[str] = []
    for pack_dir in packs:
        p, t, errs = verify_pack(pack_dir)
        total_passed += p
        total_all += t
        all_errors.extend(f"{pack_dir.name}: {e}" for e in errs)
    print(f"Verified Python examples across {len(packs)} packs: {total_passed}/{total_all}")
    if all_errors:
        for err in all_errors:
            print("- " + err)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
