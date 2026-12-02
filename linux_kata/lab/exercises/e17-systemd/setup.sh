#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

# Remove everything from a previous run
for u in kata-quotes.service kata-report.service kata-legacy.service kata-cleanup.timer kata-cleanup.service; do
    systemctl unmask "$u" &>/dev/null
    systemctl disable --now "$u" &>/dev/null
    systemctl reset-failed "$u" &>/dev/null
    rm -rf "/etc/systemd/system/$u" "/etc/systemd/system/$u.d" "/usr/lib/systemd/system/$u"
done
rm -rf /var/lib/kata-report /var/lib/kata-cleanup
ensure_user quotes
fresh_dirs

# The application the student turns into a service
cat > /usr/local/bin/kata-quotes <<'PY'
#!/usr/bin/env python3
# Tiny HTTP service: GET / returns a quote. Port from $PORT (default 8091).
import http.server, os, pwd, socketserver
port = int(os.environ.get("PORT", "8091"))
user = pwd.getpwuid(os.getuid()).pw_name

class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = f"Talk is cheap. Show me the code. (served by {user} on port {port})\n".encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)
    def log_message(self, fmt, *a):
        print("request:", fmt % a, flush=True)

print(f"kata-quotes starting on port {port} as {user}", flush=True)
socketserver.TCPServer.allow_reuse_address = True
socketserver.TCPServer(("127.0.0.1", port), H).serve_forever()
PY

# A one-shot report job whose unit has a typo in ExecStart
cat > /usr/local/bin/kata-report <<'SH'
#!/bin/sh
mkdir -p /var/lib/kata-report
{
    echo "report generated $(date -u +%FT%TZ)"
    echo "invocation $INVOCATION_ID"
    echo "load: $(cut -d' ' -f1-3 /proc/loadavg)"
} > /var/lib/kata-report/report.txt
echo "report written"
SH
cat > /etc/systemd/system/kata-report.service <<'UNIT'
[Unit]
Description=Kata daily report

[Service]
Type=oneshot
ExecStart=/usr/local/bin/kata-reprot
UNIT

# A legacy agent that must never run again, installed like a package would
cat > /usr/local/sbin/legacy-agent <<'SH'
#!/bin/sh
while :; do echo "legacy-agent: polling (interval $2)"; sleep "$2"; done
SH
cat > /usr/lib/systemd/system/kata-legacy.service <<'UNIT'
[Unit]
Description=Legacy polling agent (to be retired)

[Service]
ExecStart=/usr/local/sbin/legacy-agent --interval 30

[Install]
WantedBy=multi-user.target
UNIT

# The job the timer will run
cat > /usr/local/bin/kata-cleanup <<'SH'
#!/bin/sh
mkdir -p /var/lib/kata-cleanup
date -u +%FT%TZ > /var/lib/kata-cleanup/last-run
echo "cleanup done"
SH
chmod 755 /usr/local/bin/kata-quotes /usr/local/bin/kata-report /usr/local/sbin/legacy-agent /usr/local/bin/kata-cleanup

systemctl daemon-reload
systemctl enable --now kata-legacy.service &>/dev/null
systemctl start kata-report.service &>/dev/null   # fails: that's the point
give_to_student
