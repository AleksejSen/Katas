# Processes: background jobs, wait, exit status, signals, trap

**Scenario:** your scripts start other programs, run things in parallel,
must not hang forever, and must clean up after themselves even when they
are killed. Each task is a script `qN.sh` in `~/practice/e09/` (already
there, empty). The checker runs them, measures how long they take and
sends them signals.

Practice files: `~/practice/e09/` · `out/` is for files your scripts write.

---

## Tasks

1. `q1.sh` starts `sleep 30` in the **background**, prints `running` if
   that process is alive (`kill -0 $!`), sends it **SIGTERM**, **waits**
   for it and prints the exit status `wait` reports (`143` = 128 + 15).
2. `q2.sh` runs `ls /nonexistent` (hide its error) and prints its exit
   status; then runs `grep -q root /etc/passwd` and prints its exit status.
3. `q3.sh` runs these three in **parallel**, then prints `All done`:
   `sleep 2; echo "Task 1 done"`, `sleep 3; echo "Task 2 done"`,
   `sleep 1; echo "Task 3 done"`. It must finish in about **3 seconds**,
   not 6.
4. `q4.sh` starts `(sleep 1; exit 3)` and `(sleep 1; exit 0)` in the
   background, saves both PIDs, waits for **each** and prints
   `job1 3` and `job2 0`.
5. `q5.sh` creates a temp file with `mktemp`, writes its path to
   `out/q5.path`, sets a **trap on EXIT** that deletes it, prints
   `working`, then exits with status **1** (a simulated failure). The temp
   file must be gone afterwards.
6. `q6.sh` traps **SIGTERM** and **SIGINT**: on either it prints
   `Signal received, cleaning up` and exits with status **130**. Until then
   it prints `ready` once and loops forever (`sleep 0.2` per round). The
   checker starts it, waits a moment, and sends SIGTERM.
7. `q7.sh` runs `sleep 5` with a **1-second time limit** (`timeout`) and
   prints `timed out` if it was stopped by the limit, else `finished`.
8. `q8.sh` starts three jobs: `(sleep 3; exit 3)`, `(sleep 1; exit 1)`,
   `(sleep 2; exit 2)`, then uses **`wait -n`** three times to print the
   status of each job **as it finishes**: `1`, `2`, `3`.
9. `q9.sh` reads the names in `items.txt` and for each runs
   `sleep 1; echo "processed NAME"`, **at most 3 at the same time** (use
   `xargs -P 3`, or background jobs). It prints the results **sorted**. Six
   items must take about **2 seconds**.
10. `q10.sh` starts `sleep 77` in the background, prints the **number of
    processes** whose command line is `sleep 77` (`pgrep -fc` or similar),
    kills them **by name** with `pkill`, waits a moment, and prints the
    number again: `1`, `0`.

When you are done: `kata check e9`. Stuck? `kata hint e9`.
