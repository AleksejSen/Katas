#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"

fresh_dirs
cd "$P" || exit 1

mkdir -p logs/archive
seq 1 500 | sed 's/^/app line /' > logs/app.log
seq 1 50 | sed 's/^/db line /' > logs/db.log
: > logs/empty.log
echo "older app" > "logs/old app.log"
echo "not a log" > logs/notes.txt
echo "nested" > logs/archive/nested.log
chmod 640 logs/db.log
starter rotate.sh "rotate.sh [-k KEEP] DIR - see: kata task 1"

give_to_student
