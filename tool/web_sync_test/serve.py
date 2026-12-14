#!/usr/bin/env python3
"""Checks whether two browsers on one Wi-Fi can connect directly (FEAT-092).

Run it, open the printed address on both devices and follow the page. The
server only serves the page, passes the two connection codes and prints the
results: the test data itself goes from browser to browser.

    python3 tool/web_sync_test/serve.py [port]
"""
import json
import socket
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

PAGE = Path(__file__).with_name("index.html")
MAX_BODY = 64 * 1024
codes = {}


class Handler(BaseHTTPRequestHandler):
    def reply(self, status, body=b"", kind="application/json"):
        self.send_response(status)
        self.send_header("Content-Type", kind)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/":
            self.reply(200, PAGE.read_bytes(), "text/html; charset=utf-8")
        elif self.path in ("/offer", "/answer"):
            code = codes.get(self.path)
            self.reply(200, code) if code else self.reply(204)
        else:
            self.reply(404)

    def do_POST(self):
        length = int(self.headers.get("Content-Length", 0))
        if length > MAX_BODY:
            self.reply(413)
            return
        body = self.rfile.read(length)
        if self.path == "/offer":
            codes.clear()
            codes["/offer"] = body
        elif self.path == "/answer":
            codes["/answer"] = body
        elif self.path == "/result":
            try:
                print(json.dumps(json.loads(body), indent=2), flush=True)
            except ValueError:
                self.reply(400)
                return
        else:
            self.reply(404)
            return
        self.reply(204)

    def log_message(self, *args):
        pass


def wifi_address():
    """The address of this computer on the local network; sends nothing."""
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as probe:
        try:
            probe.connect(("192.0.2.1", 9))
            return probe.getsockname()[0]
        except OSError:
            return "localhost"


if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8092
    server = ThreadingHTTPServer(("", port), Handler)
    print(f"Open on both devices: http://{wifi_address()}:{port}", flush=True)
    print(f"To allow the camera, open on this computer: http://localhost:{port}", flush=True)
    print("Stop with Ctrl+C. The results appear below.", flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
