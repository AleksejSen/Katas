# Arrays: indexed and associative

**Scenario:** lists of hosts, ports, packages; a lookup table from user to
team. Arrays keep them in one variable without breaking items that contain
spaces. Each task is a script `qN.sh` in `~/practice/e06/` (already there,
empty).

Practice files: `~/practice/e06/`

`hosts.txt` has one host per line (some with spaces in the description
after a tab). `owners.csv` maps `service,owner`.

---

## Tasks

1. `q1.sh` creates `nums=(10 20 30 40 50)` and prints the **first**
   element, the **third**, the **last** (use a negative index), and the
   **whole** array on one line (`10 20 30 40 50`). Four lines.
2. `q2.sh` puts **all its arguments** into an array and prints the number
   of elements, then each element in brackets on its own line:
   `bash q2.sh a "b c"` prints `2`, `[a]`, `[b c]`.
3. `q3.sh` starts with an **empty** array, **appends** `red`, `green`,
   `blue` one at a time with `+=`, and prints `3 colors: red green blue`.
4. `q4.sh` creates `nums=(1 2 3 4 5)`, **removes** the third element with
   `unset`, and prints the remaining elements on one line (`1 2 4 5`) and
   then the **indexes** that are left (`0 1 3 4`).
5. `q5.sh` creates an array of the numbers 1-10 and prints the **slice**
   with the 3rd to 6th elements: `3 4 5 6`.
6. `q6.sh` reads `hosts.txt` into an array with **`mapfile`** (or
   `readarray`), one element per line, and prints `N hosts`, then the
   **last** line exactly as it is in the file.
7. `q7.sh` uses an **associative** array (`declare -A`) filled from
   `owners.csv` (skip the header) and prints the owner of the service given
   as `$1`, or `unknown` if there is none.
8. `q8.sh NAME` checks whether NAME is in the array
   `team=(alice bob "carol ann" dave)` and prints `Found` or `Not found`.
   It must be an **exact** match: `carol` is not found, `"carol ann"` is.
9. `q9.sh` prints its **arguments sorted numerically**, one per line,
   using an array: `bash q9.sh 5 2 18 1 9` prints `1 2 5 9 18`, one per line.
10. `q10.sh` merges `a=(x y)` and `b=("z z" w)` into `c`, then prints
    `${#c[@]}` and each element of `c` on its own line: `4`, `x`, `y`,
    `z z`, `w`.

When you are done: `kata check e6`. Stuck? `kata hint e6`.
