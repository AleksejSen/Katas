#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

bash "$(dirname "$0")/cleanup.sh"
ensure_user e24svc
fresh_dirs
rm -rf /opt/kata/etc/hunter.d
L=/usr/local/lib/kata-e24 && mkdir -p $L /var/lib/kata-e24
chown e24svc: /var/lib/kata-e24

cat > $L/kata-cruncher <<'PY'
#!/usr/bin/env python3
open("/proc/self/comm", "w").write("kata-cruncher")
x = 0
while True:
    x = (x * 31 + 7) % 1000003
PY
cat > $L/kata-writer <<'PY'
#!/usr/bin/env python3
import os, time
open("/proc/self/comm", "w").write("kata-writer")
block = os.urandom(1 << 20)
with open("/var/lib/kata-e24/orders.db", "wb") as f:
    while True:
        for _ in range(4):
            f.write(block)
        f.flush(); os.fsync(f.fileno())
        if f.tell() > 64 << 20:
            f.seek(0); f.truncate()
        time.sleep(0.2)
PY
cat > $L/kata-stuck <<'PY'
#!/usr/bin/env python3
import socket, time
open("/proc/self/comm", "w").write("kata-stuck")
while True:
    try:
        socket.create_connection(("10.255.255.1", 5432), timeout=5)
    except OSError:
        time.sleep(1)
PY
cat > $L/kata-leaky <<'PY'
#!/usr/bin/env python3
import time
open("/proc/self/comm", "w").write("kata-leaky")
cache = []
while len(cache) < 400:
    cache.append(bytearray(1 << 20))      # 1 MiB more every 0.25 s, never freed
    time.sleep(0.25)
time.sleep(10 ** 9)
PY
# The program with the hidden config file (students run this one)
cat > /usr/local/bin/kata-hunter <<'PY'
#!/usr/bin/env python3
import os, sys
for p in ("/etc/kata-hunter.conf", os.path.expanduser("~/.kata-hunter.conf"),
          "/opt/kata/etc/hunter.d/main.conf"):
    try:
        with open(p) as f:
            print("config loaded:", f.read().strip())
            sys.exit(0)
    except OSError:
        pass
print("fatal: configuration missing", file=sys.stderr)
sys.exit(1)
PY
cat > /usr/local/bin/kata-slow <<'PY'
#!/usr/bin/env python3
import time
with open("/etc/hostname") as f:
    f.read()
time.sleep(2)          # "waiting for a lock"
print("done")
PY
chmod 755 $L/* /usr/local/bin/kata-hunter /usr/local/bin/kata-slow

cpu=$(( $(nproc) - 1 ))
echo $cpu > "$STATE/cpu"
spawn e24svc taskset -c $cpu $L/kata-cruncher >/dev/null
spawn e24svc $L/kata-writer >/dev/null
spawn e24svc $L/kata-stuck >/dev/null
spawn e24svc $L/kata-leaky >/dev/null
give_to_student
sleep 1
