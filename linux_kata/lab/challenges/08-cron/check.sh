#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

# Cron lines without comments/blank lines, whitespace squeezed
clean() { grep -vE '^\s*(#|$)' | tr -s ' \t' ' '; }

pgrep -x cron >/dev/null && pass "cron daemon is running" || fail "cron daemon is running"
[[ $(systemctl is-enabled cron 2>/dev/null) == enabled ]] && pass "cron starts at boot" || fail "cron starts at boot (enabled)"

st=$(crontab -l -u student 2>/dev/null | clean)
grep -qE '^30 2 \* \* \* /opt/scripts/backup\.sh' <<<"$st" \
    && pass "student: backup.sh daily at 02:30" || fail "student: backup.sh daily at 02:30"
grep -qE '^0 8 \* \* (1-5|mon-fri|MON-FRI|1,2,3,4,5) /opt/scripts/report\.sh' <<<"$st" \
    && pass "student: report.sh weekdays at 08:00" || fail "student: report.sh weekdays at 08:00"

f=/etc/cron.d/healthcheck
if [[ -f $f ]]; then
    hc=$(clean < "$f")
    grep -qE '^\*/5 \* \* \* \* root /opt/scripts/healthcheck\.sh' <<<"$hc" \
        && pass "healthcheck: every 5 min as root" || fail "healthcheck: every 5 min as root  (did you include the user field?)"
    grep -qE 'healthcheck\.sh +>> */var/log/healthcheck\.log +2>&1' <<<"$hc" \
        && pass "healthcheck: output + errors appended to the log" || fail "healthcheck: output + errors appended to the log  (>> file 2>&1)"
    [[ $(stat -c %U "$f") == root ]] && pass "healthcheck file owned by root" || fail "healthcheck file owned by root"
else
    fail "/etc/cron.d/healthcheck exists"
fi

ac=$(crontab -l -u appsvc 2>/dev/null | clean)
grep -q '198.51.100.66' <<<"$ac" && fail "malicious appsvc job removed" || pass "malicious appsvc job removed"
grep -q 'cleanup.sh' <<<"$ac" && pass "appsvc cleanup job kept" || fail "appsvc cleanup job kept"

[[ -e /etc/cron.d/.syslog-update ]] && fail "hidden system cron file removed" || pass "hidden system cron file removed"
[[ -e /etc/cron.d/logrotate-app ]] && pass "legitimate system cron file kept" || fail "legitimate system cron file kept"
check_answer 08-cron-file.txt /etc/cron.d/.syslog-update "path of the hidden cron file"
check_answer 08-attacker-ip.txt 198.51.100.66 "attacker IP"

finish
