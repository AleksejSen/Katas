# Hints: processes

- `top`: press `P` to sort by CPU, `M` by memory, `q` to quit. The load
  average is in the first line.
- Non-interactive: `ps aux --sort=-%cpu | head` and `ps aux --sort=-rss | head`.
- Custom columns: `ps -eo pid,user,ni,%cpu,rss,comm --sort=-%cpu | head`.
- `ps -o pid= -p ...` and `pgrep` print bare PIDs, handy for answer files.
- `kill PID` sends SIGTERM (15). Some programs ignore it. `kill -9 PID` (SIGKILL) can't be ignored.
- `renice -n 19 -p PID` changes the priority of a running process.
- `pkill NAME` sends SIGTERM to every process whose name matches.
  Check what would match first with `pgrep -a NAME`.
