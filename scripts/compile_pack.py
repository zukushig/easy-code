#!/usr/bin/env python3
"""Compile Markdown+YAML micro-lesson sources into CodeTree v1+v2 JSON packs."""
import argparse
import hashlib
import json
import re
from pathlib import Path
import yaml


def parse_frontmatter(text: str):
    m = re.match(r"^---\s*\n(.*?)\n---\s*\n(.*)$", text, re.S)
    if not m:
        raise ValueError("Missing YAML frontmatter delimited by ---")
    meta = yaml.safe_load(m.group(1)) or {}
    body = m.group(2)
    return meta, body


def split_sections(body: str):
    sections = {}
    current = None
    buf = []
    for line in body.splitlines():
        hm = re.match(r"^##\s+([a-zA-Z0-9_-]+)\s*$", line.strip())
        if hm:
            if current is not None:
                sections[current] = "\n".join(buf).strip()
            current = hm.group(1).lower()
            buf = []
        elif current is not None:
            buf.append(line)
    if current is not None:
        sections[current] = "\n".join(buf).strip()
    return sections


def extract_code_block(section_text: str):
    m = re.search(r"```([a-zA-Z0-9_-]*)\n(.*?)\n```", section_text, re.S)
    if not m:
        raise ValueError(f"Expected fenced code block in section: {section_text[:60]}")
    return (m.group(1) or "python").strip(), m.group(2)


def parse_predict(section_text: str):
    lang, code = extract_code_block(section_text)
    options = []
    for line in section_text.splitlines():
        om = re.match(r"^\s*-\s*\[([ xX])\]\s*(.+?)\s*\|\s*(.+)$", line)
        if om:
            options.append({
                "label": om.group(2).strip(),
                "isCorrect": om.group(1).lower() == "x",
                "feedback": om.group(3).strip(),
            })
    if len(options) < 2 or not any(o["isCorrect"] for o in options):
        raise ValueError("predict section requires >=2 options and at least one [x] correct option")
    return {"language": lang, "code": code, "options": options}


def parse_drill(section_text: str, default_language: str = "python"):
    prompt = section_text.split("```", 1)[0].strip()
    blocks = re.findall(r"```([a-zA-Z0-9_-]*)\n(.*?)\n```", section_text, re.S)
    if not blocks:
        raise ValueError(f"Expected fenced code block in section: {section_text[:60]}")
    drill_lang = (blocks[0][0] or default_language or "python").strip()
    starter_code = blocks[0][1]
    solution_code = blocks[1][1] if len(blocks) >= 2 else None

    exp_m = re.search(r"^Expected:\s*(.+)$", section_text, re.M)
    if not exp_m:
        raise ValueError("drill section missing 'Expected: ...' line")
    expected = exp_m.group(1).replace("\\n", "\n") + "\n"

    val_m = re.search(r"^Validation:\s*(exact|contains|regex)\s*$", section_text, re.M)
    validation_mode = val_m.group(1) if val_m else "exact"

    hints = [m.group(1).strip() for m in re.finditer(r"^Hint:\s*(.+)$", section_text, re.M)]
    if not hints:
        raise ValueError("drill section requires at least one 'Hint: ...' line")
    out = {
        "language": drill_lang,
        "prompt": prompt,
        "starterCode": starter_code,
        "expectedOutput": expected,
        "validationMode": validation_mode,
        "hints": hints,
    }
    if solution_code is not None:
        out["solutionCode"] = solution_code
    return out


def parse_review(section_text: str):
    qm = re.search(r"^Q:\s*(.+)$", section_text, re.M)
    am = re.search(r"^A:\s*(.+)$", section_text, re.M)
    if not qm or not am:
        raise ValueError("review section requires 'Q: ...' and 'A: ...'")
    return {"question": qm.group(1).strip(), "answer": am.group(1).strip()}


def compile_pack(src_dir: Path, out_dir: Path):
    meta = yaml.safe_load((src_dir / "pack.yaml").read_text(encoding="utf-8"))
    pack_id = meta["packId"]
    lessons_dir = src_dir / "lessons"
    lesson_files = sorted(lessons_dir.glob("*.md"))
    if not lesson_files:
        raise ValueError(f"No lesson markdown files found in {lessons_dir}")

    topics, edges, terms_map, examples, lessons = [], [], {}, [], []

    for lf in lesson_files:
        fm, body = parse_frontmatter(lf.read_text(encoding="utf-8"))
        sec = split_sections(body)
        for req in ("hook", "predict", "pitfall", "drill", "review"):
            if req not in sec:
                raise ValueError(f"{lf.name} missing required section '## {req}'")

        tid = fm["id"]
        title = fm["title"]
        difficulty = fm.get("difficulty", "beginner")
        prereqs = fm.get("prereq") or []
        term_list = fm.get("terms") or []

        predict = parse_predict(sec["predict"])
        drill = parse_drill(sec["drill"], default_language=predict["language"])
        review = parse_review(sec["review"])

        lessons.append({
            "schemaVersion": 2,
            "id": tid,
            "title": title,
            "difficulty": difficulty,
            "prereq": prereqs,
            "terms": term_list,
            "hook": sec["hook"],
            "predict": predict,
            "pitfall": sec["pitfall"],
            "drill": drill,
            "review": review,
        })

        ex_id = f"ex.{tid}.drill"
        term_ids = []
        for tname in term_list:
            slug = f"term.{tname}"
            term_ids.append(slug)
            if slug not in terms_map:
                terms_map[slug] = {
                    "id": slug,
                    "displayName": tname,
                    "localizedDefinitions": {"zh-CN": f"{title}相关核心概念：{tname}"},
                    "aliases": [],
                    "topicIds": [tid],
                }
            elif tid not in terms_map[slug]["topicIds"]:
                terms_map[slug]["topicIds"].append(tid)

        topics.append({
            "id": tid,
            "difficulty": difficulty,
            "title": {"zh-CN": title},
            "summary": {"zh-CN": sec["hook"]},
            "objectives": [{"zh-CN": review["question"]}],
            "termIds": term_ids,
            "exampleIds": [ex_id],
        })

        for pr in prereqs:
            edges.append({"type": "prerequisite", "source": pr, "target": tid})

        examples.append({
            "id": ex_id,
            "language": predict["language"],
            "title": {"zh-CN": f"{title} · 微练"},
            "explanation": {"zh-CN": drill["prompt"]},
            "code": drill["starterCode"],
            "expectedOutput": drill["expectedOutput"],
        })

    path_meta = meta.get("path") or {}
    paths = []
    if path_meta:
        paths.append({
            "id": path_meta["id"],
            "title": {"zh-CN": path_meta["title"]},
            "topicIds": [l["id"] for l in lessons],
            "estimatedMinutes": path_meta.get("estimatedMinutes", len(lessons) * 5),
        })

    content_out = out_dir / "content"
    content_out.mkdir(parents=True, exist_ok=True)
    outputs = {
        "topics.json": topics,
        "edges.json": edges,
        "terms.json": list(terms_map.values()),
        "examples.json": examples,
        "paths.json": paths,
        "lessons.json": lessons,
    }
    manifest_files = []
    for fname, obj in outputs.items():
        raw = json.dumps(obj, ensure_ascii=False, indent=2) + "\n"
        fp = content_out / fname
        fp.write_text(raw, encoding="utf-8")
        raw_bytes = raw.encode("utf-8")
        manifest_files.append({
            "path": f"content/{fname}",
            "sha256": hashlib.sha256(raw_bytes).hexdigest(),
            "sizeBytes": len(raw_bytes),
        })

    manifest = {
        "schemaVersion": 2,
        "packId": pack_id,
        "version": str(meta.get("version", "2.0.0")),
        "title": meta["title"],
        "defaultLocale": meta.get("defaultLocale", "zh-CN"),
        "files": manifest_files,
    }
    (out_dir / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(
        f"Compiled {pack_id}: {len(lessons)} lessons, {len(edges)} edges, "
        f"{len(terms_map)} terms, {len(examples)} examples -> {out_dir}"
    )


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--src", required=True, help="Source pack dir with pack.yaml & lessons/*.md")
    parser.add_argument("--out", required=True, help="Output pack dir for compiled JSON & manifest")
    args = parser.parse_args()
    compile_pack(Path(args.src), Path(args.out))


if __name__ == "__main__":
    main()
