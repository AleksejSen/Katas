# Solution: performance troubleshooting

```bash
A=~/answers/e24

vmstat 1 5 | tee $A/q1                     # 1: r ≥ 1 all the time (the cruncher), wa > 0 now and then (the writer)

mpstat -P ALL 1 3                          # 2: one core has %usr ~100, %idle ~0
ps -o pid,psr,pcpu,comm -u e24svc
ps -o psr= -C kata-cruncher | tr -d ' ' > $A/q2

sudo pidstat -d 1 5                        # 3: kata-writer has the big kB_wr/s
echo kata-writer > $A/q3
sudo lsof -c kata-writer | grep REG        # 4: the regular files it has open
sudo ls -l /proc/$(pgrep -x kata-writer)/fd
echo /var/lib/kata-e24/orders.db > $A/q4

sudo timeout 7 strace -p $(pgrep -x kata-stuck) 2>&1 | grep connect    # 5
#   connect(3, {sa_family=AF_INET, sin_port=htons(5432), sin_addr=inet_addr("10.255.255.1")}, 16) = -1 EINPROGRESS
sudo ss -tnp | grep kata-stuck             # SYN-SENT ... 10.255.255.1:5432
echo 10.255.255.1:5432 > $A/q5

kata-hunter                                # 6: fatal: configuration missing
strace -e trace=openat kata-hunter 2>&1 | grep -E 'hunter|kata' | grep ENOENT
#   openat(AT_FDCWD, "/etc/kata-hunter.conf", O_RDONLY|O_CLOEXEC) = -1 ENOENT (No such file or directory)
#   openat(AT_FDCWD, "/home/student/.kata-hunter.conf", ...) = -1 ENOENT
#   openat(AT_FDCWD, "/opt/kata/etc/hunter.d/main.conf", ...) = -1 ENOENT
echo /opt/kata/etc/hunter.d/main.conf > $A/q6
sudo mkdir -p /opt/kata/etc/hunter.d
echo mode=production | sudo tee /opt/kata/etc/hunter.d/main.conf
kata-hunter                                # config loaded: mode=production

pidstat -r -u -C 'kata-' 1 3               # 7: RSS of kata-leaky grows every second
echo kata-leaky > $A/q7
sudo pkill -x kata-leaky

echo openat > $A/q8                        # 8
sudo taskset -pc 0 $(pgrep -x kata-writer) # 9
taskset -pc $(pgrep -x kata-writer)        # current affinity list: 0
strace -T kata-slow 2>&1 | tail -n 5       # 10: the <2.00...> at the end of the line
#   clock_nanosleep(CLOCK_MONOTONIC, TIMER_ABSTIME, {...}, NULL) = 0 <2.000123>
strace -c kata-slow                        # (summary per call; counts CPU time, not waiting time)
echo clock_nanosleep > $A/q10
```

**Reading the signs:**

| Symptom | Tool | Points to |
|---|---|---|
| high load, `us`+`sy` high, `id` ~0 | `vmstat`, `mpstat` | CPU-bound: who? `top`, `pidstat -u` |
| high load, `wa` high, `b` > 0 | `vmstat`, `iostat -x` | disk-bound: who? `pidstat -d`, `iotop` |
| `si`/`so` > 0, `free` low | `vmstat`, `free` | memory pressure, swapping: `pidstat -r`, `ps --sort=-rss` |
| low CPU, low I/O, still slow | `strace -p`, `ss` | waiting: network, locks, DNS, sleeps |
