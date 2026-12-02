# Advanced: strict mode, options, validation, safe parsing, script template

**Scenario:** your scripts are going to be used by other people and run
from cron. They must fail loudly instead of silently, take proper options,
reject bad input, never execute data, and look like real tools. Each task
is a script `qN.sh` in `~/practice/e10/` (already there, empty).

Practice files: `~/practice/e10/`

---

## Tasks

1. `q1.sh` turns on **strict mode** (`set -euo pipefail`), prints
   `hello, NAME` (NAME = `$1`, or `nobody` when there is no argument:
   with `set -u` that needs care), then runs `mkdir /proc/x` (which fails)
   and then `echo unreachable`. The script must **stop** at the failure,
   with exit status 1.
2. `q2.sh` parses options with **`getopts`**: `-v` (verbose), `-n NUM`
   (count, default 1), `-h` (help). After the options come words. It
   prints `verbose=0|1 count=N words=WORDS` (words separated by spaces).
   - `-h` prints `usage: q2.sh [-v] [-n NUM] WORD...` and exits 0.
   - an unknown option prints the usage line to **stderr** and exits 2.
   - `bash q2.sh -v -n 3 a b` prints `verbose=1 count=3 words=a b`.
3. `q3.sh` parses **long options** with `while`/`case`/`shift`:
   `-f FILE` or `--file FILE`, `-v` or `--verbose`, and `--` ends the
   options. It prints `file=FILE verbose=0|1 rest=REST`. `--file` without a
   value prints `error: --file needs a value` to stderr and exits 2.
   `bash q3.sh --verbose --file a.txt -- -x y` prints
   `file=a.txt verbose=1 rest=-x y`.
4. `q4.sh` classifies each argument as `ARG: email`, `ARG: phone`,
   `ARG: url` or `ARG: invalid`:
   - email: `something@something.tld` (no spaces, one `@`, a dot after it)
   - phone: optional `+`, then 7 to 15 digits, nothing else
   - url: starts with `http://` or `https://` and has at least one more
     character
5. `q5.sh` prints, one per line: 255 in **binary**, binary `1010` in
   decimal, hex `FF` in decimal, and 255 in **hex** (lower case):
   `11111111`, `10`, `255`, `ff`. Use `$((2#...))`, `$((16#...))`,
   `printf` and `bc` (or a loop) for the binary.
6. `q6.sh N` prints the **month name** for N using an associative array:
   `3` and `03` give `March`, `12` gives `December`. Anything else
   (`13`, `0`, `abc`, empty) prints `invalid month` and exits 1.
   Watch out for `08` and `09`.
7. `q7.sh` defines `run CMD [ARGS...]` that runs the command, captures its
   **stdout and stderr separately**, prints `OK: STDOUT` on success or
   `FAIL(STATUS): STDERR` on failure, and returns the command's status.
   The script then calls `run echo hi`, `run ls /nonexistent`,
   `run printf ''` and prints `done`.
8. `q8.sh` shows **subshell** scope: set `count=1`; in a subshell
   `( ... )` set `count=2`, print `inside: 2` and `cd /tmp`; after it print
   `outside: 1` and `pwd` (which must still be `~/practice/e10`).
9. `q9.sh` reads `app.conf` (`key=value` lines, `#` comments, blank lines)
   into an associative array **without sourcing or eval'ing it** (one value
   is a trap: `$(touch /tmp/pwned)`), and prints `key=value` for all keys,
   **sorted by key**, values exactly as written.
10. `q10.sh` is a proper tool built from a **template**: shebang,
    `set -euo pipefail`, a `usage()` function, a `main()` function, and
    `main "$@"` as the **last line**. Behaviour:
    - `-h` prints usage (first line starts with `usage:`) and exits 0
    - no arguments: usage to **stderr**, exit 1
    - `q10.sh FILE...` prints `FILE: N lines` for each file
    - a missing file prints `error: FILE not found` to stderr and exits 1

When you are done: `kata check e10`. Stuck? `kata hint e10`.
