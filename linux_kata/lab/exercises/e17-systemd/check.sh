#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
prop() { systemctl show -p "$1" --value "$2" 2>/dev/null; }

# 1-3: the new service
U=/etc/systemd/system/kata-quotes.service
ok test -f $U                                                      -- "1 $U exists"
ok systemctl is-active -q kata-quotes                               -- "1 kata-quotes is active"
[[ $(systemctl is-enabled kata-quotes 2>/dev/null) == enabled ]] && pass "1 kata-quotes is enabled" || fail "1 kata-quotes is enabled"
pid=$(prop MainPID kata-quotes)
[[ $pid != 0 && $(ps -o user= -p "$pid" 2>/dev/null) == quotes ]] && pass "1 runs as user quotes" || fail "1 runs as user quotes"
[[ $(prop Restart kata-quotes) == on-failure ]] && pass "1 Restart=on-failure" || fail "1 Restart=on-failure"
check_cmd q2 'Talk is cheap'                                        "2 response of the service"

[[ -n $(prop DropInPaths kata-quotes) ]] && pass "3 a drop-in file exists" || fail "3 a drop-in file exists (systemctl edit)"
grep -q 8092 $U 2>/dev/null && fail "3 the main unit file is unchanged (use a drop-in)" || pass "3 the main unit file is unchanged"
[[ $(prop Environment kata-quotes) == *PORT=8092* ]] && pass "3 Environment PORT=8092" || fail "3 Environment PORT=8092"
curl -s 127.0.0.1:8092 | grep -q 'port 8092' && pass "3 the service answers on 8092" || fail "3 the service answers on 8092 (restarted?)"
check_output q4 "$pid"                                              "4 MainPID of kata-quotes"

# 5: the broken report job
[[ $(prop Result kata-report) == success ]] && pass "5 kata-report ran successfully" || fail "5 kata-report ran successfully"
inv=$(awk '/^invocation/ {print $2}' /var/lib/kata-report/report.txt 2>/dev/null)
[[ -n $inv && -n $(journalctl -q _SYSTEMD_INVOCATION_ID="$inv" 2>/dev/null) ]] \
    && pass "5 report written by systemd (not by hand)" || fail "5 report written by systemd (systemctl start kata-report)"
check_output q5 203/EXEC                                             "5 the exit status from the journal"

# 6-7: the legacy agent
check_cmd q6 'legacy-agent --interval 30'                           "6 ExecStart of kata-legacy"
[[ $(systemctl is-enabled kata-legacy 2>/dev/null) == masked ]] && pass "7 kata-legacy is masked" || fail "7 kata-legacy is masked"
systemctl is-active -q kata-legacy && fail "7 kata-legacy is stopped" || pass "7 kata-legacy is stopped"
pgrep -f legacy-agent >/dev/null && fail "7 no legacy-agent process left" || pass "7 no legacy-agent process left"

# 8-9: the timer
T=/etc/systemd/system/kata-cleanup.timer
ok test -f $T -a -f /etc/systemd/system/kata-cleanup.service       -- "8 kata-cleanup.timer and .service exist"
cal=$(sed -n 's/^[[:space:]]*OnCalendar[[:space:]]*=[[:space:]]*//p' $T 2>/dev/null | head -n1)
[[ -n $cal && $(systemd-analyze calendar "$cal" 2>/dev/null | awk '/Normalized form/ {print $3, $4}') == '*-*-* *:00/15:00' ]] \
    && pass "8 OnCalendar = every 15 minutes" || fail "8 OnCalendar = every 15 minutes"
[[ $(prop Persistent kata-cleanup.timer) == yes ]] && pass "8 Persistent=true" || fail "8 Persistent=true"
ok systemctl is-active -q kata-cleanup.timer                        -- "8 timer is active"
[[ $(systemctl is-enabled kata-cleanup.timer 2>/dev/null) == enabled ]] && pass "8 timer is enabled" || fail "8 timer is enabled"
ok test -f /var/lib/kata-cleanup/last-run                           -- "9 cleanup ran once (/var/lib/kata-cleanup/last-run)"

[[ $(prop NoNewPrivileges kata-quotes) == yes ]] && pass "12 NoNewPrivileges=yes" || fail "12 NoNewPrivileges=yes"
[[ $(prop PrivateTmp kata-quotes) == yes ]] && pass "12 PrivateTmp=yes" || fail "12 PrivateTmp=yes"
[[ $(prop RestartUSec kata-quotes) == 5s ]] && pass "12 RestartSec=5" || fail "12 RestartSec=5"
grep -qE 'NoNewPrivileges|PrivateTmp|RestartSec' $U 2>/dev/null && fail "12 hardening is in the drop-in, not the unit file" || pass "12 hardening is in the drop-in"
check_output q13 "$(prop ControlGroup kata-quotes)"                  "13 cgroup of kata-quotes"

check_output q10 "$(systemctl get-default)"                         "10 default target"
check_cmd q11 '^(sudo +)?systemctl +daemon-reload *$'               "11 command after editing unit files"

finish
