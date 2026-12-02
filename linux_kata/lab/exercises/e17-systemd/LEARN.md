# Learn: systemd services, units and timers

**systemd** is PID 1 on almost every modern distribution (Ubuntu, Debian,
RHEL, Fedora, SUSE, Arch). It starts the system, supervises services,
restarts them when they crash, collects their output in the **journal**
and replaces cron with **timers**. This lab runs systemd too:
`ps -p 1 -o comm=` prints `systemd`.

---

## 1. Units

Everything systemd manages is a **unit**, described by a small INI-style
file. The suffix is the type:

| Type | Example | What it is |
|---|---|---|
| `.service` | `ssh.service` | a program (daemon or one-shot job) |
| `.timer` | `logrotate.timer` | runs a service on a schedule |
| `.socket` | `ssh.socket` | listens on a port, starts the service on the first connection |
| `.target` | `multi-user.target` | a group of units, like a "runlevel" |
| `.mount` | `home.mount` | a mount point (generated from `/etc/fstab`) |
| `.path` | `foo.path` | starts a service when a file changes |

Where unit files live (later ones override earlier ones):

| Directory | Who writes there |
|---|---|
| `/usr/lib/systemd/system/` (`/lib/...`) | packages. **Don't edit**, updates overwrite it |
| `/etc/systemd/system/` | **you**, the admin. Wins over `/usr/lib` |
| `/run/systemd/system/` | runtime, gone after reboot |
| `~/.config/systemd/user/` | user units (`systemctl --user`) |

```bash
systemctl cat ssh              # the unit file + drop-ins, with their paths
systemctl show ssh             # every property, resolved (long!)
systemctl show -p MainPID --value ssh   # one property, just the value
systemctl list-unit-files --type=service    # all service files and whether they're enabled
systemctl list-units --type=service --state=running
systemctl list-dependencies multi-user.target
```

## 2. Controlling services

```bash
systemctl status kata-quotes          # state, PID, memory, CGroup tree, last 10 log lines
sudo systemctl start|stop|restart kata-quotes
sudo systemctl reload nginx           # re-read config without a restart (if the service supports it)
sudo systemctl enable kata-quotes     # start at boot (creates a symlink in *.wants/)
sudo systemctl enable --now kata-quotes   # enable + start in one go
sudo systemctl disable --now kata-quotes  # stop + don't start at boot
sudo systemctl mask --now kata-legacy     # stop + forbid starting at all (symlink to /dev/null)
                                          # (refuses if you wrote the unit yourself in /etc: just delete it then)
sudo systemctl unmask kata-legacy
systemctl is-active kata-quotes       # active / inactive / failed   (exit code 0 = active)
systemctl is-enabled kata-quotes      # enabled / disabled / masked / static
systemctl is-failed kata-quotes
systemctl --failed                    # every failed unit
sudo systemctl reset-failed           # forget old failures
```

How to read `systemctl status`:

```
● kata-quotes.service - Kata quotes HTTP service
     Loaded: loaded (/etc/systemd/system/kata-quotes.service; enabled; preset: enabled)
    Drop-In: /etc/systemd/system/kata-quotes.service.d
             └─override.conf
     Active: active (running) since Wed 2026-12-02 09:10:01 UTC; 5s ago
   Main PID: 812 (kata-quotes)
      Tasks: 1 (limit: 18921)
     Memory: 9.1M
     CGroup: /system.slice/kata-quotes.service
             └─812 /usr/bin/python3 /usr/local/bin/kata-quotes
Dec 02 09:10:01 cloud-vm-01 kata-quotes[812]: kata-quotes starting on port 8092 as quotes
```

- **Loaded**: which file, whether it is **enabled** (starts at boot).
- **Active**: running now? `failed` shows the reason (`exit-code`,
  `signal`, `timeout`).
- The last lines come from the journal. `journalctl -u NAME` shows them all.

**enable ≠ start.** `enable` is about the **next boot**, `start` is about
**now**. Forgetting one of them is the classic mistake: `enable --now`
does both.

## 3. Writing a service unit

`/etc/systemd/system/shop.service`:

```ini
[Unit]
Description=Shop API
Documentation=https://wiki.example.com/shop
After=network-online.target postgresql.service   # start order only
Wants=network-online.target                       # soft dependency
# Requires=postgresql.service                     # hard: if it stops, we stop

[Service]
Type=simple                     # default: ExecStart is the main process
User=shop
Group=shop
WorkingDirectory=/srv/shop
Environment=PORT=8080 LOG_LEVEL=info
EnvironmentFile=-/etc/default/shop      # KEY=value lines; "-" = OK if missing
ExecStartPre=/srv/shop/bin/check-config
ExecStart=/srv/shop/bin/server --port ${PORT}
ExecReload=/bin/kill -HUP $MAINPID
Restart=on-failure              # restart after a crash, not after a clean stop
RestartSec=5                    # wait 5 s between restarts
TimeoutStopSec=30               # SIGTERM, then SIGKILL after 30 s

[Install]
WantedBy=multi-user.target      # "enable" hooks it into the normal boot
```

Then:

```bash
sudo systemctl daemon-reload            # ALWAYS after creating/editing unit files
sudo systemctl enable --now shop
systemctl status shop
sudo systemd-analyze verify /etc/systemd/system/shop.service   # lint the file
```

Rules that bite:

- `ExecStart=` needs an **absolute path**. It is not run by a shell, so
  no pipes, `>`, `&&` or `~`. Need those? `ExecStart=/bin/sh -c '...'`
  (or better, a script).
- `After=` is **ordering only**. It doesn't pull the other unit in. Combine
  it with `Wants=` or `Requires=`.
- A service must stay in the **foreground**. If the program forks into the
  background itself, use `Type=forking` (+ `PIDFile=`), or better, a flag
  that keeps it in the foreground.

**`Type=`**

| Type | Use for |
|---|---|
| `simple` / `exec` | long-running program that stays in the foreground (most services) |
| `oneshot` | a job that runs and exits (backups, reports, timer jobs) |
| `forking` | old daemons that fork into the background |
| `notify` | programs that tell systemd "I'm ready" (`sd_notify`) |

**`Restart=`**: `no` (default), `on-failure` (non-zero exit, signal,
timeout), `always` (even after a clean exit), `on-abnormal`. Too many
restarts in a short time (`StartLimitBurst=`, default 5 in 10 s) and
systemd gives up: the unit goes to `failed` with
`start-limit-hit`. `systemctl reset-failed` clears it.

Useful hardening (good to recognise in unit files):

```ini
NoNewPrivileges=yes       # no setuid escalation
PrivateTmp=yes            # own /tmp
ProtectSystem=strict      # / read-only except ReadWritePaths=
ProtectHome=yes           # no access to /home
ReadWritePaths=/var/lib/shop
DynamicUser=yes           # throw-away user, no useradd needed
MemoryMax=512M            # cgroup limits
CPUQuota=50%
```

## 4. Drop-ins: change a unit without editing it

Never edit files in `/usr/lib/systemd/system/`, because a package update
overwrites them. Add a **drop-in** instead: a file in
`/etc/systemd/system/NAME.service.d/*.conf` that **adds to or overrides**
single settings.

```bash
sudo systemctl edit kata-quotes        # opens an editor on .../kata-quotes.service.d/override.conf
                                       # put your lines BETWEEN the comments at the top
sudo systemctl edit --full kata-quotes # edit a full copy instead (copied to /etc)
systemctl cat kata-quotes              # unit + drop-ins
sudo systemctl revert kata-quotes      # delete all drop-ins and /etc copies
```

```ini
# /etc/systemd/system/kata-quotes.service.d/override.conf
[Service]
Environment=PORT=8092
Restart=always
```

Writing the drop-in by hand works too (create the directory, write the
file, then `daemon-reload`). `systemctl edit` reloads for you.

List settings (`ExecStart=`, `Environment=`, ...) are **appended** to. To
replace `ExecStart`, clear it first:

```ini
[Service]
ExecStart=
ExecStart=/usr/local/bin/new-server --flag
```

## 5. Why did it fail?

The journal of system services is readable by root and the groups `adm`
and `systemd-journal`. Without `sudo` (or one of those groups),
`journalctl` only shows messages from your own processes.

```bash
systemctl status NAME                 # Active: failed (Result: exit-code) + last lines
sudo journalctl -u NAME                    # all of its logs
sudo journalctl -u NAME -n 50 --no-pager   # the last 50
sudo journalctl -u NAME -b                 # since this boot
journalctl -xeu NAME                  # end of log, with explanations
systemctl show -p Result,ExecMainStatus NAME
```

Typical causes and what the journal says:

| Journal says | Cause |
|---|---|
| `Failed to locate executable ...` / `status=203/EXEC` | wrong path, not executable, no shebang |
| `status=217/USER` | `User=` doesn't exist |
| `status=200/CHDIR` | `WorkingDirectory=` doesn't exist |
| `status=1/FAILURE` | the program itself exited with an error: read its output above |
| `Start request repeated too quickly` | crash loop: `start-limit-hit` |
| `Address already in use` | another process has the port (`ss -tlnp`) |

## 6. Targets and boot

Targets group units. They replace the old SysV runlevels:

| Target | Old runlevel | Meaning |
|---|---|---|
| `poweroff.target` | 0 | shut down |
| `rescue.target` | 1 | single user, minimal |
| `multi-user.target` | 3 | normal server, no GUI |
| `graphical.target` | 5 | multi-user + display manager |
| `reboot.target` | 6 | reboot |
| `emergency.target` | – | even less than rescue (root fs read-only) |

```bash
systemctl get-default                 # the boot target
sudo systemctl set-default multi-user.target
sudo systemctl isolate rescue.target  # switch now (careful over ssh!)
systemctl list-units --type=target
```

`enable` reads `[Install] WantedBy=multi-user.target` and creates the
symlink
`/etc/systemd/system/multi-user.target.wants/NAME.service`. That's
all "enabled" means.

## 7. Timers: systemd's cron

A timer `NAME.timer` starts `NAME.service` (same name) on a schedule. You
need **two files**: the job and the schedule.

```ini
# /etc/systemd/system/backup.service
[Unit]
Description=Nightly backup

[Service]
Type=oneshot
ExecStart=/usr/local/bin/backup.sh
```

```ini
# /etc/systemd/system/backup.timer
[Unit]
Description=Run backup nightly

[Timer]
OnCalendar=*-*-* 02:30:00     # every day at 02:30
Persistent=true               # catch up runs missed while the machine was off
RandomizedDelaySec=10m        # spread the load across servers

[Install]
WantedBy=timers.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now backup.timer      # enable the TIMER, not the service
systemctl list-timers                         # NEXT, LEFT, LAST, PASSED for every timer
systemctl list-timers --all
sudo systemctl start backup.service           # run the job now, by hand
journalctl -u backup.service                  # its output
```

**`OnCalendar=`** format: `DayOfWeek Year-Month-Day Hour:Minute:Second`,
where `*` means any and `a/b` means "from a, every b".

| Expression | Means | cron |
|---|---|---|
| `hourly` / `daily` / `weekly` | shortcuts | `@hourly` ... |
| `*-*-* 02:30:00` | every day 02:30 | `30 2 * * *` |
| `Mon..Fri 08:00` | weekdays 08:00 | `0 8 * * 1-5` |
| `*:0/15` | every 15 min (:00 :15 :30 :45) | `*/15 * * * *` |
| `*-*-01 00:00` | 1st of each month | `0 0 1 * *` |
| `Sat,Sun 10:00` | weekends | `0 10 * * 6,0` |

```bash
systemd-analyze calendar '*:0/15'             # normalized form + next run
systemd-analyze calendar --iterations=3 'Mon..Fri 08:00'
```

Monotonic timers (relative instead of wall-clock):

```ini
OnBootSec=5min                # 5 minutes after boot
OnUnitActiveSec=1h            # then every hour after the last run
```

**Timers vs cron**: timers log to the journal, can catch up missed runs
(`Persistent=`), get dependencies, resource limits and `systemctl status`,
and never run twice at the same time. Cron is simpler and everywhere. You
will meet both.

One-off and transient jobs, no files needed:

```bash
sudo systemd-run --on-active=10m /usr/local/bin/backup.sh     # in 10 minutes
sudo systemd-run --on-calendar='*-*-* 03:00' --unit=tmpjob /bin/true
sudo systemd-run --unit=test -p MemoryMax=100M stress --vm 1  # run anything as a transient service
```

## 8. Sockets, user units and other bits

```bash
systemctl list-sockets                # socket activation: ssh.socket starts ssh.service on demand
systemctl --user status               # your own user units (~/.config/systemd/user/)
sudo loginctl enable-linger alice     # alice's user units run without her being logged in
systemd-cgls                          # the cgroup tree: which process belongs to which unit
systemd-cgtop                         # top, per unit
sudo systemctl kill -s HUP nginx      # send a signal to all processes of a unit
systemctl show -p NRestarts kata-quotes   # how often has it been restarted?
```

## Cheat sheet

**Control**

| Command | Does |
|---|---|
| `systemctl status X` | state, PID, last logs |
| `start` / `stop` / `restart` / `reload X` | now |
| `enable` / `disable X` | at boot |
| `enable --now X` | both |
| `mask --now` / `unmask X` | forbid / allow starting |
| `is-active` / `is-enabled` / `is-failed X` | for scripts |
| `--failed` / `reset-failed` | failed units |
| `daemon-reload` | after editing unit files |

**Inspect**

| Command | Does |
|---|---|
| `systemctl cat X` | unit + drop-ins |
| `systemctl show -p P --value X` | one property |
| `systemctl list-units --type=service` | loaded services |
| `systemctl list-unit-files` | all unit files + state |
| `systemctl list-dependencies X` | dependency tree |
| `systemd-analyze verify FILE` | lint a unit |
| `systemd-cgls` | processes per unit |

**Edit**

| Command | Does |
|---|---|
| `/etc/systemd/system/` | your units |
| `systemctl edit X` | drop-in override |
| `systemctl edit --full X` | full copy in /etc |
| `systemctl revert X` | remove overrides |
| `ExecStart=` (empty) | clear before replacing |

**Targets and timers**

| Command | Does |
|---|---|
| `get-default` / `set-default T` | boot target |
| `isolate T` | switch target now |
| `list-timers` | schedules |
| `enable --now X.timer` | activate a timer |
| `systemd-analyze calendar 'EXPR'` | test OnCalendar |
| `systemd-run --on-active=10m CMD` | one-off job |
