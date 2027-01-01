#!/usr/bin/env python3
"""Batch-compile, validate, and optionally zip CodeTree v2 knowledge packs.

Usage (run from artifacts/pack_v2):
  python3 scripts/build_and_release.py
  python3 scripts/build_and_release.py --only distributed.raft-consensus,compilers.lexer-parser
  python3 scripts/build_and_release.py --zip ../file_generation/ttl=63d/output/CodeTree-pack-v2-release.zip
  python3 scripts/build_and_release.py --skip-compile --zip ../file_generation/ttl=63d/output/CodeTree-pack-v2-101packs-v2.6.3.zip
"""
from __future__ import annotations

import argparse
import os
import pathlib
import subprocess
import sys
import zipfile


def run_cmd(cmd: list[str]) -> str:
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        sys.stderr.write(f"FAILED: {' '.join(cmd)}\n{res.stdout}\n{res.stderr}\n")
        raise SystemExit(res.returncode)
    return res.stdout.strip()


def package_zip(out_zip: pathlib.Path, include_dirs: list[str]) -> tuple[int, int]:
    out_zip.parent.mkdir(parents=True, exist_ok=True)
    count = 0
    with zipfile.ZipFile(out_zip, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for d in include_dirs:
            p = pathlib.Path(d)
            if not p.exists():
                continue
            for root, _, files in os.walk(p):
                for fname in sorted(files):
                    fpath = pathlib.Path(root) / fname
                    zf.write(fpath, fpath.as_posix())
                    count += 1
    return count, out_zip.stat().st_size


def main() -> None:
    parser = argparse.ArgumentParser(description="Compile, validate, and package CodeTree v2 packs")
    parser.add_argument("--src-root", type=pathlib.Path, default=pathlib.Path("content-src/packs"))
    parser.add_argument("--compiled-root", type=pathlib.Path, default=pathlib.Path("compiled"))
    parser.add_argument("--only", type=str, help="Comma-separated pack IDs to compile")
    parser.add_argument("--skip-compile", action="store_true", help="Skip compilation and only validate/zip")
    parser.add_argument("--zip", type=pathlib.Path, help="Output zip path")
    parser.add_argument("--check-todo", action="store_true", help="Fail if any lesson markdown contains TODO markers")
    args = parser.parse_args()

    if args.check_todo and args.src_root.exists():
        todo_hits: list[str] = []
        for md in sorted(args.src_root.rglob("*.md")):
            if "TODO" in md.read_text(encoding="utf-8"):
                todo_hits.append(md.as_posix())
        if todo_hits:
            sys.stderr.write("ERROR: Unfinished TODO placeholders found:\n  " + "\n  ".join(todo_hits) + "\n")
            raise SystemExit(1)

    if not args.skip_compile:
        if args.only:
            pack_ids = [x.strip() for x in args.only.split(",") if x.strip()]
        else:
            pack_ids = sorted(p.name for p in args.src_root.iterdir() if p.is_dir())
        for pid in pack_ids:
            src = args.src_root / pid
            out = args.compiled_root / pid
            if not src.exists():
                raise SystemExit(f"ERROR: source directory not found: {src}")
            msg = run_cmd([sys.executable, "scripts/compile_pack.py", "--src", str(src), "--out", str(out)])
            print(msg)

    val_msg = run_cmd([sys.executable, "scripts/validate_v2_packs.py"])
    print(val_msg)

    if args.zip:
        entries, size_bytes = package_zip(args.zip, ["compiled", "content-src", "scripts"])
        print(f"PACKAGED {args.zip}: {entries} entries, {size_bytes:,} bytes")


if __name__ == "__main__":
    main()
