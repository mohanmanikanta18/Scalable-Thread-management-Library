from __future__ import annotations

import argparse
import http.server
import os
from pathlib import Path


ROOT = Path(__file__).resolve().parent


def main() -> int:
    parser = argparse.ArgumentParser(description="Start the ThreadMaster project site.")
    parser.add_argument("--host", default="127.0.0.1", help="Host interface to bind.")
    parser.add_argument("--port", type=int, default=8000, help="Port to listen on.")
    args = parser.parse_args()

    os.chdir(ROOT)
    handler = http.server.SimpleHTTPRequestHandler

    with http.server.ThreadingHTTPServer((args.host, args.port), handler) as server:
        print(f"Serving ThreadMaster at http://{args.host}:{args.port}/index.html")
        print("Press Ctrl+C to stop the server.")
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            print("\nServer stopped.")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
