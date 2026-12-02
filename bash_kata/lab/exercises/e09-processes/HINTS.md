# Hints: processes

1. `sleep 30 &`, `pid=$!`, `kill -0 "$pid" && echo running`,
   `kill "$pid"`, `wait "$pid"; echo $?`.
2. `ls /nonexistent 2>/dev/null; echo $?`. `$?` changes after **every**
   command, so read it right away.
3. `{ sleep 2; echo "Task 1 done"; } &` three times, then `wait`.
4. `(sleep 1; exit 3) & p1=$!`, ... then `wait "$p1"; echo "job1 $?"`.
5. `tmp=$(mktemp)`, `echo "$tmp" > out/q5.path`,
   `trap 'rm -f "$tmp"' EXIT`, `echo working`, `exit 1`.
6. `trap 'echo "Signal received, cleaning up"; exit 130' TERM INT`, then
   `echo ready; while true; do sleep 0.2; done`. Bash runs the trap when
   the current foreground command (the sleep) ends, so keep it short.
7. `timeout 1 sleep 5`; status 124 means the limit was hit.
8. Start all three with `&`, then `wait -n; echo $?` three times.
9. `xargs -P 3 -I{} bash -c 'sleep 1; echo "processed {}"' < items.txt | sort`
10. `pgrep -fc 'sleep 77'` counts. `pkill -f 'sleep 77'`, `sleep 0.3`, count
    again. `pgrep -c` prints `0` when nothing matches (and exits 1).
