#!/usr/bin/env python3
"""从 design/tokens.json 确定性生成 Jetpack Compose 可直接使用的 InkWeaveTokens.kt。"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TOKENS = ROOT / "design/tokens.json"
OUT = ROOT / "design/android/InkWeaveTokens.kt"


def hex_to_compose(hex_color: str) -> str:
    return f"0xFF{hex_color.lstrip('#').upper()}"


def main() -> int:
    data = json.loads(TOKENS.read_text())
    light = data["color"]["light"]
    dark = data["color"]["dark"]
    motion = data["motion"]
    cloud = data["knowledgeCloud"]
    catalog = json.loads((ROOT / "content/catalog-index.json").read_text())
    pack_count = int(catalog.get("totals", {}).get("packs", 0))

    lines = [
        "// 由 scripts/export_android_tokens.py 从 design/tokens.json 自动生成，请勿手工修改。",
        "package ink.inkweave.codetree.core.designsystem",
        "",
        "import androidx.compose.ui.graphics.Color",
        "",
        "object InkWeaveTokens {",
        f'    const val DOCUMENT_VERSION = "{data["meta"]["documentVersion"]}"',
        f'    const val BRAND_NAME = "{data["meta"]["brandName"]}"',
        f"    const val PACK_COUNT = {pack_count}",
        "",
        "    object LightColor {",
        f'        val Background = {hex_to_compose(light["background"])}',
        f'        val Surface = {hex_to_compose(light["surface"])}',
        f'        val SurfaceSecondary = {hex_to_compose(light["surfaceSecondary"])}',
        f'        val TextPrimary = {hex_to_compose(light["textPrimary"])}',
        f'        val TextSecondary = {hex_to_compose(light["textSecondary"])}',
        f'        val Accent = {hex_to_compose(light["accent"])}',
        f'        val SemanticSuccess = {hex_to_compose(light["success"])}',
        f'        val SemanticError = {hex_to_compose(light["error"])}',
        f'        val Border = {hex_to_compose(light["border"])}',
        f'        val Focus = {hex_to_compose(light["focus"])}',
        f'        val BackgroundElevated = {hex_to_compose(light["backgroundElevated"])}',
        f'        val SurfaceTertiary = {hex_to_compose(light["surfaceTertiary"])}',
        f'        val TextTertiary = {hex_to_compose(light["textTertiary"])}',
        f'        val Info = {hex_to_compose(light["info"])}',
        f'        val LevelBeginner = {hex_to_compose(light["levelBeginner"])}',
        f'        val LevelIntermediate = {hex_to_compose(light["levelIntermediate"])}',
        f'        val LevelAdvanced = {hex_to_compose(light["levelAdvanced"])}',
        "    }",
        "",
        "    object DarkColor {",
        f'        val Background = {hex_to_compose(dark["background"])}',
        f'        val Surface = {hex_to_compose(dark["surface"])}',
        f'        val SurfaceSecondary = {hex_to_compose(dark["surfaceSecondary"])}',
        f'        val TextPrimary = {hex_to_compose(dark["textPrimary"])}',
        f'        val TextSecondary = {hex_to_compose(dark["textSecondary"])}',
        f'        val Accent = {hex_to_compose(dark["accent"])}',
        f'        val SemanticSuccess = {hex_to_compose(dark["success"])}',
        f'        val SemanticError = {hex_to_compose(dark["error"])}',
        f'        val Border = {hex_to_compose(dark["border"])}',
        f'        val Focus = {hex_to_compose(dark["focus"])}',
        f'        val BackgroundElevated = {hex_to_compose(dark["backgroundElevated"])}',
        f'        val SurfaceTertiary = {hex_to_compose(dark["surfaceTertiary"])}',
        f'        val TextTertiary = {hex_to_compose(dark["textTertiary"])}',
        f'        val Info = {hex_to_compose(dark["info"])}',
        f'        val LevelBeginner = {hex_to_compose(dark["levelBeginner"])}',
        f'        val LevelIntermediate = {hex_to_compose(dark["levelIntermediate"])}',
        f'        val LevelAdvanced = {hex_to_compose(dark["levelAdvanced"])}',
        "    }",
        "",
        "    object Motion {",
        f'        const val MICRO_MS = {motion["microMs"]}',
        f'        const val STANDARD_MS = {motion["standardMs"]}',
        f'        const val NODE_STAGGER_MS = {motion["nodeStaggerMs"]}',
        f'        const val EXPANSION_MAX_MS = {motion["expansionMaxMs"]}',
        f'        const val REDUCED_MOTION_MS = {motion["reducedMotionMs"]}',
        f'        const val SPLASH_TOTAL_MS = {motion["splashTotalMs"]}',
        f'        const val SPRING_STIFFNESS = {motion["springStiffness"]}f',
        f'        const val SPRING_DAMPING = {motion["springDamping"]}f',
        "    }",
        "",
        "    object Cloud {",
        f'        const val MIN_TOUCH_DP = {cloud["minimumTouchDp"]}',
        f'        const val DEFAULT_VISIBLE_LIMIT = {cloud["defaultVisibleLimit"]}',
        f'        const val DEFAULT_PRIMARY_LIMIT = {cloud["defaultPrimaryLimit"]}',
        f'        const val DEFAULT_SECONDARY_LIMIT = {cloud["defaultSecondaryLimit"]}',
        f'        const val PRIMARY_RADIUS_FACTOR = {cloud["primaryRadiusFactor"]}f',
        f'        const val SECONDARY_RADIUS_FACTOR = {cloud["secondaryRadiusFactor"]}f',
        f'        const val MIN_ZOOM = {cloud["minZoom"]}f',
        f'        const val MAX_ZOOM = {cloud["maxZoom"]}f',
        "    }",
        "",
        "    // 供 Compose 组件直接消费的浅色主题语义色与常量。",
        "    val ColorTextPrimary = Color(LightColor.TextPrimary)",
        "    val ColorTextSecondary = Color(LightColor.TextSecondary)",
        "    val ColorSurfaceCard = Color(LightColor.Surface)",
        "    val ColorAccentPrimary = Color(LightColor.Accent)",
        "    val ColorSemanticSuccess = Color(LightColor.SemanticSuccess)",
        "    val ColorSemanticError = Color(LightColor.SemanticError)",
        "}",
        "",
    ]
    parser = argparse.ArgumentParser(description="导出或校验 Compose 令牌")
    parser.add_argument("--check", action="store_true", help="只校验 InkWeaveTokens.kt 是否与 tokens.json 同步")
    args = parser.parse_args()
    rendered = "\n".join(lines)
    if args.check:
        if not OUT.is_file() or OUT.read_text() != rendered:
            print(f"Token sync FAILED: {OUT} 与 tokens.json 不一致")
            return 1
        print(f"Token sync OK: {OUT}")
        return 0
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(rendered)
    print(f"Exported: {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
