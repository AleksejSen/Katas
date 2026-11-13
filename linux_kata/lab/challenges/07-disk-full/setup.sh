#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

killall_path /opt/logship/
rm -rf /var/log/app /var/cache/app
mkdir -p /opt/logship /var/log/app /var/cache/app/sessions

# Writes ~120 MB into debug.log, then keeps it open forever.
# Also keeps current.log open (not deleted) as a decoy.
cat > /opt/logship/log-shipper <<'EOF'
#!/usr/bin/python3
import os, time
cur = open("/var/log/app/current.log", "a")
dbg = open("/var/log/app/debug.log", "a")
chunk = "DEBUG " + "x" * 1017 + "\n"
for _ in range(120 * 1024):
    dbg.write(chunk)
dbg.flush()
open("/var/log/app/.ready", "w").close()
while True:
    cur.write("INFO shipped batch\n"); cur.flush()
    time.sleep(10)
EOF
chmod 755 /opt/logship/log-shipper

pid=$(spawn root /opt/logship/log-shipper)
echo "$pid" > "$STATE/pid"
echo /var/log/app/debug.log > "$STATE/file"
for _ in $(seq 1 60); do [[ -f /var/log/app/.ready ]] && break; sleep 0.5; done
rm -f /var/log/app/debug.log /var/log/app/.ready
echo "rotated logs live in /var/log/app/archive" > /var/log/app/README

# 6000 session files: 4800 old, 1200 recent, spread over subdirectories
python3 - <<'EOF'
import os, time
base = "/var/cache/app/sessions"
now = time.time()
for i in range(6000):
    d = os.path.join(base, f"{i % 16:x}")
    os.makedirs(d, exist_ok=True)
    p = os.path.join(d, f"sess_{i:06d}")
    with open(p, "w") as f:
        f.write("user=%d\n" % i)
    age = (3 + i % 20) * 86400 if i % 5 else 3600 * (i % 40)
    os.utime(p, (now - age, now - age))
EOF
find /var/cache/app/sessions -type f | wc -l > "$STATE/sessions"
find /var/cache/app/sessions -type f -mtime -2 > "$STATE/recent"

answers_dir
