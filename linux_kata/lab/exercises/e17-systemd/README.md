# systemd: services, units and timers

**Scenario:** the new box runs systemd, like every modern server. A
developer handed you a small Python service to run in production, a nightly
report job is broken, an old agent must be retired for good, and a cleanup
script needs a schedule. Do it the systemd way: unit files, drop-ins, the
journal and timers.

Answers: `~/answers/e17/` · Unit files go in `/etc/systemd/system/` (use `sudo`).

---

## A new service

1. Turn `/usr/local/bin/kata-quotes` into a service called **`kata-quotes`**:
   - unit file `/etc/systemd/system/kata-quotes.service`
   - runs as the user **`quotes`**
   - **restarts** automatically when it crashes (`on-failure`)
   - starts at **boot** (wanted by `multi-user.target`) and is **running now**
2. It listens on port 8091 by default. Fetch `/` with `curl` and save the
   response → `q2`.
3. Move it to port **8092** without touching the unit file: add a
   **drop-in** (`systemctl edit`) that sets the environment variable
   `PORT=8092`. Restart it and make sure it answers on 8092.
4. The **main PID** of `kata-quotes` (ask systemd, not `ps`) → `q4`.
12. **Harden** `kata-quotes` in the drop-in from task 3 (still not in
    the main unit file): it may never gain privileges through setuid
    programs (`NoNewPrivileges`), gets its **own private `/tmp`**
    (`PrivateTmp`), and waits **5 seconds** before a restart
    (`RestartSec`). Restart it and make sure it still answers. The
    restart gives it a new main PID: save `q4` again.
13. In which **control group** (cgroup path) do the processes of
    `kata-quotes` run? Ask systemd, or find it in `systemd-cgls` → `q13`.

## A broken job

5. `kata-report.service` failed. `systemctl status` and the journal show
   the **status** its main process exited with (`status=NNN/WORD`). Save
   that `NNN/WORD` → `q5`. Look up what it means, find the mistake in the
   unit (`systemctl cat`), fix it,
   reload systemd and **start it again** until it succeeds. It writes
   `/var/lib/kata-report/report.txt`.

## Retire an old agent

6. Which command does `kata-legacy.service` run (its `ExecStart`)? → `q6`.
7. Stop it, and make sure **nobody can start it again**, not even by
   hand or as a dependency.

## A timer instead of cron

8. Create `kata-cleanup.service` (runs `/usr/local/bin/kata-cleanup`, a
   one-shot job) and `kata-cleanup.timer`, which runs it **every 15
   minutes** (on the hour, :15, :30, :45). Runs that were missed while the
   machine was off must be **caught up** at the next boot. **Enable and
   start** the timer. `systemctl list-timers` shows when it fires next.
9. Don't wait 15 minutes: run the cleanup **service** once by hand.

## Quiz

10. Which **target** does this machine boot into by default? → `q10`.
11. You edited a unit file by hand. Which command makes systemd re-read
    it? → `q11`.

When you are done: `kata check e17`. Stuck? `kata hint e17`.
