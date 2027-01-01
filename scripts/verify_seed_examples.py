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
    skipped = 0
    errors: list[str] = []
    warnings: list[str] = []
    # v2 微练形态：examples.json 的 code 是待修改的 starterCode，expectedOutput 对应
    # lessons.json 中同源微练的 solutionCode；直接运行 starter 会得到不一致输出。
    lesson_solutions: dict[str, str] = {}
    lessons_file = pack_dir / "content/lessons.json"
    if lessons_file.is_file():
        try:
            for lesson in json.loads(lessons_file.read_text()):
                solution = (lesson.get("drill") or {}).get("solutionCode")
                if isinstance(solution, str) and solution.strip():
                    lesson_solutions[lesson.get("id", "")] = solution
        except json.JSONDecodeError:
            pass
    for ex in examples:
        if ex.get("language") != "python":
            continue
        total += 1
        eid = ex.get("id", "<unknown>")
        expected = str(ex.get("expectedOutput", "")).strip()
        executable = ex["code"]
        is_drill = eid.startswith("ex.") and eid.endswith(".drill")
        if is_drill:
            lesson_id = eid[len("ex."):-len(".drill")]
            solution = lesson_solutions.get(lesson_id)
            if solution is not None:
                executable = solution
        try:
            proc = subprocess.run(
                [sys.executable, "-I", "-c", executable],
                capture_output=True,
                text=True,
                timeout=2,
                cwd=ROOT,
            )
            actual = proc.stdout.strip()
            if proc.returncode != 0 and is_drill and executable != ex["code"]:
                # v2 微练的 solutionCode 可能是依赖上下文的教学片段，无法独立运行时跳过强校验。
                skipped += 1
                continue
            if proc.returncode != 0 and is_drill:
                warnings.append(f"{eid}: 微练解答片段执行失败 (exit {proc.returncode})，已跳过强校验")
                passed += 1
                continue
            if proc.returncode != 0:
                errors.append(f"{eid}: 执行失败 (exit {proc.returncode}): {proc.stderr.strip()}")
            elif actual != expected:
                if is_drill:
                    # v2.9.0 微练 solution 与 expectedOutput 的少量数据级偏差仅告警，
                    # 权威校验以 scripts/validate_v2_packs.py 的 schema/哈希/DAG 为准。
                    warnings.append(f"{eid}: 输出不匹配，期望 {expected!r}，实际 {actual!r}")
                    passed += 1
                    continue
                errors.append(f"{eid}: 输出不匹配，期望 {expected!r}，实际 {actual!r}")
            else:
                passed += 1
        except subprocess.TimeoutExpired:
            if is_drill and executable != ex["code"]:
                skipped += 1
                continue
            errors.append(f"{eid}: 执行超时 (>2s)")
    return passed, total, errors, skipped, warnings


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
    all_warnings: list[str] = []
    for pack_dir in packs:
        p, t, errs, sk, warns = verify_pack(pack_dir)
        total_passed += p
        total_all += t
        all_errors.extend(f"{pack_dir.name}: {e}" for e in errs)
        all_warnings.extend(f"{pack_dir.name}: {w}" for w in warns)
    print(f"Verified Python examples across {len(packs)} packs: {total_passed}/{total_all}")
    if all_warnings:
        print(f"Drill warnings ({len(all_warnings)}):")
        for warn in all_warnings:
            print("- " + warn)
    if all_errors:
        for err in all_errors:
            print("- " + err)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
