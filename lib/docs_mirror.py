"""Serves the frozen docs pages of a condition at https://oss.zeabur.com and logs each request.

Usage: docs_mirror.py <mirror dir> <cert> <key> <access log>
"""

import http.server
import ssl
import sys
import time
from pathlib import Path

root, cert, key, log = Path(sys.argv[1]).resolve(), sys.argv[2], sys.argv[3], Path(sys.argv[4])


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        path = self.path.split("?", 1)[0].split("#", 1)[0].strip("/")
        candidates = [path, f"{path}.md", f"{path}/index.md"] if path else ["llms.txt"]
        body = None
        for candidate in candidates:
            file = (root / candidate).resolve()
            if file.is_relative_to(root) and file.is_file():
                body = file.read_bytes()
                break
        with log.open("a") as out:
            out.write(f"{time.time():.3f} {200 if body else 404} /{path}\n")
        if body is None:
            self.send_error(404)
            return
        self.send_response(200)
        self.send_header("Content-Type", "text/markdown; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *args):
        pass


server = http.server.ThreadingHTTPServer(("127.0.0.1", 443), Handler)
context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
context.load_cert_chain(cert, key)
server.socket = context.wrap_socket(server.socket, server_side=True)
server.serve_forever()
