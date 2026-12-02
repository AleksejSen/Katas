# Bash Kata

Bash scripting exercises, from the first `mkdir` to tools that are safe to
hand to cron.

## 🐳 Hands-on Lab (Docker)

Everything happens in `lab/`, a disposable Ubuntu machine in Docker. You
can't break your own machine there.

```bash
cd lab && ./lab.sh     # then: kata list / kata start e1 / kata learn e1
```

**Exercises** (`e01`-`e12`) are drills, one part of bash each. Every
exercise has:

- `LEARN.md`: a thorough guide, with examples and a cheat sheet
- `README.md`: the tasks: small scripts you write in `~/practice/eNN/`
- `HINTS.md`, `SOLUTION.md`, and an automatic checker (`kata check eN`)
  that runs your scripts with many inputs

| | Exercise | | Exercise |
|---|---|---|---|
| e01 | basics: files, permissions, globs, `&&`/`\|\|` | e07 | file I/O: redirection, here-docs, FDs, `<(...)` |
| e02 | variables, quoting, parameter expansion | e08 | text processing: grep, sed, awk, sort, uniq, tr |
| e03 | loops: for, while read, until | e09 | processes: `&`, wait, signals, trap, timeout |
| e04 | conditionals: `[[ ]]`, `(( ))`, case | e10 | advanced: strict mode, getopts, validation, templates |
| e05 | functions and a sourced library | e11 | find |
| e06 | arrays: indexed, associative, mapfile | e12 | grep and regular expressions |

**Challenges** (`01`-`03`) ask for complete tools: a log rotator, a backup
script with retention and locking, and a CSV report generator.

See [lab/README.md](lab/README.md) for details.

## Reference Documentation

The `reference/` folder has a quick lookup per topic:

- [00_bash_basics.md](reference/00_bash_basics.md) - basic commands, files, navigation
- [01_variables.md](reference/01_variables.md) - variables, environment, strings
- [02_loops.md](reference/02_loops.md) - for, while, until, loop control
- [03_conditionals.md](reference/03_conditionals.md) - if, case, test operators
- [04_functions.md](reference/04_functions.md) - functions, parameters, return values
- [05_arrays.md](reference/05_arrays.md) - indexed and associative arrays
- [06_file_operations.md](reference/06_file_operations.md) - I/O, redirection, pipes
- [07_text_processing.md](reference/07_text_processing.md) - grep, sed, awk
- [08_process_management.md](reference/08_process_management.md) - jobs, signals
- [09_advanced.md](reference/09_advanced.md) - traps, debugging, best practices

## How to Use

1. Start the lab: `cd lab && ./lab.sh`
2. Work through the exercises in order: `kata start e1`, `kata learn e1`,
   write the scripts, `kata check e1`
3. Use `kata hint eN` before `kata solution eN`
4. Run `shellcheck` on your scripts: most of its warnings are real bugs
5. When the exercises feel easy, move on to the challenges (`kata start 1`)

## Prerequisites

- Docker (the lab runs Ubuntu 24.04 in a container)

## Additional Resources

- [Bash manual](https://www.gnu.org/software/bash/manual/)
- [ShellCheck wiki](https://www.shellcheck.net/wiki/)
- [BashFAQ](https://mywiki.wooledge.org/BashFAQ) and [Bash pitfalls](https://mywiki.wooledge.org/BashPitfalls)
- [Explainshell.com](https://explainshell.com/)
