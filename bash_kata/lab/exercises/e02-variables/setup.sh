#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P" || exit 1

mkdir etc
touch etc/{app,db,cache,web}.conf etc/notes.txt etc/old.conf.bak
for i in $(seq 1 10); do starter "q$i.sh" "task $i - see: kata task e2"; done
rm -rf /tmp/kata-e02

give_to_student
