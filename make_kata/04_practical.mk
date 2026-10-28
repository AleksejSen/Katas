# Kata: Practical Makefiles (task runner) - Brief code, verbose comments
#
# RUN:
#   make -f 04_practical.mk            # default goal: help
#   make -f 04_practical.mk venv test  # Python workflow (uses ../python_kata)
#   make -f 04_practical.mk sub        # recursive make into project/
#   make -f 04_practical.mk oneshell
#   make -f 04_practical.mk clean
#
# Most Makefiles you'll meet today aren't compiling C - they're task runners
# for a project: set up a venv, lint, test, build a Docker image, deploy.
# This kata collects the patterns that make such Makefiles pleasant.
#
# Key concepts:
# - Self-documenting `help` target from `## comments`
# - Real file targets as "stamps" so slow setup (venv, pip) runs only when needed
# - Recursive make: $(MAKE) -C dir (passes -j, -n etc. correctly)
# - .ONESHELL: run a whole recipe in one shell
# - SHELL / .SHELLFLAGS: bash with strict mode for every recipe
# - Variables for image names/tags; docker targets (see ../docker_kata)
# - Guarding required variables

SHELL := bash
# Fail on errors, unset vars, and pipe failures
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := help
.DELETE_ON_ERROR:

PY_KATAS := ../python_kata/katas
VENV     := .venv
PY       := $(VENV)/bin/python
IMAGE    ?= kata-app
TAG      ?= $(shell git rev-parse --short HEAD 2>/dev/null || echo dev)

.PHONY: help venv test lint sub oneshell docker-build docker-run deploy clean

# === Self-documenting help ===
# Any target followed by `## text` shows up here. grep the Makefile itself
# (MAKEFILE_LIST), then format with awk.
help: ## Show this help
	@grep -hE '^[a-zA-Z_-]+:.*## ' $(MAKEFILE_LIST) | \
	  awk 'BEGIN {FS = ":.*## "}; {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

# === Stamp files ===
# $(VENV)/bin/activate is a REAL file: the venv is created only if it is
# missing. Make re-runs pip only if requirements.txt is newer than the stamp.
$(VENV)/bin/activate:
	python3 -m venv $(VENV)

$(VENV)/.installed: requirements.txt | $(VENV)/bin/activate
	$(PY) -m pip install --quiet -r requirements.txt
	touch $@

requirements.txt:
	@echo "# no third-party deps yet" > $@

venv: $(VENV)/.installed ## Create the virtualenv and install deps (once)

test: venv ## Run all Python katas inside the venv
	@for f in $(PY_KATAS)/kata_*.py; do \
	  $(PY) "$$f" > /dev/null 2>&1 && echo "  ok  $$(basename $$f)"; \
	done

lint: venv ## Byte-compile all katas to catch syntax errors
	$(PY) -m compileall -q $(PY_KATAS) && echo "  syntax ok"

# === Recursive make ===
# Always use $(MAKE), never plain `make`: it forwards flags like -n and -j.
sub: ## Build and run the C project in ./project
	$(MAKE) -C project run

# === .ONESHELL ===
# Normally each line is a separate shell. With .ONESHELL (it applies to the
# whole Makefile, so it's shown here as a separate explicit-shell recipe
# instead) you can write multi-line scripts naturally:
oneshell: ## Show a multi-line script in one shell
	@bash -c '\
	  cd /tmp; \
	  NAME=world; \
	  echo "still in $$(pwd), hello $$NAME"'

# === Docker targets ===
docker-build: ## Build the image from ../docker_kata/02_first_dockerfile
	docker build -t $(IMAGE):$(TAG) ../docker_kata/02_first_dockerfile

docker-run: docker-build ## Run the image
	docker run --rm $(IMAGE):$(TAG)

# === Guarding required variables ===
# `make deploy` fails early with a clear message unless ENV is given.
guard-%:
	@if [ -z '$($*)' ]; then echo "ERROR: variable $* is required" >&2; exit 1; fi

deploy: guard-ENV ## Pretend deploy (needs ENV=staging|prod)
	@echo "deploying $(IMAGE):$(TAG) to $(ENV)"

clean: ## Remove the venv and generated files
	rm -rf $(VENV) requirements.txt
	$(MAKE) -C project clean

# === EXERCISES ===
# 1. Add a `format` target with a `## ...` comment; check it appears in help.
# 2. Add `ruff` to requirements.txt; observe that only pip re-runs, not venv.
# 3. Make `test` depend on `lint`. Run `make -f 04_practical.mk -n test`.
# 4. Run `make -f 04_practical.mk -j2 lint sub` - both run in parallel.
# 5. Write a `docker-push` target that requires REGISTRY via guard-REGISTRY
#    and tags the image as $(REGISTRY)/$(IMAGE):$(TAG).
