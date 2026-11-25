# Learn: Functions & Conditionals

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Make guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Syntax:** `$(name arg1,arg2,...)`. A space after the name, commas between arguments. Spaces after a comma are **part of the argument** (`$(subst a, b,aaa)` gives ` b b b`). To use a literal comma or space, put it in a variable: `comma := ,` and `space := $(empty) $(empty)`.
- **Words:** almost every function works on whitespace-separated words. File names with spaces do not work in Make.
- **When functions run:** in a `:=` assignment, while the Makefile is parsed. In a `=` variable or a recipe, each time it is expanded. `$(info)` and `$(error)` at the top level print during parsing, before any rule runs.
- **`wildcard`:** the only reliable way to glob in a variable. Returns an empty string if nothing matches.
- **`patsubst` and the shorthands:** `$(patsubst %.c,%.o,$(SRCS))` = `$(SRCS:%.c=%.o)`; `$(SRCS:.c=.o)` replaces only a suffix. `%` matches the stem once per word.
- **`filter` / `filter-out`:** keep or drop words matching one or more patterns: `$(filter %.c %.h,$(FILES))`.
- **`foreach`:** `$(foreach f,$(LIST),text with $(f))` expands the text once per word and joins the results with spaces.
- **`if`, `or`, `and`:** a non-empty string is true, an empty one is false. `$(if $(X),yes,no)`.
- **`call`:** a variable used as a function. `$(1)`, `$(2)` are the arguments, `$(0)` is the function's name.
- **`shell`:** runs a command and returns its output with newlines turned into spaces. Use `:=`, so it runs once.
- **Conditionals:** `ifeq (a,b)`, `ifneq`, `ifdef VAR`, `ifndef`, with `else ifeq ...` and `endif`. They are evaluated at **parse time**, so they decide which lines of the Makefile exist. They can't see files created by recipes. `ifdef` does not expand the variable; to test "empty" use `ifeq ($(strip $(X)),)`.
- **Special variables:** `MAKECMDGOALS` (the goals on the command line), `CURDIR` (the directory Make runs in), `MAKEFILE_LIST` (the makefiles read so far; the last one is the current file), `MAKEFLAGS` (the flags).

## Commands

### Printing while parsing

```make
$(info MODE=$(MODE))                    # plain message
$(warning deprecated option)            # Makefile:12: deprecated option
$(error Unknown MODE '$(MODE)')         # Makefile:12: *** Unknown MODE 'bogus'.  Stop.
```

### Trying a function quickly

```bash
make -f - <<< '$(info $(patsubst %.c,%.o,a.c b.c))'   # a.o b.o (then "No targets", ignore it)
```

## Real-world use

- `SRCS := $(wildcard src/*.c)` plus `OBJS := $(SRCS:src/%.c=build/%.o)` is the core of most C Makefiles (kata 04).
- `$(error ...)` to validate options (`MODE`, `ENV`) gives users a clear message instead of a broken build.
- The `Q := @` / `VERBOSE=1` idiom keeps logs short by default and complete when debugging. The Linux kernel uses `make V=1`, CMake-generated Makefiles `make VERBOSE=1`.
- `ifeq ($(OS),Windows_NT)` / `UNAME := $(shell uname -s)` selects platform-specific flags.
- Skip expensive setup for `make clean`: `ifneq ($(MAKECMDGOALS),clean)` around `-include $(DEPS)`.
