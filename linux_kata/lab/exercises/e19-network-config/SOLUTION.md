# Solution: network configuration

```bash
A=~/answers/e19

# 1-3
sudo ip link add kata0 type dummy
sudo ip addr add 10.50.0.1/24 dev kata0
sudo ip link set kata0 up
sudo ip link set kata0 mtu 1400
sudo ip route add 10.60.0.0/16 dev kata0
ip route get 10.60.1.1                       # 10.60.1.1 dev kata0 src 10.50.0.1 ...
ip route get 10.60.1.1 | grep -oP 'dev \K\S+' > $A/q3

# 4. bridge, namespaces, veth pairs
sudo ip link add br-kata type bridge
sudo ip addr add 192.168.77.1/24 dev br-kata
sudo ip link set br-kata up
for ns in red blue; do
    sudo ip netns add $ns
    sudo ip link add veth-$ns type veth peer name eth0 netns $ns
    sudo ip link set veth-$ns master br-kata
    sudo ip link set veth-$ns up
    sudo ip -n $ns link set lo up
    sudo ip -n $ns link set eth0 up
done
sudo ip -n red  addr add 192.168.77.10/24 dev eth0
sudo ip -n blue addr add 192.168.77.20/24 dev eth0
bridge link                                  # veth-red and veth-blue are ports of br-kata

sudo ip netns exec red ping -c2 192.168.77.20                      # 5

sudo ip -n red route add default via 192.168.77.1                  # 6
sudo ip netns exec red ping -c2 192.168.99.1

# 7-8. tcpdump
sudo tcpdump -ni veth-green -c 3             # 192.168.99.2.xxxxx > 192.168.99.1.7531: UDP, length 22
echo 7531 > $A/q7
sudo tcpdump -ni veth-green -c 1 -A udp      # the payload is printed after the header
echo KATA-SECRET=orange-42 > $A/q8
sudo tcpdump -ni veth-green -c 5 -w ~/practice/e19/telemetry.pcap udp   # 14
sudo chown "$USER": ~/practice/e19/telemetry.pcap
tcpdump -nr ~/practice/e19/telemetry.pcap                         # reading needs no root

# 9-10. nftables
sudo nft add table inet kata
sudo nft add chain inet kata input '{ type filter hook input priority 0; policy accept; }'
sudo nft add rule inet kata input tcp dport 9200 drop
sudo nft list table inet kata
sudo ip netns exec green nc -zv -w2 192.168.99.1 9100    # succeeded
sudo ip netns exec green nc -zv -w2 192.168.99.1 9200    # timed out
{ echo 'flush ruleset'; sudo nft list ruleset; } | sudo tee /etc/nftables.conf > /dev/null
sudo nft -c -f /etc/nftables.conf && echo syntax OK

# 11-13
ethtool veth-green | awk '/Speed:/ {print $2}' > $A/q11          # 10000Mb/s
printf '%s\n' 10.20.30.40/24 10.20.30.1 10.20.0.53 10.20.0.54 > $A/q12
printf '%s\n' 172.16.8.25/22 172.16.8.1 172.16.0.2 172.16.0.3 > $A/q13
```

`drop` vs `reject`: `drop` silently discards the packet, so the client
waits until it times out. `reject` answers with an error, so the client
gets "connection refused" immediately. Use `reject` towards your own
users, and `drop` towards the internet.
