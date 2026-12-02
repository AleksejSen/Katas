#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

# kernel
check_output q1 "$(uname -r)"                                         "1 kernel release"
check_output q2 "$(tr ' ' '\n' < /proc/cmdline | sed -n 's/^root=//p')" "2 root= from the kernel command line"
check_output q3 "$(lsmod | awk '$1 == "bridge" {print $2}')"          "3 size of the bridge module"
check_output q4 "$(sysctl -n net.ipv4.ip_forward vm.swappiness)"      "4 ip_forward and swappiness"
check_output q5 "$(grep -c ^processor /proc/cpuinfo)"                 "5 CPUs from /proc/cpuinfo"

F=/etc/sysctl.d/90-kata.conf
if [[ -f $F ]]; then
    pass "6 $F exists"
    v() { sed 's/#.*//' $F | awk -F= -v k="$1" '{gsub(/[ \t]/, "", $1); gsub(/[ \t]/, "", $2)} $1 == k {print $2}'; }
    [[ $(v vm.swappiness) == 10 ]] && pass "6 vm.swappiness = 10" || fail "6 vm.swappiness = 10"
    [[ $(v net.ipv4.tcp_syncookies) == 1 ]] && pass "6 net.ipv4.tcp_syncookies = 1" || fail "6 net.ipv4.tcp_syncookies = 1"
    bad=$(sed 's/#.*//' $F | awk -F= 'NF {gsub(/[ \t]/, "", $1); print $1}' | while read -r k; do
        [[ -e /proc/sys/${k//./\/} ]] || echo "$k"; done)
    [[ -z $bad ]] && pass "6 every key exists" || fail "6 every key exists (unknown: $bad)"
else
    fail "6 $F exists"
fi

# boot
check_output q7 "$(systemctl get-default)"                            "7 default target"
check_output q8 "$(systemd-analyze blame 2>/dev/null | awk 'NR == 1 {print $2}')" "8 slowest unit at boot"
G=$P/grub
grep -qx 'GRUB_TIMEOUT=10' $G && pass "9 GRUB_TIMEOUT=10" || fail "9 GRUB_TIMEOUT=10"
grep -qx 'GRUB_CMDLINE_LINUX="console=ttyS0,115200 net.ifnames=0"' $G \
    && pass "9 net.ifnames=0 added to GRUB_CMDLINE_LINUX" || fail "9 net.ifnames=0 added to GRUB_CMDLINE_LINUX (keep console=...)"
check_cmd q10 '^(sudo +)?(update-grub|grub-mkconfig +-o +/boot/grub/grub\.cfg)\s*$'        "10 regenerate grub.cfg on Ubuntu"
check_cmd q11 '^(sudo +)?grub2-mkconfig +-o +/boot/grub2/grub\.cfg\s*$'                    "11 regenerate grub.cfg on RHEL"
check_cmd q12 '^\s*systemd\.unit=rescue(\.target)?\s*$'                                     "12 kernel parameter for rescue mode"

# time
[[ $(readlink /etc/localtime) == */Europe/Stockholm ]] && pass "13 time zone Europe/Stockholm" || fail "13 time zone Europe/Stockholm"
check_output q14 "$(TZ=Europe/Stockholm date +%z)"                    "14 UTC offset of Stockholm now"
check_output q15 "2023-11-14 22:13:20"                                "15 epoch 1700000000 in UTC"
check_output q16 "2025-07-01 08:00"                                   "16 12:00 UTC in New York"
chronyc -n sources 2>/dev/null | grep -q '192\.0\.2\.123' && pass "17 chrony uses server 192.0.2.123" || fail "17 chrony uses server 192.0.2.123"
grep -qsE '^\s*server\s+192\.0\.2\.123\s+.*iburst' /etc/chrony/sources.d/kata.sources \
    && pass "17 in /etc/chrony/sources.d/kata.sources with iburst" || fail "17 in /etc/chrony/sources.d/kata.sources with iburst"
check_output q18 2028-02-29                                            "18 last day of February 2028"
check_output q19 Saturday                                              "19 weekday of 2000-01-01"

finish
