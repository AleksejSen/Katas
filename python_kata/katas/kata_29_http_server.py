# Kata: HTTP Server - Brief code, verbose comments
#
# A click counter: GET / shows a number and a button, the button sends
# POST /click which adds one. By default the kata starts the server in a
# background thread and talks to it with urllib. For a real browser:
#
#   python3 kata_29_http_server.py server     # then open http://localhost:8080/
#
# Key concepts:
# - A handler class with do_GET / do_POST; a NEW handler object per request
# - Response order: send_response -> send_header... -> end_headers -> wfile.write
# - self.path is the URL path; routing is just comparing it
# - GET reads, POST changes. Answer a POST with a 303 redirect so a browser
#   refresh doesn't submit again
# - ThreadingHTTPServer handles requests in threads, so shared state needs a Lock
#
# THEORY
#
# HTTP is text over TCP
#   A request and a response, as they travel over the socket from kata 28:
#       POST /click HTTP/1.1            HTTP/1.1 303 See Other
#       Host: 127.0.0.1:8080            Location: /
#       Content-Length: 0               Content-Length: 0
#       <blank line>                    <blank line>
#       <body>                          <body>
#   Start line, headers, a blank line, then the body. Content-Length (or
#   chunked encoding) tells the reader where the body ends: HTTP's framing.
#
# Methods and status codes
#   GET is safe and idempotent: browsers and proxies may cache, prefetch or
#   retry it, so it must never change data. POST changes things and is not
#   idempotent. PUT and DELETE are idempotent: repeating them has the same
#   effect as once. Status classes: 2xx success, 3xx redirect, 4xx the client
#   got it wrong, 5xx the server failed.
#
# Stateless
#   Each request stands alone; the server doesn't remember the client. State
#   lives on the server (the count here, usually a database) or travels with
#   every request in cookies or tokens.
#
# Post/Redirect/Get
#   After a POST the server answers 303 + Location. The browser then GETs that
#   page, so the last request in its history is a harmless GET and a refresh
#   doesn't submit the form again.
#
# The handler model
#   http.server reads and parses the request, creates a NEW handler object and
#   calls do_<METHOD>(). ThreadingHTTPServer uses one thread per request
#   (kata 26), so shared module-level state needs a Lock.
#
# Content-Type and escaping
#   Content-Type (a MIME type) tells the browser how to treat the bytes. Any
#   user-supplied text placed in HTML must go through html.escape(), otherwise
#   it can inject scripts (XSS).
#
# Production
#   http.server is for learning and local tools: few security checks, no TLS by
#   default. Real apps use the WSGI interface (PEP 3333: app(environ,
#   start_response)) via Flask or Django behind gunicorn, or ASGI for async
#   (FastAPI on uvicorn). Clients: urllib in the standard library, or requests
#   / httpx.

import json
import sys
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.request import Request, urlopen

count = 0  # Module level: handler objects don't live past one request
lock = threading.Lock()

PAGE = """<!DOCTYPE html>
<html><body style="font-family: sans-serif; text-align: center">
  <h1>{count}</h1>
  <form action="/click" method="post"><button>Click me</button></form>
</body></html>
"""


class Handler(BaseHTTPRequestHandler):
    def reply(self, status: int, body: str, content_type: str) -> None:
        data = body.encode()  # Sockets send bytes
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()  # Blank line between headers and body
        self.wfile.write(data)

    def do_GET(self) -> None:
        if self.path == "/":
            self.reply(200, PAGE.format(count=count), "text/html")
        elif self.path == "/api/count":
            self.reply(200, json.dumps({"count": count}), "application/json")
        else:
            self.reply(404, "not found", "text/plain")

    def do_POST(self) -> None:
        global count
        if self.path != "/click":
            self.reply(404, "not found", "text/plain")
            return
        with lock:  # `count += 1` from two threads at once could lose a click
            count += 1
        self.send_response(303)          # "Done, now GET this:"
        self.send_header("Location", "/")
        self.end_headers()

    def log_message(self, format: str, *args) -> None:
        print(f"  [server] {format % args}")


def fetch(url: str, method: str = "GET") -> str:
    req = Request(url, method=method, data=b"" if method == "POST" else None)
    with urlopen(req) as resp:  # Follows the 303 by itself
        return resp.read().decode()


if __name__ == "__main__":
    print("=== HTTP Server Kata ===\n")
    if sys.argv[1:] == ["server"]:
        print("http://localhost:8080/  (Ctrl+C to stop)")
        ThreadingHTTPServer(("127.0.0.1", 8080), Handler).serve_forever()

    server = ThreadingHTTPServer(("127.0.0.1", 0), Handler)  # Port 0: any free port
    base = f"http://127.0.0.1:{server.server_address[1]}"
    threading.Thread(target=server.serve_forever, daemon=True).start()

    print(f"[client] GET /api/count -> {fetch(base + '/api/count')}")
    for _ in range(3):
        fetch(base + "/click", "POST")
    print(f"[client] after 3 clicks -> {fetch(base + '/api/count')}")
    page = fetch(base + "/")
    print(f"[client] page shows: {page.split('<h1>')[1].split('</h1>')[0]}")
    server.shutdown()
