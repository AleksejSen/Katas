# Bash Kata Lab: a practice machine for bash scripting in Docker

Practice on a disposable Ubuntu 24.04 machine called `bash-lab`. There are
two tracks:

- **Exercises** (`e01`-`e12`): one part of bash each (variables, loops,
  conditionals, functions, arrays, I/O, text tools, processes, ...). Each
  one comes with a thorough guide and small scripts for you to write.
- **Challenges** (`01`-`03`): real tools that combine everything: a log
  rotator, a backup script with retention and locking, a CSV report.

You write scripts in `~/practice/`, and `kata check` **runs them** as
`student` with many different arguments and inputs, compares what they
print, checks their exit statuses and the files they leave behind.

Nothing you do in the lab touches your own computer. Break it freely and
reset it in seconds.

## Quick start

```bash
cd bash_kata/lab
./lab.sh            # builds the image (first time) and opens a shell as "student"
```

Inside the lab:

```bash
kata list           # all exercises and challenges + status
kata start e3       # set up exercise e03 (empty scripts) and show the task
kata learn e3       # read the guide: concepts explained with examples
kata hint e3        # stuck? hints first...
kata check e3       # run your scripts against the checker
kata solution e3    # ...reference solution as a last resort
kata start 1        # the same for challenge 01
```

Exercise scripts live in `~/practice/eNN/qN.sh` (created empty by
`kata start`). Write them with `vim`/`nano`, run them with `bash qN.sh
ARGS`, and lint them with `shellcheck qN.sh`. A few tasks in e01, e11 and
e12 save command output to `~/answers/eNN/qN` instead. You have
passwordless `sudo`.

## Exercises

| # | Exercise | You practise |
|---|----------|--------------|
| e01 | Basics | `mkdir -p`, brace expansion, `cp`/`mv`/`rm`, `chmod`, globs, `ln -s`, `&&`/`\|\|`, `$(...)` |
| e02 | Variables | quoting, `export`, `${#s}`, `${s/a/b}`, `${s^^}`, `${s:off:len}`, `${p##*/}`, `$(( ))`, `${1:-def}`, `${v:=def}`, `${1:?msg}` |
| e03 | Loops | `for` over lists/globs/`"$@"`, C-style `for`, `while read`, `until`, `break`/`continue`, CSV loops |
| e04 | Conditionals | `if`/`elif`, `[[ ]]` strings and patterns, `=~`, `(( ))` numbers, file tests, `case`, exit statuses |
| e05 | Functions | arguments, `return` vs output, `local`, defaults, recursion, `shift`, a sourced library |
| e06 | Arrays | indexed and associative arrays, `+=`, `unset`, slices, `mapfile`, exact search, sorting, merging |
| e07 | File I/O | `>`/`>>`/`2>`, here-docs, here-strings, `exec 3<`, `read -u`, `comm` + `<(...)`, `exec > log`, stdin-or-file |
| e08 | Text processing | `grep`, `sed`, `awk` fields/sums/arrays, `cut`, `sort -k`, `uniq -c`, `tr`, top-N pipelines |
| e09 | Processes | `&`, `$!`, `wait`/`wait -n`, `kill`, exit codes 128+N, `trap` EXIT/TERM, `timeout`, `xargs -P`, `pkill -f` |
| e10 | Advanced | `set -euo pipefail`, `getopts`, long options, validation, octal trap, base conversion, capturing stderr, safe config parsing, script template |
| e11 | find | `-name -type -size -mtime -empty -perm -user`, `-maxdepth`, `-delete`, `-exec {} +`, `-printf` |
| e12 | grep | `-i -v -c -n -w -o -A -r -l --include -F -E`, regular expressions |

Suggested order: e01 → e12, then the challenges.

## Challenges

| # | Challenge | You practise |
|---|-----------|--------------|
| 01 | Log rotation | `getopts`, `nullglob`, rotating files top-down, `gzip`, keeping permissions, names with spaces |
| 02 | Backups | `tar -C --exclude`, timestamped names, count-based retention, an atomic `mkdir` lock, `trap` cleanup |
| 03 | CSV report | messy input (CRLF, blanks, bad rows), awk `FNR`/`FILENAME`, grouping, `printf` columns, meaningful exit codes |

The challenges are independent; each asks for one complete tool.

## Managing the lab

| Command | What it does |
|---------|--------------|
| `./lab.sh` | start (if needed) and open a shell as `student` |
| `./lab.sh root` | shell as root |
| `./lab.sh reset` | throw the machine away and start a fresh one |
| `./lab.sh down` | stop and remove the container |
| `./lab.sh rebuild` | rebuild the image (after changing `Dockerfile` or `bin/`) |

`kata start N` can be run again at any time to reset one exercise. It
**replaces** the scripts in `~/practice/eNN/` with empty ones, so copy
anything you want to keep first.

## How it works

```
lab/
├── Dockerfile          Ubuntu 24.04 + shellcheck and tools, user "student" with sudo
├── lab.sh              build / run / shell helper
├── bin/kata            the runner (installed in /usr/local/bin)
├── exercises/          mounted read-only at /kata/exercises
│   ├── lib.sh          exercise helpers (builds on challenges/lib.sh)
│   └── eNN-name/       the six files below, plus an optional cleanup.sh
│                       that stops its background processes
└── challenges/         mounted read-only at /kata/challenges
    ├── lib.sh          pass/fail/finish and other shared helpers
    └── NN-name/
        ├── README.md   the task
        ├── LEARN.md    guide: concepts, commands, examples, cheat sheet
        ├── HINTS.md
        ├── SOLUTION.md
        ├── setup.sh    creates practice files and empty scripts (runs as root)
        └── check.sh    runs the student's scripts and checks results (root)
```

This is the same layout and `kata` runner as `linux_kata/lab`.

### Adding an exercise

Create `exercises/e13-something/` with the six files. Scripts start with
`source "$(dirname "$0")/../lib.sh"` (challenges: `../../exercises/lib.sh`).
`fresh_dirs` creates `$P` (`~/practice/eNN`), `starter qN.sh "comment"`
writes an empty script, and `give_to_student` hands everything to the
student. In `check.sh`:

| Helper | Checks |
|--------|--------|
| `check_script qN.sh EXPECTED LABEL [ARGS...]` | the script's stdout (set `IN=...` for stdin, `ERR=1` to include stderr) |
| `check_status qN.sh STATUS LABEL [ARGS...]` | its exit status |
| `check_uses qN.sh REGEX LABEL` / `check_avoids` | the code uses / does not use a construct (comments ignored) |
| `check_code 'BASH CODE' EXPECTED LABEL` | a line of bash run as student in `$P`, e.g. to call functions from a sourced library |
| `check_output qN EXPECTED LABEL` | an answer file in `~/answers/eNN/` (spacing ignored) |
| `ok TEST... -- LABEL` | any test command |

Scripts run as `student` with a clean environment and a 10-second limit.
If `setup.sh` or the student's scripts start background processes, add a
`cleanup.sh` that stops them.
