#!/usr/bin/env bash
source "$LAB/lib/check.sh"

section "Behaviour"
run_tests

section "Rules"
forbid task.cpp 1 'std::string[^_]|std::string$' "1 split makes no std::string objects"
forbid task.cpp 2 'std::string[^_]|std::string$' "2 trim makes no std::string objects"

finish
