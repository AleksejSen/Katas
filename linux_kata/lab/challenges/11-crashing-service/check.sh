#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

check_answer 11-port-pid.txt "$(cat "$STATE/old.pid")"                   "PID of the process that held port 8080"
check_answer 11-first-error.txt "orderd: FATAL: cannot read /etc/orderd/orderd.conf: Permission denied" "the first FATAL error in the journal"

sha256sum -c --status "$STATE/unit.sha" && pass "orderd.service file unchanged (fix the system, not the unit)" \
    || fail "orderd.service file unchanged (fix the system, not the unit)"
[[ $(systemctl show -p User --value orderd) == orderd ]] && pass "still runs as user orderd" || fail "still runs as user orderd (no drop-in changing User=)"
pgrep -x orderd-old >/dev/null && fail "the old instance is gone" || pass "the old instance is gone"

C=/etc/orderd/orderd.conf
sudo -u orderd test -r $C && pass "orderd can read its config" || fail "orderd can read its config"
sudo -u legacy test -r $C && fail "the config (it has a password!) is not readable for everyone" \
    || pass "the config is not readable for everyone"
sudo -u orderd test -w /var/lib/orderd && pass "orderd can write /var/lib/orderd" || fail "orderd can write /var/lib/orderd"
[[ $(stat -c %a /var/lib/orderd) != *7 && $(stat -c %a /var/lib/orderd) != *[2367] ]] \
    && pass "/var/lib/orderd is not world-writable" || fail "/var/lib/orderd is not world-writable"

systemctl is-active -q orderd && pass "orderd is active" || fail "orderd is active"
[[ $(systemctl is-enabled orderd 2>/dev/null) == enabled ]] && pass "orderd starts at boot" || fail "orderd starts at boot"
[[ $(curl -s -m 3 127.0.0.1:8080/health) == ok ]] && pass "GET /health answers ok" || fail "GET /health answers ok"

finish
