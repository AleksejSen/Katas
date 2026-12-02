# Learn: processes, jobs and signals in scripts

Every command you run is a **process** with a PID. A script can run
processes in the foreground (wait for them) or in the background (keep
going), check how they ended, stop them with **signals**, and react to
signals sent to itself with **trap**.

---

## 1. Exit status

```bash
ls /nonexistent 2>/dev/null
echo $?            # 2   (status of the LAST command; read it right away)

if grep -q root /etc/passwd; then echo found; fi   # if uses the status
cmd || echo "cmd failed with $?"
status=$?          # save it before running anything else
```

0 = success, 1-125 = failure (the program decides what each number means),
126 = not executable, 127 = command not found, 128+N = killed by signal N.

In a pipeline `$?` is the status of the last command; `${PIPESTATUS[@]}`
holds all of them, and `set -o pipefail` makes any failure count.

## 2. Background jobs

```bash
sleep 30 &              # run in the background; the script continues
pid=$!                  # PID of the last background job
jobs                    # list jobs of this shell (interactive use)
kill -0 "$pid" && echo "still running"    # signal 0 = "does it exist?"

{ sleep 2; echo "Task 1 done"; } &       # a group of commands as one job
( cd /tmp && make ) &                    # a subshell as one job
```

Output of background jobs still goes to the terminal (or wherever stdout
points), mixed with everything else.

## 3. wait

```bash
wait                   # wait for ALL background jobs of this shell
wait "$pid"            # wait for one; returns ITS exit status
wait -n                # wait for the NEXT job to finish (any); its status
```

```bash
# Run in parallel, collect results
for h in web-01 web-02 db-01; do
    ping -c1 -W1 "$h" &>/dev/null &
    pids[$h]=$!        # with declare -A pids
done
for h in "${!pids[@]}"; do
    wait "${pids[$h]}" && echo "$h up" || echo "$h down"
done
```

### Limiting parallelism

```bash
xargs -P 4 -I{} ./process.sh {} < items.txt   # at most 4 at a time

for f in *.log; do                            # the same with jobs
    gzip "$f" &
    (( $(jobs -rp | wc -l) >= 4 )) && wait -n
done
wait
```

## 4. Time limits

```bash
timeout 5 curl -s http://slow.example     # stop after 5 s (SIGTERM)
timeout -k 2 5 cmd                        # SIGKILL 2 s later if it ignores TERM
(( $? == 124 )) && echo "timed out"
```

## 5. Signals

| Signal | Number | Meaning | Can trap? |
|--------|--------|---------|-----------|
| SIGHUP | 1 | terminal closed / "reload config" | yes |
| SIGINT | 2 | Ctrl+C | yes |
| SIGQUIT | 3 | Ctrl+\ | yes |
| SIGKILL | 9 | kill now | **no** |
| SIGTERM | 15 | please stop (the default of `kill`) | yes |
| SIGSTOP / SIGTSTP | 19 / 20 | pause (Ctrl+Z is TSTP) | STOP: no |
| SIGCONT | 18 | resume | yes |

```bash
kill "$pid"              # SIGTERM
kill -INT "$pid"         # by name
kill -9 "$pid"           # last resort: no cleanup possible
pkill -f 'sleep 77'      # by command line (-f) or name (no -f)
pgrep -fa 'sleep 77'     # find: PIDs and command lines
pgrep -fc 'sleep 77'     # count
killall nginx            # by exact process name
```

Always try SIGTERM first and give the process a moment; use `-9` only when
it does not stop.

## 6. trap: react to signals and to exit

```bash
trap 'echo "interrupted"; exit 130' INT TERM    # on Ctrl+C or kill
trap 'rm -f "$tmp"' EXIT                        # whenever the script ends
trap '' HUP                                     # ignore a signal
trap - INT                                      # back to the default
trap -p                                         # show current traps
```

The cleanup pattern every script with temp files should use:

```bash
tmp=$(mktemp)                  # /tmp/tmp.XXXXXXXXXX, unique and private
trap 'rm -f "$tmp"' EXIT
...work with "$tmp"...
exit 1                         # the trap still runs
```

`EXIT` runs on a normal end, on `exit`, on errors with `set -e`, and after
a trapped signal handler calls `exit`. Nothing runs on SIGKILL.

Bash runs a trap only **between** commands: while a long foreground
command (`sleep 60`) runs, the trap waits. Use short sleeps in loops, or
`sleep 60 & wait $!` (wait is interrupted by signals right away).

Use single quotes in `trap '...'` so variables are expanded when the trap
**runs**, not when it is set.

## 7. Subshells and process IDs

```bash
echo $$                # PID of the script (also inside subshells!)
echo $BASHPID          # PID of the current (sub)shell
echo $PPID             # parent's PID
( exit 3 ); echo $?    # a subshell has its own exit status: 3
```

## 8. Looking at processes

```bash
ps -ef                         # everything
ps -u student -o pid,stat,etime,cmd
ps -o pid,cmd --ppid $$        # my children
pstree -p $$                   # as a tree
```

## Cheat sheet

| Want | Write |
|------|-------|
| status of last command | `$?` |
| run in background / its PID | `cmd &` / `$!` |
| wait for all / one / next | `wait` / `wait $pid` / `wait -n` |
| is it alive | `kill -0 $pid` |
| stop politely / by name | `kill $pid` / `pkill -f pattern` |
| time limit | `timeout 5 cmd` (status 124) |
| parallel with a limit | `xargs -P 4` |
| clean up on exit | `trap 'rm -f "$tmp"' EXIT` |
| catch Ctrl+C / kill | `trap '...; exit 130' INT TERM` |

See also: `help trap`, `help wait`, `man 7 signal`, linux_kata e13.
