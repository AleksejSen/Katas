# Kata: A Real C/C++ Project Makefile - Brief code, verbose comments
#
# RUN (from this directory):
#   make              # build build/app (debug)
#   make run          # build and run
#   make -j           # parallel build
#   make MODE=release # optimized build into build/release/
#   make clean
#
#   Then experiment with incremental builds:
#   touch src/util.c && make     # only util.o is recompiled, then relinked
#   touch include/util.h && make # both .c files include it -> both recompile
#
# This is the classic Makefile for a compiled project: sources in src/,
# headers in include/, all outputs in a build directory. It shows the pieces
# that make Make actually useful: pattern rules, automatic dependency
# tracking, out-of-source builds, and order-only prerequisites.
#
# Key concepts:
# - Pattern rules: $(BUILD)/%.o: src/%.c
# - Automatic header dependencies with -MMD -MP and -include
# - Order-only prerequisites ( | dir ) for creating output directories
# - Conventional variables: CC, CFLAGS, CPPFLAGS, LDFLAGS, LDLIBS
# - .DELETE_ON_ERROR: no half-written targets after a failed recipe
# - Per-mode build dirs so debug/release objects never mix

MODE    ?= debug
BUILD   := build/$(MODE)
TARGET  := $(BUILD)/app

CC       := gcc
# Preprocessor flags; -MMD -MP write .d dependency files next to each .o
CPPFLAGS := -Iinclude -MMD -MP
CFLAGS   := -std=c17 -Wall -Wextra -Wpedantic
LDFLAGS  :=
LDLIBS   := -lm

ifeq ($(MODE),release)
  CFLAGS += -O2 -DNDEBUG
else
  CFLAGS += -g -O0
endif

SRCS := $(wildcard src/*.c)
OBJS := $(SRCS:src/%.c=$(BUILD)/%.o)
DEPS := $(OBJS:.o=.d)

.PHONY: all run clean
.DELETE_ON_ERROR:

all: $(TARGET)

# === Link step ===
# $^ = all objects, $@ = the executable
$(TARGET): $(OBJS)
	$(CC) $(LDFLAGS) $^ $(LDLIBS) -o $@

# === Compile step: pattern rule ===
# One rule for every .c -> .o. The `| $(BUILD)` part is an ORDER-ONLY
# prerequisite: the directory must exist, but its timestamp (which changes
# whenever a file is added) must not trigger rebuilds.
$(BUILD)/%.o: src/%.c | $(BUILD)
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

$(BUILD):
	mkdir -p $@

run: $(TARGET)
	./$(TARGET)

clean:
	rm -rf build

# === Automatic dependencies ===
# gcc -MMD writes build/<mode>/main.d containing e.g.
#     build/debug/main.o: src/main.c include/util.h
# Including those files teaches Make which headers each object depends on.
# The leading - means "don't fail if they don't exist yet" (first build).
-include $(DEPS)

# === EXERCISES ===
# The task and exercises are in README.md, the concepts in LEARN.md.
