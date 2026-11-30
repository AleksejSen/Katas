# Learn: system information and monitoring

Two questions: **what is this machine?** (hardware, OS, disks) and **what
is it doing?** (processes, load, memory, I/O). Challenge 05 goes deeper
into fighting runaway processes.

---

## 1. Identity: OS, kernel, host

```bash
hostname                 # machine name   (hostnamectl on systemd hosts: more details)
uname -a                 # everything about the kernel
uname -r                 # kernel release: 6.8.0-31-generic
uname -m                 # architecture: x86_64, aarch64
cat /etc/os-release      # distribution: NAME, VERSION_ID, PRETTY_NAME, ID
. /etc/os-release && echo "$PRETTY_NAME"   # source it to use the variables
lsb_release -a           # same idea (if installed)
date; date -u            # local time / UTC
timedatectl              # time zone and NTP sync (systemd)
uptime                   # how long it has been up + load average
uptime -p                # "up 3 days, 4 hours"
who -b                   # last boot time
```

## 2. CPU and load

```bash
nproc                    # number of CPUs available to you
lscpu                    # model, cores, threads, sockets, caches, flags
grep -c ^processor /proc/cpuinfo
cat /proc/loadavg        # 0.42 0.35 0.30 2/345 6789
```

**Load average** = the average number of processes that are running or
waiting (for CPU, or for disk in "D" state) over 1, 5 and 15 minutes.
Compare it to `nproc`: a load of 4.0 on 4 CPUs means fully busy. On 1 CPU
it means 3 processes are always waiting.

## 3. Memory

```bash
free -h                  # human units
free -m                  # MiB
cat /proc/meminfo        # all the details
vmstat 1 5               # every second, 5 times: procs, memory, swap, io, cpu
```

```
               total        used        free      shared  buff/cache   available
Mem:            7.6G        2.1G        1.2G        120M        4.3G        5.2G
Swap:           2.0G          0B        2.0G
```

Look at **available**, not "free". Linux uses idle RAM as disk cache
(buff/cache) and gives it back when programs need it. "free" being low is
normal. "available" being low, and swap filling up, is a problem.

## 4. Disks and filesystems

```bash
df -h                    # usage of every mounted filesystem
df -hT                   # ... with the filesystem type (ext4, xfs, overlay, tmpfs)
df -h /var               # the filesystem that /var is on
df -i                    # inodes (a disk can be "full" with free space left)
du -sh dir               # total size of a directory
du -sk dir               # in KiB (good for sorting and scripts)
du -h --max-depth=1 /var | sort -h      # which subdirectory is big?
du -s * | sort -rn | head -5            # largest entries here (KiB)
ncdu /                   # interactive disk usage browser
lsblk                    # block devices and partitions as a tree
lsblk -f                 # with filesystems, labels, UUIDs
mount | column -t        # what is mounted where (findmnt: as a tree)
cat /proc/mounts
```

`df` asks the filesystem, `du` adds up files. When they disagree, a
deleted file is usually still held open by a process (challenge 07).

## 5. Processes: `ps`

```bash
ps                         # your processes in this terminal
ps aux                     # ALL processes, BSD style: USER PID %CPU %MEM VSZ RSS TTY STAT START TIME COMMAND
ps -ef                     # ALL processes, System V style: UID PID PPID C STIME TTY TIME CMD
ps -u e13svc               # one user's processes
ps -p 1234                 # one PID
ps -C nginx                # by command name
ps -o pid,ppid,user,ni,%cpu,%mem,rss,etime,cmd -p 1234   # choose the columns
ps -o rss= -p 1234         # one value, no header (the "=" removes the header)
ps aux --sort=-%cpu | head # top CPU users
ps aux --sort=-rss | head  # top memory users
ps -ejH / ps axjf          # process tree
pstree -p                  # tree with PIDs
pstree -p e13svc           # one user's trees
```

| Column | Meaning |
|--------|---------|
| PID / PPID | process ID / parent's PID |
| %CPU | CPU share (averaged over the process lifetime in `ps`. `top` shows the current value) |
| RSS | **resident** memory in KiB: RAM actually used |
| VSZ | virtual size in KiB (includes unused reservations, usually misleading) |
| NI | nice value: -20 (highest priority) .. 19 (lowest) |
| STAT | R running, S sleeping, D uninterruptible (I/O), Z zombie, T stopped. `+` foreground, `s` session leader, `<`/`N` high/low priority |
| TIME | CPU time used so far |

## 6. Finding processes: `pgrep`

```bash
pgrep reportgen          # PIDs whose NAME contains reportgen
pgrep -x reportgen       # exact name
pgrep -a reportgen       # PID + full command line
pgrep -f 'python.*app'   # match the FULL command line
pgrep -u e13svc          # by user
pgrep -u e13svc -c       # count
pgrep -P 1234            # children of PID 1234
pidof nginx              # PIDs of a program
```

## 7. Live view: `top` / `htop`

```bash
top                      # interactive
top -b -n 1 | head -20   # one snapshot, for scripts and logs
top -u e13svc            # one user
htop                     # friendlier: F6 sort, F9 kill, F7/F8 nice, t tree
```

Keys in `top`: `P` sort by CPU, `M` by memory, `k` kill, `r` renice, `1`
per-CPU view, `c` full command, `u` filter by user, `q` quit.

The header shows uptime and load, task counts, and the CPU split. **us**
is user, **sy** kernel, **wa** waiting for I/O (high = disk bottleneck) and
**st** is stolen by the hypervisor (high = noisy neighbour on a VM).

## 8. Signals: `kill`, `pkill`

```bash
kill 1234                # SIGTERM (15): "please exit" (the program can clean up)
kill -9 1234             # SIGKILL: immediate, no cleanup. Last resort
kill -HUP 1234           # SIGHUP: many daemons reload their config
kill -STOP / -CONT 1234  # pause / resume
kill -l                  # list signals
pkill -x reportgen       # signal by name (SIGTERM by default)
pkill -u e13svc          # every process of a user
killall reportgen        # by exact name
sudo kill ...            # needed for other users' processes
```

Always try **TERM first**, wait a few seconds, then KILL.

## 9. Priority: `nice`, `renice`

```bash
nice -n 10 ./backup.sh       # start with lower priority
renice -n 15 -p 1234         # change a running process
sudo renice -n -5 -p 1234    # raising priority (negative) needs root
ionice -c3 -p 1234           # idle I/O priority (disk-heavy jobs)
```

Higher nice = "nicer to others" = lower priority. Normal users can only
increase niceness, and only for their own processes.

## 10. Under the hood: /proc

```bash
cat /proc/1234/status    # name, state, PPID, memory (VmRSS), threads
cat /proc/1234/cmdline | tr '\0' ' '   # full command line
ls -l /proc/1234/cwd /proc/1234/exe     # working directory, binary
ls -l /proc/1234/fd      # open files
cat /proc/1234/environ | tr '\0' '\n'  # environment (root or owner)
```

## 11. Other tools to know

| Tool | Shows |
|------|-------|
| `vmstat 1` | memory, swap, I/O, CPU every second |
| `iostat -xz 1` | per-disk utilisation and latency (sysstat) |
| `mpstat -P ALL 1` | per-CPU usage |
| `sar` | history of all of the above (if collection is enabled) |
| `dmesg -T` / `journalctl -k` | kernel messages: OOM killer, disk errors |
| `lsof -p PID` | files a process has open |
| `ss -tulpn` | listening sockets (e14) |
| `watch -n 2 'cmd'` | rerun a command every 2 s |

## Cheat sheet

**System**

| Command | Does |
|---|---|
| `hostname` | machine name |
| `uname -r` / `-m` | kernel / architecture |
| `cat /etc/os-release` | distribution |
| `uptime` | running time, load |
| `cat /proc/loadavg` | load averages |
| `nproc` / `lscpu` | CPU count / details |
| `date` | current time |

**Memory and disk**

| Command | Does |
|---|---|
| `free -h` / `-m` | memory |
| `vmstat 1` | stats every second |
| `df -hT` | free space, with fs type |
| `df -i` | free inodes |
| `du -sh dir` | size of dir |
| `du -s * \| sort -rn` | biggest items here |
| `lsblk -f` | block devices |
| `findmnt` | mounts as a tree |

**Processes**

| Command | Does |
|---|---|
| `ps aux` / `ps -ef` | all processes |
| `ps -u USER` | processes of a user |
| `ps -o pid,ppid,user,ni,%cpu,rss,cmd` | chosen columns |
| `ps --sort=-%cpu` | sort by CPU |
| `pstree -p` | tree with PIDs |
| `pgrep -a name` | find PIDs with command line |
| `pgrep -x` / `-f` / `-u` / `-c` / `-P` | exact / full cmd / user / count / parent |
| `top` (`P` `M` `k` `r` `1` `q`) | live: sort CPU/mem, kill, renice, per-CPU, quit |
| `htop` | nicer top |
| `cat /proc/PID/status` | process details; also `cmdline` `fd` `cwd` |

**Signals and priority**

| Command | Does |
|---|---|
| `kill PID` | ask to stop (TERM) |
| `kill -9 PID` | force kill |
| `kill -HUP PID` | reload |
| `pkill name` / `killall name` | by name |
| `nice -n N cmd` | start with lower priority |
| `renice -n N -p PID` | change priority |
