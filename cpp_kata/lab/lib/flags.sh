#!/usr/bin/env bash
# Compiler flags for the check (lib/check.sh) and for `kata build`.
# Set LAB and W before you source this file.

CXX=${CXX:-g++}
STD_FLAGS=(-std=c++23 -Wall -Wextra -Werror -Wno-missing-field-initializers -g -I "$W" -I "$LAB/lib")
SAN_FLAGS=(-O1 -fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer)
export ASAN_OPTIONS=detect_stack_use_after_return=1:detect_leaks=1:abort_on_error=0
export UBSAN_OPTIONS=halt_on_error=1:print_stacktrace=1
