# Kata: Make Variables - Brief code, verbose comments
#
# RUN:
#   make -f 02_variables.mk
#   make -f 02_variables.mk NAME=Alex             # override from command line
#   CC=clang make -f 02_variables.mk flavors       # from environment
#   make -f 02_variables.mk automatic
#
# Variables hold text. $(NAME) or ${NAME} expands them. Make has two
# flavors of assignment that behave very differently, plus conditional and
# append forms. Recipe lines are passed to the shell, so a shell variable
# needs $$ (Make turns $$ into a single $).
#
# Key concepts:
# - =   recursive (lazy): expanded every time it's USED
# - :=  simple (immediate): expanded once, when DEFINED
# - ?=  set only if not already set (env / command line defaults)
# - +=  append
# - Precedence: command line > makefile > environment (unless ?=)
# - Automatic variables: $@ $< $^ $? $* in recipes
# - $$ for shell variables inside recipes
# - export: pass make variables to recipe environments

.PHONY: all flavors precedence automatic shellvars exported pitfall

all: flavors precedence shellvars exported pitfall

# === Recursive (=) vs simple (:=) ===
# GREETING isn't defined yet - fine, expanded later
LAZY = $(GREETING) world
# Expanded NOW: GREETING is empty here
EAGER := $(GREETING) world
GREETING = hello

# Classic pitfall: X = $(X) more  -> infinite recursion error. Use += or :=.
LIST := one
# Appends with a space: "one two"
LIST += two
# Fine with :=
LIST := $(LIST) three

# ?= only assigns if the variable is unset. Try: CC=clang make -f 02_variables.mk
# Note: CC has a built-in default "cc", so ?= won't apply!
CC ?= gcc
# A custom variable: ?= works as expected
COMPILER ?= gcc

flavors:
	@echo "LAZY  (=)  -> '$(LAZY)'"
	@echo "EAGER (:=) -> '$(EAGER)'"
	@echo "LIST       -> '$(LIST)'"
	@echo "CC         -> '$(CC)'  (built-in default, origin: $(origin CC))"
	@echo "COMPILER   -> '$(COMPILER)'"

# === Precedence ===
NAME = Makefile-default
precedence:
	@echo "NAME = $(NAME)   (origin: $(origin NAME))"
	@echo "Try: make -f 02_variables.mk precedence NAME=cli"
	@echo "     NAME=env make -f 02_variables.mk precedence   (makefile wins over env)"
	@echo "     NAME=env make -e -f 02_variables.mk precedence (-e: env wins)"

# === Automatic variables ===
# Available inside recipes:
#   $@  target name           $<  first prerequisite
#   $^  all prereqs (dedup)   $?  prereqs newer than the target
#   $*  the stem matched by % in a pattern rule
automatic: dep_a.txt dep_b.txt
	@echo "\$$@ = $@"
	@echo "\$$< = $<"
	@echo "\$$^ = $^"
	@echo "\$$? = $?"
	rm -f dep_a.txt dep_b.txt

dep_%.txt:
	@echo "pattern rule: building $@ with stem \$$* = $*"
	@touch $@

# === Shell variables in recipes ===
# $(VAR) is expanded by Make BEFORE the shell sees the line.
# $$VAR reaches the shell as $VAR.
shellvars:
	@for f in a b c; do echo "shell loop: $$f"; done
	@echo "make sees HOME=$(HOME), shell sees HOME=$$HOME"
	@echo "shell PID: $$$$"   # $$$$ -> $$ in the shell -> process id

# === export ===
export DEPLOY_ENV = staging
exported:
	@sh -c 'echo "child process sees DEPLOY_ENV=$$DEPLOY_ENV"'

# === Pitfall: trailing comments keep whitespace ===
# Everything up to the # is the value, INCLUDING the spaces before it.
# That's why every comment in this file sits on its own line.
PADDED = value   # oops
pitfall:
	@echo "PADDED -> '$(PADDED)'"

# === Target-specific variables ===
# Variables can be set per target (and inherited by its prerequisites).
debug: CFLAGS = -g -O0
release: CFLAGS = -O2
debug release:
	@echo "$@ build uses CFLAGS='$(CFLAGS)'"

# === EXERCISES ===
# 1. Change GREETING to "hi" AFTER the flavors target and predict LAZY/EAGER.
# 2. Write a variable VERSION that uses $(shell git describe --always 2>/dev/null || echo dev)
#    with := and print it. Why is := better than = for $(shell ...)?
# 3. Add a target that loops over $(LIST) in the shell and prints each item.
# 4. Use `override NAME = forced` and check whether the command line can still change it.
# 5. Print `make -p -f 02_variables.mk | grep '^CC '` - where does CC come from?
