# Linux Kata Lab: a practice "cloud VM" in Docker

Real sysadmin scenarios on a disposable Ubuntu 24.04 machine called
`cloud-vm-01`. Each challenge **builds a live scenario**: runaway processes,
a backdoor on an open port, a disk full of deleted-but-open logs, malicious
cron jobs. You solve it with real commands, and `kata check` verifies the
machine's state.

Nothing you do in the lab touches your own computer. Break it freely and
reset it in seconds.

## Quick start

```bash
cd linux_kata/lab
./lab.sh            # builds the image (first time) and opens a shell as "student"
```

Inside the lab:

```bash
kata list           # all challenges + status
kata start 1        # set up challenge 01 and show the task
kata learn 1        # read the guide: commands explained with examples
kata hint 1         # stuck? hints first...
kata check 1        # verify your work
kata solution 1     # ...reference solution as a last resort
```

Answers that are *values* (a PID, a path, a count) go into `~/answers/`.
Everything else is checked by inspecting the machine. You have passwordless
`sudo` (password `student` if anything asks).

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

Suggested order: 01 → 10. Challenges are independent, so you can jump around.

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
├── bin/kata            the challenge runner (installed in /usr/local/bin)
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

The container runs with `--init` (so background "services" keep running and
get reaped) and `SYS_PTRACE` (so `lsof`/`ss -p` can see other users'
processes, as on a real VM). There is no systemd, so use `service cron start`
rather than `systemctl`.

### Adding a challenge

Create `challenges/11-something/` with the six files above. `setup.sh` and
`check.sh` start with `source "$(dirname "$0")/../lib.sh"`. Use `$STATE`
(a root-only directory) to store expected answers, `check_answer FILE
EXPECTED LABEL` for answer files, and `pass`/`fail` + `finish` for state
checks. Since `challenges/` is mounted live, it shows up in `kata list`
right away.
