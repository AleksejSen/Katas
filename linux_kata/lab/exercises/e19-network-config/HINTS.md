# Hints: network configuration

1. `ip link add NAME type dummy`, `ip addr add ADDR/PREFIX dev NAME`,
   `ip link set NAME up`.
2. `ip link set NAME mtu N`
3. `ip route add NET/PREFIX dev NAME`. Then `ip route get 10.60.1.1`: the
   word after `dev`.
4. In order:
   - `ip link add br-kata type bridge`, then give it the address and bring it up
   - `ip netns add red` (and blue)
   - `ip link add veth-red type veth peer name eth0 netns red`: creates the
     pair and moves one end straight into the namespace
   - `ip link set veth-red master br-kata` and `ip link set veth-red up`
   - inside: `ip -n red addr add ... dev eth0`, `ip -n red link set eth0 up`,
     `ip -n red link set lo up`

   `ip -n red ...` is short for `ip netns exec red ip ...`.
   `bridge link` or `ip link show master br-kata` lists the ports.
5. `ip netns exec red ping -c2 192.168.77.20`. If it fails, check each
   end with `ip -br link` (in both namespaces): everything `UP`?
6. `ip -n red route add default via 192.168.77.1`
7. `sudo tcpdump -ni veth-green` shows `IP 192.168.99.2.PORT >
   192.168.99.1.PORT: UDP`. The destination is after `>`. `-c 3` stops
   after 3 packets.
8. `-A` prints the payload as ASCII, `-X` as hex + ASCII.
9. ```
   sudo nft add table inet kata
   sudo nft add chain inet kata input '{ type filter hook input priority 0; policy accept; }'
   sudo nft add rule inet kata input tcp dport 9200 drop
   ```
   `sudo nft list ruleset` shows the result.
10. `sudo nft list ruleset | sudo tee /etc/nftables.conf`. Check the file
    with `sudo nft -c -f /etc/nftables.conf`. Does the file start with
    `flush ruleset`? It should, so that loading it twice doesn't double
    the rules.
11. `ethtool veth-green | grep Speed`
12. Under `ens3:`: `addresses`, `routes` → `via`, `nameservers` → `addresses`.
13. `address1=ADDR/PREFIX,GATEWAY` and `dns=` (separated by `;`).
14. `-w FILE` writes raw packets instead of printing them, `-c 5` stops
    after 5. Read with `tcpdump -nr FILE` (add `-A` for the payload). The
    file belongs to root when you capture with sudo: `chown` it or read it
    with sudo too.
