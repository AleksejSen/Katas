# Make Kata 05: Rules in Depth

**Topics:** implicit rules, pattern rules, static pattern rules, the stem `%`, rule chains and intermediate files, multiple vs grouped targets (`&:`), double-colon rules, `vpath`, `*` vs `$(wildcard)`, pattern-specific variables

The ideas and commands behind this kata are in [LEARN.md](LEARN.md); the general Make guide is [../LEARN.md](../LEARN.md).

Kata 01 wrote one rule per file. Real Makefiles write one rule for many
files. This kata shows every kind of rule GNU Make has, most of them
following [makefiletutorial.com](https://makefiletutorial.com/#fancy-rules).

## Files

- `Makefile`: one target per kind of rule, with detailed comments.
- `hello.c`: built by a built-in implicit rule.
- `pages/*.md`: turned into `out/*.html` by a static pattern rule.

## Task

Run everything from this directory.

1. `make` builds everything. Read the output next to the Makefile.
   Which line did *you* not write anywhere? (`cc -Wall -O2 hello.c -o hello`)
2. Implicit rules:

   ```bash
   make clean
   make -r implicit                 # no built-in rules: nothing builds hello
   make -p -f /dev/null | grep -A3 '^%: %.c'
   ```

3. Static pattern rule: `touch pages/faq.md && make site`. Which files are rebuilt?
4. Intermediate files: `make clean && make chain`. Look for `rm words.upper`
   at the end. Run `make chain` again: why is `words.upper` not rebuilt?
5. Grouped targets: `make clean && make -j4 grouped`. The generator runs once.
6. `make log` and `make stars`.
7. `make clean`

## Exercises

1. Uncomment `.SECONDARY:` and run `make clean chain`. What changes?
2. Change `parser.c parser.h &:` to `parser.c parser.h:` (single colon) and
   run `make clean && make -j4 grouped`. How many times does the generator run?
3. Add `pages/news.md`. Without touching the Makefile, rebuild the site.
   Which pages are rebuilt?
4. Replace the static pattern rule with a plain pattern rule
   (`out/%.html: %.md | out`). Does it still work? What could go wrong in a
   bigger Makefile?
5. Turn `log::` into two `log:` rules. Read the warning.
6. Add a pattern-specific variable for `out/faq.html` only that changes `SITE`.
7. Write `bye.c` and build it with `make bye`, without adding any rule.
