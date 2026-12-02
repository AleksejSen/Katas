# Hints: performance troubleshooting

1. `vmstat 1 5 > ~/answers/e24/q1`. The first line is the average since
   boot; the following lines are the live samples.
2. `mpstat -P ALL 1 3`: the core with `%idle` near 0. Alternatives: `top`,
   then press `1`; or `ps -o pid,psr,pcpu,comm -u e24svc` (psr = the
   core a process last ran on).
3. `sudo pidstat -d 1 5`: column `kB_wr/s`. (`iotop` is another option,
   when installed.)
4. `sudo lsof -p PID` or `sudo ls -l /proc/PID/fd`. `lsof -c NAME` selects
   by command name.
5. `sudo strace -p PID` shows the system call it hangs in (Ctrl+C to
   detach). Look for `connect(...)`: `sin_port=htons(...)` and
   `inet_addr("...")`. `ss -tnp` shows the connection attempt too, in
   state `SYN-SENT`.
6. `strace kata-hunter`. Too much output? `strace -e trace=openat
   kata-hunter`. Errors like `ENOENT` (No such file or directory) are the
   interesting lines. Then `sudo mkdir -p DIR` and `sudo tee FILE`.
7. `pidstat -r 1 5` (RSS column, watch it grow), or run
   `ps -o pid,rss,comm -u e24svc` a few times. `sudo pkill -x NAME`.
8. Look at your strace output from task 6: the name before the `(`.
9. `taskset -pc CPULIST PID` changes the affinity of a running process;
   `taskset -pc PID` shows it.
10. `strace -T` appends `<seconds>` to every line: the time spent in that
    call. Look for the big number. `-tt` adds a clock time in front.
