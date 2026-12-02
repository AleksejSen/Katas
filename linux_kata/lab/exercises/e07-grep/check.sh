#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

check_output q1  "$(grep ERROR server.log)"                         "1 ERROR lines"
check_output q2  "$(grep -ci timeout server.log)"                   "2 timeout in any case"
check_output q3  "$(grep -vE 'INFO|DEBUG' server.log)"              "3 neither INFO nor DEBUG"
check_output q4  "$(grep -n panic server.log)"                      "4 panic with line numbers"
check_output q5  "$(grep -w fail server.log)"                       "5 the whole word fail"
check_output q6  "$(grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' server.log | sort -u)" "6 unique IPv4 addresses"
check_output q7  "$(grep -A 3 Traceback server.log)"                "7 Traceback + 3 lines"
check_output q8  "$(grep -F '[cache.*]' server.log)"                "8 literal [cache.*]"
check_output q9  "$(grep -vE '^\s*(#|$)' nginx.conf)"               "9 config without comments/blank lines"
check_output q10 "$(printf '%s\n' anna.berg@shop.example.com invoices@example.org lars_92@mail.example.net ops@example.com security+reports@example.com | sort)" "10 e-mail addresses"
check_output q11 "$(grep -rl TODO src | sort)"                      "11 files with TODO"
check_sorted q12 "$(grep -rni --include='*.py' password src)"       "12 password in .py files"
check_output q13 "$(grep -cE '" 5[0-9]{2} ' access.log)"            "13 number of 5xx responses"
check_output q14 "$(su student -c 'grep -rl cloud-vm-01 /etc 2>/dev/null' | sort)" "14 files in /etc with cloud-vm-01"
check_output q15 "$(grep -Ff blocklist.txt server.log)"            "15 lines with a blocklisted IP"
check_output q16 "$(grep -rL TODO src | sort)"                      "16 files without TODO"
check_output q17 "$(grep -C 1 panic server.log)"                    "17 panic with one line of context"
check_output q18 "$(grep -m 2 WARN server.log)"                     "18 first 2 WARN lines"

finish
