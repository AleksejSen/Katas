# Learn: Make as a Task Runner

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Make guide is [../LEARN.md](../LEARN.md).

## Concepts

- **A uniform front door:** `make setup`, `make test`, `make lint`, `make run` work the same in every repository, whatever the language. The Makefile documents the commands and saves typing long `docker`/`pytest`/`npm` lines.
- **Phony targets everywhere:** most targets in a task runner are not files, so they all go in `.PHONY`.
- **`.DEFAULT_GOAL := help`:** plain `make` should be harmless and informative.
- **Self-documenting help:** each target gets a `## text` comment. `help` greps `$(MAKEFILE_LIST)` (all makefiles read, including `include`d ones) and formats the result with `awk`.
- **Stamp files:** slow setup steps produce a real file. `$(VENV)/bin/activate` exists once the venv does; `$(VENV)/.installed` is touched after `pip install` and depends on `requirements.txt`. Make's timestamp logic then reruns only what's needed. The same trick works for `npm ci` (`node_modules/.stamp: package-lock.json`), `docker build` (`.image.stamp: Dockerfile $(SRC)`) or downloads.
- **Order-only for setup:** `$(VENV)/.installed: requirements.txt | $(VENV)/bin/activate` creates the venv if missing, but a newer venv doesn't reinstall.
- **Strict shell:** `SHELL := bash` and `.SHELLFLAGS := -eu -o pipefail -c` make every recipe line fail on errors, unset variables and failing pipes, like `set -euo pipefail` in a script.
- **Recursive make:** `$(MAKE) -C ../04_c_project run` delegates to another project's Makefile and passes `-n`, `-j` and command-line variables along.
- **Guards:** `guard-%` is a pattern rule that fails if the variable named by the stem is empty. `deploy: guard-ENV` stops before anything happens. Inline alternative: `$(if $(ENV),,$(error ENV is required))` in the recipe.
- **Tags from git:** `TAG ?= $(shell git rev-parse --short HEAD 2>/dev/null || echo dev)` gives every image a traceable tag, and `make docker-build TAG=1.2.0` overrides it.

## Commands

### The help target

```make
help: ## Show this help
	@grep -hE '^[a-zA-Z_-]+:.*## ' $(MAKEFILE_LIST) | \
	  awk 'BEGIN {FS = ":.*## "}; {printf "  %-14s %s\n", $$1, $$2}'
```

### `make -j` with readable output

```bash
make -j4 -Otarget lint test     # parallel, but each target's output stays together
```

`-O` (`--output-sync`) buffers output per target (`-Otarget`) or per line (`-Oline`).

### `make -n` and `$(MAKE)`

`make -n sub` still runs the sub-make (in dry-run mode, because `-n` is passed down in `MAKEFLAGS`). That's how a dry run of a recursive build shows everything.

## Real-world use

- Keep recipes short. When a recipe grows beyond a few lines, move it to `scripts/name.sh` and call that: easier to test, lint (shellcheck) and run without Make.
- Keep tool versions and image names in variables at the top (`PYTHON ?= python3`, `IMAGE ?= myapp`) so CI can override them: `make test PYTHON=python3.13`.
- CI pipelines often call the same `make lint test build` targets developers run locally, so "works on my machine" and CI do the same thing.
- Alternatives: `just` (a command runner without file timestamps), `task` (Taskfile.yml), npm scripts. Make wins when some tasks really produce files (venvs, images, generated code) and are worth skipping when up to date.
