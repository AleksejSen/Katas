# Make Kata Exercises

Hands-on GNU Make katas, from the first rule to project Makefiles and task
runners. Every kata is a folder, like `../docker_kata` and `../git-katas`:

- `README.md`: the task. What to run, step by step, and **Exercises** at the end.
- `LEARN.md`: the concepts and commands the kata practises, and how they are
  used in real projects.
- `Makefile`: short code with detailed comments, like `../cpp_kata`. Read it
  top to bottom next to the output.

New to Make, or confused by an output or error? Read [LEARN.md](LEARN.md):
the model behind targets and timestamps, how to read what Make prints, every
kind of rule, variables and functions, a table of error messages, a
debugging checklist and a cheat sheet. Each section links the katas that
practise it. Katas 05 and 06 and parts of the guide follow
[makefiletutorial.com](https://makefiletutorial.com/), which is worth
reading alongside.

Requires GNU Make 4.3+ (`make --version`; grouped targets in 05 need 4.3)
and gcc for 04 and 05. Run every command from the kata's own directory.

## Kata List

1. [**01_basics/**](01_basics/README.md) - Rules, targets, prerequisites, recipes, timestamps, `.PHONY`, `@` and `-`, one shell per line
2. [**02_variables/**](02_variables/README.md) - `=` vs `:=` vs `?=` vs `+=`, precedence, automatic variables (`$@ $< $^ $? $*`), `$$`, `export`, target-specific variables, the trailing-comment pitfall
3. [**03_functions_conditionals/**](03_functions_conditionals/README.md) - `wildcard`, `patsubst`, `filter`, `foreach`, `call`, `shell`, `ifeq`/`ifdef`, `$(error)`, `$(info)`
4. [**04_c_project/**](04_c_project/README.md) - A real C project: pattern rules, automatic header dependencies (`-MMD -MP`), out-of-source builds, order-only prerequisites, debug/release modes
5. [**05_rules/**](05_rules/README.md) - Implicit rules, static pattern rules, rule chains and intermediate files, grouped targets (`&:`), double-colon rules, `vpath`, `*` vs `$(wildcard)`
6. [**06_advanced/**](06_advanced/README.md) - `define`/canned recipes, `.ONESHELL`, `export` and recursive make, `override`, `origin`/`flavor`, `$(eval $(call ...))` generated rules, `-k`/`-i`/`.DELETE_ON_ERROR`
7. [**07_practical/**](07_practical/README.md) - Make as a task runner: self-documenting `help`, venv stamp files, recursive `$(MAKE) -C`, strict bash, Docker targets, variable guards

## Running

```bash
cd 01_basics && make            # default goal
make hello                      # one target
make -n all                     # dry run: show commands only
make -C 04_c_project run        # from this directory, without cd
```

Useful debugging flags: `-n` (dry run), `-B` (rebuild everything), `--trace`
(why is this rebuilt?), `-p` (print the database of rules and variables),
`-j` (parallel), `-k` (keep going), `--warn-undefined-variables`.

## Gotchas Collected Here

- Recipe lines must start with a **TAB**, not spaces (`missing separator` error).
- Each recipe line runs in a **separate shell**; join with `\` and `&&`, or use `.ONESHELL`.
- `$` is special: write `$$` to pass `$` to the shell.
- A trailing `# comment` after an assignment keeps the spaces before it in the value.
- `*` is not expanded in variables: use `$(wildcard ...)`.
- A space after a comma in a function call is part of the argument.
- An undefined variable is silently empty.
- Always call sub-makes with `$(MAKE)`, never `make`.

## Related

- `../docker_kata/04_multistage` builds `04_c_project` inside a container.
- `07_practical` drives `../python_kata` and `../docker_kata/02_first_dockerfile`.
- `../cpp_kata/Makefile` and `../python_kata/Makefile` are real task-runner Makefiles to read.

## Cleanup

```bash
for d in 01_basics 04_c_project 05_rules 06_advanced 07_practical; do make -C "$d" clean; done
```
