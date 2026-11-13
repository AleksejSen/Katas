#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

B=/opt/appsvc/bin
killall_path "$B/"
ensure_user appsvc
mkdir -p $B

# Runaway CPU burner that ignores SIGTERM
cat > $B/report-gen <<'EOF'
#!/usr/bin/python3
import signal
signal.signal(signal.SIGTERM, signal.SIG_IGN)
signal.signal(signal.SIGINT, signal.SIG_IGN)
x = 0
while True:
    x = (x * 31 + 7) % 1000003
EOF

# Memory hog: holds ~300 MB, exits cleanly on SIGTERM
cat > $B/cache-warmer <<'EOF'
#!/usr/bin/python3
import time
cache = bytearray(300 * 1024 * 1024)
for i in range(0, len(cache), 4096):
    cache[i] = 1          # touch every page so it really counts as RSS
while True:
    time.sleep(5)
EOF

# Backup: moderate CPU, must survive
cat > $B/backup-agent <<'EOF'
#!/usr/bin/python3
import time
while True:
    end = time.time() + 0.3
    while time.time() < end:
        pass
    time.sleep(0.4)
EOF

# Harmless background noise
cat > $B/queue-worker <<'EOF'
#!/usr/bin/python3
import time
data = bytearray(20 * 1024 * 1024)
while True:
    time.sleep(3)
EOF
chmod 755 $B/*

spawn appsvc $B/queue-worker >/dev/null
spawn appsvc $B/queue-worker >/dev/null
spawn appsvc $B/report-gen   > "$STATE/cpu"
spawn appsvc $B/cache-warmer > "$STATE/mem"
spawn root   $B/backup-agent > "$STATE/backup"
spawn www-data $B/queue-worker >/dev/null
echo appsvc > "$STATE/user"

sleep 2   # let the memory hog allocate before you start looking
answers_dir
