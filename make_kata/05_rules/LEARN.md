# Learn: Rules in Depth

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Make guide is [../LEARN.md](../LEARN.md).

## Concepts

- **`*` and `%` are different:** `*` is a file-system glob. Make expands it in targets and prerequisites, but **not** in variables (`X := *.o` is the text `*.o`), and an unmatched `*` stays literal. Always use `$(wildcard *.o)`. `%` is a pattern: it matches any non-empty text, the **stem**, and the same stem is substituted into the prerequisites.
- **Implicit rules:** GNU Make ships rules for common cases: `%.o` from `%.c`, `%.cc`, `%.cpp`; a program `%` from `%.o` or `%.c`; and more (yacc, lex, Fortran...). They use `CC`, `CFLAGS`, `CPPFLAGS`, `LDFLAGS`, `LDLIBS`, `CXX`, `CXXFLAGS`. `hello: hello.c` with no recipe is enough to build a program. `make -r` turns them off.
- **Pattern rules:** `%.o: %.c` is your own implicit rule. Make uses it for any target that matches if the prerequisites exist or can be made. If several rules match, the one with the shortest stem (most specific) wins, and explicit rules beat pattern rules.
- **Static pattern rules:** `$(HTML): out/%.html: %.md` applies the pattern to an explicit list of targets only. Safer than a pattern rule in a big Makefile, because it can't match an unrelated file. Combine with `$(filter %.x,$(LIST))` to give each file type its own rule.
- **Chains and intermediate files:** Make can chain pattern rules (`.txt → .upper → .count`). A file created only as a link in such a chain is **intermediate**: deleted when Make finishes, and not rebuilt just because it is missing. `.SECONDARY:` (all, or a list) keeps intermediates; `.PRECIOUS:` keeps them even when Make is interrupted; `.INTERMEDIATE:` marks a file as intermediate on purpose.
- **Multiple targets:** `alpha beta:` is shorthand for the same rule written once per target. The recipe runs once **per target**.
- **Grouped targets `&:`** (GNU Make 4.3+): `parser.c parser.h &:` says one run of the recipe makes all of them. Needed for code generators, or `-j` may run the generator twice at once. In older Makes people used a stamp file or a pattern rule with two targets (`%.c %.h: %.y`, which is always grouped).
- **Double-colon rules:** `log::` rules are independent. Each has its own prerequisites, and all their recipes run. With single colons, two recipes for one target is a warning and the second wins.
- **`vpath`:** `vpath %.md pages` makes Make also look in `pages/` for prerequisites matching `%.md`. `$<` then contains the found path (`pages/intro.md`). `VPATH = dir1:dir2` applies to all files.
- **Pattern-specific variables:** `out/%.html: SITE := Make Kata` sets the variable for every target matching the pattern, like a target-specific variable.

## Commands

### `make -p -f /dev/null`

Prints the built-in rules and variables. Real output (shortened):

```
%: %.c
#  recipe to execute (built-in):
	$(LINK.c) $^ $(LOADLIBES) $(LDLIBS) -o $@

%.o: %.c
#  recipe to execute (built-in):
	$(COMPILE.c) $(OUTPUT_OPTION) $<
```

and `COMPILE.c = $(CC) $(CFLAGS) $(CPPFLAGS) $(TARGET_ARCH) -c`.

### `make -r`

No built-in rules (and `-R`: no built-in variables). Big projects set `MAKEFLAGS += -rR` in the Makefile: Make starts faster and never surprises you with a rule you did not write.

### What the output says

```
  generator runs ONCE for: parser.c (the whole group is: parser.c parser.h)
rm words.upper                       ← Make cleaning up an intermediate file
Makefile:4: warning: overriding recipe for target 'all'
Makefile:2: warning: ignoring old recipe for target 'all'
```

## Real-world use

- C/C++ projects use pattern rules (`build/%.o: src/%.c`) or static pattern rules (`$(OBJS): build/%.o: src/%.c`); both are common.
- Documentation, data and asset pipelines (Markdown → HTML, `.svg` → `.png`, raw → processed CSV) are a great fit for pattern rules. Make gives you incremental, parallel builds for free.
- Code generators (protobuf, yacc/bison, Qt moc) produce several files at once: use `&:` or a pattern rule with several targets.
- `.SECONDARY:` with no prerequisites is a common line in data pipelines that want to keep every intermediate result.
