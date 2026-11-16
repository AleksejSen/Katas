#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

check_output q1 "$P/srv/app/releases/v1/assets/img/old" "1 treasure directory"
check_output q2 "$(ls -A "$P/project")"                 "2 all entries in project/"
check_output q3 worker.log                              "3 newest log"
check_output q4 big.dat                                 "4 largest data file"
check_output q5 "$(find /etc -maxdepth 1 -mindepth 1 -type d | wc -l)" "5 directories in /etc"

q6=$(norm 2>/dev/null < "$A/q6"); q6=${q6%/}; q6=${q6#./}
[[ $q6 == ../../shared/config ]] && pass "6 relative path" || fail "6 relative path"

check_output q7 "$(stat -c %i "$P/data/big.dat")"       "7 inode of big.dat"
check_output q8 releases/v3                             "8 symlink target"
check_output q9 "$(find "$P/srv" -type f | wc -l)"      "9 regular files under srv/"

ok test -d "$P/sandbox/a/b/c" -- "10 sandbox/a/b/c exists"
ok test -f "$P/sandbox/a/b/c/here" -- "10 sandbox/a/b/c/here exists"

finish
