#!/usr/bin/env python3
"""校验 CodeTree 视觉资产结构、令牌一致性、可访问性关键规则与 PNG 尺寸。"""

from __future__ import annotations

import argparse
import json
import re
import struct
import sys
import zlib
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DESIGN = ROOT / "design"
TOKENS = DESIGN / "tokens.json"
MAIN_ICON = DESIGN / "icons/codetree-icon.svg"
FOREGROUND_ICON = DESIGN / "icons/codetree-icon-foreground.svg"
MONO_ICON = DESIGN / "icons/codetree-icon-mono.svg"
CLOUD = DESIGN / "graph/knowledge-cloud.svg"
EXPANDED = DESIGN / "graph/knowledge-cloud-expanded.svg"
HOME_LIGHT = DESIGN / "previews/app-home-light.svg"
HOME_DARK = DESIGN / "previews/app-home-dark.svg"
TOPIC_DETAIL = DESIGN / "previews/app-topic-detail-light.svg"
TERMINAL_DARK = DESIGN / "previews/app-terminal-dark.svg"
DICTIONARY_LIGHT = DESIGN / "previews/app-dictionary-light.svg"
AI_ASSISTANT_LIGHT = DESIGN / "previews/app-ai-assistant-light.svg"
ONBOARDING_LIGHT = DESIGN / "previews/app-onboarding-light.svg"
PACKS_LIGHT = DESIGN / "previews/app-packs-light.svg"
MOTION_STATES = DESIGN / "previews/app-motion-cloud-states.svg"
UPDATE_CHANNEL = DESIGN / "previews/app-update-channel-light.svg"
ACHIEVEMENTS_LIGHT = DESIGN / "previews/app-achievements-light.svg"
ERROR_STATE = DESIGN / "illustrations/error-state-mono.svg"
SPLASH_LIGHT = DESIGN / "previews/app-splash-light.svg"
SPLASH_DARK = DESIGN / "previews/app-splash-dark.svg"
LIVE_SYNC = DESIGN / "previews/app-live-sync-light.svg"
TABLET_SPLIT = DESIGN / "previews/app-tablet-split-light.svg"
TERMINAL_DIAG = DESIGN / "previews/app-terminal-diagnostics-dark.svg"
EMPTY_STATE = DESIGN / "illustrations/empty-state-mono.svg"
OFFLINE_STATE = DESIGN / "illustrations/offline-state-mono.svg"
NON_ICON_SVGS = {
    CLOUD, EXPANDED, HOME_LIGHT, HOME_DARK,
    TOPIC_DETAIL, TERMINAL_DARK, DICTIONARY_LIGHT, AI_ASSISTANT_LIGHT,
    ONBOARDING_LIGHT, PACKS_LIGHT, MOTION_STATES, UPDATE_CHANNEL, ACHIEVEMENTS_LIGHT,
    SPLASH_LIGHT, SPLASH_DARK, LIVE_SYNC, TABLET_SPLIT, TERMINAL_DIAG,
    EMPTY_STATE, OFFLINE_STATE, ERROR_STATE,
}
PREVIEW = DESIGN / "visual-language.html"
VISUAL_DOC = ROOT / "docs/09-VISUAL-DESIGN.md"
UPDATE_DOC = ROOT / "docs/10-UPDATE-POLICY.md"
PNG_SIZES = {"icon-1024.png": 1024, "icon-192.png": 192, "icon-48.png": 48,
             "icon-512.png": 512, "icon-96.png": 96}


def local_name(tag: str) -> str:
    return tag.rsplit("}", 1)[-1]


def srgb_channel(value: int) -> float:
    channel = value / 255
    return channel / 12.92 if channel <= 0.04045 else ((channel + 0.055) / 1.055) ** 2.4


def luminance(hex_color: str) -> float:
    value = hex_color.lstrip("#")
    if len(value) != 6:
        raise ValueError("仅支持六位 RGB 色值")
    red, green, blue = (int(value[index:index + 2], 16) for index in (0, 2, 4))
    return 0.2126 * srgb_channel(red) + 0.7152 * srgb_channel(green) + 0.0722 * srgb_channel(blue)


def contrast_ratio(first: str, second: str) -> float:
    light, dark = sorted((luminance(first), luminance(second)), reverse=True)
    return (light + 0.05) / (dark + 0.05)


def parse_svg(path: Path) -> tuple[ET.Element, list[str]]:
    try:
        root = ET.fromstring(path.read_text())
    except (ET.ParseError, FileNotFoundError) as error:
        return ET.Element("svg"), [f"{path.name}: SVG 无法解析：{error}"]
    errors: list[str] = []
    if local_name(root.tag) != "svg":
        errors.append(f"{path.name}: 根元素不是 svg")
    if root.get("viewBox") != "0 0 1024 1024" and path not in NON_ICON_SVGS:
        errors.append(f"{path.name}: viewBox 必须为 0 0 1024 1024")
    for element in root.iter():
        name = local_name(element.tag)
        if name in {"script", "foreignObject", "image"}:
            errors.append(f"{path.name}: 禁止元素 {name}")
        for key, value in element.attrib.items():
            if local_name(key) == "href" and not value.startswith("#"):
                errors.append(f"{path.name}: 外部资源引用 {value}")
            if isinstance(value, str) and re.search(r"url\(\s*['\"]?(?:https?:)?//", value):
                errors.append(f"{path.name}: 外部资源引用 {value}")
    for required in ("title", "desc"):
        if not any(local_name(element.tag) == required for element in root):
            errors.append(f"{path.name}: 缺少 {required} 无障碍说明")
    return root, errors


def element_by_id(root: ET.Element, element_id: str) -> ET.Element | None:
    return next((element for element in root.iter() if element.get("id") == element_id), None)


def gradient_colors(root: ET.Element, gradient_id: str) -> list[str]:
    gradient = element_by_id(root, gradient_id)
    if gradient is None:
        return []
    return [
        element.get("stop-color", "")
        for element in gradient.iter()
        if local_name(element.tag) == "stop"
    ]


def cat_path(root: ET.Element) -> str:
    path = element_by_id(root, "cat-silhouette")
    if path is not None and local_name(path.tag) == "path":
        return path.get("d", "")
    return next(
        (
            element.get("d", "")
            for element in root.iter()
            if local_name(element.tag) == "path" and element.get("d", "").startswith("M512 800")
        ),
        "",
    )


def png_size(path: Path) -> tuple[int, int]:
    data = path.read_bytes()[:33]
    if len(data) != 33 or data[:8] != b"\x89PNG\r\n\x1a\n" or data[12:16] != b"IHDR":
        raise ValueError("不是有效的 PNG 文件头")
    if data[8:12] != b"\x00\x00\x00\r":
        raise ValueError("IHDR 长度非法")
    if struct.unpack(">I", data[29:33])[0] != zlib.crc32(data[12:29]):
        raise ValueError("IHDR CRC 校验失败")
    return struct.unpack(">II", data[16:24])


def validate_tokens(data: dict) -> list[str]:
    errors: list[str] = []
    if data.get("meta", {}).get("documentVersion") != "v0.72.0":
        errors.append("设计令牌 documentVersion 必须为 v0.72.0")
    icon = data.get("color", {}).get("icon", {})
    expected = ["#4B4E53", "#24262A", "#0B0C0E"]
    actual = [icon.get("backgroundStart"), icon.get("backgroundMiddle"), icon.get("backgroundEnd")]
    if actual != expected:
        errors.append("图标底板渐变令牌不符合规范")
    cloud = data.get("knowledgeCloud", {})
    if cloud.get("minimumTouchDp", 0) < 48:
        errors.append("云图触控目标小于 48dp")
    if cloud.get("defaultVisibleLimit") != 19:
        errors.append("云图默认可见节点预算必须为 19")
    if cloud.get("defaultPrimaryLimit") != 6:
        errors.append("云图 defaultPrimaryLimit 必须为 6")
    if cloud.get("defaultSecondaryLimit") != 12:
        errors.append("云图 defaultSecondaryLimit 必须为 12")
    if cloud.get("primaryRadiusFactor") != 0.26 or cloud.get("secondaryRadiusFactor") != 0.43:
        errors.append("云图两环半径系数必须为 0.26 / 0.43")
    min_zoom = cloud.get("minZoom")
    max_zoom = cloud.get("maxZoom")
    if (
        not isinstance(min_zoom, (int, float))
        or isinstance(min_zoom, bool)
        or not isinstance(max_zoom, (int, float))
        or isinstance(max_zoom, bool)
        or not 0 < min_zoom < max_zoom
    ):
        errors.append("云图缩放范围非法：要求 0 < minZoom < maxZoom")
    motion = data.get("motion", {})
    for key, limit in (("microMs", 160), ("expansionMaxMs", 480), ("reducedMotionMs", 120)):
        value = motion.get(key)
        if not isinstance(value, (int, float)) or isinstance(value, bool) or not 0 < value <= limit:
            errors.append(f"动效令牌 {key} 缺失或超出预算（0 < {key} <= {limit}ms）")
    if data.get("spacingDp") != [4, 8, 12, 16, 24, 32, 48, 64]:
        errors.append("spacingDp 必须为 4/8/12/16/24/32/48/64 序列")
    for theme in ("light", "dark"):
        colors = data.get("color", {}).get(theme, {})
        missing = [
            role
            for role in ("surface", "textPrimary", "textSecondary", "focus")
            if role not in colors
        ]
        for role in missing:
            errors.append(f"缺少颜色令牌：{theme}.{role}")
        if missing:
            continue
        for role in ("textPrimary", "textSecondary"):
            if contrast_ratio(colors[role], colors["surface"]) < 4.5:
                errors.append(f"{theme}.{role} 与一级表面对比度小于 4.5:1")
        if contrast_ratio(colors["focus"], colors["surface"]) < 3:
            errors.append(f"{theme}.focus 与一级表面对比度小于 3:1")
    return errors


def validate_html(text: str) -> list[str]:
    errors: list[str] = []
    required = {
        "移动端 viewport": '<meta name="viewport"',
        "系统减少动效": "prefers-reduced-motion: reduce",
        "手动减少动效": 'id="motion-toggle"',
        "深色模式": 'id="theme-toggle"',
        "可见焦点": ":focus-visible",
        "节点键盘操作": 'event.key === \'Enter\'',
        "动态详情播报": 'aria-live="polite"',
        "等价节点列表": "等价列表",
        "云图展开状态": 'aria-pressed="false"',
    }
    for label, marker in required.items():
        if marker not in text:
            errors.append(f"视觉规范页缺少：{label}")
    if '<script src=' in text or '<img src="http' in text or '<link rel="stylesheet" href="http' in text:
        errors.append("视觉规范页包含外部运行资源")
    return errors


def expanded_cloud_errors(root: ET.Element, text: str) -> list[str]:
    errors: list[str] = []
    for element_id in ("cloud-root", "ring-primary", "ring-secondary", "cloud-edges", "cloud-aggregate"):
        if element_by_id(root, element_id) is None:
            errors.append(f"展开态云图缺少结构层：{element_id}")
    if "+2" not in text:
        errors.append("展开态云图缺少聚合节点示例：+2")
    return errors


def home_preview_errors(text: str) -> list[str]:
    errors: list[str] = []
    for label in ("学习", "词典", "终端", "AI", "我的", "继续学习"):
        if label not in text:
            errors.append(f"首页预览缺少要素：{label}")
    return errors


def empty_state_errors(text: str) -> list[str]:
    errors: list[str] = []
    for label in ("没有已下载的知识包", "浏览知识包"):
        if label not in text:
            errors.append(f"空状态插画缺少要素：{label}")
    return errors


def offline_state_errors(root: ET.Element, text: str) -> list[str]:
    errors: list[str] = []
    for label in ("当前处于离线状态", "继续离线学习"):
        if label not in text:
            errors.append(f"离线状态插画缺少要素：{label}")
    if element_by_id(root, "offline-cat-cut") is None or "linearGradient" in text:
        errors.append("离线状态单色插画必须使用透明镂空且不包含渐变")
    return errors


def module_preview_errors(name: str, text: str, markers: tuple[str, ...]) -> list[str]:
    errors: list[str] = []
    for marker in markers:
        if marker not in text:
            errors.append(f"{name} 预览缺少要素：{marker}")
    return errors


def self_test() -> None:
    import copy
    import zlib

    assert round(contrast_ratio("#000000", "#FFFFFF"), 2) == 21.0
    assert round(contrast_ratio("#FFFFFF", "#FFFFFF"), 2) == 1.0
    assert contrast_ratio("#1D1D1F", "#FFFFFF") > 4.5
    ihdr_body = struct.pack(">II", 48, 48) + b"\x08\x02\x00\x00\x00"
    header = (
        b"\x89PNG\r\n\x1a\n"
        + struct.pack(">I", 13)
        + b"IHDR"
        + ihdr_body
        + struct.pack(">I", zlib.crc32(b"IHDR" + ihdr_body))
    )
    temporary = ROOT / ".design-self-test.png"
    try:
        temporary.write_bytes(header)
        assert png_size(temporary) == (48, 48)
        temporary.write_bytes(b"not-a-png")
        try:
            png_size(temporary)
        except ValueError:
            pass
        else:
            raise AssertionError("损坏 PNG 未被拒绝")
        temporary.write_bytes(header[:-1] + bytes([header[-1] ^ 0xFF]))
        try:
            png_size(temporary)
        except ValueError:
            pass
        else:
            raise AssertionError("IHDR CRC 损坏的 PNG 未被拒绝")
    finally:
        temporary.unlink(missing_ok=True)
    minimal = '<meta name="viewport" content="width=device-width">'
    assert any("系统减少动效" in error for error in validate_html(minimal))
    assert validate_tokens({"meta": {"documentVersion": "v0.4"}})

    # —— 加固新增：令牌预算、缺失令牌、SVG 外部 url()、按主题回退 ——
    base_tokens = {
        "meta": {"documentVersion": "v0.72.0"},
        "color": {
            "icon": {
                "backgroundStart": "#4B4E53",
                "backgroundMiddle": "#24262A",
                "backgroundEnd": "#0B0C0E",
            },
            "light": {
                "surface": "#FFFFFF",
                "textPrimary": "#1D1D1F",
                "textSecondary": "#636366",
                "focus": "#0A84FF",
            },
            "dark": {
                "surface": "#1C1C1E",
                "textPrimary": "#F5F5F7",
                "textSecondary": "#AEAEB2",
                "focus": "#64D2FF",
            },
        },
        "motion": {
            "microMs": 160,
            "standardMs": 320,
            "nodeStaggerMs": 40,
            "expansionMaxMs": 480,
            "reducedMotionMs": 120,
        },
        "spacingDp": [4, 8, 12, 16, 24, 32, 48, 64],
        "knowledgeCloud": {
            "minimumTouchDp": 48,
            "defaultVisibleLimit": 19,
            "defaultPrimaryLimit": 6,
            "defaultSecondaryLimit": 12,
            "primaryRadiusFactor": 0.26,
            "secondaryRadiusFactor": 0.43,
            "minZoom": 0.65,
            "maxZoom": 2.5,
        },
    }
    assert validate_tokens(base_tokens) == []

    slow = copy.deepcopy(base_tokens)
    slow["motion"]["expansionMaxMs"] = 600
    assert any("expansionMaxMs" in e for e in validate_tokens(slow))

    slow_reduced = copy.deepcopy(base_tokens)
    slow_reduced["motion"]["reducedMotionMs"] = 300
    assert any("reducedMotionMs" in e for e in validate_tokens(slow_reduced))

    slow_micro = copy.deepcopy(base_tokens)
    slow_micro["motion"]["microMs"] = 400
    assert any("microMs" in e for e in validate_tokens(slow_micro))

    bad_spacing = copy.deepcopy(base_tokens)
    bad_spacing["spacingDp"] = [4, 8, 10]
    assert any("spacingDp" in e for e in validate_tokens(bad_spacing))

    bad_limits = copy.deepcopy(base_tokens)
    bad_limits["knowledgeCloud"]["defaultPrimaryLimit"] = 8
    assert any("defaultPrimaryLimit" in e for e in validate_tokens(bad_limits))

    bad_zoom = copy.deepcopy(base_tokens)
    bad_zoom["knowledgeCloud"]["maxZoom"] = 0.5
    assert any("Zoom" in e or "zoom" in e for e in validate_tokens(bad_zoom))

    missing_dark = copy.deepcopy(base_tokens)
    del missing_dark["color"]["dark"]["surface"]
    assert any("dark.surface" in e for e in validate_tokens(missing_dark))

    svg_bad = (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">'
        "<title>t</title><desc>d</desc>"
        '<rect fill="url(https://evil.example/x.png)"/></svg>'
    )
    temp_svg = ROOT / ".design-self-test.svg"
    try:
        temp_svg.write_text(svg_bad)
        _, svg_errors = parse_svg(temp_svg)
        assert any("外部资源" in e for e in svg_errors)
    finally:
        temp_svg.unlink(missing_ok=True)

    # —— v0.6 新增资产门禁：展开态云图、首页预览、空状态 ——
    minimal_cloud = ET.fromstring(
        '<svg><g id="cloud-root"/><g id="ring-primary"/><g id="ring-secondary"/>'
        '<g id="cloud-edges"/><g id="cloud-aggregate"/></svg>'
    )
    assert expanded_cloud_errors(minimal_cloud, "+2") == []
    assert any("cloud-aggregate" in e for e in expanded_cloud_errors(ET.Element("svg"), "+2"))
    assert any("聚合" in e for e in expanded_cloud_errors(minimal_cloud, ""))
    assert home_preview_errors("学习 词典 终端 AI 我的 继续学习") == []
    assert any("首页预览" in e for e in home_preview_errors("学习"))
    assert empty_state_errors("没有已下载的知识包 浏览知识包") == []
    assert any("空状态" in e for e in empty_state_errors("空"))
    offline_ok = ET.fromstring('<svg><defs><mask id="offline-cat-cut"/></defs></svg>')
    assert offline_state_errors(offline_ok, "当前处于离线状态 继续离线学习") == []
    assert any("离线状态" in e for e in offline_state_errors(ET.Element("svg"), "当前处于离线状态 继续离线学习"))
    assert module_preview_errors("节点详情", "定义函数 双语语法示例 在终端运行示例", ("定义函数", "双语语法示例")) == []
    assert any("节点详情" in e for e in module_preview_errors("节点详情", "空白", ("定义函数",)))


def main() -> int:
    parser = argparse.ArgumentParser(description="校验 CodeTree 视觉设计资产")
    parser.add_argument("--self-test", action="store_true", help="只运行校验器正反例自测")
    args = parser.parse_args()
    self_test()
    print("Self-test: OK")
    if args.self_test:
        return 0

    errors: list[str] = []
    try:
        tokens = json.loads(TOKENS.read_text())
        errors.extend(validate_tokens(tokens))
    except (OSError, json.JSONDecodeError) as error:
        print("Validation: FAILED")
        print(f"- tokens.json 无法解析：{error}")
        return 1

    parsed: dict[Path, ET.Element] = {}
    all_svgs = (
        MAIN_ICON, FOREGROUND_ICON, MONO_ICON, CLOUD, EXPANDED,
        HOME_LIGHT, HOME_DARK, TOPIC_DETAIL, TERMINAL_DARK,
        DICTIONARY_LIGHT, AI_ASSISTANT_LIGHT, ONBOARDING_LIGHT, PACKS_LIGHT,
        MOTION_STATES, UPDATE_CHANNEL, ACHIEVEMENTS_LIGHT, SPLASH_LIGHT, SPLASH_DARK, LIVE_SYNC,
        TABLET_SPLIT, TERMINAL_DIAG,
        EMPTY_STATE, OFFLINE_STATE, ERROR_STATE,
    )
    for path in all_svgs:
        root, svg_errors = parse_svg(path)
        parsed[path] = root
        errors.extend(svg_errors)

    icon_tokens = tokens["color"]["icon"]
    main = parsed.get(MAIN_ICON, ET.Element("svg"))
    foreground = parsed.get(FOREGROUND_ICON, ET.Element("svg"))
    mono = parsed.get(MONO_ICON, ET.Element("svg"))
    if gradient_colors(main, "ink-background") != [
        icon_tokens["backgroundStart"], icon_tokens["backgroundMiddle"], icon_tokens["backgroundEnd"]
    ]:
        errors.append("主图标底板渐变与令牌不一致")
    if gradient_colors(main, "silver-cat") != [
        icon_tokens["catStart"], icon_tokens["catMiddle"], icon_tokens["catEnd"]
    ]:
        errors.append("主图标银色渐变与令牌不一致")
    if gradient_colors(foreground, "silver-cat") != gradient_colors(main, "silver-cat"):
        errors.append("自适应前景银色渐变与主图标不一致")
    if not cat_path(main) or len({cat_path(main), cat_path(foreground), cat_path(mono)}) != 1:
        errors.append("主图标、自适应前景和单色层的猫轮廓不一致")
    if element_by_id(mono, "cat-cutouts") is None or "linearGradient" in MONO_ICON.read_text():
        errors.append("单色图标必须具有透明镂空且不包含渐变")
    if "ink-background" in FOREGROUND_ICON.read_text():
        errors.append("自适应前景不应包含不透明底板")

    cloud = parsed.get(CLOUD, ET.Element("svg"))
    for element_id in ("cloud-root", "ring-primary", "ring-secondary", "cloud-edges"):
        if element_by_id(cloud, element_id) is None:
            errors.append(f"云图缺少结构层：{element_id}")
    cloud_text = CLOUD.read_text()
    for label in ("函数", "参数", "返回值", "调用", "作用域", "闭包", "高阶函数", "单元测试"):
        if label not in cloud_text:
            errors.append(f"云图缺少示例节点：{label}")

    expanded = parsed.get(EXPANDED, ET.Element("svg"))
    errors.extend(expanded_cloud_errors(expanded, EXPANDED.read_text()))
    errors.extend(home_preview_errors(HOME_LIGHT.read_text()))
    errors.extend(home_preview_errors(HOME_DARK.read_text()))
    errors.extend(empty_state_errors(EMPTY_STATE.read_text()))
    errors.extend(offline_state_errors(parsed.get(OFFLINE_STATE, ET.Element("svg")), OFFLINE_STATE.read_text()))
    errors.extend(module_preview_errors("节点详情", TOPIC_DETAIL.read_text(), ("定义函数", "双语语法示例", "在终端运行示例", "向 AI 提问")))
    errors.extend(module_preview_errors("安全终端", TERMINAL_DARK.read_text(), ("安全终端", "sandbox://", "运行沙箱示例", "取消")))
    errors.extend(module_preview_errors("中英词典", DICTIONARY_LIGHT.read_text(), ("词典", "闭包", "关联知识节点")))
    errors.extend(module_preview_errors("AI 助手", AI_ASSISTANT_LIGHT.read_text(), ("AI 助手", "已选上下文", "隐私边界", "发送")))
    errors.extend(module_preview_errors("首次引导", ONBOARDING_LIGHT.read_text(), ("认识墨猫", "跳过", "下一步")))
    errors.extend(module_preview_errors("知识包管理", PACKS_LIGHT.read_text(), ("知识包与插件", "SHA-256", "断点续传")))
    errors.extend(module_preview_errors("云图动效四态", MOTION_STATES.read_text(), ("默认态", "聚焦高亮态", "减少动效", "墨猫")))
    errors.extend(module_preview_errors("应用内更新渠道", UPDATE_CHANNEL.read_text(), ("应用内更新渠道", "Stable", "SHA-256")))
    errors.extend(module_preview_errors("墨迹成就", ACHIEVEMENTS_LIGHT.read_text(), ("墨迹成就", "徽章墙", "初识墨迹")))
    errors.extend(module_preview_errors("浅色开屏", SPLASH_LIGHT.read_text(), ("玄猫格致", "INKWEAVE", "680ms")))
    errors.extend(module_preview_errors("深色开屏", SPLASH_DARK.read_text(), ("玄猫格致", "INKWEAVE", "680ms")))
    errors.extend(module_preview_errors("知识库实时更新", LIVE_SYNC.read_text(), ("知识库实时更新", "ETag", "立即增量更新")))
    errors.extend(module_preview_errors("平板双栏布局", TABLET_SPLIT.read_text(), ("知识云图", "定义函数", "在右栏终端运行")))
    errors.extend(module_preview_errors("终端诊断", TERMINAL_DIAG.read_text(), ("终端诊断", "SyntaxError", "一键修复建议")))
    if element_by_id(parsed.get(ERROR_STATE, ET.Element("svg")), "error-cat-cut") is None or "linearGradient" in ERROR_STATE.read_text():
        errors.append("错误状态单色插画必须使用透明镂空且不包含渐变")
    errors.extend(module_preview_errors("错误状态插画", ERROR_STATE.read_text(), ("知识包校验未通过", "查看详情并重试")))

    errors.extend(validate_html(PREVIEW.read_text()))
    for name, expected in PNG_SIZES.items():
        path = DESIGN / "previews" / name
        try:
            actual = png_size(path)
            if actual != (expected, expected):
                errors.append(f"{name} 尺寸为 {actual}，期望 {(expected, expected)}")
        except (OSError, ValueError) as error:
            errors.append(f"{name} 校验失败：{error}")
    try:
        if png_size(DESIGN / "previews/knowledge-cloud.png") != (1200, 760):
            errors.append("knowledge-cloud.png 尺寸必须为 1200×760")
    except (OSError, ValueError) as error:
        errors.append(f"knowledge-cloud.png 校验失败：{error}")
    extra_pngs = (
        ("knowledge-cloud-expanded.png", (1200, 760)),
        ("app-home-light.png", (390, 844)),
        ("app-home-dark.png", (390, 844)),
        ("app-topic-detail-light.png", (390, 844)),
        ("app-terminal-dark.png", (390, 844)),
        ("app-dictionary-light.png", (390, 844)),
        ("app-ai-assistant-light.png", (390, 844)),
        ("app-onboarding-light.png", (390, 844)),
        ("app-packs-light.png", (390, 844)),
        ("app-motion-cloud-states.png", (1200, 760)),
        ("app-update-channel-light.png", (390, 844)),
        ("app-achievements-light.png", (390, 844)),
        ("error-state-mono.png", (480, 320)),
        ("app-splash-light.png", (390, 844)),
        ("app-splash-dark.png", (390, 844)),
        ("app-live-sync-light.png", (390, 844)),
        ("app-tablet-split-light.png", (1024, 768)),
        ("app-terminal-diagnostics-dark.png", (390, 844)),
        ("empty-state-mono.png", (480, 320)),
        ("offline-state-mono.png", (480, 320)),
    )
    for name, size in extra_pngs:
        try:
            if png_size(DESIGN / "previews" / name) != size:
                errors.append(f"{name} 尺寸必须为 {size[0]}×{size[1]}")
        except (OSError, ValueError) as error:
            errors.append(f"{name} 校验失败：{error}")

    for marker in ("墨猫", "黑灰渐变", "云图扩散", "稳定布局算法", "减少动效", "美术验收清单"):
        if marker not in VISUAL_DOC.read_text():
            errors.append(f"视觉规范缺少章节要素：{marker}")
    for marker in ("每次更新必填记录", "标准更新顺序", "图标更新", "云图更新", "完成定义与回退", "validate_design.py"):
        if marker not in UPDATE_DOC.read_text():
            errors.append(f"更新条例缺少章节要素：{marker}")

    print(f"SVG assets: {len(all_svgs)}")
    print(f"PNG previews: {len(PNG_SIZES) + 1 + len(extra_pngs)}")
    print("Design tokens: 1")
    print("Interactive preview: 1")
    print("Contrast checks: light/dark primary, secondary and focus")
    if errors:
        print("Validation: FAILED")
        for error in errors:
            print("- " + error)
        return 1
    print("Validation: OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
