#!/usr/bin/env bash
source "$LAB/lib/check.sh"

# A regex for the special member functions of class $1 (not the default constructor)
special() { echo "~$1|$1[[:space:]]*\\([[:space:]]*(const[[:space:]]+)?$1[[:space:]]*&|operator[[:space:]]*="; }

section "Behaviour"
run_tests

section "Compile-fail tests"
compile_fail copy_token.cpp  "4 a Token cannot be copied"
compile_fail move_token.cpp  "4 a Token cannot be moved"
compile_fail copy_socket.cpp "5 a Socket cannot be copied"

section "Rules"
forbid  task.hpp 1 "$(special Person)"           "1 Person: the rule of zero (no special member functions)"
forbid  task.hpp 2 "$(special Image)"            "2 Image: the rule of zero (no special member functions)"
forbid  task.hpp 2 '\b(new|delete)\b'            "2 Image: no new or delete"
require task.hpp 3 'virtual[[:space:]]*~Shape\([[:space:]]*\)[[:space:]]*=[[:space:]]*default' \
                                                 "3 the virtual destructor is = default"
require task.hpp 3 'Shape[[:space:]]*\([[:space:]]*Shape[[:space:]]*&&[[:space:]]*\)[[:space:]]*=[[:space:]]*default' \
                                                 "3 the move constructor is = default"
require task.hpp 4 '=[[:space:]]*delete'         "4 Token uses = delete"
forbid  task.hpp 5 "$(special Socket)"           "5 Socket: the rule of zero (no special member functions)"
require task.hpp 5 'unique_ptr'                  "5 Socket holds a std::unique_ptr"

section "Questions (answers/q1 .. q4)"
answer q1 no        "6 q1"
answer q2 copy-ctor "6 q2"
answer q3 no        "6 q3"
answer q4 yes       "6 q4"

finish
