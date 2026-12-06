#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

check_output q1  "$(head -n 15 app.log)"         "1 first 15 lines"
check_output q2  "$(tail -n 5 app.log)"          "2 last 5 lines"
check_output q3  "$(sed -n '100,110p' app.log)"  "3 lines 100-110"
check_output q4  "$(tail -n +995 app.log)"       "4 line 995 to the end"
check_output q5  "$(wc -l < app.log)"            "5 number of lines (just the number)"
check_output q6  "$(wc -c < app.log)"            "6 number of bytes (just the number)"
check_output q7  637                             "7 line of 'checksum mismatch'"
check_output q8  "$(head -n 3 app.log | tac)"    "8 first 3 lines reversed"
check_output q9  6                               "9 line with the TAB"
check_output q10 3.14.159                        "10 firmware version"
check_cmd    q11 "^[[:space:]]*$(cat logs/*.log | wc -l)([[:space:]]+total)?[[:space:]]*$" "11 total lines in logs/*.log"
check_output q12 X9Z4                            "12 ALERT code from live.log"
# the --- / +++ headers hold timestamps, so compare them by name only
if [[ -f $A/q13 ]] && head -n1 "$A/q13" | grep -q '^--- config.ini.bak' && sed -n 2p "$A/q13" | grep -q '^+++ config.ini' \
    && [[ $(tail -n +3 "$A/q13") == "$(diff -u config.ini.bak config.ini | tail -n +3)" ]]; then
    pass "13 unified diff, old file first"
else
    fail "13 unified diff, old file (config.ini.bak) first"
fi
check_output q14 tools.deb                       "14 the corrupt download"
check_output q15 1501                            "15 first differing byte"
check_output q16 $'bob\nerin'                    "16 users who left"
check_sorted q17 "$(diff -rq site-old site-new)" "17 summary of differing files"

finish
