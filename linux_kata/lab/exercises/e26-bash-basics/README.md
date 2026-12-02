# Bash basics: if, tests, case, loops, functions

**Scenario:** before you write tools (e27, e28), get the building blocks into
your fingers: conditions and all the test flags, `case`, every kind of
loop, functions and arithmetic. Each task is a small script.

Practice files: `~/practice/e26/`. The ten scripts are there, empty and
executable. The checker runs each of them with many inputs. Run them
yourself the same way: `./what.sh /etc`.

General rules for every script: errors and usage on **stderr**; a
wrong number of arguments or invalid input prints a line starting with
`usage:` and exits **2**.

---

## Conditions

1. **`what.sh PATH`** prints exactly one word (or two) for what PATH is,
   checked **in this order**:
   `symlink` (even a broken one) → `missing` → `directory` →
   `empty file` → `executable file` → `file` → `other` (devices, sockets...).
   `./what.sh /dev/null` → `other`.
2. **`compare.sh A B`** compares two **integers** (negative ones too) and
   prints `A < B`, `A > B` or `A = B`, e.g. `3 < 10`. (Careful: as *text*,
   "10" < "3".) If either isn't an integer:
   `error: not a number: X` on stderr, exit 2.
3. **`kind.sh NAME...`** prints `NAME: TYPE` for each argument, using
   **`case`**, checked in this order:
   - `hidden`: starts with a dot
   - `log`: ends in `.log`, or `.log.` followed by a number (`app.log.3`)
   - `archive`: `.tar.gz`, `.tgz`, `.tar.xz`, `.zip`
   - `config`: `.conf`, `.cfg`, `.ini`, `.yaml`, `.yml`
   - `other`
4. **`checkpw.sh PASSWORD`** checks a password and prints every rule it
   breaks, in this order: `too short` (fewer than 8 characters), `no
   digit`, `no uppercase`, `no lowercase`, `contains a space`. If it
   breaks none: print `ok`, exit 0. Otherwise exit 1. An empty password
   prints just `empty`, exit 1.

## Loops

5. **`countdown.sh N`** counts down from N to 1, one number per line, then
   prints `liftoff`. Use a **`while`** loop. N must be a positive integer.
6. **`fizzbuzz.sh N`** prints 1..N, but `Fizz` for multiples of 3, `Buzz`
   for multiples of 5 and `FizzBuzz` for multiples of both. Use a
   **C-style `for ((...))`** loop.
7. **`sizes.sh DIR`** prints `NAME SIZE_IN_BYTES` for every **regular
   file** directly in DIR (not directories, not symlinks), in the order of
   the glob. Names may contain spaces. No regular files: print `no files`.
   DIR isn't a directory: `error: not a directory: DIR`, exit 1. Try it
   on `data/`.
8. **`hosts.sh FILE`** reads an inventory **line by line** (`while read`):
   each line is `HOST [PORT]`. Skip empty lines and comments (`#`, maybe
   indented) with `continue`. **Stop** at a line `END` with `break`. Print
   `HOST:PORT`, with port `22` when it's missing. The last line of a file
   may have no newline: it must still be processed. Try it on `hosts.txt`.
9. **`retry.sh N COMMAND [ARGS...]`** runs the command until it succeeds,
   at most N times, using an **`until`** loop. Before each try print
   `attempt K`. On success print `ok after K`, exit 0. After N failures print
   `giving up after N`, exit 1. Test with `./flaky.sh 3`, which succeeds
   on its third call (it counts in `.flaky`: `rm .flaky` to reset).

## Functions and arithmetic

10. **`stats.sh NUMBER...`** prints `count=N sum=S min=MIN max=MAX
    avg=AVG` (integer average, rounded down) for the numbers, e.g.
    `count=6 sum=108 min=4 max=42 avg=18`. Write at least **three
    functions** (e.g. `sum`, `min`, `max`) that use **`local`** variables
    and give their result with `echo`.

## Files and input

11. **`sync.sh SRC DST`** copies SRC to DST only if DST is **missing** or
    SRC is **newer** than DST (`[[ ... -nt ... ]]`), and prints `copied`.
    Otherwise it prints `up to date` and copies nothing. SRC missing:
    `error: no such file: SRC` on stderr, exit 1. Wrong number of
    arguments: `usage:`, exit 2.
12. **`ask.sh`** asks `Continue? [y/N] ` (on stderr, which `read -p` does
    by itself) and waits at most **3 seconds** for an answer. `y` or `Y`
    prints `yes`; anything else, end of input, or the timeout prints `no`.
    Exit 0 in every case.

When you are done: `kata check e26`. Stuck? `kata hint e26`.
