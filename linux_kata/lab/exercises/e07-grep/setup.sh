#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P"

cat > server.log <<'EOF'
2024-05-02 00:00:01 INFO  starting shop-api v2.4.1 on 0.0.0.0:8080
2024-05-02 00:00:02 DEBUG config loaded from /etc/shop/app.yml
2024-05-02 00:00:02 INFO  connected to db 10.0.3.15:5432
2024-05-02 00:01:10 INFO  GET /health from 10.0.0.2 200
2024-05-02 00:03:44 WARN  slow query (1450ms) from 10.0.3.15
2024-05-02 00:05:12 INFO  [cache.redis] hit ratio 0.93
2024-05-02 00:05:13 WARN  [cache.*] wildcard invalidation requested by 192.168.1.50
2024-05-02 00:07:00 ERROR upstream Timeout talking to payments 172.16.4.20
2024-05-02 00:07:01 INFO  retrying payments call
2024-05-02 00:07:31 ERROR upstream TIMEOUT talking to payments 172.16.4.20
2024-05-02 00:08:00 WARN  login failed for user=admin from 203.0.113.77
2024-05-02 00:08:01 WARN  login failed for user=admin from 203.0.113.77
2024-05-02 00:08:02 WARN  login failure threshold reached for 203.0.113.77
2024-05-02 00:08:05 INFO  healthcheck fail count=0
2024-05-02 00:09:00 DEBUG gc pause 12ms
2024-05-02 00:10:15 ERROR worker crashed
Traceback (most recent call last):
  File "/srv/shop/worker.py", line 88, in run
    order = queue.pop()
IndexError: pop from empty list
2024-05-02 00:10:16 INFO  worker restarted
2024-05-02 00:11:00 WARN  [cache.*] flush took 800ms
2024-05-02 00:12:30 DEBUG request id=81723 timeout=30s
2024-05-02 00:14:02 ERROR db pool exhausted (10.0.3.15)
2024-05-02 00:14:03 CRIT  panic: runtime error: invalid memory address
2024-05-02 00:14:03 INFO  supervisor restarting process
2024-05-02 00:15:00 INFO  [cache.redis] reconnected
2024-05-02 00:16:40 WARN  disk /var at 91% on 10.0.0.9
2024-05-02 00:17:20 ERROR job export failed: fail fast enabled
Traceback (most recent call last):
  File "/srv/shop/export.py", line 12, in main
    write_csv(rows)
PermissionError: [Errno 13] Permission denied: '/data/export.csv'
2024-05-02 00:18:00 INFO  GET /health from 10.0.0.2 200
2024-05-02 00:19:59 CRIT  kernel panic averted, memory pressure high
2024-05-02 00:20:00 INFO  shutting down
EOF

cat > nginx.conf <<'EOF'
# nginx config for shop
# managed by hand, sorry

user www-data;
worker_processes auto;

events {
    # tune for 2 cores
    worker_connections 1024;
}

http {
    #gzip on;
    sendfile on;

    server {
        listen 80;
        server_name shop.example.com;
        # TODO: add TLS
        root /srv/shop/public;
    }
}
EOF

cat > contacts.txt <<'EOF'
Ops on call: ops@example.com, phone +46 8 123 45 67
Anna Berg <anna.berg@shop.example.com>
billing: invoices@example.org / backup contact anna.berg@shop.example.com
security reports -> security+reports@example.com
not an address: user@localhost or @handle
Lars (lars_92@mail.example.net) prefers phone
EOF

mkdir -p src/app src/web/static src/tests
cat > src/app/db.py <<'EOF'
import os
DB_PASSWORD = os.environ.get("DB_PASSWORD")   # TODO: use a secrets manager
def connect(password=DB_PASSWORD):
    pass
EOF
cat > src/app/auth.py <<'EOF'
def check(user, password):
    # compare hashes, never plain text
    return hash(password) == user.password_hash
EOF
cat > src/app/util.py <<'EOF'
def slug(s):
    return s.lower().replace(" ", "-")
EOF
cat > src/web/app.js <<'EOF'
// TODO: remove debug logging
const password = document.querySelector('#password');
EOF
echo "body { color: red } /* TODO dark mode */" > src/web/static/site.css
cat > src/tests/test_auth.py <<'EOF'
def test_wrong_Password():
    assert not check(user, "nope")
EOF
echo "PASSWORD=changeme" > src/.env

# access.log: 300 combined-format lines, deterministic statuses
awk 'BEGIN {
    split("200 200 200 304 200 404 200 500 200 301 200 503 200 200 502 403 200", st, " ")
    split("/ /cart /api/items /login /static/app.js /api/pay /admin", pth, " ")
    for (i = 1; i <= 300; i++) {
        ip = "10.1." (i % 7) "." (i * 13 % 250 + 1)
        printf "%s - - [02/May/2024:10:%02d:%02d +0000] \"GET %s HTTP/1.1\" %s %d \"-\" \"curl/8.5\"\n", ip, int(i / 60), i % 60, pth[i % 7 + 1], st[(i * 7) % 17 + 1], i * 37 % 5000
    }
}' > access.log
printf '%s\n' 203.0.113.77 192.168.1.50 > blocklist.txt

give_to_student
