"""Tiny HTTP backend shared by all system design katas.

Standard library only, plus psycopg when DATABASE_URL points at Postgres.
Every response is JSON and names the server that answered, so you can
see load balancing, failover and caching from the outside with curl.

Endpoints:
  GET /              who answered, client address, X-Forwarded-For
  GET /health        liveness check, always 200 while the process runs
  GET /visits        insert a row into the database, return the total count
  GET /slow?ms=2000  sleep before answering (timeouts, least_conn)
  GET /cpu?work=N    burn CPU with N sha256 rounds (scaling)
  GET /fail          always 500 (health checks, proxy_next_upstream)
  GET /crash         kill the process with exit code 1 (restart policies)
"""

import hashlib
import json
import os
import signal
import socket
import sqlite3
import sys
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

PORT = int(os.environ.get("PORT", "8000"))
DATABASE_URL = os.environ.get("DATABASE_URL", "sqlite:///data/app.db")
SERVER = os.environ.get("SERVER_NAME") or socket.gethostname()
STARTED = time.time()


class Store:
    """Visit counter in SQLite (file in the container) or Postgres (separate server)."""

    def __init__(self, url):
        self.url = url
        self.kind = "postgres" if url.startswith("postgres") else "sqlite"
        self.ready = False
        self.lock = threading.Lock()

    def connect(self):
        if self.kind == "postgres":
            import psycopg

            return psycopg.connect(self.url, connect_timeout=3, autocommit=True)
        path = urlparse(self.url).path  # sqlite:///data/app.db -> /data/app.db
        os.makedirs(os.path.dirname(path), exist_ok=True)
        conn = sqlite3.connect(path, timeout=5)
        conn.isolation_level = None  # autocommit, like the Postgres connection
        return conn

    def init(self, conn):
        if self.ready:
            return
        with self.lock:
            if self.kind == "postgres":
                # Advisory lock: several app servers may start at the same moment.
                conn.execute("SELECT pg_advisory_lock(42)")
                conn.execute(
                    "CREATE TABLE IF NOT EXISTS visits ("
                    " id BIGSERIAL PRIMARY KEY, server TEXT NOT NULL,"
                    " at TIMESTAMPTZ NOT NULL DEFAULT now())"
                )
                conn.execute("SELECT pg_advisory_unlock(42)")
            else:
                conn.execute(
                    "CREATE TABLE IF NOT EXISTS visits ("
                    " id INTEGER PRIMARY KEY AUTOINCREMENT, server TEXT NOT NULL,"
                    " at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP)"
                )
            self.ready = True

    def visit(self):
        mark = "%s" if self.kind == "postgres" else "?"
        conn = self.connect()
        try:
            self.init(conn)
            conn.execute(f"INSERT INTO visits (server) VALUES ({mark})", (SERVER,))
            return conn.execute("SELECT count(*) FROM visits").fetchone()[0]
        finally:
            conn.close()


store = Store(DATABASE_URL)


class Handler(BaseHTTPRequestHandler):
    server_version = "kata-app"

    def send_json(self, status, body):
        data = json.dumps(body).encode() + b"\n"
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.send_header("X-Server", SERVER)
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        self.t0 = time.perf_counter()
        url = urlparse(self.path)
        args = parse_qs(url.query)
        arg = lambda name, default: int(args.get(name, [default])[0])
        base = {"server": SERVER}

        if url.path == "/":
            self.send_json(200, base | {
                "time": time.strftime("%H:%M:%S"),
                "client": self.client_address[0],
                "forwarded_for": self.headers.get("X-Forwarded-For"),
                "host": self.headers.get("Host"),
            })
        elif url.path == "/health":
            self.send_json(200, base | {"status": "ok", "uptime_s": round(time.time() - STARTED)})
        elif url.path == "/visits":
            try:
                self.send_json(200, base | {"db": store.kind, "visits": store.visit()})
            except Exception as e:  # database down, wrong URL, ...
                self.send_json(503, base | {"db": store.kind, "error": str(e).strip()})
        elif url.path == "/slow":
            ms = arg("ms", 2000)
            time.sleep(ms / 1000)
            self.send_json(200, base | {"slept_ms": ms})
        elif url.path == "/cpu":
            work = arg("work", 20000)
            h = b"kata"
            for _ in range(work):
                h = hashlib.sha256(h).digest()
            self.send_json(200, base | {"work": work, "ms": round((time.perf_counter() - self.t0) * 1000, 1)})
        elif url.path == "/fail":
            self.send_json(500, base | {"error": "this endpoint always fails"})
        elif url.path == "/crash":
            self.send_json(200, base | {"crashing": True})
            self.wfile.flush()
            log(f"{SERVER} crash requested, exiting with code 1")
            os._exit(1)
        else:
            self.send_json(404, base | {"error": "not found"})

    def log_request(self, code="-", size="-"):
        ms = (time.perf_counter() - getattr(self, "t0", time.perf_counter())) * 1000
        xff = self.headers.get("X-Forwarded-For") if self.headers else None
        log(f"{SERVER} {self.client_address[0]} \"{self.requestline}\" {code} {ms:.1f}ms xff={xff or '-'}")

    def log_message(self, fmt, *args):  # errors from http.server itself
        log(f"{SERVER} " + fmt % args)


def log(line):
    print(time.strftime("%Y-%m-%dT%H:%M:%S"), line, flush=True)


def main():
    # Python as PID 1 ignores SIGTERM unless it installs a handler,
    # which would make `docker stop` wait 10 s and then SIGKILL.
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
    httpd = ThreadingHTTPServer(("0.0.0.0", PORT), Handler)
    httpd.daemon_threads = True
    log(f"{SERVER} listening on :{PORT}, database={store.kind}")
    httpd.serve_forever()


if __name__ == "__main__":
    main()
