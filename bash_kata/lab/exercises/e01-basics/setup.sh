#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P" || exit 1

mkdir incoming
for f in report.pdf a.tmp b.tmp "~draft.doc" "~notes" notes.txt "build.tmp.keep" data.csv; do
    echo x > "incoming/$f"
done

for i in 8 9 10; do starter "q$i.sh" "task $i - see: kata task e1"; done

give_to_student
