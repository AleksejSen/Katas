# Linux Kata Lab: a practice "cloud VM" in Docker

Practice on a disposable Ubuntu 24.04 machine called `cloud-vm-01`. There
are two tracks:

- **Exercises** (`e00`-`e29`): one tool family each (navigation, cut/sort,
  grep, awk, find, networking, systemd, storage, ssh, bash scripting ...). Each one comes
  with a thorough guide to the commands and **practice files** to work on.
- **Challenges** (`01`-`11`): realistic incidents that combine those tools.

The machine runs **systemd** as PID 1, like a real server, so services,
timers and the journal work for real.

Each challenge **builds a live scenario**: runaway processes,
a backdoor on an open port, a disk full of deleted-but-open logs, malicious
cron jobs. You solve it with real commands, and `kata check` verifies the
machine's state.

Files, users, services and the network in the lab are separate from your
own computer. Break them freely and reset in seconds. The one thing it
shares is the **kernel** (see "How it works").

## Quick start

```bash
cd linux_kata/lab
./lab.sh            # builds the image (first time) and opens a shell as "student"
```

Inside the lab:

```bash
kata list           # all exercises and challenges + status
kata start e5       # set up exercise e05 (practice files) and show the task
kata learn e5       # read the guide: commands explained with examples
kata hint e5        # stuck? hints first...
kata check e5       # verify your work
kata solution e5    # ...reference solution as a last resort
kata start 1        # the same for challenge 01
```

Exercise practice files live in `~/practice/eNN/`, and their answers go
in `~/answers/eNN/qN`. Usually that is a command's output:
`cut -d, -f1 data.csv > ~/answers/e05/q1`. Challenge answers that are
*values* (a PID, a path, a count) go into `~/answers/`. Everything else is
checked by inspecting the machine. You have passwordless
`sudo` (password `student` if anything asks).

## Exercises

| # | Exercise | You practise |
|---|----------|--------------|
| e00 | Terminal shortcuts | readline keys (`Ctrl+A/E/U/K/W/Y/R`), history expansion (`!!`, `!$`, `^a^b`), job control (`Ctrl+Z`, `bg`, `fg`, `&`) |
| e01 | Navigation | `pwd`, `cd`, `ls` (all the flags), `tree`, `readlink`, `stat`, absolute vs relative paths, `mkdir -p` |
| e02 | File operations | `touch`, `cp -a`, `mv`, `rm --`, brace expansion, globs, `ln`/`ln -s`, `file`, `chmod` |
| e03 | Shell environment | `compgen -c/-b/-a/-u/-g`, `type`, `command -v`, variables, `export`, `PATH`, `$?`, aliases, functions, `~/.bashrc`, `source` |
| e04 | Viewing files | `cat -A`, `less`, `head`, `tail -n +N`, `tail -f`, `sed -n 'a,bp'`, `wc`, `tac`, `strings`, `diff`, `cmp`, `comm`, `sha256sum -c` |
| e05 | Columns and counting | `cut`, `sort -t -k -n -h -V -u`, `uniq -c/-d`, `tr`, `paste`, `column`, `head`/`tail` on sorted data, `less -S`, sum with `paste -sd+ \| bc` |
| e06 | Pipes and redirection | `>`, `>>`, `2>`, `2>&1`, `/dev/null`, here-docs, `<<<`, `tee`, `sudo tee`, `xargs -0`, `<(...)`, `pipefail`, generating input: `seq`, `{1..10}`, `printf`, `yes`, `shuf` |
| e07 | grep | `-i -v -c -n -w -o -A -r -l --include -F -E`, regular expressions, IPs/e-mails |
| e08 | sed | `s///g`, `-n p`, `d`, `a`/`i`, addresses and ranges, capture groups, `-i.bak` |
| e09 | awk | fields, `-F`, patterns, `BEGIN`/`END`, sums, arrays, `!seen[$0]++`, `printf`, `toupper` |
| e10 | find | `-name -iname -type -size -mtime -empty -perm -user -xtype l`, `-delete`, `-exec {} +`, `-printf` |
| e11 | Account lookups | `getent passwd/group/services/hosts`, `compgen -u/-g`, `id`, `groups`, `passwd -S`, `chage -l` |
| e12 | Archives | `tar -c/-t/-x` with `-z/-J`, `--exclude`, one member, `-O`, `-r`, `gzip -k/-t`, `zgrep`, `zip -r`, `unzip -Z1/-d` |
| e13 | System monitoring | `uname`, `nproc`, `free`, `df -T`, `du`, `/etc/os-release`, `ps -o/--sort`, `pgrep`, `renice`, `pkill` |
| e14 | Networking | `ip addr/link/route`, `/etc/resolv.conf`, `ss -tlnp`, `curl -I/-w/-d/-O`, `nc`, `sha256sum -c`, `getent hosts`, `ping` |
| e15 | Packages, services, logs | `dpkg -l/-S/-L`, `apt install`, `service`, `zcat -f`/`zgrep`, logrotate, `systemctl`/`journalctl` |
| e16 | tmux | sessions (`new -s`, `attach -t`, `ls`, `kill-session`), detach, windows, panes, moving panes (`break-pane`, `join-pane`), copy mode, `capture-pane`, `send-keys`, `~/.tmux.conf` |
| e17 | systemd | unit files, `enable --now`, `User=`, `Restart=`, drop-ins (`systemctl edit`), exit statuses, `mask`, timers (`OnCalendar=`, `Persistent=`), targets |
| e18 | Journal and kernel log | `journalctl -u/-t/-p/-k/-b/--since/-o cat/-o json`, custom fields, `logger`, `systemd-cat`, journald drop-ins, `dmesg -T/-w/--level/-F`, OOM and I/O errors |
| e19 | Network configuration | `ip link/addr/route add`, dummy, bridge, veth, network namespaces, `tcpdump`, `nft` tables/chains/rules, `/etc/nftables.conf`, `ethtool`, netplan, nmcli |
| e20 | Kernel, boot and time | `uname`, `/proc/cmdline`, `lsmod`, `sysctl` + `/etc/sysctl.d`, `/proc`, `/sys`, `systemd-analyze`, GRUB, rescue boot, `timedatectl`, `date -d`, `TZ=`, chrony |
| e21 | Storage | `lsblk`, `blkid`, `findmnt`, GPT with `sfdisk`/`fdisk`/`parted`, loop devices, `mkfs`, `mount`, `/etc/fstab` by UUID, `e2fsck`, LVM (`pvcreate`, `vgcreate`, `lvcreate`, `lvextend -r`) |
| e22 | SSH | `ssh-keygen`, `ssh-copy-id`, `~/.ssh/config`, `known_hosts`, `-L` tunnels, `scp`, `ssh-agent`, `sshd_config.d` hardening, `sshd -t/-T` |
| e23 | Advanced permissions | `sudoers.d` + `visudo`, `sudo -l -U`, shell escapes, ACLs (`setfacl`, mask, default ACLs), `umask`, `chattr +i/+a`, `setcap`/`getcap`, setuid audit |
| e24 | Performance | `vmstat`, `mpstat`, `iostat`, `pidstat -u/-d/-r`, `lsof`, `strace -p/-e/-c`, `ss` SYN-SENT, `taskset`, `sar` |
| e25 | Handy utilities | `basename`, `dirname`, `realpath`, `mktemp`, `patch`, `split`, `dd`, `xxd`, `base64`, `numfmt`, `iconv`, `envsubst`, `timeout`, `watch`, duplicates by checksum, `flock` |
| e26 | Bash basics | script files, quoting, `$1 $# "$@" $?`, `if`/`elif`, `[ ]` vs `[[ ]]` vs `(( ))`, file/string/number test flags, `case`, `for`, C-style `for`, `while`, `until`, `while read`, `break`/`continue`, functions, `local` |
| e27 | Bash data, expansion, I/O | arrays and `declare -A` maps, `printf`, here-docs and here-strings, `${v:?}` `${v:=}` `${v:+}` substrings, `BASH_REMATCH`, brace expansion, `globstar`/`nullglob`/`extglob`, `export`, `source`, subshells, `<( )`, `exec` and fds, `PIPESTATUS`, `&` + `wait`, signals and `trap`, `at`, `select`, recursion, `expect` |
| e28 | Bash scripts for admins | `set -euo pipefail`, exit codes, `getopts`, `mapfile`, `mktemp` + `trap`, `flock`, atomic deploys, dry-run, `logger`, cron, `shellcheck` |
| e29 | Daily drill | the everyday commands in one kata: files, `find`, `grep`, `sort`/`uniq`, `sed`, `awk`, redirection, `tar`, users and groups, `ps`/`kill`, `journalctl`, `ip`, `ss`, `lsof`, `nc`, `curl`, `ssh`/`scp`/`rsync`, sshd, `vim`, `crontab`, loops. New random data at each start: repeat it often |

Suggested order: e00 → e28, then the challenges. Repeat e29 as a daily review.

## Challenges

| # | Challenge | You practise |
|---|-----------|--------------|
| 01 | Users and groups | `useradd`, `usermod -aG`, `userdel -r`, `groupadd`, `passwd -l/-e`, `chage`, `id`, `getent` |
| 02 | Permissions | `chmod` (octal + symbolic), `chown -R`, setgid/sticky bits, `find -perm`, `stat` |
| 03 | Biggest files | `df`, `du`, `find -size/-mtime/-printf/-delete`, `sort -h/-n`, `head`, `awk` sums |
| 04 | Log analysis | pipes: `awk`, `cut`, `sort`, `uniq -c`, `grep -oE`, `wc`; top IPs, 404s, brute-force |
| 05 | Resource hogs | `top`, `ps --sort`, `pgrep/pkill`, `kill` signals (TERM vs KILL), `renice`, load average |
| 06 | Ports | `ss -tulnp`, `lsof -i`, `fuser`, `/proc/PID`, `curl`, `nc`, localhost vs 0.0.0.0 |
| 07 | Disk full | `df` vs `du`, `lsof +L1`, `/proc/PID/fd`, `truncate`, inodes, mass deletes |
| 08 | Cron | crontab syntax, `crontab -e/-l/-u`, `/etc/cron.d`, removing malicious persistence |
| 09 | Backups | `tar` (create/list/extract one file/exclude), `gzip`/`zcat`/`zgrep`, `rsync --delete` |
| 10 | Security audit | `grep -r --include`, `sed -i`, `xargs`, `find -mtime/-perm -4000/-nouser`, `/etc/passwd` |
| 11 | Crashing service | `systemctl status`, start limits, `reset-failed`, `journalctl -u`, permissions for a service user, `ss -tlnp`, `enable` |

Suggested order: 01 → 11. Challenges are independent, so you can jump around.

## Managing the lab

| Command | What it does |
|---------|--------------|
| `./lab.sh` | start (if needed) and open a shell as `student` |
| `./lab.sh root` | shell as root |
| `./lab.sh reset` | throw the machine away and start a fresh one |
| `./lab.sh down` | stop and remove the container |
| `./lab.sh rebuild` | rebuild the image (after changing `Dockerfile` or `bin/`) |

`kata start N` can be run again at any time to reset just one scenario.

## How it works

```
lab/
├── Dockerfile          Ubuntu 24.04 + admin tools, user "student" with sudo
├── lab.sh              build / run / shell helper
├── bin/kata            the runner (installed in /usr/local/bin)
├── bin/lab-init        container entrypoint: prepares cgroups and loop devices, starts systemd
├── exercises/          mounted read-only at /kata/exercises
│   ├── lib.sh          exercise helpers (builds on challenges/lib.sh)
│   └── eNN-name/       same six files as a challenge, plus an optional
│                       cleanup.sh that stops its background processes
└── challenges/         mounted read-only at /kata/challenges
    ├── lib.sh          helpers shared by setup/check scripts
    └── NN-name/
        ├── README.md   the task
        ├── LEARN.md    guide: concepts, commands, examples, cheat sheet
        ├── HINTS.md
        ├── SOLUTION.md
        ├── setup.sh    builds the scenario (runs as root)
        └── check.sh    verifies the result (runs as root)
```

The container runs **systemd as PID 1** (`bin/lab-init` remounts the
cgroup tree writable, then starts `/sbin/init`). It is **not**
`--privileged`, but it gets the extra capabilities a real admin needs:

| Flag | Why |
|---|---|
| `SYS_ADMIN`, no AppArmor profile, `--cgroupns=private` | systemd manages its own cgroups; `mount` works |
| `SYS_PTRACE` | `lsof`, `ss -p`, `strace` on other users' processes |
| `SYS_NICE` | `renice` other users' processes |
| `NET_ADMIN`, `NET_RAW` | interfaces, routes, namespaces, nftables, tcpdump: all inside the container's own network namespace |
| `SYSLOG` | `dmesg` |
| `LINUX_IMMUTABLE` | `chattr +i/+a` |
| `SYS_RESOURCE`, `IPC_LOCK` | online filesystem resize, LVM |
| `/dev/loop-control` + block major 7 | loop devices for the storage exercise |
| `/dev/mapper/control` + device-mapper major | LVM, **only** if your computer has no device-mapper volumes (LVM/LUKS) of its own |

What that means for your computer: a container shares the host's
**kernel**. `dmesg` shows your computer's kernel log, `lsmod` its modules,
and root in the lab could change kernel-wide settings (it can remount
`/proc/sys` writable) or clear the kernel log. Loop devices and LVM
volumes are kernel objects too: `./lab.sh down` and `reset` release them
first (each exercise's `cleanup.sh`). Files, users, services and the
network inside the lab are separate from your machine, as before.

To run a second, throw-away copy next to your lab (e.g. to test changes):
`LAB_NAME=kata-test ./lab.sh up`.

### Adding an exercise

Create `exercises/e29-something/` with the same six files. Scripts start
with `source "$(dirname "$0")/../lib.sh"`. `fresh_dirs` creates
`$P` (`~/practice/eNN`) and `$A` (`~/answers/eNN`), and `give_to_student`
hands them to the student. In `check.sh`, use `check_output qN EXPECTED
LABEL` (spacing doesn't matter), `check_sorted` (line order doesn't matter),
`check_cmd qN REGEX LABEL` (for "write the command" answers) and
`ok TEST... -- LABEL`. If `setup.sh` starts background processes, add a
`cleanup.sh` that stops them. `kata` runs it when the exercise passes and
before any other exercise or challenge starts.

### Adding a challenge

Create `challenges/11-something/` with the six files above. `setup.sh` and
`check.sh` start with `source "$(dirname "$0")/../lib.sh"`. Use `$STATE`
(a root-only directory) to store expected answers, `check_answer FILE
EXPECTED LABEL` for answer files, and `pass`/`fail` + `finish` for state
checks. Since `challenges/` is mounted live, it shows up in `kata list`
right away.
