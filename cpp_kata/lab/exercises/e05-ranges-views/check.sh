#!/usr/bin/env bash
source "$LAB/lib/check.sh"

section "Behaviour"
run_tests

section "Rules: views, no raw loops"
for n in $(seq 1 14); do
    forbid  task.cpp "$n" '\b(for|while|do|goto)\b' "$n no raw loop"
    require task.cpp "$n" '\b(rv|views)::'         "$n uses a view"
done

finish
