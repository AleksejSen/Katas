#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
inns() { ip netns exec "$@" &>/dev/null; }

# 1-3: a dummy interface
[[ $(ip -d link show kata0 2>/dev/null) == *dummy* ]] && pass "1 kata0 is a dummy interface" || fail "1 kata0 is a dummy interface"
ip -4 addr show kata0 2>/dev/null | grep -q 'inet 10\.50\.0\.1/24' && pass "1 kata0 has 10.50.0.1/24" || fail "1 kata0 has 10.50.0.1/24"
ip link show kata0 2>/dev/null | grep -q ',UP' && pass "1 kata0 is up" || fail "1 kata0 is up"
[[ $(cat /sys/class/net/kata0/mtu 2>/dev/null) == 1400 ]] && pass "2 MTU 1400" || fail "2 MTU 1400"
ip route show 10.60.0.0/16 2>/dev/null | grep -q 'dev kata0' && pass "3 route to 10.60.0.0/16 via kata0" || fail "3 route to 10.60.0.0/16 via kata0"
check_output q3 kata0                                                   "3 ip route get 10.60.1.1 uses kata0"

# 4-6: bridge + two namespaces
[[ $(ip -d link show br-kata 2>/dev/null) == *bridge* ]] && pass "4 bridge br-kata" || fail "4 bridge br-kata"
ip -4 addr show br-kata 2>/dev/null | grep -q 'inet 192\.168\.77\.1/24' && pass "4 br-kata has 192.168.77.1/24" || fail "4 br-kata has 192.168.77.1/24"
for n in red:10 blue:20; do
    ns=${n%:*}; ip=192.168.77.${n#*:}
    ip netns list | grep -qw "$ns" && pass "4 namespace $ns" || fail "4 namespace $ns"
    ip -n "$ns" -4 addr 2>/dev/null | grep -q "inet $ip/24" && pass "4 $ns has $ip/24" || fail "4 $ns has $ip/24"
    [[ $(ip link show master br-kata 2>/dev/null | grep -c "veth-$ns") == 1 ]] && pass "4 veth-$ns is attached to br-kata" || fail "4 veth-$ns is attached to br-kata"
done
inns red ping -c1 -W1 192.168.77.20 && pass "5 red can ping blue" || fail "5 red can ping blue"
ip -n red route 2>/dev/null | grep -q '^default via 192\.168\.77\.1' && pass "6 red: default route via 192.168.77.1" || fail "6 red: default route via 192.168.77.1"
inns red ping -c1 -W1 192.168.99.1 && pass "6 red reaches 192.168.99.1" || fail "6 red reaches 192.168.99.1"

# 7-8: tcpdump
check_output q7 7531                                                    "7 destination port of the telemetry"
check_output q8 KATA-SECRET=orange-42                                   "8 payload of the telemetry"

F=$P/telemetry.pcap
if [[ -f $F ]]; then
    n=$(tcpdump -nr "$F" 2>/dev/null | grep -c '\.7531: UDP')
    (( n >= 5 )) && pass "14 telemetry.pcap holds the UDP packets" || fail "14 telemetry.pcap holds 5 UDP packets to port 7531 ($n found)"
else
    fail "14 ~/practice/e19/telemetry.pcap exists"
fi
# 9-10: nftables
inns green nc -zw2 192.168.99.1 9100 && pass "9 port 9100 still reachable from green" || fail "9 port 9100 still reachable from green"
inns green nc -zw2 192.168.99.1 9200 && fail "9 port 9200 blocked from green" || pass "9 port 9200 blocked from green"
nft list table inet kata 2>/dev/null | grep -qE 'tcp dport 9200 .*(drop|reject)' && pass "9 rule in table inet kata" || fail "9 rule in table inet kata"
grep -q 'table inet kata' /etc/nftables.conf && grep -qE 'dport 9200 .*(drop|reject)' /etc/nftables.conf \
    && pass "10 rules saved to /etc/nftables.conf" || fail "10 rules saved to /etc/nftables.conf"
nft -c -f /etc/nftables.conf &>/dev/null && pass "10 /etc/nftables.conf loads" || fail "10 /etc/nftables.conf loads (nft -c -f)"

# 11-13: reading configs
check_output q11 "$(ethtool veth-green 2>/dev/null | awk '/Speed:/ {print $2}')" "11 link speed of veth-green"
check_output q12 $'10.20.30.40/24\n10.20.30.1\n10.20.0.53\n10.20.0.54'  "12 web-03: address, gateway, DNS"
check_output q13 $'172.16.8.25/22\n172.16.8.1\n172.16.0.2\n172.16.0.3'  "13 db-07: address, gateway, DNS"

finish
