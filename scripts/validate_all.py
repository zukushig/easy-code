#!/usr/bin/env python3
"""统一一键校验入口：串行运行设计、工作流、内容与合集全部校验与自测。"""

from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def run_step(label: str, cmd: list[str]) -> tuple[str, int]:
    print(f"==> [{label}] {' '.join(cmd)}")
    proc = subprocess.run(cmd, cwd=ROOT)
    return label, proc.returncode


def main() -> int:
    parser = argparse.ArgumentParser(description="一键运行喵码树 MeowTree 全部门禁校验")
    parser.add_argument("--fast", action="store_true", help="只运行正反例自测与静态校验，跳过合集压缩包检查")
    args = parser.parse_args()

    steps = [
        ("design-self-test", [sys.executable, "scripts/validate_design.py", "--self-test"]),
        ("design", [sys.executable, "scripts/validate_design.py"]),
        ("workflows-self-test", [sys.executable, "scripts/validate_workflows.py", "--self-test"]),
        ("workflows", [sys.executable, "scripts/validate_workflows.py"]),
        ("content-self-test", [sys.executable, "scripts/validate_content.py", "--self-test"]),
        ("content", [sys.executable, "scripts/validate_content.py"]),
        ("verify-python-examples", [sys.executable, "scripts/verify_seed_examples.py"]),
        ("android-tokens-sync", [sys.executable, "scripts/export_android_tokens.py", "--check"]),
        ("catalog-index-sync", [sys.executable, "scripts/generate_catalog_index.py", "--check"]),
    ]
    if not args.fast:
        steps.extend([
            ("merge-self-test", [sys.executable, "scripts/merge_docs.py", "--self-test"]),
            ("merge-check", [sys.executable, "scripts/merge_docs.py", "--check"]),
        ])

    results = [run_step(label, cmd) for label, cmd in steps]
    failed = [(label, code) for label, code in results if code != 0]
    print(f"\nSummary: {len(results) - len(failed)}/{len(results)} passed")
    if failed:
        for label, code in failed:
            print(f"- FAILED: {label} (exit {code})")
        return 1
    print("All validations: OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
