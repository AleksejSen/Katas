# Hints: system monitoring

1. `uname -r`
2. `nproc`
3. `free -m | awk '/^Mem:/ {print $2}'`
4. `df -T /`. The type is the second column of the second line.
5. `du -sk ~/practice/e13/data | cut -f1`
6. `cd ~/practice/e13/data && du -s * | sort -rn | head -n 3`, then keep
   only the names (`awk '{print $2}'`).
7. `. /etc/os-release; echo "$PRETTY_NAME"`
8. `pgrep -x reportgen | sort -n`
9. `ps -o user= -C cruncher`
10. `ps aux --sort=-%cpu | head -n 2`, or `top -b -n1`. Keep only the PID.
11. `ps -o ppid= -C worker-a`
12. `pgrep -u e13svc | wc -l` (or `pgrep -c -u e13svc`)
13. `ps -o rss= -C memhog`
14. `sudo renice -n 15 -p <PID>`
15. `sudo pkill -x reportgen`. TERM is the default signal.
16. `kill -STOP PID` pauses, `kill -CONT PID` resumes (with `sudo`: it is
    another user's process). `ps -o stat= -C cruncher` shows `T` = stopped.
17. `/proc/PID/fd/` holds one symlink per open file. `sudo ls -l` on it,
    with the PID from `pgrep -x memhog`.
