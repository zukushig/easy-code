#!/usr/bin/env python3
"""用无头浏览器截图验证设计页面，并收集控制台错误。"""
from __future__ import annotations

import argparse
import asyncio
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SHOTS = ROOT / ".shots"


async def shoot(page, name, url, w, h, actions=None, theme=None, full=False):
    await page.set_viewport_size({"width": w, "height": h})
    errors = []
    page.on("console", lambda m: errors.append(f"[{m.type}] {m.text}") if m.type in ("error", "warning") else None)
    page.on("pageerror", lambda e: errors.append(f"[pageerror] {e}"))
    await page.goto(url, wait_until="networkidle")
    if theme:
        await page.evaluate(f"document.documentElement.dataset.theme='{theme}'")
    if actions:
        await actions(page)
    await page.wait_for_timeout(900)
    path = SHOTS / f"{name}.png"
    await page.screenshot(path=str(path), full_page=full)
    if errors:
        print(f"  ! {name} 控制台:")
        for e in dict.fromkeys(errors):
            print("     ", e)
    else:
        print(f"  ✓ {name}  {path.relative_to(ROOT)}")
    return errors


async def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--page", default="design/inkweave-web-app.html")
    ap.add_argument("--only", default="")
    args = ap.parse_args()

    from playwright.async_api import async_playwright

    SHOTS.mkdir(exist_ok=True)
    url = "file://" + str(ROOT / args.page)
    bad = 0

    async with async_playwright() as pw:
        b = await pw.chromium.launch()
        page = await b.new_page(device_scale_factor=2)

        def go_view(v):
            async def f(p):
                await p.evaluate("document.querySelector('[data-view=\"%s\"]').click()" % v)
            return f

        plan = [
            ("app-light", 1440, 900, None, "light", False),
            ("app-dark", 1440, 900, None, "dark", False),
            ("app-paths", 1440, 900, go_view("paths"), "light", False),
            ("app-dict", 1440, 900, go_view("dict"), "light", False),
            ("app-term", 1440, 900, go_view("term"), "dark", False),
            ("app-ide", 1440, 900, go_view("ide"), "dark", False),
            ("app-packs", 1440, 900, go_view("packs"), "light", False),
            ("app-tablet", 1024, 800, None, "light", False),
            ("app-mobile", 390, 844, None, "light", False),
            ("app-mobile-dark", 390, 844, None, "dark", False),
        ]
        if args.only:
            keys = set(args.only.split(","))
            plan = [p for p in plan if p[0] in keys]  # noqa

        for name, w, h, act, theme, full in plan:
            errs = await shoot(page, name, url, w, h, act, theme, full)
            bad += len([e for e in errs if "pageerror" in e or "[error]" in e])

        await b.close()
    print(f"完成，错误 {bad} 项")
    return 1 if bad else 0


if __name__ == "__main__":
    raise SystemExit(asyncio.run(main()))
