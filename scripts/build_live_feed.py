#!/usr/bin/env python3
"""从指定知识包目录生成可直接部署的知识库实时更新订阅清单 live-feed.json。"""

from __future__ import annotations

import argparse
import hashlib
import json
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def build_feed(pack_dir: Path, channel: str, poll_seconds: int) -> dict:
    manifest_path = pack_dir / "manifest.json"
    if not manifest_path.is_file():
        raise FileNotFoundError(f"找不到清单文件：{manifest_path}")
    manifest = json.loads(manifest_path.read_text())

    files = []
    digest_acc = hashlib.sha256()
    for entry in manifest.get("files", []):
        rel = entry["path"]
        target = pack_dir / rel
        if not target.is_file():
            raise FileNotFoundError(f"清单引用文件不存在：{target}")
        data = target.read_bytes()
        sha = hashlib.sha256(data).hexdigest()
        digest_acc.update(sha.encode("utf-8"))
        files.append({"path": rel, "sha256": sha, "sizeBytes": len(data)})

    return {
        "feedVersion": 1,
        "packId": manifest["packId"],
        "channel": channel,
        "latestVersion": manifest["version"],
        "publishedAt": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "pollIntervalSeconds": poll_seconds,
        "etag": digest_acc.hexdigest()[:16],
        "minAppVersion": manifest["minAppVersion"],
        "deltaSupported": True,
        "rollbackSnapshotRequired": True,
        "files": files,
        "changelog": [
            f"{manifest['packId']} v{manifest['version']} 实时增量清单（支持按文件 SHA-256 差分拉取）"
        ],
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="生成知识库实时更新清单 live-feed.json")
    parser.add_argument("--pack", default="content/seed/core.seed", help="知识包目录路径")
    parser.add_argument("--channel", default="stable", choices=("stable", "beta", "offline"))
    parser.add_argument("--poll-seconds", type=int, default=3600, help="最小轮询间隔（秒，>=300）")
    parser.add_argument("--out", default="", help="输出文件路径，默认写入知识包根目录 live-feed.json")
    args = parser.parse_args()

    if args.poll_seconds < 300:
        raise ValueError("poll-seconds 不能小于 300 秒")

    pack_dir = (ROOT / args.pack).resolve()
    feed = build_feed(pack_dir, args.channel, args.poll_seconds)
    out_path = Path(args.out).resolve() if args.out else (pack_dir / "live-feed.json")
    out_path.write_text(json.dumps(feed, ensure_ascii=False, indent=2) + "\n")
    print(f"Generated: {out_path} (pack={feed['packId']}, version={feed['latestVersion']}, etag={feed['etag']})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
