#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

check_answer 06-tcp-ports.txt  "$(cat "$STATE/ports")"  "listening TCP ports"
check_answer 06-local-port.txt "5432"                    "localhost-only port"
check_answer 06-udp-name.txt   "syslog-relay"            "program on UDP 5514"
check_answer 06-pid.txt        "$(cat "$STATE/pid")"    "PID on port 31337"
check_answer 06-user.txt       "$(cat "$STATE/user")"   "user of the backdoor"
check_answer 06-path.txt       "$(cat "$STATE/path")"   "real path of the backdoor"
check_answer 06-secret.txt     "$(cat "$STATE/secret")" "secret word from the web page"

ss -Htln 'sport = :31337' | grep -q . && fail "port 31337 is closed" || pass "port 31337 is closed"
[[ -e $(cat "$STATE/path") ]] && fail "backdoor file deleted" || pass "backdoor file deleted"
ss -Htln 'sport = :8080' | grep -q . && pass "web server on 8080 still running" || fail "web server on 8080 still running (don't kill the good ones)"

finish
