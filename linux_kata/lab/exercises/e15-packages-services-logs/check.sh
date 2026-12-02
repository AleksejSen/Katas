#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
D=/var/log/kata-shop

n=$(dpkg -l | grep -c '^ii')      # before or after installing figlet
check_cmd q1 "^[[:space:]]*($n|$((n - 1)))[[:space:]]*$"           "1 number of installed packages"
check_output q2 curl                                               "2 owner of /usr/bin/curl"
check_output q3 "$(dpkg-query -W -f='${Version}\n' bash)"          "3 version of bash"
check_output q4 "$(dpkg -L cron | grep '^/usr/sbin/')"             "4 cron's files in /usr/sbin"
[[ $(dpkg-query -W -f='${Status}' figlet 2>/dev/null) == @(install|hold)" ok installed" ]] \
    && pass "5 figlet installed" || fail "5 figlet installed"
pgrep -x cron >/dev/null && pass "6 cron is running" || fail "6 cron is running"

check_output q7  "$(grep -c 'Failed password' /var/log/kata-auth.log)" "7 failed passwords"
check_output q8  203.0.113.5                                       "8 top attacking IP"
check_output q9  "$(zcat -f $D/app.log* | grep -c ERROR)"          "9 ERROR lines in all three logs"
check_output q10 "$(zcat -f $D/app.log.2.gz $D/app.log.1 $D/app.log | grep -m1 ERROR)" "10 oldest ERROR line"

C=/etc/logrotate.d/kata-shop
if [[ -f $C ]]; then
    pass "11 $C exists"
    strip() { sed 's/#.*//' "$C"; }
    grep -q '/var/log/kata-shop/\*\.log' "$C" && pass "11 covers /var/log/kata-shop/*.log" || fail "11 covers /var/log/kata-shop/*.log"
    for w in daily compress missingok notifempty; do
        strip | grep -qw "$w" && pass "11 $w" || fail "11 $w"
    done
    strip | grep -qE '^\s*rotate\s+7\b' && pass "11 rotate 7" || fail "11 rotate 7"
    logrotate -d "$C" &>/dev/null && pass "11 logrotate -d accepts it" || fail "11 logrotate -d accepts it (syntax error?)"
else
    fail "11 $C exists"
fi

check_cmd q12 '^(sudo +)?systemctl +enable +(--now +)?nginx(\.service)?$'                    "12 enable nginx at boot"
check_cmd q13 '^(sudo +)?systemctl +restart +nginx(\.service)?$'                             "13 restart nginx"
check_cmd q14 '^(sudo +)?journalctl +(-u +ssh(\.service)? +(-f|--follow)|(-f|--follow) +-u +ssh(\.service)?|-fu +ssh|--unit[= ]ssh(\.service)? +(-f|--follow))$' "14 follow the ssh unit's logs"
check_cmd q15 '^(sudo +)?systemctl +(--failed|list-units +--failed|--state=failed|list-units +--state=failed)$' "15 list failed units"
apt-mark showhold 2>/dev/null | grep -qx figlet && pass "16 figlet is on hold" || fail "16 figlet is on hold"
since=$(cat "$STATE/started" 2>/dev/null || echo 0)
journalctl -q -t backup -p err --since "@$since" 2>/dev/null | grep -q 'backup FAILED' \
    && pass "17 'backup FAILED' logged with tag backup, priority err" \
    || fail "17 'backup FAILED' logged with tag backup, priority user.err"

finish
