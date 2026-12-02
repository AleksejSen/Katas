# System monitoring: what is this machine and what is it doing?

**Scenario:** first five minutes on an unfamiliar server. What OS and
kernel, how many CPUs, how much memory, which filesystems? Then the
processes: what is running, who owns it, what eats the CPU and memory,
who started what. Finally, deal with a few of them.

Practice files: `~/practice/e13/` · Answers: `~/answers/e13/`

The setup started several processes as the user `e13svc`: `reportgen`
(several copies), `cruncher`, `memhog`, and `supervisor` with a child
`worker-a`.

---

## The machine

1. The **kernel release** (like `6.8.0-31-generic`) → `q1`.
2. The **number of CPUs** available → `q2`.
3. **Total memory in MiB**, as `free -m` reports it → `q3`.
4. The **filesystem type** of `/` → `q4`.
5. The **disk usage** of `~/practice/e13/data` in **KiB**, as `du -sk`
   reports it (just the number) → `q5`.
6. The **names of the 3 largest directories** inside `~/practice/e13/data`,
   largest first, one per line → `q6`.
7. The **OS name and version** (the `PRETTY_NAME` from `/etc/os-release`,
   without quotes) → `q7`.

## The processes

8. The **PIDs** of all `reportgen` processes, one per line, sorted
   numerically → `q8`.
9. Which **user** runs `cruncher`? → `q9`.
10. The **PID** of the process using the **most CPU** right now → `q10`.
11. The **PPID** (parent PID) of `worker-a` → `q11`.
12. How many processes does **`e13svc`** run? → `q12`.
13. `memhog`'s **resident memory (RSS) in KiB**, as `ps` shows it → `q13`.

## Take action

14. **Lower the priority** of `cruncher` to nice value **15**.
15. **Stop** all `reportgen` processes **gracefully** (SIGTERM, not SIGKILL).
16. **Pause** `cruncher` without killing it. Save the **STAT** letter(s)
    `ps` shows for it while it is paused to `q16`. Then let it **continue**.
17. `memhog` keeps a file open under `/var/tmp`. Find it through
    `/proc/PID/fd` and save its full path to `q17`.

They belong to another user, so you need `sudo`.

When all checks pass, `kata` stops the `e13svc` processes for you. They
are also stopped when you start another exercise or challenge.

When you are done: `kata check e13`. Stuck? `kata hint e13`.
