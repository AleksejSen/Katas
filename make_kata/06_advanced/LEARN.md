# Learn: Advanced Variables, Recipes & Generated Rules

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Make guide is [../LEARN.md](../LEARN.md).

## Concepts

- **`define ... endef`:** a variable with several lines. In a recipe each line becomes its own recipe line, so it still runs in its own shell. Used for **canned recipes** (steps shared by several rules) and for templates with `$(call)`.
- **`.ONESHELL:`:** the whole recipe goes to one shell, so `cd`, variables and multi-line `if`/`for` work like a script. It applies to **every** recipe in the file. Only the first line's `@`/`-` prefixes count. Combine with `SHELL := bash` and `.SHELLFLAGS := -eu -o pipefail -c`, otherwise a failing line in the middle goes unnoticed.
- **Environment and export:** Make imports every environment variable as a Make variable at start-up (and exports those again). A variable defined in the Makefile is **not** in the environment of recipes or sub-makes until you `export` it. `unexport VAR` stops it; `.EXPORT_ALL_VARIABLES:` exports everything.
- **Recursive make:** `$(MAKE) -C dir`. Command-line variables and flags reach the sub-make through `MAKEFLAGS` without any `export`. `MAKELEVEL` is 0 for the top-level make and grows by one per level. Lines with `$(MAKE)` run even under `make -n`, so a dry run goes all the way down.
- **`override`:** a command-line value normally beats any assignment in the Makefile. `override VAR = x` or `override VAR += x` wins anyway. Typical use: flags that must always be present.
- **`$(origin VAR)`:** `undefined`, `default`, `environment`, `environment override` (with `-e`), `file`, `command line`, `override`, `automatic`.
- **`$(flavor VAR)`:** `undefined`, `recursive` (`=`), `simple` (`:=`).
- **`$(value VAR)`:** the text of a variable without expanding it.
- **`ifdef` vs empty:** `ifdef` is true if the variable has a non-empty value, without expanding it, so `X = $(EMPTY)` counts as defined, and one space counts as a value. To test for "empty after expansion", use `ifeq ($(strip $(X)),)`.
- **Commas and spaces:** a comma splits function arguments, and a space after a comma is kept. `comma := ,` and `space := $(empty) $(empty)` let you use them as text: `$(subst $(space),$(comma),a b c)` is `a,b,c`.
- **`$(eval)`:** parses text as Makefile code. With `$(call template,arg)` and `$(foreach)` it generates a set of rules and variables from a list. The template is expanded twice (by `call`, then by `eval`), so write `$$` for anything that must be expanded later: automatic variables (`$$@`), and variables that are set after the template runs.
- **`MAKEFLAGS`:** the flags Make runs with, as a string. Its first word holds the single-letter flags (`n` for `-n`, `k`, `i`, `s`...), so `$(findstring n,$(firstword -$(MAKEFLAGS)))` detects a dry run. (Testing the whole string would also match an `n` in a command-line variable.)
- **Errors:** `-` before a line ignores its failure. `make -k` keeps going with other targets after an error and reports at the end. `make -i` ignores every error (rarely a good idea). `.DELETE_ON_ERROR:` removes a target whose recipe failed, so the broken file can't look up to date next run. Make also deletes the target it was building when you press Ctrl+C.

## Commands

### `make -k`

Real output from `make -k errors`:

```
make: *** [Makefile:168: one] Error 1
make: *** Deleting file 'one'
touch two
false
make: *** [Makefile:171: two] Error 1
make: *** Deleting file 'two'
make: Target 'errors' not remade because of errors.
```

### `make -f file`, `make -C dir`

`-f` reads another makefile in the same directory; `-C` changes directory first and reads the `Makefile` there. `--no-print-directory` removes the `make[1]: Entering directory` lines.

### Debugging generated rules

```make
$(info $(call PROGRAM_template,alpha))   # print the text instead of eval'ing it
```

```bash
make -pq | grep -A10 '^bin/alpha:'        # the rule as Make sees it after eval (-q: build nothing)
```

## Real-world use

- `make -k` in CI or before a commit shows all failing targets at once instead of one per run.
- `.ONESHELL` with strict bash makes long deploy or release recipes readable. Alternatively move the script into a `scripts/*.sh` file and call it from the recipe, which is easier to test.
- `$(eval $(call ...))` is how non-recursive Makefiles for many programs or libraries (and frameworks like the Android or Buildroot build systems) avoid copy-paste. Keep templates small and always have a way to print them.
- `override CFLAGS += -fPIC` (or `-Wall`) guarantees a flag the build depends on, even when a user or packager passes their own `CFLAGS`.
- Export only what a sub-process needs. `.EXPORT_ALL_VARIABLES` leaks every Makefile variable into every command's environment.
