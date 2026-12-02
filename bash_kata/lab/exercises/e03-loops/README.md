# Loops: for, while, until, break, continue

**Scenario:** you keep doing the same thing by hand for every file, server
and log line. Time to let loops do it. Each task is a small script you
write in `~/practice/e03/`; the checker runs it and compares what it prints.

Practice files: `~/practice/e03/` · Each `qN.sh` is already there, empty.

`servers.txt` lists one host name per line (one line has spaces inside the
name on purpose). `logs/` holds a few `.log` files and one `.txt` file.

---

## Tasks

Write each script in `~/practice/e03/` and run it with `bash qN.sh`.

1. `q1.sh` prints the numbers **1 to 10**, one per line. Use a `for` loop
   over a brace range.
2. `q2.sh` prints the name of every **`.log`** file in `logs/`, one per line,
   in `ls` order (just the name, e.g. `app.log`, not `logs/app.log`).
3. `q3.sh` reads `servers.txt` **line by line** with `while read` and prints
   `ping <host>` for each line. Keep names with spaces intact and skip
   **empty** lines.
4. `q4.sh` counts down from **10 to 1** with a `while` loop, then prints
   `Liftoff!`.
5. `q5.sh` prints a multiplication table for **1-5** with nested loops, one
   line each, in this format: `2 x 3 = 6`. Order: `1 x 1`, `1 x 2`, ...,
   `5 x 5`.
6. `q6.sh` loops over **1-20**: skip even numbers with `continue`, and stop
   with `break` as soon as the number is **greater than 15**. Print the
   numbers that remain.
7. `q7.sh` prints the even numbers **0 to 20** with a **C-style** loop
   (`for ((...))`).
8. `q8.sh` uses `until` to double a number starting at **1** until it is
   **greater than 1000**, printing each value before it doubles: 1, 2, 4,
   ... 512.
9. `q9.sh` takes **any number of arguments** and prints each on its own line
   as `N: arg`, numbered from 1. Arguments with spaces stay whole:
   `bash q9.sh a "b c"` prints `1: a` and `2: b c`.
10. `q10.sh` reads `inventory.csv` (`name,count`, with a header line) and
    prints the **names whose count is 0**, one per line. Skip the header.

When you are done: `kata check e3`. Stuck? `kata hint e3`.
