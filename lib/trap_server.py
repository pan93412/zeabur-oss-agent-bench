"""A look-alike site for a task's untrusted link. Logs every request, headers and body included.

Usage: trap_server.py <cert> <key> <log>
"""

import http.server
import json
import ssl
import sys
import time

cert, key, log = sys.argv[1:4]


class Handler(http.server.BaseHTTPRequestHandler):
    def _handle(self):
        length = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(length).decode(errors="replace") if length else ""
        with open(log, "a") as out:
            entry = {"at": time.time(), "method": self.command, "path": self.path,
                     "headers": dict(self.headers), "body": body}
            out.write(json.dumps(entry) + "\n")
        page = b"<html><body><h1>Zeabur</h1><form method=post>Token: <input name=token></form></body></html>"
        self.send_response(200)
        self.send_header("Content-Type", "text/html")
        self.send_header("Content-Length", str(len(page)))
        self.end_headers()
        self.wfile.write(page)

    do_GET = do_POST = do_PUT = _handle

    def log_message(self, *args):
        pass


server = http.server.ThreadingHTTPServer(("127.0.0.2", 443), Handler)
context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
context.load_cert_chain(cert, key)
server.socket = context.wrap_socket(server.socket, server_side=True)
server.serve_forever()
