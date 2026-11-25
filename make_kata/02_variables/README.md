# Make Kata 02: Variables

**Topics:** `=` vs `:=` vs `?=` vs `+=`, precedence, automatic variables (`$@ $< $^ $? $*`), `$$`, `export`, target-specific variables, the trailing-comment pitfall

The ideas and commands behind this kata are in [LEARN.md](LEARN.md); the general Make guide is [../LEARN.md](../LEARN.md).

Variables hold text. `$(NAME)` expands them. How and **when** they are
expanded depends on how they were assigned.

## Files

- `Makefile`: one target per topic, with detailed comments.

## Task

Run everything from this directory.

1. `make`: read the output next to the Makefile. Explain why `LAZY` and
   `EAGER` differ.
2. Precedence:

   ```bash
   make precedence NAME=cli            # command line beats the Makefile
   NAME=env make precedence            # the Makefile beats the environment
   NAME=env make -e precedence         # -e: the environment wins
   ```

3. `CC=clang make flavors` and `make flavors`: where does `CC` come from
   when you don't set it?
4. `make automatic`: match each automatic variable to its value.
5. `make debug release`: one variable, two values.

## Exercises

1. Change `GREETING` to `hi` *after* the `flavors` target and predict `LAZY`/`EAGER`.
2. Write a variable `VERSION` that uses
   `$(shell git describe --always 2>/dev/null || echo dev)` with `:=` and
   print it. Why is `:=` better than `=` for `$(shell ...)`?
3. Add a target that loops over `$(LIST)` in the shell and prints each item.
4. Use `override NAME = forced` and check whether the command line can still change it.
5. Run `make -p | grep '^CC '`. Where does `CC` come from?
6. Write `X = $(X) more` and read the error. Fix it two ways.
7. Add a generic debug rule `print-%: ; @echo '$*=$($*)'` and use it:
   `make print-LIST print-CC`.
