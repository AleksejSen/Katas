#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P" || exit 1

printf '%s\t%s\n' web-01 "front web server" web-02 "front web server" db-01 "main  database" cache-01 "redis cache" > hosts.txt
printf '%s\n' service,owner nginx,alice postgres,bob redis,carol "log shipper,dave" > owners.csv
for i in $(seq 1 10); do starter "q$i.sh" "task $i - see: kata task e6"; done

give_to_student
