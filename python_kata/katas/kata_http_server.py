# Kata: HTTP Server - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.10+
# - No external dependencies
#
# IMPORTS:
# - http.server: a tiny HTTP/1.x server built on socketserver (see kata_sockets)
# - urllib.request: the matching stdlib HTTP client, used by the demo
# - urllib.parse: split a request path into path + query string
# - json: build a small JSON API endpoint
# - threading: run the server in the background, protect shared state
# - sys: command-line mode selection
#
# A click counter web app: a page shows a number and a button, pressing the
# button sends a POST that increments it. By default the kata starts the server
# on a free port in a background thread and talks to it with urllib, so it is
# self-contained. To click the button in a real browser:
#
#   python3 kata_http_server.py server     # then open http://localhost:8080/
#   (or from another terminal: curl -i localhost:8080/  /  curl -i -X POST localhost:8080/click)
#
# Key concepts:
# - HTTP is text over TCP: request line + headers + blank line + optional body
# - BaseHTTPRequestHandler: one instance PER REQUEST, dispatches to do_GET/do_POST
# - Response = send_response(status) -> send_header(...)* -> end_headers() -> wfile.write(body)
# - Routing is just comparing self.path (after stripping the ?query part)
# - GET reads state, POST changes it
# - Post/Redirect/Get: answer a POST with 303 + Location so a browser refresh
#   re-sends a harmless GET instead of re-submitting the form
# - ThreadingHTTPServer runs each request in its own thread, so shared state
#   (the counter) needs a Lock; `count += 1` is read-modify-write, not atomic
# - Content-Length tells the client where the body ends (TCP has no boundaries)
# - The body is bytes: str.encode() on the way out, int(Content-Length) to read in

import json
import sys
import threading
from http import HTTPStatus
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.error import HTTPError
from urllib.parse import parse_qs, urlsplit
from urllib.request import Request, urlopen

HOST, PORT = "127.0.0.1", 8080

# === Shared state ===
# Lives in the module, not the handler: a new handler object is created for
# every request, so anything stored on `self` is gone once the response is sent.
click_count = 0
count_lock = threading.Lock()

# Doubled braces {{ }} are literal braces inside an f-string; {count} is substituted.
PAGE = """<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>Python Click Counter</title>
  <style>
    body {{ font-family: sans-serif; text-align: center; margin-top: 50px; background: #f4f7f6; }}
    .card {{ background: white; padding: 30px; border-radius: 10px; display: inline-block;
             box-shadow: 0 4px 6px rgba(0,0,0,0.1); }}
    .counter {{ font-size: 48px; font-weight: bold; color: #007BFF; margin: 20px 0; }}
    button {{ padding: 12px 24px; font-size: 18px; cursor: pointer; background: #007BFF;
              color: white; border: none; border-radius: 5px; }}
    button:hover {{ background: #0056b3; }}
  </style>
</head>
<body>
  <div class="card">
    <h1>Python Click Counter</h1>
    <div class="counter">{count}</div>
    <!-- Submitting the form makes the browser send: POST /click -->
    <form action="/click" method="post"><button type="submit">Click Me!</button></form>
    <form action="/reset" method="post"><button type="submit">Reset</button></form>
  </div>
</body>
</html>
"""


class CounterHandler(BaseHTTPRequestHandler):
    # --- Small helper: every response follows the same status/headers/body order ---
    def send_body(self, status: HTTPStatus, body: str, content_type: str) -> None:
        data = body.encode("utf-8")  # Sockets carry bytes, not str
        self.send_response(status)  # Writes "HTTP/1.0 200 OK" + Server/Date headers
        self.send_header("Content-Type", f"{content_type}; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))  # Byte count, not char count
        self.end_headers()  # The blank line that separates headers from body
        self.wfile.write(data)  # wfile = the client socket, as a writable file

    def redirect(self, location: str) -> None:
        # 303 See Other: "the POST worked, now GET this URL". No body needed.
        self.send_response(HTTPStatus.SEE_OTHER)
        self.send_header("Location", location)
        self.send_header("Content-Length", "0")
        self.end_headers()

    # --- GET: read-only. Called for "GET <path> HTTP/1.1" ---
    def do_GET(self) -> None:
        url = urlsplit(self.path)  # "/api/count?pretty=1" -> path="/api/count", query="pretty=1"
        with count_lock:
            count = click_count  # Snapshot under the lock, render outside it
        if url.path == "/":
            self.send_body(HTTPStatus.OK, PAGE.format(count=count), "text/html")
        elif url.path == "/api/count":
            # parse_qs gives lists, since a key may repeat: ?a=1&a=2 -> {"a": ["1", "2"]}
            pretty = parse_qs(url.query).get("pretty") == ["1"]
            body = json.dumps({"count": count}, indent=2 if pretty else None)
            self.send_body(HTTPStatus.OK, body, "application/json")
        else:
            self.send_body(HTTPStatus.NOT_FOUND, "not found\n", "text/plain")

    # --- POST: changes state. Called for "POST <path> HTTP/1.1" ---
    def do_POST(self) -> None:
        global click_count
        # A form POST has a body (empty here). Read exactly Content-Length bytes:
        # reading "until EOF" would hang, the client keeps the connection open.
        length = int(self.headers.get("Content-Length", 0))
        self.rfile.read(length)
        path = urlsplit(self.path).path
        if path not in ("/click", "/reset"):
            self.send_body(HTTPStatus.NOT_FOUND, "not found\n", "text/plain")
            return
        with count_lock:  # Two threads doing += at once could lose a click
            click_count = click_count + 1 if path == "/click" else 0
            count = click_count
        print(f"  [server] {path} -> count = {count}")
        self.redirect("/")  # Post/Redirect/Get

    # Default logging writes an Apache-style line to stderr; prefix it to match the demo output
    def log_message(self, format: str, *args: object) -> None:
        print(f"  [server] {self.address_string()} {format % args}")


# === Client side of the demo ===
def fetch(url: str, method: str = "GET") -> tuple[int, str, str]:
    req = Request(url, method=method, data=b"" if method == "POST" else None)
    try:
        # urlopen follows the 303 automatically, so a POST returns the page it redirects to
        with urlopen(req, timeout=5) as resp:
            return resp.status, resp.headers["Content-Type"], resp.read().decode()
    except HTTPError as err:  # 4xx/5xx raise; the error object is also a response
        return err.code, err.headers["Content-Type"], err.read().decode()


def main() -> None:
    print("=== HTTP Server Kata ===\n")
    mode = sys.argv[1] if len(sys.argv) > 1 else "demo"

    if mode == "server":
        # "" would bind all interfaces (reachable from your LAN); 127.0.0.1 is local only
        with ThreadingHTTPServer((HOST, PORT), CounterHandler) as httpd:
            print(f"Click counter running at http://localhost:{PORT}/ (Ctrl+C to stop)")
            try:
                httpd.serve_forever()  # Loop: accept -> new thread -> handler -> do_XXX
            except KeyboardInterrupt:
                print("\nbye")
        return

    # Port 0 = let the OS pick a free port, so the demo never clashes with anything
    with ThreadingHTTPServer((HOST, 0), CounterHandler) as httpd:
        base = f"http://{HOST}:{httpd.server_address[1]}"
        threading.Thread(target=httpd.serve_forever, daemon=True).start()

        print("--- GET / (render the page) ---")
        status, ctype, body = fetch(base + "/")
        counter_line = next(line.strip() for line in body.splitlines() if 'class="counter"' in line)
        print(f"  [client] {status} {ctype}: {counter_line}\n")

        print("--- POST /click x3 (each answered with 303 -> GET /) ---")
        for _ in range(3):
            status, _, _ = fetch(base + "/click", "POST")
            print(f"  [client] final status after redirect: {status}")
        print()

        print("--- GET /api/count (JSON + query string) ---")
        print(f"  [client] {fetch(base + '/api/count')[2]}")
        print(f"  [client] pretty:\n{fetch(base + '/api/count?pretty=1')[2]}\n")

        print("--- 10 concurrent clicks (threads + lock) ---")
        clickers = [threading.Thread(target=fetch, args=(base + "/click", "POST")) for _ in range(10)]
        for t in clickers:
            t.start()
        for t in clickers:
            t.join()
        print(f"  [client] count is now {json.loads(fetch(base + '/api/count')[2])['count']} (expected 13)\n")

        print("--- Unknown path ---")
        status, _, body = fetch(base + "/nope")
        print(f"  [client] {status}: {body.strip()}")

        httpd.shutdown()  # Stop serve_forever (from another thread), then the with-block closes the socket


if __name__ == "__main__":
    main()
