KATA_DIR := katas
PYTHON   ?= python3

# Run a specific kata (usage: make run NAME=kata_15_decorators [ARGS="..."])
run:
	@if [ -z "$(NAME)" ]; then \
		echo "Usage: make run NAME=kata_name"; \
		$(MAKE) --no-print-directory list; \
		exit 1; \
	fi
	@$(PYTHON) $(KATA_DIR)/$(NAME).py $(ARGS)

# Run every kata and report which ones fail
check:
	@fail=0; for f in $(KATA_DIR)/kata_*.py; do \
		if $(PYTHON) $$f > /dev/null 2>&1; then echo "  ok    $$f"; \
		else echo "  FAIL  $$f"; fail=1; fi; \
	done; exit $$fail

# Static type check (optional, needs mypy installed)
typecheck:
	$(PYTHON) -m mypy $(KATA_DIR)

# List all available katas
list:
	@echo "Available katas:"
	@ls $(KATA_DIR)/kata_*.py | xargs -n1 basename | sed 's/\.py$$//; s/^/  /'

# Remove bytecode caches
clean:
	find . -name __pycache__ -type d -exec rm -rf {} +
	rm -rf .mypy_cache

.PHONY: run check typecheck list clean
