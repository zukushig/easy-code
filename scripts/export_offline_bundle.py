#!/usr/bin/env python3
"""导出独立可离线托管的玄猫格致 Web 学习站压缩包 InkWeave-Web-Offline.zip。"""

from __future__ import annotations

import argparse
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main() -> int:
    parser = argparse.ArgumentParser(description="导出离线 Web 学习站压缩包")
    parser.add_argument("--out", default="build/InkWeave-Web-Offline.zip", help="输出 zip 路径")
    args = parser.parse_args()

    out_path = (ROOT / args.out).resolve()
    out_path.parent.mkdir(parents=True, exist_ok=True)
    include_dirs = [ROOT / "content", ROOT / "design"]

    count = 0
    with zipfile.ZipFile(out_path, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for base in include_dirs:
            for file_path in sorted(base.rglob("*")):
                if file_path.is_file() and "/android/" not in file_path.as_posix():
                    zf.write(file_path, file_path.relative_to(ROOT).as_posix())
                    count += 1
    print(f"Exported offline web bundle: {out_path} ({count} files)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
