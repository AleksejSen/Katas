#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

pid=$(cat "$STATE/pid")
check_answer 07-pid.txt "$pid" "PID holding the deleted file"
check_answer 07-file.txt "$(cat "$STATE/file")" "path of the deleted file"

if kill -0 "$pid" 2>/dev/null; then
    pass "log-shipper is still running"
    fd=$(find /proc/"$pid"/fd -lname '*debug.log (deleted)' 2>/dev/null | head -1)
    if [[ -n $fd ]]; then
        bytes=$(stat -L -c %s "$fd")
        [[ $bytes == 0 ]] && pass "deleted file truncated to 0 bytes" \
            || fail "deleted file truncated to 0 bytes  (still $((bytes/1024/1024)) MB)"
    else
        fail "deleted debug.log is still held open by the process  (fd not found)"
    fi
else
    fail "log-shipper is still running  (you stopped it; kata start 07 to retry)"
fi

check_answer 07-sessions.txt "$(cat "$STATE/sessions")" "number of session files"
old=$(find /var/cache/app/sessions -type f -mtime +2 | wc -l)
[[ $old == 0 ]] && pass "old session files deleted" || fail "old session files deleted  ($old left)"
missing=0; while read -r f; do [[ -e $f ]] || missing=$((missing+1)); done < "$STATE/recent"
[[ $missing == 0 ]] && pass "recent session files kept" || fail "recent session files kept  ($missing deleted)"

finish
