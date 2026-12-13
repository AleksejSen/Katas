#!/usr/bin/env bash
source "$LAB/lib/check.sh"

section "Behaviour"
run_tests

section "No raw loops"
for n in $(seq 1 18); do
    forbid task.cpp "$n" '\b(for|while|do|goto)\b' "$n no raw loop"
done

finish
