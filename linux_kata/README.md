# Linux Kata Exercises

This directory contains comprehensive Linux command line exercises to help you master essential Linux skills.

## 🐳 Hands-on Lab (Docker)

The `lab/` folder contains a disposable "cloud VM" in Docker with 10 realistic
sysadmin challenges: users/groups, permissions, finding big files, log
analysis with pipes, resource-hogging processes, open ports, disk-full
incidents, cron, backups and a security audit. Each one sets up a live
scenario, checks your work automatically, and has a LEARN.md guide.

```bash
cd lab && ./lab.sh     # then: kata list / kata start 1
```

See [lab/README.md](lab/README.md).

## Exercise Structure

Each exercise file contains:
- A problem description
- A code block for your solution
- Solutions in collapsible details at the bottom

## Topics Covered

### Core Exercises

1. **00_terminal_shortcuts.md** - Terminal shortcuts (Ctrl+A, Ctrl+E, Alt+B, history, etc.)
2. **01_navigation.md** - Directory navigation, file listing, path understanding
3. **02_file_operations.md** - Creating, copying, moving, deleting files, permissions
4. **03_text_processing.md** - Pipes, redirection, text processing tools
5. **04_archives.md** - tar, gzip, zip - Creating and extracting archives
6. **05_grep_sed_awk.md** - Pattern matching, text transformation, data processing
7. **06_system_monitoring.md** - System information, process monitoring, disk/memory usage
8. **07_network_commands.md** - Network connectivity, configuration, remote access

## Reference Documentation

Comprehensive reference documentation is available in the `reference/` folder:

- **[00_essential_commands.md](reference/00_essential_commands.md)** - Complete reference for all essential Linux commands
- **[01_terminal_shortcuts.md](reference/01_terminal_shortcuts.md)** - Complete terminal shortcuts reference

## How to Use

1. Start with **00_terminal_shortcuts.md** to learn terminal navigation shortcuts
2. Progress through exercises in numerical order
3. If you need help, check the corresponding reference documentation
4. Try to solve each exercise before viewing the solution
5. Practice regularly to build muscle memory

## Learning Path

### Beginner
1. Terminal Shortcuts (00_terminal_shortcuts.md)
2. Navigation (01_navigation.md)
3. File Operations (02_file_operations.md)

### Intermediate
4. Text Processing (03_text_processing.md)
5. Archives (04_archives.md)
6. System Monitoring (06_system_monitoring.md)

### Advanced
7. Grep, Sed, Awk (05_grep_sed_awk.md)
8. Network Commands (07_network_commands.md)

## Prerequisites

- Linux operating system (Ubuntu, Debian, Fedora, Arch, etc.)
- Terminal access
- Basic computer literacy

## Running Solutions

Copy the commands from the solutions and run them in your terminal:

```bash
# Copy commands and paste in terminal
# Or save to a script and run:
bash script.sh
```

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
