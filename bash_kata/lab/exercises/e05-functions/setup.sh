#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P" || exit 1

for i in $(seq 1 8) 10; do starter "q$i.sh" "task $i - see: kata task e5"; done

give_to_student
