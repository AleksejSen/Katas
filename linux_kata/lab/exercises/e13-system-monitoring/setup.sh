#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

id e13svc &>/dev/null && pkill -9 -u e13svc 2>/dev/null
ensure_user e13svc
fresh_dirs

# Programs with recognisable process names
L=/usr/local/lib/kata-e13
mkdir -p $L
cp /usr/bin/sleep $L/reportgen
cp /usr/bin/yes   $L/cruncher
cat > $L/worker-a <<'EOF'
#!/bin/bash
while :; do sleep 60; done
EOF
cat > $L/supervisor <<'EOF'
#!/bin/bash
/usr/local/lib/kata-e13/worker-a &
wait
EOF
cat > $L/memhog <<'EOF'
#!/usr/bin/env python3
import time
open("/proc/self/comm", "w").write("memhog")   # set the process name
data = b"\x01" * (60 * 1024 * 1024)   # 60 MiB, really touched
lock = open("/var/tmp/kata-e13/memhog.lock", "w")   # kept open: visible in /proc/PID/fd
time.sleep(10**7)
EOF
chmod 755 $L/*
rm -rf /var/tmp/kata-e13 && mkdir -p /var/tmp/kata-e13 && chown e13svc: /var/tmp/kata-e13

for i in 1 2 3; do spawn e13svc $L/reportgen 100000 >/dev/null; done
spawn e13svc timeout 3600 $L/cruncher >/dev/null      # burns one CPU for at most an hour
spawn e13svc $L/supervisor >/dev/null
spawn e13svc $L/memhog >/dev/null

# Directories with known sizes
cd "$P"
mkdir -p data/{logs,db,cache,tmp,uploads}
head -c 5000000 /dev/urandom > data/db/main.db
head -c 3000000 /dev/urandom > data/uploads/video.bin
head -c 1200000 /dev/urandom > data/logs/app.log
head -c 400000  /dev/urandom > data/cache/c.bin
head -c 1000    /dev/urandom > data/tmp/t
give_to_student
sleep 2     # let memhog allocate its memory
