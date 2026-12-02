# Learn: packages, services and logs

---

## 1. Packages on Debian/Ubuntu: `apt` and `dpkg`

`dpkg` installs single `.deb` files and keeps the database of what is
installed. `apt` sits on top: it downloads from repositories and resolves
dependencies.

### apt

```bash
sudo apt update                  # refresh the package lists (do this first!)
sudo apt upgrade                 # upgrade everything that can be upgraded
sudo apt full-upgrade            # ... also when packages must be added/removed
sudo apt install figlet          # install (-y: don't ask)
sudo apt install ./pkg.deb       # install a local file, with dependencies
sudo apt remove figlet           # remove, keep config files
sudo apt purge figlet            # remove including config files
sudo apt autoremove              # remove dependencies nobody needs any more
apt search figlet                # search names and descriptions
apt show figlet                  # details: version, size, dependencies, description
apt list --installed             # installed packages
apt list --upgradable            # what `upgrade` would update
apt-cache policy nginx           # installed vs available versions, and from which repo
apt-mark hold nginx              # never upgrade this package (unhold to undo)
```

Repositories are configured in `/etc/apt/sources.list` and
`/etc/apt/sources.list.d/`. Logs of what apt did: `/var/log/apt/history.log`
and `/var/log/dpkg.log`.

`apt` is meant for people. In scripts use `apt-get` / `apt-cache`, whose
output format stays stable.

### dpkg: querying what is installed

```bash
dpkg -l                          # all packages (ii = installed)
dpkg -l | grep '^ii' | wc -l     # count installed packages
dpkg -l 'nginx*'                 # matching packages
dpkg -s bash                     # status and details of one package
dpkg -S /usr/bin/curl            # which package owns this file? -> curl: /usr/bin/curl
dpkg -S "$(command -v ls)"       # which package does a command come from?
dpkg -L cron                     # all files a package installed
dpkg-query -W -f='${Version}\n' bash          # just the version
dpkg-query -W -f='${Package} ${Installed-Size}\n' | sort -k2 -n | tail   # biggest packages
sudo dpkg -i pkg.deb             # install a .deb (no dependency resolution)
```

### Other distributions

| Task | Debian/Ubuntu | RHEL/Fedora | Alpine | Arch |
|------|---------------|-------------|--------|------|
| refresh | `apt update` | (automatic) | `apk update` | `pacman -Sy` |
| install | `apt install x` | `dnf install x` | `apk add x` | `pacman -S x` |
| remove | `apt remove x` | `dnf remove x` | `apk del x` | `pacman -R x` |
| owner of a file | `dpkg -S f` | `rpm -qf f` | `apk info --who-owns f` | `pacman -Qo f` |
| files of a package | `dpkg -L x` | `rpm -ql x` | `apk info -L x` | `pacman -Ql x` |

## 2. Services: systemd and `systemctl`

Almost every modern distribution uses **systemd** as PID 1. It starts
**units**: services (`nginx.service`), timers, mounts, sockets.

```bash
systemctl status nginx           # running? since when? PID, memory, last log lines
sudo systemctl start nginx       # start now
sudo systemctl stop nginx        # stop now
sudo systemctl restart nginx     # stop + start
sudo systemctl reload nginx      # re-read config without stopping (if supported)
sudo systemctl enable nginx      # start at boot (creates a symlink)
sudo systemctl enable --now nginx    # enable + start
sudo systemctl disable nginx     # don't start at boot
systemctl is-active nginx        # active / inactive (good for scripts)
systemctl is-enabled nginx       # enabled / disabled
systemctl --failed               # units that failed (= systemctl list-units --failed)
systemctl list-units --type=service          # loaded services
systemctl list-unit-files --state=enabled    # what starts at boot
systemctl cat nginx              # show the unit file
sudo systemctl edit nginx        # override settings in a drop-in file
sudo systemctl daemon-reload     # after editing unit files
systemctl list-timers            # systemd's cron replacement
sudo systemctl mask nginx        # make it impossible to start
```

A minimal unit file, `/etc/systemd/system/shop.service`:

```ini
[Unit]
Description=Shop API
After=network.target

[Service]
User=shop
WorkingDirectory=/srv/shop
ExecStart=/srv/shop/bin/server --port 8080
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

Then: `sudo systemctl daemon-reload && sudo systemctl enable --now shop`.

### Without systemd (most containers, old systems)

```bash
service --status-all             # [ + ] running, [ - ] stopped
sudo service cron start          # runs /etc/init.d/cron start
sudo service cron status
ls /etc/init.d/
```

## 3. Logs

### Classic log files: `/var/log`

| File | Contains |
|------|----------|
| `/var/log/syslog` (Debian) / `messages` (RHEL) | general system log |
| `/var/log/auth.log` (Debian) / `secure` (RHEL) | logins, sudo, ssh |
| `/var/log/kern.log` | kernel messages |
| `/var/log/dpkg.log`, `/var/log/apt/` | package changes |
| `/var/log/nginx/`, `/var/log/apache2/` | web server access/error logs |
| `/var/log/wtmp`, `btmp`, `lastlog` | binary login records (`last`, `lastb`, `lastlog`) |

Many are readable only by root and the `adm` group: use `sudo`, or add
admins to `adm`.

### Reading logs

```bash
sudo tail -f /var/log/auth.log                    # watch live
sudo grep 'Failed password' /var/log/auth.log | wc -l
sudo grep 'Failed password' /var/log/auth.log | grep -oE 'from [0-9.]+' | sort | uniq -c | sort -rn | head
sudo less +G /var/log/syslog                      # open at the end
```

### Rotated logs

`logrotate` renames logs regularly so they don't grow forever:
`app.log` → `app.log.1` → `app.log.2.gz` → ... The **highest number is the
oldest**. Older rotations are usually compressed.

```bash
ls -ltr /var/log/kata-shop/                       # oldest first
zcat -f app.log.2.gz app.log.1 app.log | grep ERROR   # oldest → newest, -f passes plain files through
zgrep -h ERROR app.log*                           # grep plain and .gz files alike (-h: no file names)
zgrep -c ERROR app.log*                           # count per file
```

### logrotate configuration

Global settings are in `/etc/logrotate.conf`, per-application files in
`/etc/logrotate.d/`. It runs once a day (cron or a systemd timer).

```
/var/log/kata-shop/*.log {
    daily               # or weekly / monthly / size 100M
    rotate 7            # keep 7 old files
    compress            # gzip old files
    delaycompress       # ... but not the most recent one (.1 stays plain)
    missingok           # no error if the log is missing
    notifempty          # don't rotate empty logs
    create 0640 www-data adm   # create a new empty log with these permissions
    copytruncate        # for apps that can't reopen their log (copy, then truncate)
    postrotate
        systemctl reload nginx > /dev/null 2>&1 || true
    endscript
}
```

```bash
sudo logrotate -d /etc/logrotate.d/kata-shop    # dry run: show what it would do
sudo logrotate -f /etc/logrotate.d/kata-shop    # force a rotation now
```

### journald and `journalctl`

On systemd systems, all service output goes to the **journal**:

```bash
journalctl                         # everything (oldest first, in a pager)
journalctl -e                      # jump to the end
journalctl -f                      # follow (like tail -f)
journalctl -u ssh                  # one unit
journalctl -u ssh -f               # one unit, follow
journalctl -u nginx --since "1 hour ago"
journalctl --since "2024-05-04 10:00" --until "2024-05-04 11:00"
journalctl -b                      # since the last boot (-b -1: the boot before)
journalctl -p err                  # priority err and worse
journalctl -k                      # kernel messages (like dmesg)
journalctl _PID=1234               # one process
journalctl -o json-pretty -n 5     # structured output
journalctl --disk-usage            # how much space the journal uses
sudo journalctl --vacuum-time=7d   # delete entries older than 7 days
```

### Writing to the log

```bash
logger "backup finished"           # to syslog/journal from a script
logger -t backup -p user.err "backup FAILED"
```

## Cheat sheet

**`apt`**

| Command | Does |
|---|---|
| `apt update` | refresh package lists |
| `apt upgrade` | upgrade all |
| `apt install` / `remove` / `purge P` | install / remove / remove with config |
| `apt autoremove` | remove unused dependencies |
| `apt search` / `show P` | find / details |
| `apt list --installed` | installed packages |
| `apt-cache policy P` | installed vs candidate version |

**`dpkg`**

| Command | Does |
|---|---|
| `dpkg -l` | installed packages |
| `dpkg -s P` | status of P |
| `dpkg -S FILE` | which package owns FILE |
| `dpkg -L P` | files in P |
| `dpkg-query -W -f='${Version}' P` | version only |

**Services**

| Command | Does |
|---|---|
| `systemctl status X` | state and recent logs |
| `systemctl start` / `stop` / `restart X` | control now |
| `systemctl reload X` | reload config |
| `systemctl enable --now X` | start now and at boot |
| `systemctl disable X` | not at boot |
| `systemctl is-active X` | for scripts |
| `systemctl --failed` | failed units |
| `systemctl cat` / `edit X` | show / override unit |
| `systemctl daemon-reload` | after editing units |
| `service --status-all` | old-style overview |
| `service X start` / `status` | old-style control |

**Logs**

| Command | Does |
|---|---|
| `/var/log/syslog` | system log |
| `/var/log/auth.log` | logins, sudo |
| `tail -f log` | follow |
| `zcat -f log*` | read rotated and plain together |
| `zgrep -h pat log*` | search, no filenames |
| `logrotate -d` / `-f conf` | dry run / force rotation |
| `/etc/logrotate.d/` | rotation configs |
