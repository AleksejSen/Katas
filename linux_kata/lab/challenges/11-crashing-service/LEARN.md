# Learn: debugging a failing systemd service

The tools are in e17 (systemd) and e18 (journal). This is the method.

---

## 1. Read the state

```bash
systemctl status orderd
```

| `Active:` line says | Meaning |
|---|---|
| `failed (Result: exit-code)` | the program exited with an error: read its log |
| `failed (Result: start-limit-hit)`, or a log line `Start request repeated too quickly` | it crashed too often, too fast: systemd stopped retrying |
| `activating (auto-restart)` | between two crash-restarts right now |
| `failed (Result: signal)` / `core-dump` | killed by a signal / crashed (segfault) |
| `failed (Result: timeout)` | didn't start (or stop) in time |
| `inactive (dead)` | not running, not failed: never started or stopped normally |

`Main PID: ... (code=exited, status=203/EXEC)`: the status numbers above
200 are systemd's own errors (203 = could not execute, 217 = user, 200 =
working directory, see e17).

## 2. The start limit

`Restart=always` + a program that dies instantly = a crash loop. To
protect the machine, systemd allows only `StartLimitBurst=` starts (default 5)
within `StartLimitIntervalSec=` (default 10 s). After that the unit stays
`failed`, the journal says `Start request repeated too quickly`, and
manual starts are refused too until the interval has passed. Clear it at
once with:

```bash
sudo systemctl reset-failed orderd
sudo systemctl start orderd
systemctl show -p NRestarts orderd       # how often it was restarted
```

## 3. Read the logs: first error first

The **first** error is usually the cause. Later errors are often just
consequences:

```bash
sudo journalctl -u orderd -b                     # this boot
sudo journalctl -u orderd -o cat | grep -m1 FATAL
sudo journalctl -u orderd -n 20 --no-pager       # the latest attempt
sudo journalctl -u orderd -f                     # watch while you start it in another terminal
```

## 4. Reproduce it by hand, as the service user

```bash
systemctl cat orderd                         # User=, ExecStart=, Environment=, WorkingDirectory=
sudo -u orderd /usr/local/bin/orderd         # same user, same command
sudo -u orderd -s /bin/bash                  # a shell as that user (if its shell is nologin)
sudo -u orderd test -r /etc/orderd/orderd.conf && echo readable
namei -l /var/lib/orderd/state               # permissions of every directory on the path
```

Typical causes:

| Error | Look at |
|---|---|
| `Permission denied` | `ls -l`, `namei -l`, owner/group of files vs `User=`/`Group=`. SELinux on RHEL: `ausearch -m avc` |
| `Address already in use` | `ss -tlnp`: who has the port? |
| `No such file or directory` | paths in the unit and the config, `WorkingDirectory=` |
| `exec format error` / `203/EXEC` | missing shebang, wrong architecture, not executable |
| killed, `oom-kill` | `dmesg`, `MemoryMax=` in the unit |
| works by hand as root, fails as service | different user, environment (`PATH`!), working directory |

## 5. Fix the system, not the symptom

- Give access to the **service user or group**, not to everyone. Don't
  use `chmod 777` or `644` on files with secrets.
- Change units with **drop-ins** (`systemctl edit`), not by editing
  package files.
- After fixing: `reset-failed`, `start`, check `status` and the logs,
  test the function (`curl`), and `enable` it if it must survive a reboot.
