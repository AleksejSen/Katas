"""HTTP server that shuts down gracefully on SIGTERM."""

import os
import signal
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORT = int(os.environ.get("PORT", "8000"))


class Handler(BaseHTTPRequestHandler):
    def do_GET(self) -> None:
        body = f"ok (uid={os.getuid()}, version={os.environ.get('APP_VERSION')})\n".encode()
        self.send_response(200)
        self.end_headers()
        self.wfile.write(body)


server = ThreadingHTTPServer(("0.0.0.0", PORT), Handler)


def shutdown(signum: int, _frame: object) -> None:
    print(f"received {signal.Signals(signum).name}, shutting down gracefully", flush=True)
    # shutdown() blocks until serve_forever exits, so call it from another thread
    threading.Thread(target=server.shutdown).start()


signal.signal(signal.SIGTERM, shutdown)
signal.signal(signal.SIGINT, shutdown)
print(f"serving on :{PORT} as uid {os.getuid()}", flush=True)
server.serve_forever()
print("bye", flush=True)
