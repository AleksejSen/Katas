# Make Kata Exercises

Compact, runnable Makefiles with brief code and verbose comments (same format as
`../cpp_kata` and `../python_kata`). Read each file top to bottom, run the targets
listed in its header, then do the **EXERCISES** at the bottom of the file.

Requires GNU Make 4.x (`make --version`) and gcc for the project kata.

## Kata List

1. **01_basics.mk** - Rules, targets, prerequisites, recipes, timestamps, `.PHONY`, `@` and `-`, one shell per line
2. **02_variables.mk** - `=` vs `:=` vs `?=` vs `+=`, precedence, automatic variables (`$@ $< $^ $? $*`), `$$`, export, target-specific variables, the trailing-comment pitfall
3. **03_functions_conditionals.mk** - `wildcard`, `patsubst`, `filter`, `foreach`, `call`, `shell`, `ifeq`/`ifdef`, `$(error)`, `$(info)`
4. **project/Makefile** - A real C project: pattern rules, automatic header dependencies (`-MMD -MP`), out-of-source builds, order-only prerequisites, debug/release modes
5. **04_practical.mk** - Make as a task runner: self-documenting `help`, venv stamp files, recursive `$(MAKE) -C`, strict bash, Docker targets, variable guards

## Running

```bash
make -f 01_basics.mk                # default goal
make -f 01_basics.mk hello          # one target
make -f 01_basics.mk -n all         # dry run: show commands only
make -C project run                 # the C project (or: cd project && make run)
make -f 04_practical.mk             # prints help
```

Useful debugging flags: `-n` (dry run), `-B` (rebuild everything), `-d` / `--trace`
(why is this rebuilt?), `-p` (print the database of rules and variables), `-j` (parallel).

## Gotchas Collected Here

- Recipe lines must start with a **TAB**, not spaces (`missing separator` error).
- Each recipe line runs in a **separate shell**; join with `\` or `&&`.
- `$` is special: write `$$` to pass `$` to the shell.
- A trailing `# comment` after an assignment keeps the spaces before it in the value.
- Always call sub-makes with `$(MAKE)`, never `make`.
