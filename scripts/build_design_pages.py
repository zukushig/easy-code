#!/usr/bin/env python3
"""把 design/src/ 下的源文件组装成自包含的设计页面。

用法：
  python3 scripts/build_design_pages.py            # 构建全部页面
  python3 scripts/build_design_pages.py app        # 仅构建主应用
"""
from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "design" / "src"
OUT = ROOT / "design"

PAGES = {
    "app": {
        "template": "app.html",
        "css": ["tokens.css", "app.css"],
        "js": ["app.js"],
        "out": "inkweave-web-app.html",
    },
    "visual": {
        "template": "visual.html",
        "css": ["tokens.css", "visual.css"],
        "js": ["visual.js"],
        "out": "visual-language.html",
    },
    "dashboard": {
        "template": "dashboard.html",
        "css": ["tokens.css", "dashboard.css"],
        "js": ["dashboard.js"],
        "out": "asset-dashboard.html",
    },
}


def build(name: str) -> None:
    cfg = PAGES[name]
    tpl_path = SRC / cfg["template"]
    if not tpl_path.exists():
        print(f"  ! 缺少模板 {tpl_path.name}，跳过")
        return
    html = tpl_path.read_text(encoding="utf-8")
    css = "\n".join((SRC / f).read_text(encoding="utf-8") for f in cfg["css"] if (SRC / f).exists())
    js = "\n".join((SRC / f).read_text(encoding="utf-8") for f in cfg["js"] if (SRC / f).exists())
    html = html.replace("/*__TOKENS__*/", css).replace("/*__APP__*/", "").replace("/*__JS__*/", js)
    out = OUT / cfg["out"]
    out.write_text(html, encoding="utf-8")
    print(f"  ✓ {out.relative_to(ROOT)}  {out.stat().st_size/1024:.0f} KB")


def main() -> int:
    names = sys.argv[1:] or list(PAGES)
    print("构建设计页面：")
    for n in names:
        if n not in PAGES:
            print(f"  ! 未知页面 {n}")
            continue
        build(n)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
