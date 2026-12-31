#!/usr/bin/env python3
"""把矢量品牌图标渲染为 Android 启动图标构建所需 PNG（透明底前景）。"""

from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]

def main() -> int:
    try:
        import cairosvg
    except ImportError:
        print(
            "缺少 cairosvg，请先执行：python3 -m pip install cairosvg",
            file=sys.stderr,
        )
        return 1
    src = ROOT / "assets/icons/codetree-icon-foreground.svg"
    dst = ROOT / "assets/icons/codetree-icon-foreground.png"
    if not src.exists():
        print(f"找不到图标源文件：{src}", file=sys.stderr)
        return 1
    cairosvg.svg2png(
        url=str(src),
        write_to=str(dst),
        output_width=1024,
        output_height=1024,
    )
    print(f"已生成 {dst.relative_to(ROOT)} (1024x1024)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
