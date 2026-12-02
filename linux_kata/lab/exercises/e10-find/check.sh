#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

check_sorted q1  "$(find project -name '*.log')"                 "1 .log files"
check_sorted q2  "$(find project -iname 'readme*')"              "2 readme in any case"
check_sorted q3  "$(find project -type d -name cache)"           "3 cache directories"
check_sorted q4  $'project/data/dump.sql\nproject/data/images.tar\nproject/data/old export.csv' "4 files over 1 MiB"
check_sorted q5  $'project/conf/legacy.conf\nproject/data/old export.csv\nproject/logs/archive/app-2023-12.log\nproject/logs/archive/app-2024-01.log' "5 older than 30 days"
check_sorted q6  $'project/logs/app.log\nproject/logs/worker.log\nproject/src/main.py' "6 modified in the last 2 days"
check_sorted q7  $'project/data/empty.csv\nproject/root_only\nproject/src/cache\nproject/tmp/empty_dir\nproject/tmp/placeholder\nproject/web/static/cache' "7 empty files and dirs"
check_sorted q8  $'project/conf/cache.conf\nproject/scripts/backup.sh' "8 world-writable files"
check_sorted q9  $'project/conf/legacy.conf\nproject/data/dump.sql\nproject/root_only' "9 not owned by student"

[[ -z $(find project -name '*.bak') && -f project/src/main.py && -f project/conf/app.conf ]] \
    && pass "10 .bak files deleted" || fail "10 .bak files deleted (and nothing else)"

check_output q11 "$(find project -name '*.log' -type f -printf '%s\n' | awk '{s += $1} END {print s}')" "11 total size of .log files"

[[ -x project/scripts/deploy.sh && -x project/scripts/backup.sh ]] \
    && pass "12 .sh files executable" || fail "12 .sh files executable"

check_sorted q13 $'project/logs/latest.log.link\nproject/src/missing.link' "13 broken symlinks"
check_sorted q14 $'project/conf/app.conf\nproject/conf/legacy.conf'      "14 .conf files with SECRET"
check_output q15 "$(find project -type f -printf '%s %p\n' | sort -rn | head -n 3)" "15 3 largest files"
check_sorted q16 $'project/Makefile\nproject/README.md'        "16 regular files directly in project/"
check_sorted q17 project/src/main.py                             "17 .py files outside vendor/"
check_sorted q18 project/bin/ping-helper                         "18 setuid files"

finish
