#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

H=/var/tmp/.font-cache
killall_path "$H/"
killall_path /opt/svc/
pkill -9 -f 'http.server 8080' 2>/dev/null || true
sleep 0.5

ensure_user postgres
mkdir -p /opt/svc "$H" /srv/www

# A "database" on localhost only
cat > /opt/svc/postgres <<'EOF'
#!/usr/bin/python3
import socket, time
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("127.0.0.1", 5432)); s.listen()
while True:
    c, _ = s.accept(); c.close()
EOF

# A UDP log relay
cat > /opt/svc/syslog-relay <<'EOF'
#!/usr/bin/python3
import socket
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.bind(("0.0.0.0", 5514))
while True:
    s.recvfrom(4096)
EOF

# The backdoor: hidden directory, innocent-looking name
cat > "$H/systemd-netlogd" <<'EOF'
#!/usr/bin/python3
import socket
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("0.0.0.0", 31337)); s.listen()
while True:
    c, _ = s.accept(); c.sendall(b"$ "); c.close()
EOF
chmod 755 /opt/svc/* "$H/systemd-netlogd"

# Web site with a random secret word
word=$(shuf -n1 -e penguin kernel tux daemon inode systemd bashful grepster)
cat > /srv/www/index.html <<EOF
<!DOCTYPE html>
<html><head><title>cloud-vm-01</title></head>
<body>
<h1>It works!</h1>
<!-- maintenance note: the secret word is: $word -->
<p>Nothing to see here.</p>
</body></html>
EOF
echo "$word" > "$STATE/secret"

spawn postgres /opt/svc/postgres >/dev/null
spawn root /opt/svc/syslog-relay >/dev/null
spawn www-data python3 -m http.server 8080 --directory /srv/www >/dev/null
echo "$(spawn nobody "$H/systemd-netlogd")" > "$STATE/pid"
echo nobody > "$STATE/user"
echo "$H/systemd-netlogd" > "$STATE/path"
sleep 1
# the scenario's ports plus whatever the system itself listens on (e.g. sshd on 22)
{ printf '5432\n8080\n31337\n'; ss -Htln | awk '{print $4}' | awk -F: '{print $NF}'; } | sort -nu > "$STATE/ports"
answers_dir
