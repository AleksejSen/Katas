# Kata: Make Basics - Brief code, verbose comments
#
# RUN:
#   make -f 01_basics.mk            # runs the default goal (first target)
#   make -f 01_basics.mk hello      # run one target
#   make -f 01_basics.mk -n all     # dry run: print commands without running them
#
# Make builds TARGETS from PREREQUISITES using RECIPES. It compares file
# timestamps: a target is rebuilt only if it doesn't exist or is older than
# one of its prerequisites. That's the whole idea - everything else is
# convenience on top.
#
#   target: prerequisite1 prerequisite2
#   <TAB>recipe line 1
#   <TAB>recipe line 2
#
# Key concepts:
# - Rules: target, prerequisites, recipe (recipe lines MUST start with a TAB)
# - Default goal: the first target in the file (unless .DEFAULT_GOAL is set)
# - .PHONY: targets that are not files (all, clean, test...)
# - Each recipe line runs in its OWN shell (cd in one line doesn't affect the next)
# - @ hides the command echo, - ignores errors
# - Timestamps drive rebuilds: touch a prerequisite to force a rebuild

# === Default goal ===
# `all` is first, so plain `make -f 01_basics.mk` builds it.
all: hello greeting.txt shout.txt

# === Phony target ===
# Without .PHONY, a file named "hello" in this directory would make Make
# think the target is up to date and skip it.
.PHONY: all hello clean shells errors

hello:
	echo "Make echoes each command before running it"
	@echo "The @ prefix hides the echo - only the output is shown"

# === File targets ===
# greeting.txt has no prerequisites: built once, then "up to date" forever.
greeting.txt:
	@echo "building $@"
	echo "hello from make" > greeting.txt

# shout.txt depends on greeting.txt: rebuilt whenever greeting.txt is newer.
# Try: make -f 01_basics.mk shout.txt   (twice - second time does nothing)
#      touch greeting.txt; make -f 01_basics.mk shout.txt   (rebuilds)
shout.txt: greeting.txt
	@echo "building shout.txt because greeting.txt changed (or shout.txt is missing)"
	tr a-z A-Z < greeting.txt > shout.txt

# === One shell per line ===
shells:
	cd /tmp && pwd
	pwd    # Back in the original directory! Each line is a new shell.
	cd /tmp && \
	  pwd  # Backslash joins lines into ONE shell command

# === Error handling ===
# Make stops at the first failing command. A leading - ignores the failure.
errors:
	-false
	@echo "still running after an ignored error"

clean:
	rm -f greeting.txt shout.txt

# === EXERCISES ===
# 1. Add a target `count.txt` that depends on shout.txt and writes the number
#    of characters in it (wc -c). Verify it only rebuilds when needed.
# 2. Make `all` also build count.txt.
# 3. Create a file named `clean` (touch clean) and remove clean from .PHONY.
#    What happens with `make -f 01_basics.mk clean`? Why? Undo it.
# 4. Run `make -f 01_basics.mk -n all` after `clean`. What is printed vs run?
# 5. Set `.DEFAULT_GOAL := hello` at the top and check what plain make does.
