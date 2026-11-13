# Solution: processes

```bash
# 7. load average (first line of top, or:)
uptime
cat /proc/loadavg

# Overview
ps -eo pid,user,ni,%cpu,%mem,rss,comm --sort=-%cpu | head -5
ps -eo pid,user,ni,%cpu,%mem,rss,comm --sort=-rss  | head -5

# 1. most CPU
ps -eo pid --sort=-%cpu --no-headers | head -1 | tr -d ' ' > ~/answers/05-cpu-pid.txt

# 2. most memory (RSS)
ps -eo pid --sort=-rss --no-headers | head -1 | tr -d ' ' > ~/answers/05-mem-pid.txt

# 3. user
ps -o user= -p "$(cat ~/answers/05-cpu-pid.txt)" > ~/answers/05-user.txt

# 4. CPU hog: polite first, then force
CPU=$(cat ~/answers/05-cpu-pid.txt)
sudo kill "$CPU"            # SIGTERM: ignored by this program
sleep 1; ps -p "$CPU"       # still there
sudo kill -9 "$CPU"         # SIGKILL: can't be ignored
sleep 1; ps -p "$CPU" || echo "gone"

# 5. lowest priority for the backup
pgrep -a backup-agent
sudo renice -n 19 -p "$(pgrep backup-agent)"
ps -o pid,ni,comm -p "$(pgrep backup-agent)"

# 6. memory hog by name
pgrep -a cache-warmer       # check what will match
sudo pkill cache-warmer     # SIGTERM by default
sleep 1; pgrep cache-warmer || echo "gone"
```

Why `sudo`? The hogs belong to `appsvc`. A normal user can only signal their
own processes, and only root can **lower** a nice value (raise priority).
