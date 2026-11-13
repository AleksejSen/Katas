# Solution: disk full

```bash
# 1. df vs du
df -h /
sudo du -shx / 2>/dev/null

# 2 + 3. deleted but still open
sudo lsof +L1
sudo lsof +L1 | awk '/debug.log/ {print $2}' | head -1 > ~/answers/07-pid.txt
PID=$(cat ~/answers/07-pid.txt)
sudo ls -l /proc/$PID/fd
echo /var/log/app/debug.log > ~/answers/07-file.txt

# 4. truncate through the file descriptor
FD=$(sudo ls -l /proc/$PID/fd | awk '/debug.log \(deleted\)/ {print $9}')
sudo truncate -s 0 /proc/$PID/fd/$FD
sudo ls -lL /proc/$PID/fd/$FD        # size now 0
df -h /                              # space is back

# 5. count session files
find /var/cache/app/sessions -type f | wc -l > ~/answers/07-sessions.txt

# 6. delete old ones safely
find /var/cache/app/sessions -type f -mtime +2 | wc -l      # preview count
sudo find /var/cache/app/sessions -type f -mtime +2 -delete
```

Alternative for 4 if a restart **were** allowed: restarting (or killing) the
process closes the file and the kernel frees the space immediately.
