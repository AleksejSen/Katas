# Learn: Make Variables

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Make guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Recursive `=`:** stores the text unexpanded and expands it every time it is used. It can refer to variables defined later. `$(shell ...)` in a `=` variable runs on every use.
- **Simple `:=`:** expands the right side once, at the point of definition. Variables defined later are not seen. This is the safe default (`::=` is the POSIX spelling of the same thing).
- **Conditional `?=`:** assigns only if the variable is not defined yet, so the environment or command line can supply a value. Built-in variables like `CC` are already defined (`cc`), so `CC ?= gcc` does nothing.
- **Append `+=`:** adds a space and the text. It keeps the flavor of the variable it appends to.
- **Self-reference:** `X = $(X) more` is an infinite loop and Make refuses it: `Recursive variable 'X' references itself (eventually).  Stop.`
- **Undefined = empty:** referring to a variable that was never set gives an empty string, not an error. `make --warn-undefined-variables` reports them.
- **Precedence:** `override` > command line > Makefile > environment > built-in defaults. `make -e` puts the environment above the Makefile. `$(origin VAR)` tells you which one won: `default`, `environment`, `file`, `command line`, `override`, `automatic`.
- **Automatic variables:** set per rule, only valid inside the recipe. `$@` target, `$<` first prerequisite, `$^` all prerequisites (deduplicated), `$+` all with duplicates, `$?` prerequisites newer than the target, `$*` the stem of a pattern rule, `$(@D)`/`$(@F)` directory and file part of the target.
- **`$$`:** Make expands `$(...)` before the shell runs the line. `$$` reaches the shell as `$`: `$$HOME`, `$$f` in a loop, `$$$$` for the shell's PID.
- **`export`:** Make variables are not environment variables. `export VAR` (or `export VAR = value`) passes it to every recipe's shell and sub-make.
- **Target-specific variables:** `debug: CFLAGS = -g` sets `CFLAGS` while building `debug` and all its prerequisites.
- **Whitespace:** a value starts at the first non-space character and ends at the end of the line, including trailing spaces before a `# comment`. That is why comments in these Makefiles sit on their own lines.

## Commands

### `$(origin VAR)` and `$(info ...)`

```make
$(info CC=$(CC) from $(origin CC))    # CC=cc from default
```

### `make -p`

Prints every variable and rule Make knows, including built-ins, after reading the Makefile. Very long: pipe it into `grep` or `less`.

```bash
make -p | grep '^CC '         # CC = cc
make -p -f /dev/null | less   # built-in variables and rules only
```

### `make VAR=value` and `make -e`

```bash
make precedence NAME=cli
NAME=env make -e precedence
```

## Real-world use

- Use `:=` for almost everything, `?=` for settings the user may want to change (`PREFIX ?= /usr/local`, `MODE ?= debug`), `+=` to add flags.
- Use the conventional names (`CC`, `CXX`, `CFLAGS`, `CXXFLAGS`, `CPPFLAGS`, `LDFLAGS`, `LDLIBS`, `PREFIX`, `DESTDIR`) so distribution packagers and CI can override them without editing the file.
- Pass flags on the command line, not in the environment: `make CFLAGS=-O3`. The environment loses against any assignment in the Makefile.
- A `print-%` rule is a handy permanent debugging aid in big Makefiles.
