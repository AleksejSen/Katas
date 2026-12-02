# Learn: beyond rwx

Challenge 02 covers the basics: owner/group/other, `chmod`, `chown`,
setgid directories, the sticky bit. Real servers need finer tools:

| Tool | Answers the question |
|---|---|
| **sudo** / sudoers | which user may run which command as whom? |
| **ACLs** | can I give *one more* user or group access to a file? |
| **umask** | which permissions do *new* files get? |
| **attributes** (`chattr`) | can a file be protected even from root? |
| **capabilities** | can a program get *one* root power instead of all of them? |
| **setuid/setgid** | which programs run with their owner's rights, and are they safe? |

---

## 1. sudo and sudoers

`sudo` checks `/etc/sudoers` and `/etc/sudoers.d/*`. **Always edit with
`visudo`**: it locks the file and checks the syntax before saving. A
broken sudoers file can lock everybody out of root.

```bash
sudo visudo                          # main file
sudo visudo -f /etc/sudoers.d/ops    # a drop-in (preferred: one file per purpose)
sudo visudo -c                       # check all files
sudo -l                              # what may I run?
sudo -l -U alice                     # what may alice run? (as root)
sudo -l -U alice /usr/bin/systemctl restart nginx   # may she run exactly this? (exit code)
```

Rule format:

```
WHO    WHERE = (AS_USER:AS_GROUP)  [TAG:] COMMANDS
alice  ALL   = (ALL:ALL)           ALL                          # everything, as anyone
%sudo  ALL   = (ALL:ALL)           ALL                          # group (Debian: sudo, RHEL: wheel)
%ops   ALL   = (root)              NOPASSWD: /usr/bin/systemctl restart kata-web
bob    ALL   = (www-data)          ALL                          # anything, but only as www-data
deploy ALL   = (root)              NOPASSWD: /usr/bin/systemctl restart app, /usr/bin/systemctl status app
```

```bash
sudo -u www-data whoami              # run as another user (bob's rule above)
sudo -u www-data -s                  # a shell as that user
sudo -i                              # root login shell
```

Aliases keep big files readable:

```
Cmnd_Alias  WEB = /usr/bin/systemctl restart nginx, /usr/bin/systemctl reload nginx
User_Alias  WEBADMINS = alice, carol
WEBADMINS   ALL = (root) NOPASSWD: WEB
Defaults    timestamp_timeout=5      # minutes until sudo asks again
Defaults    logfile=/var/log/sudo.log
```

Rules that bite:

- **Full paths** for commands: `/usr/bin/systemctl`, not `systemctl`
  (`which systemctl`).
- Arguments are matched literally, and a `*` matches spaces too:
  `/usr/bin/tail /var/log/*` also allows `tail /var/log/../../etc/shadow`.
- **The last matching rule wins.**
- Files in `/etc/sudoers.d/` must not contain `.` or end in `~`, otherwise
  they're ignored. Mode `440`.
- **Shell escapes**: many programs can start other programs. Allowing
  them via sudo = allowing a root shell: `less`, `more`, `man`, `vi`/`vim`,
  `nano` (^R^X), `find -exec`, `awk 'BEGIN{system("sh")}'`, `python`, `tar
  --checkpoint-action`, `git`, `env` ... ([GTFOBins](https://gtfobins.github.io)
  lists them). For reading logs use `journalctl` rules, `sudoedit`, or
  group `adm` instead.
- `sudoedit /etc/nginx/nginx.conf` (rule: `sudoedit /etc/nginx/*.conf`)
  edits a copy with *your* editor as *you*, then copies it back as root.
  This is the safe way to delegate file edits.

Logs: `sudo journalctl _COMM=sudo` or `/var/log/auth.log`.

## 2. ACLs: access control lists

Classic permissions have exactly **one** owner and **one** group. ACLs add
entries for further users and groups.

```bash
getfacl file                         # show
setfacl -m u:bob:rx dir              # modify: add/replace an entry for user bob
setfacl -m g:auditors:r file         # for a group
setfacl -R -m u:bob:rX dir           # recursive; capital X = x only for directories (and already-executable files)
setfacl -d -m u:bob:r dir            # DEFAULT ACL: inherited by new files in dir
setfacl -x u:bob file                # remove bob's entry
setfacl -b file                      # remove all ACLs
getfacl a | setfacl --set-file=- b   # copy ACLs from a to b
```

```
$ getfacl /srv/e23/reports
# file: srv/e23/reports
# owner: root
# group: root
user::rwx              ← owner (= the classic owner bits)
user:bob:r-x           ← named user
group::r-x             ← owning group
mask::r-x              ← upper limit for named users, named groups and group::
other::---
default:user:bob:r--   ← inherited by new files
```

`ls -l` shows a **`+`** after the mode when there is an ACL:
`drwxr-x---+`. Then **the group bits shown by `ls` are the mask**, not the
group's permissions.

**The mask**: the effective permission of every named entry (and the
group) is `entry AND mask`. `getfacl` shows `#effective:` where they
differ. `chmod g=...` on a file with an ACL changes the **mask**, so a
careless `chmod 640` can silently take rights away from ACL users.

Copying with `cp` drops ACLs unless you use `cp -a` / `cp --preserve=all`.
`tar --acls` and `rsync -A` keep them.

## 3. umask: permissions of new files

New files start at `666` (rw for all), new directories at `777`. The
**umask** lists the bits to **remove**:

| umask | files | directories | typical for |
|---|---|---|---|
| `022` | 644 | 755 | most systems: others can read |
| `002` | 664 | 775 | shared group work (Debian with user groups) |
| `027` | 640 | 750 | servers: others get nothing |
| `077` | 600 | 700 | private: only me |

```bash
umask                    # 0022
umask -S                 # u=rwx,g=rx,o=rx
umask 027                # for this shell
echo 'umask 027' >> ~/.bashrc     # for me, permanently
```

System-wide: `/etc/login.defs` (`UMASK`), `/etc/profile`, pam_umask.
Services: `UMask=0027` in a systemd unit.

## 4. File attributes: `chattr` / `lsattr`

Extra flags stored by the filesystem (ext4, xfs, btrfs), enforced even
for root:

```bash
lsattr file                   # ----i---------e---- file
sudo chattr +i file           # immutable: no write, delete, rename or hard link. Not even by root
sudo chattr -i file
sudo chattr +a log            # append-only: only >> works (great for logs)
sudo chattr -R +i dir/
lsattr -d dir                 # the directory itself
```

| Letter | Meaning |
|---|---|
| `i` | immutable |
| `a` | append only |
| `e` | extents (ext4 default, ignore) |
| `A` | don't update atime |
| `C` | no copy-on-write (btrfs) |

When root gets `Operation not permitted` on a file whose permissions look
fine, check `lsattr`. Attackers use `+i` to protect their backdoors;
admins use it for critical config files.

## 5. Capabilities: one root power instead of all

Root's powers are split into ~40 **capabilities**. A program can get
just the ones it needs, instead of being setuid root:

| Capability | Allows |
|---|---|
| `cap_net_raw` | raw sockets (ping, tcpdump) |
| `cap_net_bind_service` | bind ports below 1024 |
| `cap_net_admin` | change interfaces, routes, firewall |
| `cap_sys_ptrace` | trace other processes (strace, gdb) |
| `cap_dac_override` | ignore file permissions |
| `cap_chown` | change file owners |
| `cap_sys_admin` | "the new root": mount and lots more |
| `cap_sys_time` | set the clock |

File capabilities:

```bash
getcap /usr/bin/ping                            # /usr/bin/ping cap_net_raw=ep
sudo setcap cap_net_raw+ep /usr/local/bin/kata-ping
sudo setcap cap_net_bind_service+ep /usr/local/bin/myserver   # port 80 without root
sudo setcap -r file                             # remove
getcap -r / 2>/dev/null                         # audit: every file with capabilities
```

`e` = effective, `p` = permitted, `i` = inheritable. `+ep` is what you
normally want. Copying a file (`cp`) drops its capabilities.

Process capabilities:

```bash
grep Cap /proc/self/status        # bit masks
capsh --decode=0000003fffffffff   # into names
getpcaps PID
```

systemd units: `AmbientCapabilities=CAP_NET_BIND_SERVICE` with
`User=app` lets a service bind port 80 without running as root.
Containers drop most capabilities. This lab adds some back (see
`lab.sh`).

## 6. setuid and setgid programs

A **setuid** file runs with its **owner's** UID (`passwd` must write
`/etc/shadow`). `ls -l` shows `s` instead of `x`: `-rwsr-xr-x`.

```bash
find / -xdev -perm -4000 -type f 2>/dev/null     # setuid files
find / -xdev -perm -2000 -type f 2>/dev/null     # setgid files
sudo chmod u-s file                              # remove setuid
sudo chmod 4755 file                             # set it (rarely a good idea)
```

Normal setuid-root programs: `passwd`, `su`, `sudo`, `mount`, `umount`,
`chsh`, `newgrp`, `gpasswd`, `ping` (on old systems). Anything else,
especially in `/usr/local`, `/tmp` or home directories, needs a good
explanation. A setuid **interpreter, editor, pager, `find`, `cp` or
`tar`** gives every user root. Mount untrusted filesystems with `nosuid`.

## Cheat sheet

**sudo**

| Command | Does |
|---|---|
| `visudo -f /etc/sudoers.d/x` | edit safely |
| `visudo -c` | check syntax |
| `sudo -l` / `sudo -l -U u` | what may I / u run |
| `%grp ALL=(root) NOPASSWD: /full/cmd args` | one command |
| `u ALL=(www-data) ALL` | act as another user |
| `sudo -u user cmd` | run as user |
| `sudoedit file` | safe delegated editing |

**ACL**

| Command | Does |
|---|---|
| `getfacl f` | show |
| `setfacl -m u:x:rwx f` / `g:x:` | add/modify |
| `setfacl -d -m ...` | default (inherited) |
| `setfacl -R -m u:x:rX dir` | recursive |
| `setfacl -x u:x` / `-b` | remove one / all |
| `+` in `ls -l` | has an ACL |

**umask, attributes, capabilities**

| Command | Does |
|---|---|
| `umask 027` | new files 640, dirs 750 |
| `lsattr f` / `chattr +i` / `+a` | immutable / append-only |
| `getcap -r /` | find capabilities |
| `setcap cap_net_raw+ep f` / `-r` | set / remove |
| `find / -perm -4000` | setuid audit |
