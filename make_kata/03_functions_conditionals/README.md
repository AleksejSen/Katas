# Make Kata 03: Functions & Conditionals

**Topics:** `wildcard`, `patsubst` and substitution references, `filter`, `foreach`, `call`, `shell`, `ifeq`/`ifdef`, `$(error)`, `$(info)`, `MAKECMDGOALS`

The ideas and commands behind this kata are in [LEARN.md](LEARN.md); the general Make guide is [../LEARN.md](../LEARN.md).

Make's functions turn one list of words into another: file names into
object names, sources into build paths. Conditionals choose which lines of
the Makefile exist at all.

## Files

- `Makefile`: `files`, `text` and `control` print the result of each function; the conditionals pick `CFLAGS` from `MODE`.

## Task

Run everything from this directory.

1. `make`: note the `[parse time]` line. It is printed before any target runs. Why?
2. `make MODE=release` and `make MODE=bogus`.
3. `make check-tools` and `make check-tools VERBOSE=1`: compare the output.
4. `make text control`: then look at `MAKECMDGOALS` in the output.

## Exercises

1. Using `wildcard` and `patsubst`, list every `../0*/Makefile` as
   `build/<kata>.done` (hint: `dir`, `notdir` or `patsubst ../%/Makefile,...`).
2. Write a function `upper` using `$(shell echo $(1) | tr a-z A-Z)` and call it.
3. Add a `profile` mode with `-pg` to the `MODE` conditional.
4. Make `check-tools` fail (exit 1) if any tool is missing.
5. Show that a space after a comma matters: compare `$(subst a,b,aaa)` with `$(subst a, b,aaa)`.
6. Print `$(shell ls -l)`. What happened to the newlines?
