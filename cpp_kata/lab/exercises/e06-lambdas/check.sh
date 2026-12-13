#!/usr/bin/env bash
source "$LAB/lib/check.sh"

section "Behaviour"
run_tests

section "Rules"
require task.hpp 2  'mutable'                 "2 the counter is a mutable lambda"
require task.hpp 7  '\}\s*\(\s*\)\s*;'        "7 an immediately invoked lambda sets the value"
require task.hpp 9  '=\s*std::move\('         "9 an init capture moves the name"
require task.hpp 10 '\[\s*this\s*\]'          "10 the lambda captures this"
forbid  task.hpp 11 '\[\s*&'                  "11 the lambda does not capture by reference"
require task.hpp 12 'this\s+auto'             "12 a recursive lambda with this auto"
require task.hpp 13 'mutable'                 "13 a mutable lambda keeps the sum"
forbid  task.hpp 13 '\b(for|while|do|goto)\b' "13 no raw loop"
require task.hpp 14 '\[\]\s*<\s*typename'     "14 a lambda with a template parameter list"

finish
