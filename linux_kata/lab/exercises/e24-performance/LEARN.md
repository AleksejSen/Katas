# Learn: performance troubleshooting

"The server is slow" has four usual causes: **CPU**, **disk I/O**,
**memory**, or **waiting** (network, locks, a slow dependency). Each has
its tell-tale numbers. Work from the overview down to the process, and
then into the process.

Tools: `uptime` / `top` (e13), and here **vmstat**, **mpstat**,
**iostat**, **pidstat**, **sar** (package sysstat), **lsof** and
**strace**.

---

## 1. The 60-second overview

```bash
uptime                   # load averages: compare with nproc
vmstat 1 5               # CPU, memory, swap, I/O, run queue: every second, 5 times
mpstat -P ALL 1 3        # per CPU core
iostat -xz 1 3           # per disk
free -h                  # memory
pidstat 1 5              # per process CPU
dmesg -T | tail          # OOM kills, disk errors (e18)
```

## 2. `vmstat`

```
$ vmstat 1 5
procs -----------memory---------- ---swap-- -----io---- -system-- ------cpu-----
 r  b   swpd   free   buff  cache   si   so    bi    bo   in   cs us sy id wa st
 2  0      0 812344  91200 3022124    0    0     5    40  310  520 12  2 85  1  0
 1  1      0 809120  91200 3025000    0    0     0 20480  900 1400  6  4 70 20  0
```

The **first line** is the average since boot. Ignore it and read the
rest.

| Column | Meaning | Worry when |
|---|---|---|
| `r` | runnable processes (running + waiting for a CPU) | > number of CPUs, constantly |
| `b` | processes blocked, usually on disk I/O | > 0 for a long time |
| `swpd` | swap in use | growing |
| `si` / `so` | swap in / out per second | **anything** but 0 for a while: memory pressure |
| `bi` / `bo` | blocks read / written per second | compare with what the disk can do |
| `in` / `cs` | interrupts / context switches per second | sudden huge jumps |
| `us` / `sy` | CPU % user / kernel | `sy` high: lots of syscalls, I/O, network |
| `id` | CPU % idle | ~0: CPU-bound |
| `wa` | CPU % waiting for I/O | > 10–20 %: disk-bound |
| `st` | stolen by the hypervisor | > 0 on a VM: noisy neighbours, too small instance |

`vmstat -S M` shows memory in MiB, `vmstat -w` uses wide columns.

## 3. CPU: `mpstat`, `pidstat -u`, `taskset`

```bash
mpstat -P ALL 1 3        # %usr %sys %iowait %irq %soft %idle per core
pidstat -u 1 5           # per process: %usr %system %CPU and the CPU it ran on
pidstat -t -p PID 1      # per thread
top                      # then: 1 = per core, P = sort by CPU, H = threads
ps -o pid,psr,pcpu,comm -u alice    # psr: the core a process last ran on
taskset -pc PID          # which cores a process may use (CPU affinity)
taskset -c 2 cmd         # start pinned to core 2
```

One core at 100 % with the others idle = a **single-threaded** hot spot.
More cores won't help it.

## 4. Disk I/O: `iostat`, `pidstat -d`

```bash
iostat -xz 1 3           # -x extended, -z hide idle devices
```

| Column | Meaning |
|---|---|
| `r/s` `w/s` | reads / writes per second (IOPS) |
| `rkB/s` `wkB/s` | throughput |
| `r_await` `w_await` | average ms per request incl. queueing: SSD < 1–2 ms, HDD ~5–15 ms |
| `aqu-sz` | average queue length |
| `%util` | % of time the device was busy (≈ 100 % = saturated, on HDDs) |

Who does the I/O?

```bash
sudo pidstat -d 1 5      # kB_rd/s kB_wr/s per process, iodelay
sudo iotop -o            # like top, only processes doing I/O (package iotop)
sudo cat /proc/PID/io    # read_bytes / write_bytes counters of one process
```

Which files?

```bash
sudo lsof -p PID                 # all open files of a process
sudo lsof -c kata-writer         # by command name
sudo lsof /var/lib/mysql/ibdata1 # who has this file open
sudo lsof +D /var/log            # everything open under a directory (slow on big trees)
sudo ls -l /proc/PID/fd          # the raw view: fd number → file
```

## 5. Memory: `free`, `pidstat -r`

```bash
free -h                          # look at "available", not "free" (cache is reclaimable)
ps -eo pid,rss,vsz,comm --sort=-rss | head   # biggest resident set
pidstat -r 1 5                   # per process: minflt/s majflt/s VSZ RSS %MEM
grep -E 'VmRSS|VmSwap' /proc/PID/status
smem -tk                         # proportional memory (PSS), package smem
```

A **leak** = RSS that only grows. Take two readings a minute apart. `majflt/s`
> 0 means pages are read back from disk/swap: memory is too small.

When memory runs out, the **OOM killer** kills the "worst" process
(`dmesg -T | grep -i 'killed process'`). `/proc/PID/oom_score_adj`
(-1000…1000) protects or sacrifices a process.

## 6. History: `sar`

`sysstat` can record all of this every 10 minutes (enable with
`ENABLED="true"` in `/etc/default/sysstat`). Then you can look at **last
night**:

```bash
sar -u                   # CPU today
sar -r                   # memory
sar -d -p                # disks
sar -n DEV               # network interfaces
sar -q                   # run queue and load
sar -u -f /var/log/sysstat/sa15     # another day (Debian: /var/log/sysstat, RHEL: /var/log/sa)
sar -u -s 02:00:00 -e 03:00:00      # a time window
sar -u 1 5               # live, like vmstat
```

## 7. Waiting: `strace`, `ss`

Low CPU, little I/O, still slow, or "it just hangs": the process is
**waiting** for something. Ask it what it's doing:

```bash
sudo strace -p PID                     # attach: shows each system call live (Ctrl+C detaches)
sudo strace -p PID -f                  # include threads/children
cat /proc/PID/wchan; echo              # kernel function it sleeps in
sudo cat /proc/PID/stack               # kernel stack
ps -o pid,stat,wchan:20,comm -p PID    # STAT D = uninterruptible (usually disk/NFS), S = sleeping
sudo ss -tnp | grep PID                # its connections: SYN-SENT = no answer from the other side
```

Hanging in `connect(...)`, `poll`/`epoll_wait` on a socket, `read` on a
socket, `futex` (waiting for a lock / another thread), `flock`, `wait4`
(waiting for a child)? The call names the culprit.

## 8. `strace`: what does a program actually do?

`strace` shows every **system call**: each time a program asks the
kernel for something (open a file, read, connect, start a process).
It's the universal tool for "why doesn't it work":

```bash
strace cmd args                         # run cmd under strace (output on stderr)
strace -f cmd                           # follow child processes
strace -e trace=openat cmd              # only file opens
strace -e trace=file cmd                # everything with a path: open, stat, access, ...
strace -e trace=network cmd             # sockets
strace -e trace=process cmd             # fork/exec/exit
strace -o trace.txt cmd                 # to a file
strace -tt -T cmd                       # timestamps + time spent in each call
strace -c cmd                           # summary: count and time per syscall
strace -s 200 cmd                       # show 200 chars of strings instead of 32
```

Reading a line:

```
openat(AT_FDCWD, "/etc/kata-hunter.conf", O_RDONLY|O_CLOEXEC) = -1 ENOENT (No such file or directory)
│      │          │                       │                      │
call   relative   the path                flags                  result: -1 = error, with errno
```

Classic uses:

| Question | Command |
|---|---|
| which config file does it read / miss? | `strace -e trace=openat,stat prog 2>&1 \| grep -v ENOENT` (or only ENOENT) |
| why "Permission denied"? | `strace -e trace=file prog 2>&1 \| grep EACCES` |
| where does it connect to? | `strace -e trace=connect prog` |
| what does it execute? | `strace -f -e trace=execve prog` |
| where does the time go? | `strace -c prog` / `strace -T` |

`strace` slows the traced program down a lot. Use it for diagnosis,
then detach. `ltrace` does the same for library calls, and `perf top` /
`perf record` profile CPU usage (package linux-tools).

## Cheat sheet

| Resource | Overview | Who | Details |
|---|---|---|---|
| CPU | `uptime`, `vmstat 1` (`r`, `us sy id`) | `top`, `pidstat -u 1` | `mpstat -P ALL 1`, `perf top` |
| Disk | `vmstat 1` (`b`, `wa`), `iostat -xz 1` | `pidstat -d 1`, `iotop -o` | `lsof -p PID` |
| Memory | `free -h`, `vmstat 1` (`si so`) | `ps --sort=-rss`, `pidstat -r 1` | `/proc/PID/status`, `dmesg` (OOM) |
| Waiting | low everything | `ps -o stat,wchan` | `strace -p PID`, `ss -tnp` |
| History | `sar -u/-r/-d/-q` | | `sar -f file -s -e` |

| Command | Does |
|---|---|
| `vmstat 1 5` | system overview, 5 samples |
| `mpstat -P ALL 1` | per core |
| `iostat -xz 1` | per disk |
| `pidstat -u/-d/-r 1` | per process CPU / disk / memory |
| `lsof -p PID` / `-c NAME` | open files |
| `strace -p PID` | attach |
| `strace -f -e trace=file cmd` | file activity |
| `strace -c cmd` | syscall summary |
| `taskset -pc PID` | CPU affinity |
