# Make Kata 04: A Real C Project

**Topics:** pattern rules, automatic header dependencies (`-MMD -MP`), out-of-source builds, order-only prerequisites, conventional variables, debug/release modes, `.DELETE_ON_ERROR`

The ideas and commands behind this kata are in [LEARN.md](LEARN.md); the general Make guide is [../LEARN.md](../LEARN.md).

This is the classic Makefile for a compiled project: sources in `src/`,
headers in `include/`, everything generated in `build/<mode>/`.

## Files

- `Makefile`: the whole build, with detailed comments.
- `src/main.c`, `src/util.c`, `include/util.h`: a tiny program.

## Task

Run everything from this directory.

1. Build and run, then build again (nothing happens):

   ```bash
   make run
   make
   ```

2. Incremental builds:

   ```bash
   touch src/util.c && make       # only util.o is recompiled, then relinked
   touch include/util.h && make   # both .c files include it: both recompile
   ```

3. Look at a dependency file: `cat build/debug/main.d`.
4. `make MODE=release` builds into `build/release/` next to the debug build.
5. `make clean && make -j` builds in parallel.

## Exercises

1. Add `src/greet.c` + `include/greet.h` with a `greet()` function and call it
   from `main.c`. Don't touch the Makefile: `wildcard` picks it up.
2. Remove `-MMD -MP`, change `include/util.h`, run `make`. Is anything
   rebuilt? (That's the bug automatic dependencies fix.) Put them back.
3. Replace `| $(BUILD)` with a normal prerequisite and add a new source file.
   Watch every object rebuild. Why?
4. Add a `test` target that runs the app and checks its output with `grep`.
5. Add an `install` target honoring `PREFIX ?= /usr/local` and `DESTDIR`
   (`install -Dm755 $(TARGET) $(DESTDIR)$(PREFIX)/bin/app`). Try
   `make install DESTDIR=/tmp/stage`.
6. Delete `include/util.h` after a build (keep a copy), remove its
   `#include`s and run `make`. Thanks to `-MP` there is no
   `No rule to make target 'include/util.h'` error. Restore the files.
7. Write the same build with only implicit rules: delete both compile and
   link rules and add `VPATH = src`. What do you lose?
