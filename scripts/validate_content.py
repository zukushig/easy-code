#!/usr/bin/env python3
"""校验 CodeTree 内容资产：清单契约、结构、引用一致性、前置环、哈希与路径安全。"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path, PurePosixPath

ROOT = Path(__file__).resolve().parents[1]
SCHEMAS = ROOT / "content/schemas"
SEED = ROOT / "content/seed"
PACKS_DIR = ROOT / "content/packs"

ID_RE = re.compile(r"^[a-z0-9][a-z0-9.-]*$")
SEMVER_RE = re.compile(r"^\d+\.\d+\.\d+([-+][0-9A-Za-z.-]+)?$")
SHA_RE = re.compile(r"^[0-9a-f]{64}$")
PLACEHOLDER_HASHES = {"LOWERCASE_SHA256_HEX"}
DIFFICULTY = {"beginner", "intermediate", "advanced"}
EDGE_TYPES = {"prerequisite", "related", "appliedIn", "confusedWith"}
REVIEW_STATUS = {"draft", "aiDraft", "reviewed", "verifiedExample"}
VERIFY_STATUS = {"unverified", "staticChecked", "executed"}
PURPOSE = {"demo", "exercise"}
CONTRIB_TYPES = {"content", "dictionary", "syntax", "theme"}
SCHEMA_FILES = ("topic", "topic-edge", "term", "syntax-example", "manifest", "learning-path", "live-sync-feed")


def _safe_rel(rel: object) -> bool:
    if not isinstance(rel, str) or not rel or "\\" in rel:
        return False
    parts = PurePosixPath(rel)
    return not parts.is_absolute() and ".." not in parts.parts


def _localized(value: object, label: str, errors: list[str]) -> None:
    if not isinstance(value, dict) or not value or not all(isinstance(v, str) for v in value.values()):
        errors.append(f"{label} 必须是至少一种语言的非空文本映射")


def validate_schemas() -> list[str]:
    errors: list[str] = []
    for name in SCHEMA_FILES:
        path = SCHEMAS / f"{name}.schema.json"
        if not path.is_file():
            errors.append(f"缺少 Schema 文件：{path.name}")
            continue
        try:
            data = json.loads(path.read_text())
        except json.JSONDecodeError as error:
            errors.append(f"{path.name} 无法解析：{error}")
            continue
        for key in ("$schema", "title", "properties", "required"):
            if key not in data:
                errors.append(f"{path.name} 缺少字段：{key}")
    return errors


def validate_pack(pack: Path) -> list[str]:
    errors: list[str] = []
    mpath = pack / "manifest.json"
    if not mpath.is_file():
        return [f"缺少 manifest.json：{pack}"]
    try:
        manifest = json.loads(mpath.read_text())
    except json.JSONDecodeError as error:
        return [f"manifest.json 无法解析：{error}"]
    if not isinstance(manifest, dict):
        return ["manifest.json 不是对象"]

    for key in ("schemaVersion", "packId", "packType", "version", "title", "defaultLocale",
                "locales", "minAppVersion", "pluginApiVersion", "entry", "files"):
        if key not in manifest:
            errors.append(f"清单缺少字段：{key}")
    for key in ("schemaVersion", "pluginApiVersion"):
        value = manifest.get(key)
        if not isinstance(value, int) or isinstance(value, bool) or value < 1:
            errors.append(f"清单 {key} 必须是正整数")
    if not ID_RE.match(str(manifest.get("packId", ""))):
        errors.append("清单 packId 不符合稳定 ID 规则")
    for key in ("version", "minAppVersion"):
        if not SEMVER_RE.match(str(manifest.get(key, ""))):
            errors.append(f"清单 {key} 不符合 SemVer")
    if manifest.get("packType") not in {"knowledge", "plugin"}:
        errors.append("清单 packType 非法")
    _localized(manifest.get("title"), "清单 title", errors)
    locales = manifest.get("locales")
    if not isinstance(locales, list) or not locales:
        errors.append("清单 locales 必须非空")
    if manifest.get("permissions"):
        errors.append("P0 权限声明必须为空")
    for contrib in manifest.get("contributions") or []:
        if not isinstance(contrib, dict) or contrib.get("type") not in CONTRIB_TYPES:
            errors.append("贡献类型不在 P0 允许范围")

    files = manifest.get("files")
    if not isinstance(files, list) or not files:
        errors.append("清单 files 必须非空")
        return errors
    declared: dict[str, dict] = {}
    for entry in files:
        if not isinstance(entry, dict):
            errors.append("files 条目不是对象")
            continue
        rel = entry.get("path", "")
        if not _safe_rel(rel):
            errors.append(f"文件路径不安全：{rel}")
            continue
        sha = entry.get("sha256", "")
        if sha in PLACEHOLDER_HASHES:
            errors.append(f"占位哈希被拒绝：{rel}")
        elif not SHA_RE.match(str(sha)):
            errors.append(f"SHA-256 格式非法：{rel}")
        size = entry.get("sizeBytes")
        if not isinstance(size, int) or isinstance(size, bool) or size < 0:
            errors.append(f"sizeBytes 非法：{rel}")
        declared[rel] = entry
    if manifest.get("entry") not in declared:
        errors.append("清单 entry 未在 files 中声明")
    for rel, entry in declared.items():
        target = pack / rel
        if not target.is_file():
            errors.append(f"声明文件不存在：{rel}")
            continue
        data = target.read_bytes()
        if isinstance(entry.get("sizeBytes"), int) and len(data) != entry["sizeBytes"]:
            errors.append(f"文件大小与清单不一致：{rel}")
        if SHA_RE.match(str(entry.get("sha256", ""))) and hashlib.sha256(data).hexdigest() != entry["sha256"]:
            errors.append(f"文件哈希与清单不一致：{rel}")

    def load(name: str) -> list:
        path = pack / "content" / f"{name}.json"
        if not path.is_file():
            errors.append(f"缺少内容文件：content/{name}.json")
            return []
        try:
            data = json.loads(path.read_text())
        except json.JSONDecodeError as error:
            errors.append(f"content/{name}.json 无法解析：{error}")
            return []
        if not isinstance(data, list):
            errors.append(f"content/{name}.json 必须是数组")
            return []
        return data

    topics, edges, terms, examples = load("topics"), load("edges"), load("terms"), load("examples")

    topic_ids: set[str] = set()
    for topic in topics:
        tid = topic.get("id", "")
        if not ID_RE.match(tid):
            errors.append(f"Topic ID 非法：{tid}")
        if tid in topic_ids:
            errors.append(f"Topic ID 重复：{tid}")
        topic_ids.add(tid)
        if topic.get("difficulty") not in DIFFICULTY:
            errors.append(f"difficulty 非法：{tid}")
        _localized(topic.get("title"), f"Topic {tid} title", errors)
        _localized(topic.get("summary"), f"Topic {tid} summary", errors)
        objectives = topic.get("objectives")
        if not isinstance(objectives, list) or not objectives:
            errors.append(f"Topic 缺少可观察目标：{tid}")
        if not topic.get("termIds"):
            errors.append(f"Topic 缺少关联术语：{tid}")
        if not topic.get("exampleIds"):
            errors.append(f"Topic 缺少示例：{tid}")
        if "exerciseIds" in topic and not topic.get("exerciseIds"):
            errors.append(f"Topic 缺少练习：{tid}")
        minutes = topic.get("estimatedMinutes")
        if minutes is not None and (not isinstance(minutes, int) or isinstance(minutes, bool) or minutes < 0):
            errors.append(f"estimatedMinutes 非法：{tid}")

    term_ids: set[str] = set()
    # v2 微课形态允许人类可读术语 ID（term.程序 / term.Tool Calling 等），仅要求非空前缀。
    TERM_ID_RE = re.compile(r"^term\.[^\n\r]+$")
    for term in terms:
        tid = term.get("id", "")
        if not (TERM_ID_RE.match(tid) or ID_RE.match(tid)):
            errors.append(f"Term ID 非法：{tid}")
        if tid in term_ids:
            errors.append(f"Term ID 重复：{tid}")
        term_ids.add(tid)
        if "reviewStatus" in term and term.get("reviewStatus") not in REVIEW_STATUS:
            errors.append(f"reviewStatus 非法：{tid}")
        _localized(term.get("localizedDefinitions"), f"Term {tid} 定义", errors)
        for alias in term.get("aliases") or []:
            if not isinstance(alias, dict) or not {"text", "locale", "matchType"} <= set(alias):
                errors.append(f"别名缺少字段：{tid}")

    example_ids: set[str] = set()
    for example in examples:
        eid = example.get("id", "")
        if not ID_RE.match(eid):
            errors.append(f"Example ID 非法：{eid}")
        if eid in example_ids:
            errors.append(f"Example ID 重复：{eid}")
        example_ids.add(eid)
        code = example.get("code")
        if not isinstance(code, str) or not code:
            errors.append(f"示例代码为空：{eid}")
            code = ""
        if "verificationStatus" in example and example.get("verificationStatus") not in VERIFY_STATUS:
            errors.append(f"verificationStatus 非法：{eid}")
        if "purpose" in example and example["purpose"] not in PURPOSE:
            errors.append(f"purpose 非法：{eid}")
        for ann in example.get("annotations") or []:
            start, end = ann.get("start"), ann.get("end")
            if (not isinstance(start, int) or not isinstance(end, int)
                    or not 0 <= start < end <= len(code)):
                errors.append(f"annotations 区间越界：{eid}")

    prereq: dict[str, list[str]] = {}
    for edge in edges:
        etype, src, tgt = edge.get("type"), edge.get("source"), edge.get("target")
        if etype not in EDGE_TYPES:
            errors.append(f"边类型非法：{src}→{tgt}")
        # v2 形态允许跨包前置边（引用其他知识包的节点）；仅校验本包内引用的存在性。
        if (src in topic_ids or src.startswith(f"{pack.name}.") or src.startswith("core.seed.")) and src not in topic_ids:
            errors.append(f"边引用不存在的节点：{src}→{tgt}")
        if (tgt in topic_ids or tgt.startswith(f"{pack.name}.") or tgt.startswith("core.seed.")) and tgt not in topic_ids:
            errors.append(f"边引用不存在的节点：{src}→{tgt}")
        if src == tgt:
            errors.append(f"自环边：{src}")
        if etype == "prerequisite":
            prereq.setdefault(src, []).append(tgt)
    color: dict[str, int] = {}

    def dfs(node: str, stack: list[str]) -> None:
        color[node] = 1
        for nxt in prereq.get(node, []):
            if color.get(nxt) == 1:
                errors.append(f"前置关系存在环：{'→'.join(stack + [nxt])}")
            elif color.get(nxt) is None:
                dfs(nxt, stack + [nxt])
        color[node] = 2

    for node in prereq:
        if color.get(node) is None:
            dfs(node, [node])

    for topic in topics:
        for ref in topic.get("termIds", []):
            if ref not in term_ids:
                errors.append(f"术语引用不存在：{topic.get('id')}→{ref}")
        for ref in topic.get("exampleIds", []) + topic.get("exerciseIds", []):
            if ref not in example_ids:
                errors.append(f"示例引用不存在：{topic.get('id')}→{ref}")
    by_id = {e.get("id"): e for e in examples}
    for topic in topics:
        for ref in topic.get("exerciseIds", []):
            example = by_id.get(ref)
            if example and example.get("purpose") not in (None, "exercise"):
                errors.append(f"练习引用了非练习示例：{ref}")
    for term in terms:
        for ref in term.get("topicIds", []):
            if ref not in topic_ids:
                errors.append(f"术语反向引用不存在：{term.get('id')}→{ref}")
        for ref in term.get("exampleIds", []):
            if ref not in example_ids:
                errors.append(f"术语示例引用不存在：{term.get('id')}→{ref}")
        for ref in term.get("relatedTermIds", []):
            if ref not in term_ids:
                errors.append(f"相关术语引用不存在：{term.get('id')}→{ref}")
    topic_terms = {t.get("id"): set(t.get("termIds", [])) for t in topics}
    term_topics = {t.get("id"): set(t.get("topicIds", [])) for t in terms}
    for tid, refs in topic_terms.items():
        for ref in refs:
            if ref in term_topics and tid not in term_topics[ref]:
                errors.append(f"术语双向关联不一致：{tid}↔{ref}（术语未反向引用）")
    for tid, refs in term_topics.items():
        for ref in refs:
            if ref in topic_terms and tid not in topic_terms[ref]:
                errors.append(f"术语双向关联不一致：{tid}↔{ref}（节点未反向引用）")

    paths_file = pack / "content/paths.json"
    if paths_file.is_file():
        try:
            paths = json.loads(paths_file.read_text())
            if not isinstance(paths, list):
                errors.append("paths.json 必须是数组")
            else:
                path_ids: set[str] = set()
                for lp in paths:
                    pid = lp.get("id", "")
                    if not ID_RE.match(str(pid)) or pid in path_ids:
                        errors.append(f"学习路径 ID 非法或重复：{pid}")
                    path_ids.add(pid)
                    _localized(lp.get("title"), f"学习路径 {pid} title", errors)
                    if lp.get("summary") is not None:
                        _localized(lp.get("summary"), f"学习路径 {pid} summary", errors)
                    if lp.get("difficulty") is not None and lp.get("difficulty") not in DIFFICULTY:
                        errors.append(f"学习路径 {pid} difficulty 非法")
                    trefs = lp.get("topicIds")
                    if not isinstance(trefs, list) or len(trefs) < 2:
                        errors.append(f"学习路径 {pid} topicIds 至少包含 2 个节点")
                    else:
                        for ref in trefs:
                            if ref not in topic_ids:
                                errors.append(f"学习路径引用不存在的节点：{pid}→{ref}")
        except json.JSONDecodeError as error:
            errors.append(f"paths.json 无法解析：{error}")

    connected = set()
    for edge in edges:
        connected.add(edge.get("source"))
        connected.add(edge.get("target"))
    if paths_file.is_file() and isinstance(paths, list):
        for lp in paths:
            for ref in lp.get("topicIds", []):
                connected.add(ref)
    for tid in topic_ids:
        if len(topic_ids) > 1 and tid not in connected:
            errors.append(f"孤立知识节点（未接入任何边或学习路径）：{tid}")

    for ex in examples:
        if not isinstance(ex.get("code"), str) or not ex["code"].strip():
            errors.append(f"示例代码为空：{ex.get('id')}")
        if not isinstance(ex.get("language"), str) or not ex["language"].strip():
            errors.append(f"示例语言缺失：{ex.get('id')}")

    live_feed = pack / "live-feed.json"
    if live_feed.is_file():
        try:
            feed = json.loads(live_feed.read_text())
            if feed.get("packId") != manifest.get("packId"):
                errors.append("live-feed.json packId 与 manifest.json 不一致")
            if feed.get("latestVersion") != manifest.get("version"):
                errors.append("live-feed.json latestVersion 与 manifest.json 不一致")
            if not isinstance(feed.get("pollIntervalSeconds"), int) or feed["pollIntervalSeconds"] < 300:
                errors.append("live-feed.json pollIntervalSeconds 必须 >= 300")
            feed_hashes = {f.get("path"): f.get("sha256") for f in feed.get("files", [])}
            for entry in files:
                p = entry.get("path")
                if feed_hashes.get(p) != entry.get("sha256"):
                    errors.append(f"live-feed.json 文件哈希与清单不一致：{p}")
        except json.JSONDecodeError as error:
            errors.append(f"live-feed.json 无法解析：{error}")

    return errors


def self_test() -> None:
    """用临时种子包 fixture 验证校验器的正反例。"""
    import tempfile

    def build_pack(base: Path) -> Path:
        pack = base / "core.test"
        (pack / "content").mkdir(parents=True)
        topics = [
            {"id": "demo.a", "domain": "python", "difficulty": "beginner",
             "title": {"zh-CN": "节点甲", "en": "Node A"},
             "summary": {"zh-CN": "甲", "en": "A"},
             "objectives": [{"zh-CN": "目标", "en": "Goal"}],
             "termIds": ["demo.term"], "exampleIds": ["demo.example"],
             "exerciseIds": ["demo.exercise"], "estimatedMinutes": 5},
            {"id": "demo.b", "domain": "python", "difficulty": "beginner",
             "title": {"zh-CN": "节点乙", "en": "Node B"},
             "summary": {"zh-CN": "乙", "en": "B"},
             "objectives": [{"zh-CN": "目标", "en": "Goal"}],
             "termIds": ["demo.term"], "exampleIds": ["demo.example"],
             "exerciseIds": ["demo.exercise"], "estimatedMinutes": 5},
        ]
        edges = [{"type": "prerequisite", "source": "demo.a", "target": "demo.b"}]
        terms = [
            {"id": "demo.term", "termType": "concept", "displayName": "term",
             "aliases": [{"text": "术语", "locale": "zh-CN", "matchType": "alias"}],
             "localizedDefinitions": {"zh-CN": "定义", "en": "definition"},
             "exampleIds": ["demo.example"], "relatedTermIds": [],
             "topicIds": ["demo.a", "demo.b"],
             "source": "fixture", "contentVersion": "0.1.0", "reviewStatus": "aiDraft"},
        ]
        examples = [
            {"id": "demo.example", "language": "python", "languageVersion": "3.12",
             "title": {"zh-CN": "示例", "en": "Example"},
             "explanation": {"zh-CN": "解释", "en": "Explanation"},
             "code": "print(1)", "expectedOutput": "1\n", "runtimeId": "python",
             "purpose": "demo", "verificationStatus": "unverified",
             "annotations": [{"start": 0, "end": 5, "zh": "输出", "en": "print"}]},
            {"id": "demo.exercise", "language": "python", "languageVersion": "3.12",
             "title": {"zh-CN": "练习", "en": "Exercise"},
             "explanation": {"zh-CN": "练习", "en": "Exercise"},
             "code": "print(2)", "expectedOutput": "2\n", "runtimeId": "python",
             "purpose": "exercise", "verificationStatus": "unverified"},
        ]
        for name, data in (("topics", topics), ("edges", edges),
                           ("terms", terms), ("examples", examples)):
            (pack / "content" / f"{name}.json").write_text(
                json.dumps(data, ensure_ascii=False, indent=2) + "\n")
        files = []
        for rel in ("content/topics.json", "content/edges.json",
                    "content/terms.json", "content/examples.json"):
            data = (pack / rel).read_bytes()
            files.append({"path": rel, "sha256": hashlib.sha256(data).hexdigest(),
                          "sizeBytes": len(data)})
        manifest = {
            "schemaVersion": 1, "packId": "core.test", "packType": "knowledge",
            "version": "0.1.0", "title": {"zh-CN": "测试包", "en": "Test Pack"},
            "defaultLocale": "zh-CN", "locales": ["zh-CN", "en"],
            "minAppVersion": "0.1.0", "pluginApiVersion": 1,
            "entry": "content/topics.json", "dependencies": [], "files": files,
        }
        (pack / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n")
        return pack

    def mutate(pack: Path, rel: str, fn) -> None:
        target = pack / rel
        data = json.loads(target.read_text())
        fn(data)
        target.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")

    with tempfile.TemporaryDirectory() as tmp:
        base = Path(tmp)
        good = build_pack(base)
        assert validate_pack(good) == [], validate_pack(good)

        dup = build_pack(Path(tempfile.mkdtemp(dir=base)))
        mutate(dup, "content/topics.json", lambda d: d.append(dict(d[0])))
        assert any("重复" in e for e in validate_pack(dup))

        dangling = build_pack(Path(tempfile.mkdtemp(dir=base)))
        mutate(dangling, "content/topics.json", lambda d: d[0].update(termIds=["ghost.term"]))
        assert any("引用" in e or "不存在" in e for e in validate_pack(dangling))

        cycle = build_pack(Path(tempfile.mkdtemp(dir=base)))
        mutate(cycle, "content/edges.json",
               lambda d: d.append({"type": "prerequisite", "source": "demo.b", "target": "demo.a"}))
        assert any("环" in e for e in validate_pack(cycle))

        placeholder = build_pack(Path(tempfile.mkdtemp(dir=base)))
        mutate(placeholder, "manifest.json", lambda d: d["files"][0].update(sha256="LOWERCASE_SHA256_HEX"))
        assert any("占位" in e or "SHA" in e for e in validate_pack(placeholder))

        badsize = build_pack(Path(tempfile.mkdtemp(dir=base)))
        mutate(badsize, "manifest.json", lambda d: d["files"][0].update(sizeBytes=1))
        assert any("大小" in e for e in validate_pack(badsize))

        traversal = build_pack(Path(tempfile.mkdtemp(dir=base)))
        mutate(traversal, "manifest.json", lambda d: d["files"][0].update(path="../evil.json"))
        assert any("路径" in e for e in validate_pack(traversal))

        badenum = build_pack(Path(tempfile.mkdtemp(dir=base)))
        mutate(badenum, "content/topics.json", lambda d: d[0].update(difficulty="expert"))
        assert any("difficulty" in e for e in validate_pack(badenum))

        badann = build_pack(Path(tempfile.mkdtemp(dir=base)))
        mutate(badann, "content/examples.json",
               lambda d: d[0].update(annotations=[{"start": 0, "end": 999}]))
        assert any("annotations" in e or "区间" in e for e in validate_pack(badann))

        noex = build_pack(Path(tempfile.mkdtemp(dir=base)))
        mutate(noex, "content/topics.json", lambda d: d[0].update(exerciseIds=[]))
        assert any("练习" in e for e in validate_pack(noex))

        tampered = build_pack(Path(tempfile.mkdtemp(dir=base)))
        (tampered / "content/topics.json").write_text("[]")
        assert any("哈希" in e or "SHA" in e for e in validate_pack(tampered))

        backref = build_pack(Path(tempfile.mkdtemp(dir=base)))
        mutate(backref, "content/terms.json", lambda d: d[0].update(topicIds=["demo.a"]))
        assert any("双向" in e or "反向" in e for e in validate_pack(backref))


def main() -> int:
    parser = argparse.ArgumentParser(description="校验 CodeTree 内容资产")
    parser.add_argument("--self-test", action="store_true", help="只运行正反例自测")
    parser.add_argument("packs", nargs="*", help="指定知识包目录；默认扫描 content/seed/*")
    args = parser.parse_args()

    self_test()
    print("Self-test: OK")
    if args.self_test:
        return 0

    errors: list[str] = []
    errors.extend(validate_schemas())
    if args.packs:
        packs = [Path(p) for p in args.packs]
    else:
        packs = []
        for parent in (SEED, PACKS_DIR):
            if parent.is_dir():
                packs.extend(sorted(p for p in parent.iterdir() if (p / "manifest.json").is_file()))
    if not packs:
        print("Validation: FAILED")
        print("- 未找到任何知识包")
        return 1
    for pack in packs:
        for error in validate_pack(pack):
            errors.append(f"{pack.name}: {error}")
    print("Schema files:", len(SCHEMA_FILES))
    print("Packs:", len(packs))
    if errors:
        print("Validation: FAILED")
        for error in errors:
            print("- " + error)
        return 1
    print("Validation: OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
