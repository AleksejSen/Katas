#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

check_script q1.sh $'Hello, File!\nThis is appended.' "1 written and appended"
check_script q1.sh $'Hello, File!\nThis is appended.' "1 same result on a second run"
check_script q2.sh "$(nl -w1 -s': ' servers.txt)"     "2 numbered lines"
check_uses   q2.sh 'while.*read'                      "2 uses while read"
check_script q3.sh "out: 1 lines, err: 1 lines"       "3 counts"
[[ $(cat out/q3.out 2>/dev/null) == servers.txt ]] && pass "3 stdout in out/q3.out" || fail "3 stdout in out/q3.out"
grep -q nonexistent out/q3.err 2>/dev/null && pass "3 stderr in out/q3.err" || fail "3 stderr in out/q3.err"
rm -f out/app.conf
check_script q4.sh "" "4 prints nothing"
[[ $(cat out/app.conf 2>/dev/null) == $'# generated for student on bash-lab\nuser=student\npath=$HOME/app' ]] \
    && pass "4 out/app.conf is exactly right" || fail "4 out/app.conf is exactly right"
check_uses   q4.sh '<<'                               "4 uses a here-document"
check_script q5.sh 4 "5 four words" "Hello World Bash Scripting"
check_script q5.sh 1 "5 one word" "word"
check_uses   q5.sh '<<<'                              "5 uses a here-string"
check_script q6.sh $'web-01\nweb-02'                  "6 first two lines via FD 3"
check_uses   q6.sh 'exec +3<'                         "6 opens FD 3 with exec"
check_uses   q6.sh 'exec +3<&-|exec +3>&-'            "6 closes FD 3"
check_script q7.sh $'jq\nripgrep\ntmux'               "7 new packages"
check_uses   q7.sh 'comm.*<\('                        "7 uses comm with process substitution"
rm -f out/q8.log
check_script q8.sh "" "8 stdout is empty"
rm -f out/q8.log; out=$(ERR=1 run_script q8.sh)
[[ $(norm <<< "$out") == "[ERROR] disk full" ]] && pass "8 only the error on stderr" || fail "8 only the error on stderr"
[[ $(cat out/q8.log 2>/dev/null) == $'[INFO] starting\n[ERROR] disk full\n[INFO] done' ]] \
    && pass "8 out/q8.log has three lines" || fail "8 out/q8.log has three lines (one run)"
rm -f out/q9.log
out=$(ERR=1 run_script q9.sh)
[[ -z $out ]] && pass "9 nothing on the terminal" || fail "9 nothing on the terminal"
[[ $(cat out/q9.log 2>/dev/null) == $'one\ntwo\nthree' ]] && pass "9 all output in out/q9.log" || fail "9 all output in out/q9.log"
IN=$'hi there\nbye\n' check_script q10.sh $'HI THERE\nBYE' "10 from stdin"
check_script q10.sh "$(tr a-z A-Z < servers.txt)"   "10 from a file" servers.txt

finish
