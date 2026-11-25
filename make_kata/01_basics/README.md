# Make Kata 01: Basics

**Topics:** rules, targets, prerequisites, recipes, timestamps, default goal, `.PHONY`, `@` and `-`, one shell per line

The ideas and commands behind this kata are in [LEARN.md](LEARN.md); the general Make guide is [../LEARN.md](../LEARN.md).

Make builds **targets** from **prerequisites** by running **recipes**, and
skips a target that is newer than all its prerequisites.

## Files

- `Makefile`: small rules with detailed comments. Read it top to bottom.

## Task

Run everything from this directory.

1. Run the default goal, then run it again. What changes the second time?

   ```bash
   make
   make
   ```

2. Watch the timestamps drive a rebuild:

   ```bash
   make shout.txt          # up to date
   touch greeting.txt
   make shout.txt          # rebuilt
   ```

3. `make shells`: compare where the two `pwd` lines run.
4. `make errors`: the failure is ignored, the next line still runs.
5. `make -n all` after `make clean`: what is printed, and what actually happens?
6. `make clean`

## Exercises

1. Add a target `count.txt` that depends on `shout.txt` and writes the number
   of characters in it (`wc -c`). Check it rebuilds only when needed.
2. Make `all` also build `count.txt`.
3. Create a file named `clean` (`touch clean`) and remove `clean` from
   `.PHONY`. What does `make clean` do now? Why? Undo it.
4. Remove the `-` in front of `false` in `errors`. What does Make print, and
   which line is not run any more?
5. Set `.DEFAULT_GOAL := hello` at the top and check what plain `make` does.
6. Replace the TAB in front of a recipe line with spaces and read the error.
