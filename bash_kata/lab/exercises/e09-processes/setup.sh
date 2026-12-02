#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P" || exit 1

mkdir out
printf '%s\n' alpha bravo charlie delta echo foxtrot > items.txt
for i in $(seq 1 10); do starter "q$i.sh" "task $i - see: kata task e9"; done

give_to_student
