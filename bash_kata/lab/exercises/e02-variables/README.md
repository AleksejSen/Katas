# Variables: assignment, quoting, expansion, arithmetic

**Scenario:** your scripts need to hold values, build strings, take
defaults and do sums. Each task is a small script `qN.sh` in
`~/practice/e02/` (already there, empty); the checker runs it with
different inputs and compares what it prints.

Practice files: `~/practice/e02/`

---

## Tasks

1. `q1.sh` sets `name=Ada` and `age=36` and prints
   `My name is Ada and I am 36 years old`.
2. `q2.sh` prints `home=` followed by the value of `$HOME`, then **exports**
   `MY_VAR=custom_value` and runs `bash -c 'echo "child sees $MY_VAR"'` so
   the **child** process prints `child sees custom_value`.
3. `q3.sh` takes a string in `$1` (e.g. `"Hello World, Bash is Great"`) and
   prints, on four lines, using **parameter expansion only** (no `sed`,
   `tr`, `cut` or `awk`):
   1. the **length** of the string
   2. the string with the **first** `Bash` replaced by `Shell`
   3. the string in **UPPERCASE**
   4. the characters at offset **6** to **10** (5 characters: `World` for
      the example)
4. `q4.sh` takes a path in `$1` like `/var/log/nginx/access.log.gz` and
   prints, using parameter expansion only: the **file name**
   (`access.log.gz`), the **directory** (`/var/log/nginx`), the name
   **without the last extension** (`access.log`), and the **last extension**
   (`gz`). One per line.
5. `q5.sh` stores the **number of `.conf` files** in `etc/` (in the practice
   directory) in a variable with command substitution, and prints
   `found N config files`.
6. `q6.sh` takes two integers `$1` and `$2` and prints their sum,
   difference, product, integer quotient and remainder, one per line, using
   `$(( ))`.
7. `q7.sh` prints `Hello, NAME!` where NAME is `$1`, or `Guest` if no
   argument (or an empty one) is given. Use `${1:-...}`.
8. `q8.sh` prints the value of the environment variable `GREETING`, or
   `Hello` if it is unset. It must also **assign** the default so a second
   `echo "$GREETING"` in the script prints the same. Use `${VAR:=...}`.
   The script prints the value twice, one per line.
9. `q9.sh` prints `ok` when `$1` is given; when it is missing, it must
   **stop with an error** using `${1:?usage: q9.sh NAME}` (exit status not 0).
10. `q10.sh` sets `file="my report.txt"` and creates that file in
    `/tmp/kata-e02/` with `touch` (create the directory first), then prints
    the output of `ls /tmp/kata-e02`. It must make **one** file named with a
    space, not two files. (Quoting!)

When you are done: `kata check e2`. Stuck? `kata hint e2`.
