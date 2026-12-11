#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
D=$(cd "$(dirname "$0")" && pwd)
L=/usr/local/lib/kata-e29
LOG=/var/log/kata-web
OPS=/home/ops
rnd() { echo "$(( $1 + RANDOM % ($2 - $1 + 1) ))"; }
tok() { head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n' | head -c "${1:-6}"; }

bash "$D/cleanup.sh"
fresh_dirs

# Accounts and settings from an earlier run
for u in maria tom intern29 contractor; do id "$u" &>/dev/null && userdel -r "$u" &>/dev/null; done
getent group webdev >/dev/null && groupdel webdev
rm -rf /srv/webshare /etc/ssh/sshd_config.d/90-e29.conf /home/student/.ssh
systemctl restart ssh.socket &>/dev/null
crontab -u student -l 2>/dev/null | grep -v 'practice/e29' | crontab -u student -

ensure_user e29svc
ensure_user ops && echo 'ops:ops123' | chpasswd
useradd -m -s /bin/bash -G users tom
useradd -m -s /bin/bash intern29
useradd -m -s /bin/bash contractor && echo 'contractor:Contract-2026' | chpasswd

# Practice files, logs and ops's files on web02
rm -rf "$LOG" "$OPS"/{.ssh,logs,docs,uploads}
mkdir -p "$LOG"
python3 -I "$D/gen.py" "$P" "$LOG" "$OPS" > "$STATE/vars"
mkdir -p "$P/work"
chown -R ops: "$OPS"
: > "$LOG/live.log" && chown e29svc: "$LOG/live.log"

# Values the checker needs (root only)
PORT=$(rnd 8100 8999); while ss -tln | grep -q ":$PORT "; do PORT=$(rnd 8100 8999); done
cat >> "$STATE/vars" <<EOF
PORT=$PORT
DBPORT=$(rnd 5400 5499)
TOKEN=$(tok 8)
HDR=$(tok 10)
TICKET=T-$(tok 5)
CRIT=$(tok 6)
NERR=$(rnd 3 9)
CODE=$(tok 4 | tr a-f A-F)
EOF
source "$STATE/vars"
cp -a "$P" "$STATE/orig"
cp -a "$LOG" "$STATE/log"
(cd "$P" && find project -printf '%P %y %s %m %T@\n' | sort) > "$STATE/project.manifest"

# ------------------------------------------------------------ programs
rm -rf "$L" && mkdir -p "$L"
cat > "$L/kata-api" <<'PY'
#!/usr/bin/env python3
import http.server, os, socketserver, urllib.parse
open("/proc/self/comm", "w").write("kata-api")
E = os.environ
print("<6>INFO starting kata-api on port " + E["PORT"], flush=True)
for i in range(int(E["NERR"])):
    print(f"<6>INFO worker {i + 1} ready", flush=True)
    print(f"<3>ERROR db query failed (attempt {i + 1})", flush=True)
print("<2>CRIT disk quota exceeded for tenant " + E["CRIT"], flush=True)

class H(http.server.BaseHTTPRequestHandler):
    def reply(self, code, body, send=True):
        b = body.encode()
        self.send_response(code)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(b)))
        self.send_header("X-Kata-Token", E["HDR"])
        self.end_headers()
        if send:
            self.wfile.write(b)
    def route(self, send=True):
        if self.path == "/status":
            self.reply(200, f"status: ok (token {E['TOKEN']})\n", send)
        elif self.path.startswith("/admin"):
            self.reply(403, "forbidden\n", send)
        else:
            self.reply(404, "not found\n", send)
    def do_GET(self): self.route()
    def do_HEAD(self): self.route(False)
    def do_POST(self):
        n = int(self.headers.get("Content-Length", 0))
        form = urllib.parse.parse_qs(self.rfile.read(n).decode())
        if self.path == "/deploy" and "version" in form:
            self.reply(200, f"deploy accepted: version={form['version'][0]} ticket={E['TICKET']}\n")
        else:
            self.reply(400, "send the form field version=...\n")
    def log_message(self, *a): pass

socketserver.ThreadingTCPServer.allow_reuse_address = True
socketserver.ThreadingTCPServer(("127.0.0.1", int(E["PORT"])), H).serve_forever()
PY

# web02's "database": accepts connections and keeps them open
cat > "$L/kata-db29" <<'PY'
#!/usr/bin/env python3
import socket, sys, threading
open("/proc/self/comm", "w").write("kata-db29")
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("0.0.0.0", int(sys.argv[1]))); s.listen(16)
def hold(c):
    while c.recv(1024): pass
while True:
    threading.Thread(target=hold, args=(s.accept()[0],), daemon=True).start()
PY

cat > "$L/kata-web29" <<'PY'
#!/usr/bin/env python3
import http.server, socketserver
open("/proc/self/comm", "w").write("kata-web29")
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200); self.end_headers(); self.wfile.write(b"web02\n")
    def log_message(self, *a): pass
socketserver.TCPServer(("0.0.0.0", 8080), H).serve_forever()
PY

# Client on this machine that keeps a connection to web02's database open
cat > "$L/kata-sync" <<'PY'
#!/usr/bin/env python3
import socket, sys, time
open("/proc/self/comm", "w").write("kata-sync")
while True:
    try:
        c = socket.create_connection(("192.168.29.2", int(sys.argv[1])), timeout=5)
        c.settimeout(None)
        while c.recv(1024): pass
    except OSError:
        pass
    time.sleep(2)
PY

cat > "$L/kata-leak" <<'PY'
#!/usr/bin/env python3
import time
open("/proc/self/comm", "w").write("kata-leak")
hold = b"x" * (150 << 20)
while True: time.sleep(3600)
PY

cat > "$L/kata-live" <<'PY'
#!/usr/bin/env python3
import random, sys, time
open("/proc/self/comm", "w").write("kata-live")
i = 0
with open(sys.argv[1], "a") as f:
    while True:
        i += 1
        if i % 7 == 0:
            f.write(time.strftime("%H:%M:%S") + f" deploy finished, DEPLOY-CODE={sys.argv[2]}\n")
        else:
            f.write(time.strftime("%H:%M:%S") + f" heartbeat {random.randint(100, 999)}\n")
        f.flush(); time.sleep(1)
PY
chmod 755 "$L"/kata-*

cat > "$L/api.env" <<EOF
PORT=$PORT
TOKEN=$TOKEN
HDR=$HDR
TICKET=$TICKET
CRIT=$CRIT
NERR=$NERR
EOF
chmod 600 "$L/api.env"

cat > /etc/systemd/system/kata-e29-api.service <<EOF
[Unit]
Description=Kata e29 API
After=network.target

[Service]
User=e29svc
EnvironmentFile=$L/api.env
ExecStart=$L/kata-api
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl start kata-e29-api

# ------------------------------------------------------------ web02
ip netns add web02
ip link add veth-w29 type veth peer name eth0 netns web02
ip addr add 192.168.29.1/24 dev veth-w29 && ip link set veth-w29 up
ip -n web02 addr add 192.168.29.2/24 dev eth0
ip -n web02 link set eth0 up && ip -n web02 link set lo up
sed -i '/[[:space:]]web02$/d' /etc/hosts 2>/dev/null || { grep -v '[[:space:]]web02$' /etc/hosts > /tmp/h; cat /tmp/h > /etc/hosts; }
echo '192.168.29.2   web02' >> /etc/hosts

cat > /etc/ssh/kata-web02.conf <<'CONF'
# sshd of the practice host web02 (runs in the network namespace web02)
Port 22
ListenAddress 192.168.29.2
PidFile /run/kata-web02-sshd.pid
HostKey /etc/ssh/ssh_host_ed25519_key
PasswordAuthentication yes
KbdInteractiveAuthentication no
PermitRootLogin no
UsePAM yes
Subsystem sftp /usr/lib/openssh/sftp-server
CONF
mkdir -p /run/sshd
ip netns exec web02 /usr/sbin/sshd -f /etc/ssh/kata-web02.conf
setsid ip netns exec web02 "$L/kata-db29" "$DBPORT" </dev/null &>/dev/null &
setsid ip netns exec web02 "$L/kata-web29" </dev/null &>/dev/null &
sleep 0.5

spawn e29svc "$L/kata-sync" "$DBPORT" >/dev/null
spawn e29svc "$L/kata-leak" >/dev/null
spawn e29svc "$L/kata-live" "$LOG/live.log" "$CODE" >/dev/null
sleep 1
pgrep -x kata-leak > "$STATE/leak.pid"

chmod 755 "$LOG" && chmod 644 "$LOG"/*
give_to_student
