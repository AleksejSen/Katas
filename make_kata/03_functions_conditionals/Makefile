# Kata: Make Functions & Conditionals - Brief code, verbose comments
#
# RUN:
#   make
#   make MODE=release
#   make check-tools
#
# Make has built-in text functions: $(function arg1,arg2,...). They operate
# on whitespace-separated words, and run when the Makefile is parsed (for :=)
# or when a recipe is expanded. Conditionals (ifeq/ifdef) are evaluated at
# PARSE time, not while recipes run.
#
# Key concepts:
# - File functions: wildcard, notdir, dir, basename, suffix, addprefix, addsuffix
# - Text functions: patsubst (and the $(VAR:.c=.o) shorthand), subst, filter,
#   filter-out, sort, words, word, strip, findstring
# - Control: foreach, if, or, and, call (user-defined functions)
# - shell: capture command output
# - Diagnostics: info, warning, error
# - Conditionals: ifeq/ifneq/ifdef/ifndef ... else ... endif
# - Special variables: MAKECMDGOALS, CURDIR, MAKEFILE_LIST

.PHONY: all files text control check-tools

SRCS := src/main.c src/util.c lib/net.cpp README.md
MODE ?= debug

all: files text control

# === File-name functions ===
files:
	@echo "wildcard ../0*   : $(notdir $(wildcard ../0*))"
	@echo "notdir         : $(notdir $(SRCS))"
	@echo "dir            : $(dir $(SRCS))"
	@echo "basename       : $(basename $(SRCS))"
	@echo "suffix         : $(suffix $(SRCS))"
	@echo "addprefix      : $(addprefix build/,$(notdir $(SRCS)))"
	@echo "addsuffix      : $(addsuffix .bak,README LICENSE)"
	@echo "CURDIR         : $(CURDIR)"

# === Text functions ===
# Keep matching words
C_SRCS := $(filter %.c,$(SRCS))
# Substitution reference (shorthand patsubst)
OBJS   := $(C_SRCS:src/%.c=build/%.o)
text:
	@echo "filter %.c     : $(C_SRCS)"
	@echo "filter-out     : $(filter-out %.md,$(SRCS))"
	@echo "patsubst       : $(patsubst %.c,%.o,$(C_SRCS))"
	@echo "shorthand      : $(OBJS)"
	@echo "subst          : $(subst src,source,$(C_SRCS))"
	@echo "sort (dedups)  : $(sort c b a b)"
	@echo "words / word 2 : $(words $(SRCS)) / $(word 2,$(SRCS))"
	@echo "findstring     : '$(findstring util,$(SRCS))'"
	@echo "strip          : '$(strip   lots   of   space  )'"

# === Control functions ===
# call: user-defined function. $(1), $(2) are the arguments.
greet = Hello, $(1)! You are $(2).
# if: non-empty string is true
pick = $(if $(1),$(1),<empty>)

control:
	@echo "foreach        : $(foreach f,$(C_SRCS),[$(notdir $(f))])"
	@echo "call           : $(call greet,Alex,learning make)"
	@echo "if             : $(call pick,value) / $(call pick,)"
	@echo "shell          : $(shell date +%Y-%m-%d)"
	@echo "MODE=$(MODE) -> CFLAGS=$(CFLAGS)"
	@echo "MAKECMDGOALS   : '$(MAKECMDGOALS)'"

# === Conditionals (parse time) ===
ifeq ($(MODE),release)
  CFLAGS := -O2 -DNDEBUG
else ifeq ($(MODE),debug)
  CFLAGS := -g -O0
else
  $(error Unknown MODE '$(MODE)', use debug or release)
endif

ifdef VERBOSE
  Q :=
else
  # The common "quiet unless VERBOSE=1" idiom
  Q := @
endif

# info/warning print at parse time - useful for debugging Makefiles
$(info [parse time] MODE=$(MODE), loaded from $(lastword $(MAKEFILE_LIST)))

# === Checking for required tools ===
REQUIRED := gcc python3 docker
check-tools:
	$(Q)$(foreach tool,$(REQUIRED),\
	  printf '%-8s %s\n' $(tool) "$$(command -v $(tool) || echo MISSING)";)

# === EXERCISES ===
# The task and exercises are in README.md, the concepts in LEARN.md.
