#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

cpu=$(cat "$STATE/cpu"); mem=$(cat "$STATE/mem"); backup=$(cat "$STATE/backup")

check_answer 05-cpu-pid.txt "$cpu" "PID of the CPU hog"
check_answer 05-mem-pid.txt "$mem" "PID of the memory hog"
check_answer 05-user.txt "$(cat "$STATE/user")" "user running the hogs"

kill -0 "$cpu" 2>/dev/null && fail "CPU hog is stopped (PID $cpu still running)" || pass "CPU hog is stopped"
kill -0 "$mem" 2>/dev/null && fail "memory hog is stopped" || pass "memory hog is stopped"

if kill -0 "$backup" 2>/dev/null; then
    pass "backup-agent is still running"
    ni=$(ps -o ni= -p "$backup" | tr -d ' ')
    [[ $ni == 19 ]] && pass "backup-agent has nice 19" || fail "backup-agent has nice 19  (current: $ni)"
else
    fail "backup-agent is still running (it was killed; kata start 05 to retry)"
fi

# The backup "completes" once you've passed, so it doesn't keep using CPU
if [[ $FAILED == 0 ]]; then
    kill "$backup" 2>/dev/null && echo "  (backup-agent finished its job and exited)"
fi

finish
