#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

ok test -d project/data -a -d project/logs -a -d project/scripts -- "1 project/{data,logs,scripts}"
[[ $(cat project/data/test.txt 2>/dev/null) == "Hello, Bash!" && $(cat project/logs/test.txt 2>/dev/null) == "Hello, Bash!" ]] \
    && pass "2 test.txt in data/ and logs/" || fail "2 test.txt in data/ and logs/ (content: Hello, Bash!)"
[[ -d project/scripts && ! -e project/scripts/test.txt ]] && pass "2 original moved out of scripts/" || fail "2 original moved out of scripts/"
[[ $(stat -c %A project/data/test.txt 2>/dev/null) == -rwxr--r--* || $(stat -c %A project/data/test.txt 2>/dev/null) == -rwxrw-r--* ]] \
    && pass "3 data/test.txt executable for owner" || fail "3 data/test.txt executable for owner (u+x only)"
[[ $(stat -c %a project/logs/test.txt 2>/dev/null) == 600 ]] && pass "3 logs/test.txt is 600" || fail "3 logs/test.txt is 600"
ok test -f project/logs/log1.txt -a -f project/logs/log5.txt -- "4 log1.txt ... log5.txt"
check_output q4 $'log2.txt\nlog3.txt\nlog4.txt' "4 glob for log2-log4"
left=$(cd incoming && ls -A | sort | tr '\n' ' ')
[[ $left == "build.tmp.keep data.csv notes.txt report.pdf " ]] && pass "5 .tmp and ~ files removed, rest kept" \
    || fail "5 .tmp and ~ files removed, rest kept (left: $left)"
check_output q6 exists "6 output of the || command"
ok test -f project/README -- "6 project/README created"
[[ -L latest.log && $(readlink -f latest.log) == "$P/project/logs/log5.txt" ]] \
    && pass "7 latest.log -> project/logs/log5.txt" || fail "7 latest.log -> project/logs/log5.txt"
check_script q8.sh $'student\n4\ndone' "8 user, entry count, done"
rm -rf /tmp/kata-e01
check_script q9.sh ok "9 creates a nested directory" /tmp/kata-e01/a/b
ok test -d /tmp/kata-e01/a/b -- "9 the directory exists"
check_script q9.sh ok "9 no error if it already exists" /tmp/kata-e01/a/b
check_script q9.sh failed "9 prints failed when it cannot" /proc/nope
rm -rf /tmp/kata-e01
check_script q10.sh "$P"$'\n'"$P/project/logs" "10 pwd before and after cd"

finish
