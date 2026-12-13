#!/usr/bin/env bash
source "$LAB/lib/check.sh"

section "Behaviour"
run_tests

section "Compile-fail tests"
compile_fail celsius_implicit.cpp "1 a double does not convert to a Celsius"
compile_fail range_implicit.cpp   "3 a double does not convert to a Range"

section "Rules"
require task.hpp 3 ':[[:space:]]*Range[[:space:]]*[({]' "3 Range(hi) delegates to Range(lo, hi)"
require task.hpp 6 '\bmutable\b'                        "6 the cache members are mutable"
require task.hpp 7 '=[[:space:]]*default'               "7 the default constructor is = default"

finish
