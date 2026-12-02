# Learn: the journal (`journalctl`) and the kernel log (`dmesg`)

On a systemd machine two logs matter most:

- the **journal** (systemd-journald): output of every service, syslog
  messages, the kernel log, logins. Binary, indexed, with metadata.
  Read it with `journalctl`.
- the **kernel ring buffer**: messages from the kernel itself (hardware,
  drivers, filesystems, OOM killer). Read it with `dmesg` (or
  `journalctl -k`).

Classic text logs in `/var/log/` (e15) often still exist next to the
journal, because `rsyslog` copies journal messages into `/var/log/syslog`.

---

## 1. Reading the journal

```bash
journalctl                        # everything, oldest first, in less
journalctl -e                     # jump to the end
journalctl -r                     # newest first
journalctl -n 20                  # the last 20 entries
journalctl -f                     # follow (like tail -f)
journalctl --no-pager | grep x    # for pipes (journalctl turns the pager off itself when piped)
```

**Permissions**: system messages are readable by root and the groups
`adm` and `systemd-journal`. Others only see their own processes'
messages (and get a hint about it). On a server: `sudo journalctl`, or
`sudo usermod -aG systemd-journal alice`.

## 2. Filtering

Filters combine (AND). Different values of the **same** field are OR.

```bash
journalctl -u nginx                     # one unit (its output + systemd's messages about it)
journalctl -u nginx -u php-fpm          # two units
journalctl -t sshd                      # by identifier/tag (SYSLOG_IDENTIFIER)
journalctl _PID=1234                    # by process
journalctl _UID=1000                    # by user
journalctl _COMM=sudo                   # by command name
journalctl /usr/sbin/sshd               # by executable
journalctl -k                           # kernel messages only (= dmesg)
journalctl -g 'timeout|refused'         # grep the MESSAGE (regex, case-insensitive if all lower case)
```

**By time and boot**

```bash
journalctl --since "2024-05-04 10:00" --until "2024-05-04 11:00"
journalctl --since "1 hour ago"
journalctl --since today              # also: yesterday, "-2d", "09:00"
journalctl -b                         # this boot
journalctl -b -1                      # the previous boot (needs a persistent journal)
journalctl --list-boots
```

**By priority** (`-p` means "this level **and worse**"):

| # | Name | Meaning |
|---|---|---|
| 0 | `emerg` | system unusable |
| 1 | `alert` | act now |
| 2 | `crit` | critical |
| 3 | `err` | error |
| 4 | `warning` | warning |
| 5 | `notice` | normal but significant |
| 6 | `info` | informational |
| 7 | `debug` | debug |

```bash
journalctl -p err                     # err, crit, alert, emerg
journalctl -p warning..err            # a range
journalctl -p 3 -b                    # errors since boot: the first thing to look at after a reboot
```

## 3. Output formats

```bash
journalctl -o short                   # default: syslog-like
journalctl -o short-iso               # ISO timestamps
journalctl -o cat                     # message text only: good for grep/wc
journalctl -o verbose                 # every field of every entry
journalctl -o json                    # one JSON object per line → jq
journalctl -o json-pretty -n 1
journalctl -u nginx -o json | jq -r '.MESSAGE'
journalctl -q ...                     # quiet: no "-- No entries --" and hint lines
```

Every entry is a set of **fields**. Trusted ones start with `_` (set by
journald: `_PID`, `_UID`, `_SYSTEMD_UNIT`, `_HOSTNAME`, `_BOOT_ID`).
Programs can add their own (`BACKUP_TARGET=...`), and you can filter on
any of them:

```bash
journalctl -o verbose -n 1                 # see what fields exist
journalctl -F _SYSTEMD_UNIT                # all values a field has
journalctl BACKUP_TARGET=nas-01
```

## 4. Writing to the journal

```bash
logger "backup finished"                        # tag = your user name, priority user.notice
logger -t backup -p user.err "backup FAILED"    # tag + priority (facility.level)
echo "hello" | systemd-cat -t myjob -p warning  # pipe output into the journal
systemd-cat -t myjob /usr/local/bin/job.sh      # run a command, its output goes to the journal
```

Services started by systemd need nothing: their **stdout/stderr go to
the journal** automatically. A line starting with `<N>` (e.g.
`<3>disk full`) gets priority N.

Structured entries with your own fields:

```bash
logger --journald <<'EOF'
MESSAGE=backup of /srv FAILED
PRIORITY=3
SYSLOG_IDENTIFIER=backup
BACKUP_TARGET=tape-02
EOF
```

## 5. Configuring journald

`/etc/systemd/journald.conf`, or better a **drop-in** in
`/etc/systemd/journald.conf.d/*.conf` (survives package updates):

```ini
# /etc/systemd/journald.conf.d/size.conf
[Journal]
Storage=persistent        # keep logs in /var/log/journal (auto: only if that dir exists)
SystemMaxUse=500M         # max disk space
SystemKeepFree=1G         # always leave this much free
MaxRetentionSec=1month    # delete older entries
ForwardToSyslog=yes       # also hand to rsyslog → /var/log/syslog
```

```bash
sudo systemctl restart systemd-journald
journalctl --disk-usage
sudo journalctl --vacuum-size=200M     # shrink now
sudo journalctl --vacuum-time=2weeks
sudo journalctl --rotate               # start new journal files
sudo journalctl --verify               # check for corruption
```

**Volatile vs persistent:** with `Storage=volatile`, or `auto` without
`/var/log/journal/`, the journal lives in `/run/log/journal` and is
**lost at reboot**, and `journalctl -b -1` shows nothing. To make it
persistent: `sudo mkdir -p /var/log/journal && sudo systemctl restart
systemd-journald`.

## 6. The kernel log: `dmesg`

The kernel keeps its messages in a ring buffer in memory (old ones are
overwritten). This is where you find **hardware and driver** problems,
which applications never see.

```bash
sudo dmesg                     # the whole buffer (dmesg_restrict=1 → root only)
sudo dmesg -T                  # human-readable timestamps instead of seconds since boot
sudo dmesg -w                  # follow new messages (-Tw: both)
sudo dmesg -H                  # human format + pager
sudo dmesg --level=err,warn    # only these levels (no "and worse" here!)
sudo dmesg -x                  # show facility and level on each line
sudo dmesg -l err -T | tail
sudo dmesg -C                  # clear the buffer (careful)
dmesg -F saved.log             # read a saved log instead of the live buffer
journalctl -k -b -1            # kernel messages of the previous boot (persistent journal)
```

`[ 3011.554210]` is **seconds since boot**. `-T` converts it to a wall
clock time, but it can be off after suspend/resume.

**Containers** share the host's kernel, so in this lab `dmesg` shows the
kernel log of the computer Docker runs on.

### What to look for

| Message | Meaning |
|---|---|
| `Out of memory: Killed process 2211 (postgres)` | the **OOM killer** killed a process: RAM + swap ran out |
| `invoked oom-killer` | the process that asked for memory (not necessarily the victim) |
| `I/O error, dev sdb, sector ...` | read/write to a disk failed: failing disk, cable, controller |
| `EXT4-fs error (device sdb1)` | filesystem corruption. Plan an `fsck` |
| `ata2: hard resetting link` | SATA link problems |
| `NIC Link is Down` / `Up` | cable, switch port, driver |
| `segfault at 0 ip ...` | a program crashed (null pointer) |
| `Possible SYN flooding on port` | many half-open TCP connections: attack or overload |
| `temperature above threshold` | overheating |
| `Call Trace:` / `BUG:` / `kernel panic` | kernel bugs or crashes |
| `audit: ... apparmor="DENIED"` | security module blocked something |

```bash
sudo dmesg -T | grep -iE 'error|fail|oom|killed|segfault|link is'
sudo dmesg -T | grep -i 'killed process'                    # OOM victims
sudo journalctl -k -p err -b                                # same idea via the journal
grep 'Killed process' /var/log/kern.log                     # if rsyslog writes kern.log
```

## Cheat sheet

**`journalctl` filters**

| Command | Does |
|---|---|
| `-u UNIT` | one service |
| `-t TAG` | by identifier |
| `-p err` | err and worse |
| `-k` | kernel only |
| `-b` / `-b -1` | this / previous boot |
| `--since "1 hour ago"` / `--until` | time window |
| `_PID=` / `_UID=` / `FIELD=value` | by field |
| `-g REGEX` | grep the message |

**`journalctl` output**

| Command | Does |
|---|---|
| `-f` / `-e` / `-r` / `-n N` | follow / end / reverse / last N |
| `-o cat` | message only |
| `-o verbose` / `-o json` | all fields |
| `-q` | no info lines |
| `-F FIELD` | values of a field |
| `--list-boots` | boots |

**Writing and maintenance**

| Command | Does |
|---|---|
| `logger -t TAG -p user.err MSG` | write an entry |
| `cmd \| systemd-cat -t TAG` | pipe into the journal |
| `/etc/systemd/journald.conf.d/` | drop-in config |
| `--disk-usage` | space used |
| `--vacuum-size=` / `--vacuum-time=` | shrink |
| `mkdir /var/log/journal` | make persistent |

**`dmesg`**

| Command | Does |
|---|---|
| `dmesg -T` | readable times |
| `dmesg -w` / `-Tw` | follow |
| `dmesg --level=err,warn` | exactly these levels |
| `dmesg -x` | show facility:level |
| `dmesg -F FILE` | read a saved log |
| `journalctl -k` | kernel log from the journal |
