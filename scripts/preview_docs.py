#!/usr/bin/env python3
"""启动本地只读预览服务器（仅绑定 127.0.0.1），用于浏览视觉规范页与知识库清单。"""

from __future__ import annotations

import argparse
import functools
import http.server
import socketserver
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main() -> int:
    parser = argparse.ArgumentParser(description="本地预览玄猫格致视觉规范与知识包")
    parser.add_argument("--port", type=int, default=8765, help="本地监听端口（默认 8765）")
    args = parser.parse_args()

    handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=str(ROOT))
    socketserver.TCPServer.allow_reuse_address = True
    with socketserver.TCPServer(("127.0.0.1", args.port), handler) as httpd:
        print(f"Serving {ROOT}")
        print(f"Visual Spec: http://127.0.0.1:{args.port}/design/visual-language.html")
        print(f"Live Feed:   http://127.0.0.1:{args.port}/content/seed/core.seed/live-feed.json")
        print("Press Ctrl+C to stop.")
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\nStopped.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
