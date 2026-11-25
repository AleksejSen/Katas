# Learn: GNU Make, from the first rule to real project Makefiles

This guide explains the ideas behind the katas: how Make decides what to
rebuild, how to **read** what it prints (and its error messages), and the
features you use every day: rules, recipes, variables, functions,
conditionals, pattern rules, header dependencies, recursive make and Make
as a task runner. Each section links the katas that practise it.

Read sections 1 to 4 before kata 01 and the rest as you reach the
matching katas. The cheat sheet at the end is a quick reference.

All example output is real, from GNU Make 4.4.1 running the katas.
Several sections follow the order and examples of
[makefiletutorial.com](https://makefiletutorial.com/), a good second read.

---

## 1. The model: a graph of files and timestamps

Make reads a list of **rules**. Each rule says: this **target** is made
from these **prerequisites** by running this **recipe**.

```
target: prerequisite1 prerequisite2
<TAB>recipe line 1
<TAB>recipe line 2
```

The rules form a dependency graph. When you ask for a target, Make walks
the graph depth first and, for every file on the way, asks one question:

> Does the target file exist, and is it newer than **all** its prerequisites?

If yes, it is **up to date** and its recipe is skipped. If no, the recipe
runs. That's the whole idea. Everything else (variables, functions, pattern
rules) is a way to write fewer rules.

```
            app            ← link:    newer than main.o and util.o?
          /     \
     main.o     util.o     ← compile: newer than its .c and the .h files?
      /   \      /   \
 main.c  util.h util.c util.h
```

Change `util.c` and only `util.o` and `app` are rebuilt. Change `util.h`
and both objects are rebuilt (if Make knows about the header, see section 10).

Make is not a shell script. It does not run rules top to bottom: it runs
only what the requested target needs, in dependency order, and with `-j`
it runs independent recipes in parallel.

Why it still matters: every C/C++ build system (CMake, autotools, kernel
Kbuild) generates or is a Makefile, and `make test` / `make deploy` is the
most common task-runner interface in any language.

Katas: [01_basics](01_basics/README.md), [04_c_project](04_c_project/README.md).

## 2. Running make

```bash
make                       # build the default goal (the first target in the file)
make clean all             # build several goals, left to right
make -C dir                # cd into dir first (what `$(MAKE) -C` does in recursive make)
make -f other.mk           # use another file
make NAME=value            # set a variable from the command line (beats the Makefile)
make -n                    # dry run: print the recipes, don't run them
make -j8                   # up to 8 recipes in parallel (-j alone: no limit)
make -k                    # keep going after an error, build what you can
make -B                    # rebuild everything (treat all targets as out of date)
make -s                    # silent: like @ before every recipe line
make -r                    # no built-in implicit rules
```

Without `-f`, Make looks for `GNUmakefile`, `makefile`, then `Makefile`.
Use `Makefile`. Check your version with `make --version`: the katas need
GNU Make 4.x (macOS ships 3.81; `brew install make` gives you `gmake`).

## 3. Reading what make prints

Make **echoes each recipe line** before running it, then the command's own
output follows:

```
$ make
cc -Wall -O2    hello.c   -o hello        ← the command Make runs (echoed)
./hello
hello from a binary built by an implicit rule   ← output of ./hello
```

An `@` at the start of a recipe line hides the echo. Most Makefiles put
`@` on `echo` lines, so you see `hello` instead of `echo hello` + `hello`.

The messages you see when nothing runs:

```
make: Nothing to be done for 'all'.   ← all is phony/has no recipe and everything below is up to date
make: 'f' is up to date.              ← you asked for a file target that is newer than its prerequisites
```

Both mean "success, nothing was stale", not an error.

Recursive make adds a level number and directory lines:

```
make[1]: Entering directory '/home/alex/Documents/Katas/make_kata/04_c_project'
...
make[1]: Leaving directory '/home/alex/Documents/Katas/make_kata/04_c_project'
```

Errors name the makefile, line and target, then `Error <exit code>` of the
failing command:

```
make: *** [Makefile:168: one] Error 1           ← stopped: the recipe for one failed at line 168
make: [Makefile:166: one] Error 1 (ignored)     ← failed, but the line had a - prefix (or make -i)
make: *** Deleting file 'one'                   ← .DELETE_ON_ERROR removed the half-made target
make: Target 'errors' not remade because of errors.   ← with -k: kept going, but this goal failed
```

`Error 127` means the shell could not find the command; `Error 2` from a
sub-make means "something failed inside the sub-make" (scroll up).

## 4. Recipes: shells, @, -, $$

- **TAB:** every recipe line starts with a TAB. Spaces give
  `Makefile:2: *** missing separator.  Stop.` (Set your editor to keep
  real tabs in Makefiles. In Vim: `:set noexpandtab`, `:set list` to see them.)
- **One shell per line:** each line runs in a new `/bin/sh`. A `cd` or a
  shell variable on one line is gone on the next. Join lines with `;` or
  `&&` and continue with `\`, or use `.ONESHELL:`.
- **Prefixes:** `@` don't echo, `-` ignore a failure, `+` run even with
  `make -n` (`$(MAKE)` lines get this automatically).
- **`$` belongs to Make:** `$(VAR)` is expanded by Make *before* the shell
  sees the line. Write `$$` to give the shell a `$`: `$$HOME`, `$$(pwd)`,
  `for f in *; do echo $$f; done`.
- **Shell:** recipes use `/bin/sh` (dash on Debian), not your login shell.
  `SHELL := bash` and `.SHELLFLAGS := -eu -o pipefail -c` give bash in
  strict mode.
- **Stop on error:** Make stops at the first recipe line that exits
  non-zero. A failing command in the middle of a `;`-joined line does
  not stop the line, so prefer `&&`, or strict mode.

```make
shells:
	cd /tmp && pwd       # /tmp
	pwd                  # back in the Makefile's directory: new shell
	for f in a b; do echo $$f; done
```

Katas: [01_basics](01_basics/README.md), [06_advanced](06_advanced/README.md)
(`.ONESHELL`), [07_practical](07_practical/README.md) (strict bash).

## 5. Phony targets and the default goal

A target is just a file name. `clean` is a file that never gets created,
so its recipe runs every time... until someone creates a file called
`clean`, and then `make clean` says `'clean' is up to date`. Declare
targets that are not files as phony:

```make
.PHONY: all clean test
```

A phony target is always out of date, and Make never looks for a file of
that name. A real file that depends on a phony target is rebuilt every
time too, so let only phony targets depend on phony targets.

The **default goal** is the first target in the file (targets starting
with `.` don't count). By convention it is `all`, or `help` in task-runner
Makefiles. `.DEFAULT_GOAL := help` sets it explicitly.

Katas: [01_basics](01_basics/README.md), [07_practical](07_practical/README.md).

## 6. Variables

```make
LAZY  = $(LATER) world   # recursive: expanded every time it is USED
EAGER := $(LATER) world  # simple: expanded once, NOW (LATER is still empty)
CC    ?= gcc             # only if not set yet (but CC has a built-in default!)
FLAGS += -Wall           # append with a space
```

- **`=` vs `:=`:** use `:=` by default. It behaves like a normal
  programming language and runs `$(shell ...)` once instead of on every
  use. Use `=` when the value must see variables defined later (or
  automatic variables like `$@`).
- **`X = $(X) more`** is an error (`Recursive variable 'X' references
  itself (eventually).  Stop.`). Use `+=` or `:=`.
- **An undefined variable is the empty string.** No error. Run
  `make --warn-undefined-variables` to catch typos.
- **Whitespace:** leading spaces of a value are stripped, trailing ones are
  not. A `# comment` after a value keeps the spaces before it, so put
  comments on their own line.
- **Precedence** (high to low): `override` in the Makefile > command line
  (`make X=1`) > the Makefile > the environment > built-in defaults.
  `make -e` lets the environment beat the Makefile.
- **Target-specific:** `debug: CFLAGS += -g` applies to `debug` and
  everything it builds. **Pattern-specific:** `%.o: CFLAGS += -O2`.
- **`export VAR`** puts a Make variable in the environment of recipes
  and sub-makes. `unexport` removes it. `.EXPORT_ALL_VARIABLES:` exports
  everything. Variables from the command line are passed to sub-makes
  automatically.
- **`define ... endef`** makes a multi-line variable, often a canned recipe.

### Automatic variables

Set by Make for each rule, usable only inside the recipe:

| Variable | Value | Example for `app: main.o util.o lib.a` |
|---|---|---|
| `$@` | the target | `app` |
| `$<` | the first prerequisite | `main.o` |
| `$^` | all prerequisites, duplicates removed | `main.o util.o lib.a` |
| `$+` | all prerequisites, duplicates kept (link order) | |
| `$?` | prerequisites newer than the target | `util.o` (if only that changed) |
| `$*` | the stem `%` matched in a pattern rule | `main` for `%.o: %.c` |
| `$|` | the order-only prerequisites | |
| `$(@D)` `$(@F)` | directory and file part of `$@` | `build` / `app` for `build/app` |

Katas: [02_variables](02_variables/README.md), [06_advanced](06_advanced/README.md).

## 7. Functions

`$(function arg1,arg2)`. Functions work on **words** (text split at
whitespace). A space after a comma becomes part of the argument.

| Group | Functions |
|---|---|
| file names | `wildcard`, `dir`, `notdir`, `basename`, `suffix`, `addprefix`, `addsuffix`, `abspath`, `realpath` |
| text | `patsubst`, `subst`, `filter`, `filter-out`, `sort`, `strip`, `findstring`, `word`, `words`, `firstword`, `lastword`, `join` |
| control | `foreach`, `if`, `or`, `and`, `call`, `eval`, `value`, `origin`, `flavor` |
| outside world | `shell` (newlines become spaces), `info`, `warning`, `error`, `file` |

```make
SRCS := $(wildcard src/*.c)            # src/main.c src/util.c
OBJS := $(SRCS:src/%.c=build/%.o)      # build/main.o build/util.o (= patsubst)
OBJS := $(patsubst src/%.c,build/%.o,$(SRCS))
DEPS := $(OBJS:.o=.d)                  # suffix-only shorthand
INCS := $(addprefix -I,inc lib/inc)    # -Iinc -Ilib/inc
upper = $(shell echo $(1) | tr a-z A-Z)
$(info $(call upper,hi))               # HI, printed while parsing
comma := ,
space := $(empty) $(empty)
CSV := $(subst $(space),$(comma),a b c)   # a,b,c
```

Katas: [03_functions_conditionals](03_functions_conditionals/README.md), [06_advanced](06_advanced/README.md).

## 8. Conditionals

```make
ifeq ($(MODE),release)
  CFLAGS += -O2
else ifeq ($(MODE),debug)
  CFLAGS += -g
else
  $(error Unknown MODE '$(MODE)')
endif

ifdef VERBOSE          # defined and non-empty
ifeq ($(strip $(X)),)  # empty or only spaces
```

Conditionals are evaluated when the Makefile is **parsed**, before any
recipe runs. They can't test a file that a recipe creates. `ifdef` does
not expand the variable: `FOO = $(EMPTY)` counts as defined. Inside a
recipe use shell `if` (with `$$`) or the `$(if ...)` function.

Kata: [03_functions_conditionals](03_functions_conditionals/README.md).

## 9. Rules for many files

### `*` and `%` are different wildcards

- `*` is a **file-system glob**, like in the shell. In a target or
  prerequisite Make expands it. In a variable it does **not**:
  `X := *.o` holds the text `*.o`. When nothing matches it stays `*.o`.
  Always write `$(wildcard *.o)`.
- `%` is a **pattern**. It matches any non-empty text (the **stem**) in a
  target, and stands for the same stem in the prerequisites.

### Pattern rules: your own implicit rules

```make
build/%.o: src/%.c | build
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@
```

Make uses this rule for any `build/X.o` it needs, if `src/X.c` exists or
can be made. When several pattern rules match, the one with the shortest
stem (the most specific) wins.

### Static pattern rules: patterns for a fixed list

```make
$(OBJS): build/%.o: src/%.c
	$(CC) -c $< -o $@
$(filter %.html,$(OUT)): %.html: %.md
	pandoc $< -o $@
```

`targets: target-pattern: prereq-pattern`. Same as a pattern rule, but it
only applies to the listed targets, so it never matches something by
surprise. Pair it with `filter` to give different file types different rules.

### Implicit (built-in) rules

GNU Make already knows how to make `X.o` from `X.c` (or `.cpp`, `.cc`),
and a program `X` from `X.o` or `X.c`:

```
%.o: %.c   →  $(CC) $(CFLAGS) $(CPPFLAGS) -c -o $@ $<
%.o: %.cpp →  $(CXX) $(CXXFLAGS) $(CPPFLAGS) -c -o $@ $<
%: %.o     →  $(CC) $(LDFLAGS) $^ $(LOADLIBES) $(LDLIBS) -o $@
```

So `hello: hello.c` with no recipe builds a program. That is why the
conventional variable names matter: `CC`, `CXX`, `CFLAGS`, `CXXFLAGS`,
`CPPFLAGS` (preprocessor: `-I`, `-D`), `LDFLAGS` (linker: `-L`), `LDLIBS`
(`-lm`). See them all with `make -p -f /dev/null`; disable them with
`make -r` (or `MAKEFLAGS += -r` in the Makefile) to get faster, more
predictable builds.

### Chains and intermediate files

If `%.count` needs `%.upper` and that needs `%.txt`, Make chains the rules.
A file made only as a step in a chain, and not mentioned anywhere, is
**intermediate**: Make deletes it at the end (`rm words.upper`), and
doesn't rebuild it just because it is missing. `.SECONDARY: file` keeps it,
`.PRECIOUS: file` also keeps it when Make is interrupted.

### Multiple, grouped and double-colon targets

```make
alpha beta:            # two independent rules with the same recipe, $@ differs
parser.c parser.h &:   # ONE recipe run makes both files (GNU Make 4.3+)
log::                  # double colon: several independent rules for one target,
log::                  # all recipes run (rare)
```

### vpath: where prerequisites live

```make
vpath %.md pages       # look for *.md in pages/ too
vpath %.h include
VPATH = src:include    # for all files
```

Useful for read-only source trees; for your own projects explicit paths
(`src/%.c`) are clearer.

Katas: [04_c_project](04_c_project/README.md), [05_rules](05_rules/README.md).

## 10. A C/C++ project: headers, build dirs, modes

The hard part of a C build is **headers**: `main.o` must be rebuilt when
`util.h` changes, but no rule says so. Ask the compiler:

```make
CPPFLAGS += -MMD -MP           # write build/main.d next to build/main.o
-include $(OBJS:.o=.d)         # read them; - : no error before the first build
```

`build/main.d` contains `build/main.o: src/main.c include/util.h`, and
`-MP` adds an empty rule for each header so deleting a header doesn't break
the build.

Other parts of a good project Makefile:

- **Out-of-source builds:** all output in `build/` (or `build/$(MODE)/`),
  so `clean` is `rm -rf build` and debug/release objects never mix.
- **Order-only prerequisites:** `build/%.o: src/%.c | build`. The
  directory must exist, but its timestamp (which changes whenever a file
  is added) must not trigger rebuilds.
- **`.DELETE_ON_ERROR:`** so a failed compile doesn't leave a broken
  `.o` that looks up to date.
- **`-j`:** correct dependencies make parallel builds safe. If `make -j`
  fails and `make` works, a dependency is missing.

The makefiletutorial.com "cookbook" extends this to a tree of sources:
`SRCS := $(shell find src -name '*.c' -or -name '*.cpp')`, objects named
`build/src/x.c.o` so `.c` and `.cpp` files can't clash, and
`INC_FLAGS := $(addprefix -I,$(shell find src -type d))`.

Kata: [04_c_project](04_c_project/README.md).

## 11. Several makefiles: include and recursive make

- **`include common.mk`** pastes another makefile in. `-include` (or
  `sinclude`) ignores missing files. If an included file can be *made* by
  a rule, Make builds it first and restarts.
- **Recursive make:** `$(MAKE) -C subdir target`. Always `$(MAKE)`, never
  `make`: it passes `-j`, `-n`, `-k` and command-line variables down
  through `MAKEFLAGS`, and runs even with `make -n`. `MAKELEVEL` is 0 at
  the top and grows by one per level. Only exported variables reach the
  sub-make's environment.
- Recursive make can't see dependencies between directories, so it can
  rebuild too little. Large projects (or CMake-generated ones) often use
  one non-recursive Makefile that includes a fragment per directory.

Katas: [06_advanced](06_advanced/README.md), [07_practical](07_practical/README.md).

## 12. Rules that write rules: `$(eval)`

```make
define PROGRAM_template
bin/$(1): $$($(1)_OBJS)
	$$(CC) $$^ -o $$@
endef
$(foreach p,$(PROGRAMS),$(eval $(call PROGRAM_template,$(p))))
```

`$(call)` fills in `$(1)`, `$(eval)` parses the result as Makefile text.
The text is expanded twice, so everything that should be expanded later
(at rule time) needs `$$`. Debug with `$(info $(call PROGRAM_template,x))`
to see the generated rule. Powerful, but hard to read: use it when the
alternative is copy-pasting the same block many times.

Kata: [06_advanced](06_advanced/README.md).

## 13. Make as a task runner

Most Makefiles in modern repos don't compile anything. They give every
project the same front door: `make setup`, `make test`, `make lint`,
`make run`, `make docker-build`, `make deploy ENV=prod`.

- **Self-documenting help:** a `## description` after each target, and a
  `help` target that greps `$(MAKEFILE_LIST)`. Make `help` the default goal.
- **Stamp files:** a real file (`.venv/.installed`, `node_modules/.stamp`)
  that a slow step touches when it is done, with the dependency manifest as
  prerequisite. `make test` then installs dependencies only when
  `requirements.txt` changed.
- **Strict shell:** `SHELL := bash`, `.SHELLFLAGS := -eu -o pipefail -c`.
- **Guards:** fail early with a clear message when a required variable is
  missing (`guard-%` pattern rule, or `$(if $(ENV),,$(error ENV is required))`).
- **Tags from git:** `TAG ?= $(shell git rev-parse --short HEAD)`.

Kata: [07_practical](07_practical/README.md).

## 14. Error messages and what they mean

All real, from GNU Make 4.4.1:

| Message | Cause | Fix |
|---|---|---|
| `Makefile:2: *** missing separator.  Stop.` | recipe line indented with spaces (or a stray line that is neither rule nor assignment) | use a TAB |
| `No rule to make target 'missing.c', needed by 'all'.  Stop.` | a prerequisite doesn't exist and no rule makes it | typo, wrong path, or a deleted file still listed in a `.d` file (`make clean`) |
| `No rule to make target 'nosuch'.  Stop.` | you asked for a goal that doesn't exist | `make help`, or check the spelling |
| `Recursive variable 'X' references itself (eventually).  Stop.` | `X = $(X) more` | `X += more` or `X := $(X) more` |
| `Circular b <- a dependency dropped.` | a depends on b, b depends on a | fix the graph |
| `warning: overriding recipe for target 'all'` / `ignoring old recipe` | two rules with recipes for one target | merge them, or use `::` if both should run |
| `warning: undefined variable 'UNDEF'` | only with `--warn-undefined-variables` | typo, or set a default with `?=` |
| `Nothing to be done for 'all'.` / `'f' is up to date.` | not an error: nothing was stale | `make -B` to force, `touch` a prerequisite |
| `[Makefile:41: implicit] Error 127` | the shell could not find the command | install it, check `PATH` and the spelling |

## 15. When make does the wrong thing

1. **What does it want to run?** `make -n target`: dry run.
2. **Why does it rebuild (or not)?** `make --trace` prints the reason for
   each recipe:

   ```
   Makefile:3: update target 'out.txt' due to: target does not exist
   Makefile:3: update target 'out.txt' due to: in.txt
   ```

   `make --debug=b` (basic) or `-d` (everything, very long) go further.
3. **What is the value of a variable?** `$(info CFLAGS=$(CFLAGS))` at
   parse time, or a generic rule: `print-%: ; @echo '$*=$($*)'` then
   `make print-CFLAGS`. `$(origin X)` says where it came from.
4. **Which rules and variables does Make know?** `make -p` prints the whole
   database, including built-in rules (`make -p -f /dev/null`).
5. **Is the recipe right?** Run the echoed command by hand in a shell.
   Remember `$$` and that each line is a separate `/bin/sh`.
6. **Is it a timestamp problem?** `ls -l --time-style=full-iso target
   prereq`. Files copied with new times, clock skew on network mounts or
   a `git checkout` can all make Make rebuild too much or too little.
   `make -B` once, or `touch` the right file.
7. **Works without `-j`, fails with it?** A missing prerequisite.
   Something uses a file before the rule that makes it has run.

## Cheat sheet

```make
# --- rules ---
target: prereqs | order-only-prereqs
	recipe                        # TAB! one shell per line
%.o: %.c                          # pattern rule (stem in $*)
$(OBJS): %.o: %.c                 # static pattern rule
a b &: ; generate both            # grouped target
x:: ; first     /  x:: ; second   # double-colon rules
.PHONY: all clean test            # not files
.DEFAULT_GOAL := help
.DELETE_ON_ERROR:                 # remove target when its recipe fails
.SECONDARY: / .PRECIOUS:          # keep intermediate files
.ONESHELL:                        # whole recipe in one shell
vpath %.h include

# --- recipe prefixes ---
@cmd     # don't echo     -cmd  # ignore failure     +cmd  # run even with -n
$$VAR    # shell variable    $(VAR)  # make variable

# --- variables ---
A = lazy   A := now   A ?= default   A += more   override A := forced
export A   unexport A   target: A := per-target   %.o: A := per-pattern
define A ... endef
$@ target   $< first prereq   $^ all prereqs   $? newer prereqs   $* stem
$(@D) $(@F) dir/file part

# --- functions ---
$(wildcard src/*.c)  $(SRCS:%.c=%.o)  $(patsubst %.c,%.o,$(X))  $(subst a,b,$(X))
$(filter %.c,$(X))  $(filter-out %.h,$(X))  $(sort $(X))  $(words $(X))  $(word 2,$(X))
$(notdir $(X))  $(dir $(X))  $(basename $(X))  $(suffix $(X))  $(addprefix -I,$(X))
$(foreach v,$(X),...)  $(if $(X),then,else)  $(call fn,a,b)  $(eval ...)
$(shell cmd)  $(info ...)  $(warning ...)  $(error ...)  $(origin X)  $(flavor X)

# --- conditionals (parse time) ---
ifeq ($(A),b) ... else ifeq (...) ... else ... endif      ifdef A / ifndef A

# --- C conventions ---
CC CXX CPPFLAGS(-I -D -MMD -MP) CFLAGS CXXFLAGS LDFLAGS(-L) LDLIBS(-lm)
-include $(OBJS:.o=.d)
PREFIX ?= /usr/local   install: ...$(DESTDIR)$(PREFIX)/bin

# --- command line ---
make -n  -j8  -k  -B  -s  -r  -C dir  -f file  VAR=value  --trace  -p  -d
make --warn-undefined-variables
```
