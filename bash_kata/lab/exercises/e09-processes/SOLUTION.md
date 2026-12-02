# Solution: processes

```bash
# q1.sh
sleep 30 &
pid=$!
kill -0 "$pid" && echo running
kill "$pid"
wait "$pid"
echo $?

# q2.sh
ls /nonexistent 2>/dev/null
echo $?
grep -q root /etc/passwd
echo $?

# q3.sh
{ sleep 2; echo "Task 1 done"; } &
{ sleep 3; echo "Task 2 done"; } &
{ sleep 1; echo "Task 3 done"; } &
wait
echo "All done"

# q4.sh
(sleep 1; exit 3) & p1=$!
(sleep 1; exit 0) & p2=$!
wait "$p1"; echo "job1 $?"
wait "$p2"; echo "job2 $?"

# q5.sh
tmp=$(mktemp)
echo "$tmp" > out/q5.path
trap 'rm -f "$tmp"' EXIT
echo working
exit 1

# q6.sh
trap 'echo "Signal received, cleaning up"; exit 130' TERM INT
echo ready
while true; do
    sleep 0.2
done

# q7.sh
timeout 1 sleep 5
if (( $? == 124 )); then echo "timed out"; else echo finished; fi

# q8.sh
(sleep 3; exit 3) &
(sleep 1; exit 1) &
(sleep 2; exit 2) &
for _ in 1 2 3; do
    wait -n
    echo $?
done

# q9.sh
xargs -P 3 -I{} bash -c 'sleep 1; echo "processed {}"' < items.txt | sort

# q10.sh
sleep 77 &
pgrep -fc 'sleep 77'
pkill -f 'sleep 77'
sleep 0.3
pgrep -fc 'sleep 77'
```

## Why

- `$!` is the PID of the last background job; `wait PID` returns that job's
  exit status. A process killed by signal N reports `128 + N`
  (SIGTERM = 15 → 143, SIGINT = 2 → 130, SIGKILL = 9 → 137).
- The EXIT trap runs whenever the script ends: normal end, `exit`, an error
  with `set -e`, or a signal that is trapped. It does **not** run on
  SIGKILL (`kill -9`), which can't be caught.
- `timeout` exits with **124** when it had to stop the command.
- In q10, `pkill -f` matches the **full command line**. Without `-f`, it
  matches only the process name (`sleep`) and would kill every sleep of
  yours. The script itself runs as `bash q10.sh`, so it does not match.
