#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

id e14svc &>/dev/null && pkill -9 -u e14svc 2>/dev/null
ensure_user e14svc
fresh_dirs

L=/usr/local/lib/kata-e14
rm -rf $L && mkdir -p $L/www/files
echo "the-password-is-swordfish" > $L/www/secret.txt
echo "<h1>kata-web</h1>"         > $L/www/index.html
mkdir -p $L/www/docs && echo "docs: you followed the redirect" > $L/www/docs/index.html
mkdir -p /tmp/e14d && echo "payload" > /tmp/e14d/payload.txt
tar -czf $L/www/files/data.tar.gz -C /tmp/e14d payload.txt && rm -rf /tmp/e14d
(cd $L/www/files && sha256sum data.tar.gz > data.tar.gz.sha256)

cat > $L/kata-web <<'EOF'
#!/usr/bin/env python3
import http.server, socketserver, threading, socket, urllib.parse, os
open("/proc/self/comm", "w").write("kata-web")
os.chdir("/usr/local/lib/kata-e14/www")

class H(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("X-Kata-Token", "tok-7f3a91")
        super().end_headers()
    def do_POST(self):
        n = int(self.headers.get("Content-Length", 0))
        name = urllib.parse.parse_qs(self.rfile.read(n).decode()).get("name", ["nobody"])[0]
        body = f"hello {name}, your request was received\n".encode()
        self.send_response(200); self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
    def log_message(self, *a): pass

def banner():
    s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    s.bind(("127.0.0.1", 9099)); s.listen(5)
    while True:
        c, _ = s.accept(); c.sendall(b"KATA-BANNER v1.4 ready\n"); c.close()

threading.Thread(target=banner, daemon=True).start()
socketserver.TCPServer.allow_reuse_address = True
socketserver.ThreadingTCPServer(("127.0.0.1", 8088), H).serve_forever()
EOF
chmod 755 $L/kata-web

sed -i '/db\.kata\.internal/d' /etc/hosts 2>/dev/null || { grep -v 'db\.kata\.internal' /etc/hosts > /tmp/h; cat /tmp/h > /etc/hosts; }
echo "10.99.0.5   db.kata.internal db" >> /etc/hosts

spawn e14svc $L/kata-web >/dev/null
give_to_student
sleep 1
