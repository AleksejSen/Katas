#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

bash "$(dirname "$0")/cleanup.sh"
ip netns del app01 2>/dev/null; ip link del veth-app 2>/dev/null
rm -f /etc/ssh/sshd_config.d/90-kata.conf
systemctl restart ssh.socket &>/dev/null
fresh_dirs

# Fresh SSH state for student and deploy
rm -rf /home/student/.ssh
ensure_user deploy
echo 'deploy:deploy123' | chpasswd
rm -rf /home/deploy/.ssh /home/deploy/notes.txt /home/deploy/site

# "app01": a second host, really a network namespace with its own sshd
ip netns add app01
ip link add veth-app type veth peer name eth0 netns app01
ip addr add 192.168.88.1/24 dev veth-app && ip link set veth-app up
ip -n app01 addr add 192.168.88.2/24 dev eth0
ip -n app01 link set eth0 up && ip -n app01 link set lo up
sed -i '/[[:space:]]app01$/d' /etc/hosts 2>/dev/null || { grep -v '[[:space:]]app01$' /etc/hosts > /tmp/h; cat /tmp/h > /etc/hosts; }
echo '192.168.88.2   app01' >> /etc/hosts

cat > /etc/ssh/kata-app01.conf <<'CONF'
# sshd of the practice host app01 (runs in the network namespace app01)
Port 22
ListenAddress 192.168.88.2
PidFile /run/kata-app01-sshd.pid
HostKey /etc/ssh/ssh_host_ed25519_key
PasswordAuthentication yes
KbdInteractiveAuthentication no
PermitRootLogin no
UsePAM yes
AllowTcpForwarding yes
Subsystem sftp /usr/lib/openssh/sftp-server
CONF
mkdir -p /run/sshd
ip netns exec app01 /usr/sbin/sshd -f /etc/ssh/kata-app01.conf

# A dashboard on app01 that only listens on app01's own localhost
L=/usr/local/lib/kata-e22 && mkdir -p $L
cat > $L/kata-dashboard <<'PY'
#!/usr/bin/env python3
import http.server, socketserver
open("/proc/self/comm", "w").write("kata-dashboard")
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = b"app01 dashboard: all systems nominal (token tun-5e7b)\n"
        self.send_response(200); self.send_header("Content-Length", str(len(body))); self.end_headers()
        self.wfile.write(body)
    def log_message(self, *a): pass
socketserver.TCPServer(("127.0.0.1", 8300), H).serve_forever()
PY
chmod 755 $L/kata-dashboard
setsid ip netns exec app01 $L/kata-dashboard </dev/null &>/dev/null &

mkdir -p $P/site/css /home/deploy/site
for f in index.html about.html css/site.css; do echo "new $f" > $P/site/$f; done
echo "old index"        > /home/deploy/site/index.html
echo "retired page"     > /home/deploy/site/old.html
chown -R deploy: /home/deploy/site
cat > $P/notes.txt <<'TXT'
Deployment notes for app01
- restart the app after copying the release
TXT
give_to_student
sleep 1
