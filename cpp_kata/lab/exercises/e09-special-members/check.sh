#!/usr/bin/env bash
source "$LAB/lib/check.sh"

section "Behaviour"
run_tests

section "Rules"
require task.hpp 3 '\bswap[[:space:]]*\('                       "3 copy assignment uses swap (copy-and-swap)"
require task.hpp 3 'Buffer[[:space:]]+[[:alnum:]_]+[[:space:]]*[({]' "3 copy assignment makes a temporary copy first"
forbid  task.hpp 6 '=[[:space:]]*default'                       "6 no = default: write the moves by hand"
require task.hpp 6 'std::move'                                  "6 the moves use std::move"

section "Questions: which function runs? (answers/q1 .. q6)"
answer q1 copy-ctor   "7 q1"
answer q2 copy-assign "7 q2"
answer q3 move-ctor   "7 q3"
answer q4 none        "7 q4"
answer q5 copy-ctor   "7 q5"
answer q6 copy-ctor   "7 q6"

finish
