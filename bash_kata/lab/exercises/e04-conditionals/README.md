# Conditionals: if, test, [[ ]], (( )), case

**Scenario:** a script that cannot decide is just a list. Make yours check
numbers, strings and files and react. Each task is a script `qN.sh` in
`~/practice/e04/` (already there, empty); the checker runs it with many
different arguments.

Practice files: `~/practice/e04/`

`files/` holds test objects: `readable.txt`, `secret.txt` (no read
permission), `empty.txt` (0 bytes), a directory `dir/`, a read-only
directory `locked/` and a symlink `link`.

---

## Tasks

1. `q1.sh N` prints `Positive`, `Negative` or `Zero` for the integer `$1`.
2. `q2.sh PATH` prints `exists` if the path exists (any type), else
   `missing`.
3. `q3.sh A B` prints `equal` if the two **strings** are the same, else
   `different`. `q3.sh "a b" "a b"` is `equal`.
4. `q4.sh A B` compares two **integers** and prints `A is greater than B`,
   `A is less than B` or `A equals B` (with the real numbers, e.g.
   `10 is greater than 9`). Careful: as strings, `10` sorts before `9`.
5. `q5.sh PATH` prints `readable` if the path is a file that exists **and**
   is readable, else `not readable`.
6. `q6.sh ANSWER` uses `case`: `y`, `Y`, `yes`, `YES` (any case of
   "yes") print `Yes`; `n`, `N`, `no` (any case) print `No`; anything else
   prints `Invalid input` and the script **exits with status 2**.
7. `q7.sh N` prints `In range` if 10 <= N <= 20, else `Out of range`.
8. `q8.sh PATH` prints `symlink`, `directory`, `empty file`, `file` or
   `other` (missing paths are `other`). A symlink is reported as `symlink`
   even if it points to a file. A 0-byte regular file is `empty file`.
9. `q9.sh DIR` prints `no such directory` if DIR is not a directory;
   otherwise `writable` or `read-only` depending on whether you can write
   to it.
10. `q10.sh FILE` checks a file name: if it is **empty** (no argument),
    print `usage: q10.sh FILE` and exit 1. If it ends in `.sh`, print
    `script`; ends in `.log` or `.txt`, print `text`; matches
    `backup-YYYY-MM-DD.tar.gz` (digits), print `backup`; anything else,
    print `unknown`. Use `[[ ]]` with patterns or a regex (`=~`).

When you are done: `kata check e4`. Stuck? `kata hint e4`.
