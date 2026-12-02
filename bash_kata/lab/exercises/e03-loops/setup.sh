#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P" || exit 1

printf '%s\n' web-01 web-02 "" "db primary" cache-01 "" > servers.txt
mkdir logs
for f in app.log auth.log notes.txt sys.log; do echo "x" > "logs/$f"; done
printf '%s\n' name,count bolts,12 nuts,0 washers,7 screws,0 "wall plugs,0" hinges,3 > inventory.csv

for i in $(seq 1 10); do starter "q$i.sh" "task $i - see: kata task e3"; done

give_to_student
