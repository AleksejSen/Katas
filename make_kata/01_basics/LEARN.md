# Learn: Make Basics

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Make guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Rule:** `target: prerequisites` followed by recipe lines that start with a **TAB**. The target is normally a file the recipe creates.
- **Up to date:** a target is rebuilt only if it does not exist or is older than one of its prerequisites. Make checks this for the whole chain, deepest first. `touch` a prerequisite to force a rebuild.
- **Default goal:** plain `make` builds the first target in the file. By convention it is called `all` and lists everything the project builds. `.DEFAULT_GOAL := name` overrides it.
- **Phony targets:** `all`, `clean`, `test` are not files. `.PHONY: clean` tells Make never to look for a file of that name, so the recipe always runs, even if a file called `clean` exists.
- **One shell per line:** each recipe line runs in a fresh `/bin/sh`. A `cd` on one line has no effect on the next. Join commands with `&&` (and `\` to continue the line) when they must share a shell.
- **Echo and errors:** Make prints each recipe line before running it. `@` hides that echo. Make stops at the first line that exits non-zero; `-` in front of a line ignores its failure.
- **No rule, no file:** a target with no recipe and no prerequisites that does not exist (`greeting.txt` before the first run) is built by its recipe; a prerequisite that doesn't exist and has no rule is an error.

## Commands

### `make` and `make target`

```bash
make                    # default goal
make hello shout.txt    # several goals, in order
```

A second run that has nothing to do prints:

```
make: Nothing to be done for 'all'.
make: 'shout.txt' is up to date.
```

### `make -n` (dry run)

Prints the recipes that *would* run, including lines with `@`. Nothing is executed (except lines containing `$(MAKE)`).

```bash
make clean && make -n all
```

### `make -B`

Treats every target as out of date: rebuild all without `make clean`.

### Errors from this kata

```
Makefile:2: *** missing separator.  Stop.          ← spaces instead of a TAB
make: [Makefile:61: errors] Error 1 (ignored)      ← a failing line with a - prefix
make: *** [Makefile:61: errors] Error 1            ← the same line without -: Make stops
```

## Real-world use

- Every Makefile starts with `.PHONY` for its non-file targets and an `all` (or `help`) default goal.
- `make -n` is the safe way to read an unknown Makefile: see what `make install` or `make deploy` would do before running it.
- Use `@` for `echo` lines and progress messages, but keep real commands visible: the echo is your build log.
- `-` is rare in good Makefiles. It hides real failures. A typical legitimate use is `-rm` of a file that may not exist (better: `rm -f`).
