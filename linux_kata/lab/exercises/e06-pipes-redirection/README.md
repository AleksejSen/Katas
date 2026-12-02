# Pipes and redirection: stdout, stderr, tee, xargs

**Scenario:** you are scripting a cleanup job and need full control over
where output goes: results to a file, errors to the bin or a log, some
things to the screen *and* a file, root-owned files written without an
editor, and file lists turned into arguments.

Practice files: `~/practice/e06/` · Answers: `~/answers/e06/`

`~/practice/e06/noisy.sh` prints lines to **stdout** (`out N`) and some to
**stderr** (`err N`). Run it once to see what it prints.

---

## Tasks

Run everything from `~/practice/e06/`.

1. Run `./noisy.sh` and save **only stdout** to `~/answers/e06/q1`. Errors
   may go to the screen.
2. Save **only stderr** to `q2`. Stdout goes to the screen.
3. Save **both** to `q3`, in the order they were printed.
4. Run `./noisy.sh` **twice**, both times **appending** stdout to `q4`
   (q4 ends up with stdout twice). Throw the errors away (`/dev/null`).
5. With **one pipeline** and no temporary file, count the **stderr** lines
   of `noisy.sh` and save the number to `q5`. Stdout must not be counted.
6. `./report.sh` prints a short report. Save it to `q6`, show it on the
   screen at the same time, **and append** it to
   `~/practice/e06/all-reports.log`. Use one command line.
7. `/etc/kata-e06.conf` is owned by root. **Append** the line
   `enabled=yes` to it **without an editor**. (Hint: `sudo echo ... >>` fails.
   Find out why.)
8. `cleanup.list` lists files in `junk/` to delete, one per line. Some names
   contain **spaces**. Delete exactly those files using `xargs`.
9. Create `~/practice/e06/banner.txt` with a **here-document**. It must
   contain exactly these three lines, with `$HOME` **literally** (not
   expanded):
   ```
   Welcome to cloud-vm-01
   Your files live in $HOME
   Be nice.
   ```
10. Compare the file **names** in `dirA/` and `dirB/` with `diff`, **without
    temporary files** (process substitution). Save diff's output to `q10`.
11. What is the exit status of `grep nomatch /etc/passwd | sort`? And of
    the same pipeline after `set -o pipefail`? Save the two numbers to
    `q11`, one per line.
12. Use a **here-string** (`<<<`) to feed `2^20` into `bc` and save the
    result to `q12`.

## Generating input

13. With `seq`, print the numbers from **10 down to 0 in steps of 2**, all
    on **one line** separated by **commas** (`10,8,...,0`) → `q13`.
14. Create the files `server01.log` ... `server12.log` (zero-padded, 12
    files) in `~/practice/e06/gen/` with a **single** command. Then save the
    **sum** of the numbers 1 to 250 (computed with `seq` and `bc`, or
    `seq` and `awk`) → `q14`.

## More substitution and xargs

15. `staff-hr.txt` and `staff-it.txt` are **unsorted** name lists. With
    `comm` and process substitution (no temporary files), save the names
    that appear in **both** lists to `q15`.
16. `backup.list` lists files in `src/`, one per line. Copy each of them
    into `saved/` with **one** `xargs` command that uses a placeholder
    (`{}`) for the file name.

When you are done: `kata check e6`. Stuck? `kata hint e6`.
