#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
D=$P/dmesg.log

check_output q1 "$(journalctl -q -u kata-billing -p err -o cat | wc -l)"                   "1 err-or-worse messages of kata-billing"
check_output q2 $'1007\n1013\n1021'                                                         "2 invoices with a gateway timeout"
check_output q3 3                                                                           "3 exit status of kata-billing"
check_output q4 $'backup run finished with 1 error\nnext backup run scheduled for 02:30'    "4 last two kata-backup messages"
check_output q5 tape-02                                                                     "5 BACKUP_TARGET of the failed backup"

journalctl -q -t e18 -p warning -o cat | grep -qx 'student was here' \
    && pass "6 your warning in the journal" || fail "6 your warning in the journal (tag e18, priority warning)"

conf=$(cat /etc/systemd/journald.conf.d/*.conf 2>/dev/null | sed 's/#.*//')
grep -q '^\[Journal\]' <<< "$conf" && grep -qE '^\s*SystemMaxUse\s*=\s*100M\s*$' <<< "$conf" \
    && pass "7 drop-in with SystemMaxUse=100M" || fail "7 drop-in in /etc/systemd/journald.conf.d/ with [Journal] SystemMaxUse=100M"
started=$(date -d "$(systemctl show -p ActiveEnterTimestamp --value systemd-journald)" +%s 2>/dev/null || echo 0)
newest=$(stat -c %Y /etc/systemd/journald.conf.d/*.conf 2>/dev/null | sort -n | tail -n1)
[[ -n $newest ]] && (( started >= newest )) && pass "7 journald restarted after the change" || fail "7 journald restarted after the change"
check_output q14 $'payment gateway timeout for invoice 1013 (retry)\nretry queue is getting long: 3 invoices' "14 billing messages matching retry"
journalctl -q -t e18job -o cat 2>/dev/null | grep -qx 'job step load done' \
    && pass "15 job output in the journal with tag e18job" || fail "15 job output in the journal with tag e18job"
grep -qE '^\s*Storage\s*=\s*persistent\s*$' <<< "$conf" && pass "16 Storage=persistent in the drop-in" || fail "16 Storage=persistent in the drop-in"
check_cmd q8 'take up'                                                                      "8 journal disk usage"

check_output q9  "$(dmesg -F $D --level=err | wc -l)"                                       "9 err-level kernel messages"
check_output q10 postgres                                                                   "10 process killed by the OOM killer"
check_output q11 sdb                                                                        "11 disk with I/O errors"
check_output q12 2                                                                          "12 times eth0 went down"
check_cmd    q13 '^(sudo +)?(dmesg +(-[Tw]{2}|-T +-w|-w +-T|--ctime +--follow|--follow +--ctime|-T +--follow|--follow +-T|-w +--ctime|--ctime +-w)|journalctl +(-kf|-fk|-k +-f|-f +-k|--dmesg +(-f|--follow)|(-f|--follow) +--dmesg))\s*$' "13 follow kernel messages with readable times"

finish
