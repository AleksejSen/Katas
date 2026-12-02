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

# dirs -v prints ~ for $HOME; accept full paths too
if [[ -f $A/q11 ]] && [[ $(sed 's|/home/student|~|g' "$A/q11" | squeeze) == "$(printf '0 ~/practice/e01/srv/app/shared/logs\n1 ~/practice/e01/srv/app/shared/config\n2 ~/practice/e01/data')" ]]; then
    pass "11 directory stack"
else
    fail "11 directory stack (dirs -v after two pushd)"
fi
check_output q12 "$P/srv/app/releases/v3/bin/start"  "12 path without symlinks"

finish
