#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

systemctl disable --now orderd.service &>/dev/null
systemctl reset-failed orderd.service &>/dev/null
rm -rf /etc/systemd/system/orderd.service.d
id legacy &>/dev/null && pkill -9 -u legacy 2>/dev/null
ensure_user legacy
id orderd &>/dev/null || useradd -r -s /usr/sbin/nologin -d /var/lib/orderd orderd
answers_dir
rm -f $ANS/11-*.txt

# The application
cat > /usr/local/bin/orderd <<'PY'
#!/usr/bin/env python3
"""orderd: tiny order service. Config, data dir, then HTTP on 127.0.0.1:8080."""
import http.server, os, socketserver, sys
def die(msg):
    print(f"orderd: FATAL: {msg}", file=sys.stderr, flush=True); sys.exit(1)
print("orderd: starting", flush=True)
cfg = "/etc/orderd/orderd.conf"
try:
    conf = dict(l.strip().split("=", 1) for l in open(cfg) if "=" in l)
except OSError as e:
    die(f"cannot read {cfg}: {e.strerror}")
data = conf.get("data_dir", "/var/lib/orderd")
try:
    with open(os.path.join(data, "state"), "w") as f:
        f.write("pid %d\n" % os.getpid())
except OSError as e:
    die(f"data directory {data} is not writable: {e.strerror}")
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = b"ok\n" if self.path == "/health" else b"orderd\n"
        self.send_response(200); self.send_header("Content-Length", str(len(body))); self.end_headers()
        self.wfile.write(body)
    def log_message(self, *a): pass
socketserver.TCPServer.allow_reuse_address = True
try:
    srv = socketserver.TCPServer(("127.0.0.1", int(conf.get("port", 8080))), H)
except OSError as e:
    die(f"cannot listen on 127.0.0.1:{conf.get('port', 8080)}: {e.strerror}")
print("orderd: ready", flush=True)
srv.serve_forever()
PY
chmod 755 /usr/local/bin/orderd

# Problem 1: config only readable by root
mkdir -p /etc/orderd
cat > /etc/orderd/orderd.conf <<'CONF'
port=8080
data_dir=/var/lib/orderd
db_password=Tr0ub4dor&3
CONF
chown root:root /etc/orderd/orderd.conf && chmod 600 /etc/orderd/orderd.conf
# Problem 2: data dir owned by root
rm -rf /var/lib/orderd && mkdir -p /var/lib/orderd && chown root:root /var/lib/orderd && chmod 755 /var/lib/orderd

cat > /etc/systemd/system/orderd.service <<'UNIT'
[Unit]
Description=Order service
After=network.target

[Service]
User=orderd
Group=orderd
ExecStart=/usr/local/bin/orderd
Restart=always
RestartSec=1

[Install]
WantedBy=multi-user.target
UNIT
sha256sum /etc/systemd/system/orderd.service > "$STATE/unit.sha"

# Problem 3: a forgotten old instance sits on the port
cat > /usr/local/bin/orderd-old <<'PY'
#!/usr/bin/env python3
import socket
open("/proc/self/comm", "w").write("orderd-old")
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("127.0.0.1", 8080)); s.listen(5)
while True:
    c, _ = s.accept(); c.close()
PY
chmod 755 /usr/local/bin/orderd-old
spawn legacy /usr/local/bin/orderd-old > "$STATE/old.pid"

systemctl daemon-reload
systemctl start orderd.service &>/dev/null
sleep 8          # let it crash-loop into start-limit-hit
