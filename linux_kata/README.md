# Linux Kata Exercises

This directory contains comprehensive Linux command line exercises to help you master essential Linux skills.

## 🐳 Hands-on Lab (Docker)

Everything happens in `lab/`, a disposable "cloud VM" in Docker. Files,
users, services and the network there are separate from your own machine.
It shares only your kernel (see `lab/README.md`).

```bash
cd lab && ./lab.sh     # then: kata list / kata start e0 / kata learn e0
```

**Exercises** (`e00`-`e29`) are drills, one tool family each. Every
exercise has:

- `LEARN.md`: a thorough guide to the commands, with examples and a cheat sheet
- `README.md`: the tasks, run on **practice files** created in `~/practice/eNN/`
- `HINTS.md`, `SOLUTION.md`, and an automatic checker (`kata check eN`)

| | Exercise | | Exercise |
|---|---|---|---|
| e00 | terminal shortcuts, history, job control | e08 | sed |
| e01 | navigation: cd, ls, tree, paths | e09 | awk |
| e02 | file operations, links, globs | e10 | find |
| e03 | shell environment: compgen, type, PATH, aliases | e11 | account lookups: getent, compgen, id |
| e04 | viewing files: cat, less, head, tail, wc | e12 | archives: tar, gzip, xz, zip |
| e05 | cut, sort, uniq, tr, paste, column | e13 | system monitoring: ps, free, df, du, renice |
| e06 | pipes, redirection, tee, xargs, seq | e14 | networking: ip, ss, curl, nc, DNS |
| e07 | grep and regular expressions | e15 | packages, services and logs |
| e16 | tmux: sessions, windows, panes | e17 | systemd: units, drop-ins, timers |
| e18 | journalctl and dmesg | e19 | network config: namespaces, tcpdump, nftables |
| e20 | kernel, boot (GRUB), time and NTP | e21 | storage: partitions, mkfs, fstab, LVM |
| e22 | SSH: keys, config, tunnels, sshd | e23 | sudoers, ACLs, umask, chattr, capabilities |
| e24 | performance: vmstat, pidstat, strace | e25 | handy utilities: diff/patch, dd, flock ... |
| e26 | bash basics: if, test flags, case, loops, functions | e27 | bash data and I/O: arrays, printf, here-docs, fds, jobs, expect |
| e28 | bash scripts for admins: getopts, trap, flock, shellcheck | e29 | daily drill: the everyday commands in one kata (new random data at each start) |

**Challenges** (`01`-`11`) are realistic incidents that combine the tools:
users/groups, permissions, finding big files, log analysis, resource-hogging
processes, open ports, disk-full incidents, cron, backups, a security
audit and a crash-looping systemd service.

See [lab/README.md](lab/README.md) for details.

## Reference Documentation

Comprehensive reference documentation is available in the `reference/` folder:

- **[00_essential_commands.md](reference/00_essential_commands.md)** - Complete reference for all essential Linux commands
- **[01_terminal_shortcuts.md](reference/01_terminal_shortcuts.md)** - Complete terminal shortcuts reference

## How to Use

1. Start the lab: `cd lab && ./lab.sh`
2. Work through the exercises in order: `kata start e0`, `kata learn e0`,
   solve, `kata check e0`
3. Use `kata hint eN` before `kata solution eN`
4. When the exercises feel easy, move on to the challenges (`kata start 1`)
5. Keep `reference/` open as a quick lookup

## PDF book

`make pdf` builds `Linux_Exercise_Book.pdf`: every exercise and challenge
`LEARN.md` guide plus the `reference/` sheets, with a contents list.
Needs `pandoc` and `weasyprint`. `make clean` removes `book/build/`.

## Prerequisites

- Docker (the lab runs Ubuntu 24.04 with systemd in a container; see
  `lab/README.md` for the capabilities it gets)
- Terminal access

## Tips for Success

1. **Practice Daily**: Even 15 minutes daily is better than long sessions weekly
2. **Use Man Pages**: `man command` for detailed help
3. **Tab Completion**: Use Tab to autocomplete commands and paths
4. **History**: Use Up/Down arrows to access command history
5. **Stay Curious**: Explore options and flags for commands you use

## Additional Resources

- [Linux Command Line Guide](https://tldp.org/LDP/Bash-Beginners-Guide/html/)
- [Arch Linux Wiki](https://wiki.archlinux.org/)
- [Linux Journey](https://linuxjourney.com/)
- [Explainshell.com](https://explainshell.com/) - Explain shell commands

## Reference Guide Summary

The reference documentation covers:

### Essential Commands
- Navigation: `pwd`, `cd`, `ls`
- File Operations: `touch`, `cp`, `mv`, `rm`, `ln`
- Permissions: `chmod`, `chown`, `chgrp`
- Viewing: `cat`, `less`, `head`, `tail`
- Search: `find`, `locate`, `which`, `whereis`
- System: `uname`, `df`, `du`, `free`, `top`
- Processes: `ps`, `kill`, `killall`, `pkill`, `pgrep`
- Network: `ping`, `ifconfig`, `netstat`, `curl`, `wget`, `ssh`, `scp`
- Text: `grep`, `sed`, `awk`, `sort`, `uniq`, `cut`, `wc`, `tr`
- Archives: `tar`, `gzip`, `zip`, `unzip`
- Users: `whoami`, `who`, `w`, `id`, `su`, `sudo`
- Packages: `apt` (Debian/Ubuntu)

### Terminal Shortcuts
- Line Navigation: Ctrl+A, Ctrl+E, Ctrl+B, Ctrl+F
- Word Navigation: Alt+B, Alt+F
- Text Manipulation: Ctrl+U, Ctrl+K, Ctrl+W, Ctrl+Y
- History: Ctrl+P, Ctrl+N, Ctrl+R, !!, !$
- Process Control: Ctrl+C, Ctrl+Z, Ctrl+D, bg, fg
- Completion: Tab, Tab Tab
- Screen Control: Ctrl+L, Ctrl+S, Ctrl+Q

Happy learning!
