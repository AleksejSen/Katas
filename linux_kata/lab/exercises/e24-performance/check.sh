#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

check_cmd    q1 'procs +-+memory'                              "1 vmstat output"
check_output q2 "$(cat "$STATE/cpu")"                          "2 the busy CPU core"
check_output q3 kata-writer                                    "3 process with the most disk writes"
check_output q4 /var/lib/kata-e24/orders.db                    "4 the file it writes"
check_output q5 10.255.255.1:5432                              "5 where kata-stuck tries to connect"
check_output q6 /opt/kata/etc/hunter.d/main.conf               "6 the config file kata-hunter looks for"
grep -qx 'mode=production' /opt/kata/etc/hunter.d/main.conf 2>/dev/null \
    && pass "6 main.conf contains mode=production" || fail "6 /opt/kata/etc/hunter.d/main.conf contains mode=production"
[[ $(sudo -u student kata-hunter 2>/dev/null) == "config loaded: mode=production" ]] \
    && pass "6 kata-hunter starts" || fail "6 kata-hunter prints 'config loaded: mode=production'"
check_output q7 kata-leaky                                     "7 the process that leaks memory"
pgrep -x kata-leaky >/dev/null && fail "7 kata-leaky is stopped" || pass "7 kata-leaky is stopped"
pgrep -x kata-cruncher >/dev/null && pass "7 the other processes still run" || fail "7 the other processes still run (only stop kata-leaky)"
check_cmd    q8 '^\s*(openat|open|stat|newfstatat|access)\s*$' "8 the syscall that showed the config path"
pid=$(pgrep -x kata-writer | head -n1)
[[ -n $pid && $(taskset -pc "$pid" 2>/dev/null | awk -F': ' '{print $2}') == 0 ]] \
    && pass "9 kata-writer is pinned to core 0" || fail "9 kata-writer is pinned to core 0"
check_cmd    q10 '^\s*(clock_nanosleep|nanosleep)\s*$'          "10 the slow system call"

finish
