"""Visit counter: a stdlib HTTP server that stores hits in Redis.

Talks to Redis with a raw socket and the RESP protocol so no third-party
packages are needed (see python_kata/katas/kata_sockets.py).
"""

import os
import signal
import socket
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

REDIS_HOST = os.environ.get("REDIS_HOST", "localhost")
GREETING = os.environ.get("GREETING", "Hello")


def redis_incr(key: str) -> int:
    # RESP: *2\r\n$4\r\nINCR\r\n$<len>\r\n<key>\r\n  ->  reply ":<n>\r\n"
    cmd = f"*2\r\n$4\r\nINCR\r\n${len(key)}\r\n{key}\r\n".encode()
    with socket.create_connection((REDIS_HOST, 6379), timeout=2) as sock:
        sock.sendall(cmd)
        return int(sock.recv(64).strip()[1:])


class Handler(BaseHTTPRequestHandler):
    def do_GET(self) -> None:
        if self.path == "/health":
            body = b"ok\n"
        else:
            hits = redis_incr("hits")
            body = f"{GREETING} from {socket.gethostname()}! Visit #{hits}\n".encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.end_headers()
        self.wfile.write(body)


if __name__ == "__main__":
    server = ThreadingHTTPServer(("0.0.0.0", 8000), Handler)
    # docker stop sends SIGTERM: shut down cleanly instead of being killed
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
    print(f"listening on :8000, redis at {REDIS_HOST}", flush=True)
    server.serve_forever()
