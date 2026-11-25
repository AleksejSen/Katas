# Make Kata 07: Make as a Task Runner

**Topics:** self-documenting `help`, `.DEFAULT_GOAL`, stamp files, recursive `$(MAKE) -C`, strict bash (`SHELL`, `.SHELLFLAGS`), Docker targets, git-based tags, variable guards

The ideas and commands behind this kata are in [LEARN.md](LEARN.md); the general Make guide is [../LEARN.md](../LEARN.md).

Most Makefiles you'll meet today don't compile C. They give a project
one front door: `make venv`, `make test`, `make docker-build`, `make deploy`.

## Files

- `Makefile`: a task runner for the Python katas in `../../python_kata`,
  the C project in `../04_c_project` and the image in
  `../../docker_kata/02_first_dockerfile`.

## Task

Run everything from this directory.

1. `make`: the default goal prints the help. Find where each line comes from.
2. Stamp files:

   ```bash
   make venv          # creates .venv and installs requirements
   make venv          # nothing to do
   touch requirements.txt
   make venv          # only pip runs again, the venv is not recreated
   ```

3. `make test lint`.
4. `make sub` and `make -n sub`: the sub-make runs even in a dry run. Why?
5. `make deploy` (fails with a clear message) and `make deploy ENV=staging`.
6. `make -n docker-build`: where does the tag come from?
7. `make clean`

## Exercises

1. Add a `format` target with a `## ...` comment; check it appears in `help`.
2. Add `ruff` to `requirements.txt`; observe that only pip re-runs, not `venv`.
3. Make `test` depend on `lint`. Run `make -n test`.
4. Run `make -j2 lint sub`: both run in parallel. Read the mixed output, then
   try `make -j2 -Otarget lint sub`.
5. Write a `docker-push` target that requires `REGISTRY` via `guard-REGISTRY`
   and tags the image as `$(REGISTRY)/$(IMAGE):$(TAG)`.
6. Make `test` exit non-zero when any kata fails. (Strict bash alone is not
   enough with `&&` inside the loop. Why?)
