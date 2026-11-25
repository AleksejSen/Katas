# Kata: Advanced Variables, Recipes & Generated Rules - Brief code, verbose comments
#
# RUN (from this directory):
#   make                      # all the demos that succeed
#   make canned               # define/endef: multi-line variables, canned recipes
#   make oneshell             # .ONESHELL in a separate Makefile (oneshell.mk)
#   make sub FROM_CLI=hi      # export/unexport and recursive make
#   make override WHO=cli     # override vs command-line variables
#   make inspect              # origin, flavor, value, ifdef vs "empty"
#   make tricks               # commas, spaces and other text tricks
#   make programs             # $(eval) generates one rule per program
#   make errors               # fails on purpose: try -k, -i, .DELETE_ON_ERROR
#   make clean
#
# 02 and 03 covered the everyday variable and function features. This kata
# is about the parts you need when a Makefile grows: multi-line variables,
# passing variables to sub-makes, overriding the command line, finding out
# where a value came from, and writing rules that write rules.
#
# Key concepts:
# - define ... endef: multi-line variables and canned recipes
# - .ONESHELL, SHELL, .SHELLFLAGS
# - export / unexport / .EXPORT_ALL_VARIABLES, MAKELEVEL, MAKEFLAGS
# - override: a makefile value that beats the command line
# - $(origin), $(flavor), $(value); ifdef does not expand
# - The comma and space tricks for function arguments
# - $(eval $(call template,...)): generated rules, and why $$ doubles
# - -k (keep going), -i (ignore errors), - prefix, .DELETE_ON_ERROR

.PHONY: all canned oneshell sub override inspect tricks programs print-template errors clean
.DELETE_ON_ERROR:

all: canned oneshell sub override inspect tricks programs

# === define ... endef ===
# A multi-line variable. Used in a recipe, each line becomes its own recipe
# line - so it runs in its own shell, like any other recipe line.
define BANNER
@echo "  +-----------------------+"
@echo "  |  $(1)"
@echo "  +-----------------------+"
endef

# A "canned recipe": the same steps reused by several targets.
define SAVE_REPORT
@echo "  writing $@"
@date +%F > $@
@echo "target=$@ prereqs=$^" >> $@
endef

canned: report.txt
	$(call BANNER,define/endef)
	@cat report.txt

report.txt: Makefile
	$(SAVE_REPORT)

# === .ONESHELL ===
# -f picks another makefile. --no-print-directory hides "Entering directory".
oneshell:
	@$(MAKE) --no-print-directory -f oneshell.mk

# === export and recursive make ===
# Make variables are NOT environment variables. A sub-make (or any program
# a recipe starts) only sees the ones you export. Variables given on the
# command line (make FROM_CLI=hi) are passed to sub-makes automatically,
# through MAKEFLAGS. Environment variables Make started with are exported too.
# .EXPORT_ALL_VARIABLES: (as a target) would export every variable.
export EXPORTED := I was exported
NOT_EXPORTED    := I stay in this make
sub:
	@echo "  [top] MAKELEVEL      = $(MAKELEVEL)"
	@$(MAKE) --no-print-directory -C sub

# === override ===
# Normally `make WHO=cli` beats any assignment in the Makefile.
# `override` turns that around. Typical use: always add a flag, even when
# the user passes their own CFLAGS on the command line.
WHO = makefile
override CFLAGS += -Wall
override:
	@echo "  WHO    = $(WHO)    (origin: $(origin WHO))"
	@echo "  CFLAGS = $(CFLAGS)   (try: make override CFLAGS=-O2)"

# === Inspecting variables ===
# origin: undefined, default, environment, file, command line, override, automatic
# flavor: undefined, recursive (=), simple (:=)
# value:  the unexpanded text of a recursive variable
EMPTY :=
BLANK := $(EMPTY) $(EMPTY)
LATER  = $(SOMETHING) later
inspect:
	@echo "  origin CC=$(origin CC), HOME=$(origin HOME), LATER=$(origin LATER), NOPE=$(origin NOPE)"
	@echo "  flavor LATER=$(flavor LATER), EMPTY=$(flavor EMPTY), NOPE=$(flavor NOPE)"
	@echo '  value  LATER=$(value LATER)'
ifdef EMPTY
	@echo "  ifdef EMPTY: true"
else
	@echo "  ifdef EMPTY: false - an empty variable counts as undefined"
endif
ifdef BLANK
	@echo "  ifdef BLANK: true  - one space is a value"
endif
ifeq ($(strip $(BLANK)),)
	@echo "  but \$$(strip \$$(BLANK)) is empty - use strip to test for 'empty'"
endif
ifneq (,$(findstring n,$(firstword -$(MAKEFLAGS))))
	@echo "  (this is a dry run: -n is in MAKEFLAGS)"
endif

# === Commas and spaces ===
# Function arguments are split at commas, and a space after a comma is
# part of the argument. To use a literal comma or space, put it in a variable.
comma := ,
space := $(EMPTY) $(EMPTY)
LIST  := a b c
tricks:
	@echo "  join with commas : $(subst $(space),$(comma),$(LIST))"
	@echo "  spaces matter    : '$(subst $(space), $(comma) ,$(LIST))'"
	@echo "  first/last word  : $(firstword $(LIST)) / $(lastword $(LIST))"
	@echo "  \$$(0) in call    : $(call whoami,x)"
whoami = I am $(0), called with $(1)

# === Generated rules: $(eval $(call ...)) ===
# PROGRAM_template is called once per program. $(call) fills in $(1), then
# $(eval) parses the result as if it were written in the Makefile.
# The text is expanded TWICE (once by call, once by eval), so anything
# that should survive until the recipe runs needs $$ (like $$@ below).
PROGRAMS := alpha beta gamma
alpha_MSG := first
beta_MSG  := second
gamma_MSG := third

define PROGRAM_template
bin/$(1): | bin
	@echo "  generating $$@"
	@printf '#!/bin/sh\necho "$(1) says $($(1)_MSG)"\n' > $$@
	@chmod +x $$@
endef

$(foreach p,$(PROGRAMS),$(eval $(call PROGRAM_template,$(p))))

# Print the generated text instead of evaluating it:
#   make print-template
# $(info) prints at the moment the recipe is expanded, before it runs.
print-template:
	$(info $(call PROGRAM_template,alpha))
	@:

programs: $(PROGRAMS:%=bin/%)
	@for p in $^; do $$p; done

bin:
	mkdir -p $@

# === Errors: -, -k, -i and .DELETE_ON_ERROR ===
# one and two both fail. Compare:
#   make errors       stops at the first failure
#   make -k errors    keeps going: builds what it can, then reports
#   make -i errors    ignores ALL errors, like a - before every line
# .DELETE_ON_ERROR (top of this file) removes a target whose recipe failed,
# so a half-written file never looks "up to date" next time. Check with ls.
errors: one two
	@echo "  errors: all prerequisites done"
one:
	-false
	touch one
	false
two:
	touch two
	false

clean:
	rm -rf bin report.txt one two
