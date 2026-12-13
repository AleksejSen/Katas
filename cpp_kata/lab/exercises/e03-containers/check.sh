#!/usr/bin/env bash
source "$LAB/lib/check.sh"

section "Behaviour"
run_tests

section "Rules"
require task.cpp 7  'priority_queue'  "7 k_smallest uses std::priority_queue"
require task.cpp 12 'equal_range'     "12 phones_of uses equal_range"
require task.cpp 13 'std::set<'       "13 unique_by_length uses a std::set"

finish
