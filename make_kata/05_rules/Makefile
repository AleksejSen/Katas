# Kata: Rules in Depth - Brief code, verbose comments
#
# RUN (from this directory):
#   make                # builds everything below
#   make implicit       # a C program built with NO recipe in this file
#   make site           # static pattern rule: pages/*.md -> out/*.html
#   make chain          # pattern rule chain + intermediate files
#   make grouped        # one recipe that makes two files (&:)
#   make multi          # several targets in one rule
#   make log            # double-colon rules
#   make stars          # the * wildcard pitfalls
#   make clean
#
# 01 used explicit rules: one target, one recipe. Real Makefiles write ONE
# rule for MANY files. This kata shows every kind of rule GNU Make knows,
# from the built-in implicit rules to grouped targets.
#
# Key concepts:
# - Implicit (built-in) rules: %.o from %.c, a program from %.o, ...
# - Pattern rules (%.x: %.y) are your own implicit rules
# - Static pattern rules: targets: target-pattern: prereq-pattern
# - % is the STEM: matched in the target, substituted in the prereqs
# - Chains of pattern rules and intermediate files (.SECONDARY, .PRECIOUS)
# - Multiple targets (a b: ...) vs grouped targets (a b &: ...)
# - Double-colon rules (::) - independent rules for the same target
# - vpath: where to look for prerequisites
# - * vs $(wildcard ...): the shell-glob pitfalls
# - Pattern-specific variables

.PHONY: all implicit site chain grouped multi log stars clean

all: implicit site chain grouped multi log

# === Implicit rules ===
# There is no recipe here. Make knows a built-in rule "%: %.c" (compile and
# link in one step) and fills in $(CC) $(CFLAGS) $(CPPFLAGS) $(LDFLAGS).
# See them all:  make -p -f /dev/null | less   (search for "%.o: %.c")
# Turn them off: make -r   (then nothing builds hello, and ./hello fails)
CFLAGS := -Wall -O2
implicit: hello
	./hello

# Only the dependency, no recipe. The implicit rule supplies the recipe.
hello: hello.c

# === Static pattern rule ===
#   targets ...: target-pattern: prereq-patterns ...
# Unlike a plain pattern rule it applies ONLY to the listed targets, so it
# can never surprise you by matching some unrelated file.
# For out/intro.html the target pattern out/%.html gives the stem "intro",
# so the prerequisite becomes intro.md, found in pages/ via vpath (below).
PAGES := $(notdir $(wildcard pages/*.md))
HTML  := $(PAGES:%.md=out/%.html)

vpath %.md pages

# Pattern-specific variable: every target that matches out/%.html sees it.
out/%.html: SITE := Make Kata

site: $(HTML) out/index.html

$(HTML): out/%.html: %.md | out
	@echo "  page  $< -> $@ (stem: $*)"
	@{ echo "<title>$(SITE): $*</title>"; sed 's/^# \(.*\)/<h1>\1<\/h1>/' $<; } > $@

# index.html depends on all pages: rebuilt when any page changes.
out/index.html: $(HTML) | out
	@echo "  index $@ from $(words $^) pages"
	@for p in $(notdir $^); do echo "<a href=\"$$p\">$$p</a>"; done > $@

out:
	mkdir -p $@

# === Pattern rule chain and intermediate files ===
# words.count needs words.upper, which needs words.txt. Nobody mentions
# words.upper explicitly, so Make treats it as INTERMEDIATE: it builds it,
# uses it, and DELETES it at the end ("rm words.upper" in the output).
# Uncomment .SECONDARY (or .PRECIOUS) to keep intermediates.
#.SECONDARY:
chain: words.count
	@cat $<

words.txt:
	@echo "one two three" > $@

%.upper: %.txt
	tr a-z A-Z < $< > $@

%.count: %.upper
	wc -w < $< | sed 's/^/words: /' > $@

# === Grouped targets (&:, GNU Make 4.3+) ===
# A code generator writes parser.c AND parser.h in one run. With &: Make
# knows that one execution of the recipe makes both files. With a plain
# colon it would think each target needs its own run (see multi below),
# and -j could run the generator twice at the same time.
grouped: parser.c parser.h
	@head -n1 parser.c parser.h

parser.c parser.h &:
	@echo "  generator runs ONCE for: $@ (the whole group is: parser.c parser.h)"
	@echo "/* generated */ int parse(void);" > parser.h
	@echo "/* generated */ int parse(void) { return 0; }" > parser.c

# === Multiple targets (plain colon) ===
# Exactly the same as writing the rule twice, once per target. $@ tells
# them apart. Use it for similar but independent targets.
multi: alpha beta
alpha beta:
	@echo "  independent rule run for $@"

# === Double-colon rules ===
# Each :: rule is independent: both recipes run, in order. With a single
# colon Make would warn "overriding recipe for target" and keep only the
# last one. Rare in practice, but you'll see it in generated Makefiles.
log::
	@echo "  first log rule"
log::
	@echo "  second log rule"

# === The * wildcard pitfalls ===
# * in a TARGET or PREREQUISITE is expanded by Make as a glob.
# * in a VARIABLE is not: the variable holds the literal text "*.nothing".
# And when * matches nothing, it stays literally "*.nothing".
# $(wildcard ...) always expands, and gives an empty list when nothing matches.
WRONG := *.nothing
RIGHT := $(wildcard *.nothing)
stars:
	@echo "WRONG  = '$(WRONG)'   (the literal text, not a list of files)"
	@echo "RIGHT  = '$(RIGHT)'   (empty: no file matches)"
	@echo "glob   = '$(wildcard *.c)'"

clean:
	rm -rf out hello hello.o words.txt *.upper *.count parser.c parser.h

# === EXERCISES ===
# The task and exercises are in README.md, the concepts in LEARN.md.
