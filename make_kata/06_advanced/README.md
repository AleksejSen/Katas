# Make Kata 06: Advanced Variables, Recipes & Generated Rules

**Topics:** `define`/`endef` and canned recipes, `.ONESHELL`, `export`/`unexport` and recursive make, `MAKELEVEL`, `MAKEFLAGS`, `override`, `origin`/`flavor`/`value`, `ifdef` vs empty, comma and space tricks, `$(eval $(call ...))`, `-k`, `-i`, `.DELETE_ON_ERROR`

The ideas and commands behind this kata are in [LEARN.md](LEARN.md); the general Make guide is [../LEARN.md](../LEARN.md).

The features you need when a Makefile grows: multi-line variables,
variables that reach sub-makes, finding out where a value came from, and
rules generated from a list. Several examples follow
[makefiletutorial.com](https://makefiletutorial.com/).

## Files

- `Makefile`: one target per topic, with detailed comments.
- `oneshell.mk`: a separate makefile, because `.ONESHELL` affects every recipe in its file.
- `sub/Makefile`: a sub-make that prints what it received.

## Task

Run everything from this directory.

1. `make` runs every demo that succeeds. Read the output next to the Makefile.
2. Recursive make:

   ```bash
   make sub                        # what does the sub-make see?
   make sub FROM_CLI=hi            # command-line variables are passed down
   NOT_EXPORTED=env make sub       # environment variables are passed down too
   ```

3. Override: `make override WHO=cli CFLAGS=-O2`. Which value wins for each?
4. `make inspect` and `make -n inspect`.
5. Generated rules: `make print-template`, then `make programs`.
6. Errors, each after `make clean`:

   ```bash
   make errors;    ls one two
   make -k errors; ls one two
   make -i errors; ls one two
   ```

7. `make clean`

## Exercises

1. Add `delta` to `PROGRAMS` with a `delta_MSG`. Nothing else should need to change.
2. In `PROGRAM_template`, change `$$@` to `$@`. Run `make print-template`
   and `make clean programs`. What went wrong, and why?
3. Comment out `export` in front of `EXPORTED`, then try
   `.EXPORT_ALL_VARIABLES:` instead. What does `make sub` show in each case?
4. Remove `.DELETE_ON_ERROR:`, run `make errors` twice. Why does the second
   run not try to build `one` again? (That's the bug it prevents.)
5. Remove `.ONESHELL:` from `oneshell.mk`. Which lines break and why?
6. Write a canned recipe `COMPILE_MSG` with `define` that prints
   `[CC] <target>` and use it in two rules.
7. Write a debug rule `print-%` that prints the value, `origin` and `flavor`
   of any variable: `make print-CC print-LATER print-EXPORTED`.
