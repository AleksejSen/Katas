#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"
cd "$P" || exit 1

row() { printf '%-8s %5d %10.2f\n' "$@"; }

expected1=$(row north 2 420.75; row west 1 210; row east 2 144.99; row south 1 80; row TOTAL 6 855.74)
check_script report.sh "$expected1" "sales.csv: report" sales.csv
check_status report.sh 3 "sales.csv: exit 3 (it has bad rows)" sales.csv
err=$(ERR=1 run_script report.sh sales.csv | grep '^bad row' | sort | tr '\n' '|')
[[ $err == "bad row sales.csv:7|bad row sales.csv:9|" ]] && pass "bad rows reported with file:line" || fail "bad rows reported with file:line (got: $err)"
out=$(run_script report.sh sales.csv); [[ $out != *"bad row"* ]] && pass "bad-row messages go to stderr" || fail "bad-row messages go to stderr"

expected2=$(row south 2 580; row north 2 420.75; row west 2 220.5; row east 2 144.99; row TOTAL 8 1366.24)
check_script report.sh "$expected2" "two files, one with CRLF line ends" sales.csv week2.csv
err=$(ERR=1 run_script report.sh sales.csv week2.csv | grep '^bad row' | sort | tr '\n' '|')
[[ $err == "bad row sales.csv:7|bad row sales.csv:9|bad row week2.csv:4|" ]] && pass "line numbers per file" || fail "line numbers per file (got: $err)"

check_script report.sh "$(row north 2 420.75; row TOTAL 2 420.75)" "-r north" -r north sales.csv
IN=$'date,region,product,amount\n2024-01-01,x,a,1.5\n2024-01-02,y,b,2\n2024-01-03,x,c,3\n' \
    check_script report.sh "$(row x 2 4.5; row y 1 2; row TOTAL 3 6.5)" "- reads stdin" -
IN=$'2024-01-01,x,a,1.5\n' check_status report.sh 0 "exit 0 without bad rows" -

check_status report.sh 1 "missing file exits 1" sales.csv nope.csv
check_script report.sh "" "missing file: no report" sales.csv nope.csv
ERR=1 check_script report.sh "error: nope.csv not found" "missing file message" nope.csv
check_status report.sh 2 "no files exits 2"
out=$(ERR=1 run_script report.sh); [[ $out == usage:* ]] && pass "usage message" || fail "usage message (starts with usage:)"

finish
