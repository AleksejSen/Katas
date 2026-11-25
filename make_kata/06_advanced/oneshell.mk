# Used by `make oneshell` in kata 06. .ONESHELL applies to EVERY recipe in
# the file it appears in, so it lives in its own small Makefile.
SHELL := bash
.SHELLFLAGS := -eu -o pipefail -c
.ONESHELL:

.PHONY: script
script:
	@cd /tmp
	name=world
	echo "  one shell: pwd is $$(pwd), name is $$name"
	for i in 1 2 3; do
	  echo "  loop $$i"
	done
