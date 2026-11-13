# Learn: finding and controlling processes

A **process** is a running program. Each one has a **PID** (process ID), a
**parent** (PPID), an owner (user) and a priority. It uses CPU time and
memory. "The server is slow" usually means one process is hogging something.

---

## 1. Quick health check: is the machine overloaded?

```bash
uptime
#  10:42:01 up 3 days,  2 users,  load average: 2.13, 1.85, 1.20
#                                               1 min  5 min  15 min
nproc                 # number of CPU cores
free -h               # memory: total / used / free / available
vmstat 1 5            # CPU, memory, swap, IO: 5 samples, 1s apart
cat /proc/loadavg
```

**Load average** = the average number of processes running or waiting for
CPU (or stuck on disk IO). Compare it with `nproc`:

- load ≈ number of cores → fully busy, OK
- load much higher than cores → processes are queueing, things feel slow
- 1-minute value much higher than 15-minute → the problem just started

In `free -h`, look at **available**, not **free**. Linux uses spare RAM as
disk cache and gives it back when needed.

---

## 2. `top`: live view

```bash
top
```

| Key | Action |
|-----|--------|
| `P` | sort by CPU (default) |
| `M` | sort by memory |
| `T` | sort by CPU time used so far |
| `1` | show each CPU core separately |
| `u` | show only one user's processes |
| `c` | show the full command line |
| `k` | kill a process (asks for PID and signal) |
| `r` | renice a process |
| `H` | show threads |
| `q` | quit |

Columns: `PID USER PR NI VIRT RES SHR S %CPU %MEM TIME+ COMMAND`

- **RES** = resident memory (RAM actually used): the number that matters
- **VIRT** = virtual memory reserved. Often huge, usually harmless.
- **S** = state: `R` running, `S` sleeping, `D` waiting on disk (can't be
  interrupted), `Z` zombie, `T` stopped
- **NI** = nice value (priority)

Header line `%Cpu(s): 25.0 us, 2.0 sy, 70.0 id, 3.0 wa`: `us` = user programs,
`sy` = kernel, `id` = idle, `wa` = waiting for disk (high `wa` = disk problem,
not CPU).

Snapshot for scripts: `top -b -n 1 | head -15`

`htop` is a friendlier `top` (F6 sort, F9 kill, F7/F8 nice, F5 tree view).

---

## 3. `ps`: a snapshot of processes

Two classic styles:

```bash
ps aux        # BSD style: every process, with user, %CPU, %MEM, RSS
ps -ef        # System V style: UID, PID, PPID, start time, command
```

```
USER   PID %CPU %MEM    VSZ    RSS TTY  STAT START  TIME COMMAND
appsvc 1158 99.6  0.0  17000  9944 ?    R    10:01  0:42 /usr/bin/python3 /opt/appsvc/bin/report-gen
```

### Choose columns and sort: `-o` and `--sort`

```bash
ps -eo pid,ppid,user,ni,%cpu,%mem,rss,etime,comm --sort=-%cpu | head
ps -eo pid,user,rss,comm --sort=-rss | head           # biggest RAM users
ps -eo pid,user,args --sort=-%cpu | head -3           # full command line
ps -o pid,ni,comm -p 1234                             # one process
ps -u appsvc -o pid,%cpu,comm                         # one user's processes
ps -eo pid --sort=-%cpu --no-headers | head -1        # just the top PID
ps -ef --forest                                       # parent/child tree
pstree -p                                             # tree with PIDs
```

| Column | Meaning |
|--------|---------|
| `pid` / `ppid` | process ID / parent's PID |
| `user` | owner |
| `%cpu` | CPU use **averaged over the process lifetime** (top shows "right now") |
| `%mem` | share of physical RAM |
| `rss` | resident memory in KiB |
| `ni` | nice value |
| `etime` | elapsed time since start |
| `comm` | short program name |
| `args` | full command line |
| `stat` | state (R, S, D, Z, T...) |

`--sort=-col` = descending, `--sort=col` = ascending.

### Finding PIDs by name: `pgrep`

```bash
pgrep cache-warmer          # PIDs whose name matches
pgrep -a cache-warmer       # PIDs + full command line
pgrep -u appsvc             # all PIDs of a user
pgrep -f 'python3 .*report' # match the full command line, not just the name
pidof sshd                  # exact program name
```

---

## 4. Signals and `kill`

`kill` doesn't only kill. It **sends a signal**. The program decides how to
react, except to SIGKILL and SIGSTOP.

| Signal | No. | Meaning | Can be caught/ignored? |
|--------|-----|---------|------------------------|
| `SIGHUP` | 1 | "hang up", by convention: reload config | yes |
| `SIGINT` | 2 | interrupt (what Ctrl+C sends) | yes |
| `SIGKILL` | 9 | kill immediately, no cleanup | **no** |
| `SIGTERM` | 15 | please terminate (the **default**) | yes |
| `SIGSTOP` | 19 | freeze | **no** |
| `SIGCONT` | 18 | continue after stop | yes |

```bash
kill 1234              # SIGTERM: polite, the program can clean up
kill -15 1234          # same
kill -TERM 1234        # same
kill -9 1234           # SIGKILL: last resort
kill -HUP 1234         # e.g. make nginx reload its config
kill -l                # list all signals
kill -0 1234 && echo alive   # signal 0 = only test if the process exists
```

**Right order:** `kill PID` → wait a few seconds → still there? → `kill -9 PID`.
SIGKILL gives the program no chance to flush files, remove lock files or close
connections cleanly, so try TERM first.

### By name

```bash
pkill cache-warmer          # SIGTERM to every process whose name matches
pkill -9 -f report-gen      # match on the full command line
pkill -u appsvc             # everything owned by appsvc
killall nginx               # exact name
```

⚠ `pkill` matches **substrings**: `pkill ssh` also hits `sshd`. Preview with
`pgrep -a PATTERN` first.

### Permissions

You can signal your own processes. To signal another user's, you need
`sudo`.

### Processes that don't die

- **`D` state** (uninterruptible sleep): stuck in the kernel waiting for IO,
  e.g. a dead NFS server. Even `-9` waits until the IO returns.
- **`Z` zombie**: already dead, only the exit status is left for the parent
  to collect. It uses no CPU or RAM. Kill (or fix) the **parent**:
  `ps -o ppid= -p ZOMBIE_PID`.

---

## 5. Priority: `nice` and `renice`

The **nice value** goes from **-20** (highest priority) to **19** (lowest).
Default 0. A "nicer" process lets others go first. It still gets all the CPU
nobody else wants.

```bash
nice -n 19 tar czf backup.tgz /data      # start with low priority
nice -n 10 ./script.sh
renice -n 19 -p 1234                     # change a running process
renice -n 5 -u appsvc                    # all of a user's processes
ps -o pid,ni,comm -p 1234                # check
sudo renice -n -5 -p 1234                # only root may raise priority (negative)
```

Disk priority works the same way: `ionice -c3 -p 1234` (idle class: disk
access only when nobody else needs it). Good for backups.

---

## 6. Memory: who is using it

```bash
free -h
ps -eo pid,user,rss,comm --sort=-rss | head
top            # then press M
cat /proc/1234/status | grep -E 'VmRSS|VmSwap'
smem -tk       # (if installed) proportional memory incl. shared pages
dmesg | grep -i 'out of memory'          # did the OOM killer kill something?
journalctl -k | grep -i oom
```

When RAM runs out, the kernel's **OOM killer** kills the process with the
worst "badness" score (usually the biggest) to save the system.

---

## 7. `/proc`: the kernel's live view of each process

Every PID has a directory `/proc/PID/`:

```bash
cat /proc/1234/cmdline | tr '\0' ' '   # full command line
ls -l /proc/1234/exe                   # path of the binary
ls -l /proc/1234/cwd                   # working directory
ls -l /proc/1234/fd                    # open files
cat /proc/1234/status                  # name, state, memory, threads, uid
cat /proc/1234/environ | tr '\0' '\n'  # environment variables (needs permission)
```

---

## 8. Jobs in your own shell

```bash
long_command &          # start in the background
jobs                    # list background jobs
fg %1                   # bring job 1 to the foreground
Ctrl+Z                  # suspend the foreground job
bg %1                   # continue it in the background
nohup cmd &             # keep running after you log out
disown %1               # detach a running job from the shell
```

---

## 9. Investigation recipe

```bash
uptime; nproc; free -h                                  # 1. how bad is it?
ps -eo pid,user,ni,%cpu,%mem,rss,comm --sort=-%cpu | head   # 2. who uses CPU?
ps -eo pid,user,rss,comm --sort=-rss | head             # 3. who uses RAM?
ps -o pid,ppid,user,etime,args -p PID                   # 4. what exactly is it?
ls -l /proc/PID/exe /proc/PID/cwd                       #    where does it live?
kill PID; sleep 3; kill -0 PID && kill -9 PID           # 5. stop it (or renice)
```

## 10. Cheat sheet

| Goal | Command |
|------|---------|
| load average | `uptime` |
| top CPU | `ps -eo pid,user,%cpu,comm --sort=-%cpu \| head` |
| top RAM | `ps -eo pid,user,rss,comm --sort=-rss \| head` |
| PID by name | `pgrep -a NAME` |
| polite stop | `kill PID` |
| force stop | `kill -9 PID` |
| stop by name | `pkill NAME` |
| lower priority | `renice -n 19 -p PID` |
| start with low priority | `nice -n 19 CMD` |
| process tree | `ps -ef --forest`, `pstree -p` |
