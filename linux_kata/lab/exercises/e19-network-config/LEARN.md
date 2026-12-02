# Learn: configuring the network

e14 showed how to **look** at the network. This guide is about
**changing** it: interfaces, addresses, routes, virtual networks with
namespaces, packet capture and the firewall.

Two layers to keep apart:

- **runtime** state, changed with `ip` and `nft`: takes effect at once and
  is **lost at reboot**. Use it for testing and troubleshooting.
- **persistent** config: files read at boot by netplan, NetworkManager,
  systemd-networkd, `nftables.service`. This is what you change on a
  real server, usually after testing with `ip`.

---

## 1. Interfaces: `ip link`

```bash
ip -br link                           # name, state, MAC
sudo ip link set eth1 up              # bring up / down
sudo ip link set eth1 down
sudo ip link set eth1 mtu 9000        # jumbo frames
sudo ip link set eth1 address 02:00:00:aa:bb:cc   # change MAC
sudo ip link set eth1 name lan0       # rename (must be down)
ip -s link show eth1                  # counters: errors, drops
ip -d link show br0                   # -d: details, e.g. the type (bridge, veth, vlan)
```

Virtual interface types you'll meet:

```bash
sudo ip link add kata0 type dummy                     # always-up fake NIC (tests, service IPs)
sudo ip link add br0 type bridge                      # software switch
sudo ip link add veth0 type veth peer name veth1      # virtual cable: two connected ends
sudo ip link add link eth0 name eth0.100 type vlan id 100   # VLAN tagged sub-interface
sudo ip link add bond0 type bond mode active-backup   # bonding: several NICs as one
sudo ip link del kata0                                # delete
```

`state UP` + `LOWER_UP` = enabled and the "cable" is connected.
`NO-CARRIER` = enabled but no link (cable, switch, other end of a veth down).

## 2. Addresses: `ip addr`

```bash
sudo ip addr add 10.50.0.1/24 dev kata0
sudo ip addr add 10.50.0.2/24 dev kata0     # several addresses per interface are fine
sudo ip addr del 10.50.0.2/24 dev kata0
sudo ip addr flush dev kata0                # remove all
ip -4 -br addr
```

Always give the **prefix**. Without it, `/32` is assumed and the kernel
won't know the local network.

## 3. Routes: `ip route`

```bash
ip route                                       # the table
sudo ip route add 10.60.0.0/16 via 10.50.0.254 # via a gateway
sudo ip route add 10.60.0.0/16 dev kata0       # directly out of an interface (point-to-point, tunnels)
sudo ip route add default via 192.168.1.1      # default gateway
sudo ip route replace default via 192.168.1.2  # add or change
sudo ip route del 10.60.0.0/16
ip route get 10.60.1.1                         # which route, interface, source address would be used
```

The **most specific** route (longest prefix) wins. `default` = `0.0.0.0/0`
is the least specific. Adding an address with a prefix also adds the
`proto kernel scope link` route for that network.

**Forwarding**: a Linux box only routes packets **between** its interfaces
when `net.ipv4.ip_forward = 1` (`sysctl net.ipv4.ip_forward`). Packets
addressed to one of its own addresses are always accepted, whichever
interface they arrive on.

**ARP / neighbours**:

```bash
ip neigh                              # IP → MAC cache
sudo ip neigh flush dev eth0
```

## 4. Network namespaces

A **network namespace** is a separate copy of the network stack, with its
own interfaces, addresses, routes, firewall and sockets. Containers are
built on them, and in a lab they let you simulate several hosts on one
machine.

```bash
sudo ip netns add red                     # create
ip netns list
sudo ip netns exec red ip addr            # run any command inside
sudo ip -n red addr                       # short form for ip commands
sudo ip netns exec red bash               # a shell inside (exit to leave)
sudo ip netns del red
```

A new namespace has only `lo`, and it is **down**. Connect namespaces with
a **veth pair** (a virtual cable):

```bash
sudo ip link add veth-red type veth peer name eth0 netns red   # create + move one end
# or in two steps:
sudo ip link add veth-red type veth peer name tmp0
sudo ip link set tmp0 netns red
sudo ip -n red link set tmp0 name eth0

sudo ip addr add 10.0.0.1/24 dev veth-red && sudo ip link set veth-red up
sudo ip -n red addr add 10.0.0.2/24 dev eth0
sudo ip -n red link set eth0 up
sudo ip -n red link set lo up
sudo ip netns exec red ping -c1 10.0.0.1
```

More than two hosts? Plug the veths into a **bridge** (a switch):

```bash
sudo ip link add br-kata type bridge
sudo ip link set br-kata up
sudo ip link set veth-red master br-kata  # plug in a port
sudo ip link set veth-red nomaster        # unplug
bridge link                               # list ports
ip link show master br-kata
```

An address on the bridge makes the host itself a member of that network
(and a possible gateway for the namespaces).

This is exactly what Docker does: `docker0` is a bridge, every container
is a namespace with a veth pair, and the `vethXXXX` interfaces on the host
are the other ends.

## 5. Capturing packets: `tcpdump`

```bash
sudo tcpdump -i eth0                       # everything on eth0 (Ctrl+C to stop)
sudo tcpdump -ni eth0                      # -n: don't resolve names/ports (faster, clearer)
sudo tcpdump -ni any                       # all interfaces
sudo tcpdump -ni eth0 -c 10                # stop after 10 packets
sudo tcpdump -ni eth0 -A                   # print payload as ASCII
sudo tcpdump -ni eth0 -X                   # payload as hex + ASCII
sudo tcpdump -ni eth0 -w cap.pcap          # save for Wireshark
tcpdump -nr cap.pcap                       # read a capture
sudo tcpdump -D                            # list interfaces
```

**Filters** (BPF syntax, combine with `and`, `or`, `not`, parentheses):

```bash
sudo tcpdump -ni eth0 host 10.0.0.5
sudo tcpdump -ni eth0 src 10.0.0.5
sudo tcpdump -ni eth0 port 443
sudo tcpdump -ni eth0 tcp port 22 and not host 10.0.0.2   # ssh except my own session
sudo tcpdump -ni eth0 udp
sudo tcpdump -ni eth0 icmp
sudo tcpdump -ni eth0 net 192.168.0.0/16
sudo tcpdump -ni eth0 'tcp[tcpflags] & tcp-syn != 0'      # SYNs: new connections
```

Reading a line:

```
10:01:02.345 IP 192.168.99.2.40312 > 192.168.99.1.7531: UDP, length 22
              └ source IP.port      └ destination IP.port
10:01:03.100 IP 10.0.0.2.51544 > 10.0.0.1.80: Flags [S], seq 123, win 64240
```

TCP flags: `[S]` SYN, `[S.]` SYN-ACK, `[.]` ACK, `[P.]` data, `[F.]` FIN,
`[R]` reset. A `[S]` with no `[S.]` coming back means the packets are
dropped on the way or by a firewall. `[S]` followed by `[R.]` means nothing
listens on that port.

## 6. The firewall: nftables

**nftables** (`nft`) replaced iptables. On many systems `iptables` is
now a front end that writes nftables rules (`iptables -V` says
`nf_tables`).

Structure: **table** (address family `ip`, `ip6`, `inet` = both, `arp`,
`bridge`) → **chains** (attached to a **hook**: `input`, `output`,
`forward`, `prerouting`, `postrouting`) → **rules** (match → verdict).

```bash
sudo nft list ruleset                                  # everything
sudo nft add table inet kata
sudo nft add chain inet kata input '{ type filter hook input priority 0; policy accept; }'
sudo nft add rule inet kata input tcp dport 9200 drop
sudo nft add rule inet kata input ip saddr 203.0.113.0/24 drop
sudo nft add rule inet kata input tcp dport { 80, 443 } accept
sudo nft insert rule inet kata input iif lo accept      # insert at the top
sudo nft -a list chain inet kata input                 # -a: show rule handles
sudo nft delete rule inet kata input handle 4          # delete by handle
sudo nft flush chain inet kata input                   # empty a chain
sudo nft delete table inet kata
```

A typical "default deny" server input chain:

```
table inet filter {
    chain input {
        type filter hook input priority 0; policy drop;
        ct state established,related accept     # replies to our own connections
        ct state invalid drop
        iif lo accept
        icmp type echo-request accept
        tcp dport 22 accept
        tcp dport { 80, 443 } accept
    }
}
```

With `policy drop`, put the `ssh` rule in **before** you load the file
over ssh, or you lock yourself out.

**Persistence**: `/etc/nftables.conf`, loaded at boot by
`nftables.service`:

```bash
{ echo 'flush ruleset'; sudo nft list ruleset; } | sudo tee /etc/nftables.conf
sudo nft -c -f /etc/nftables.conf          # syntax check only
sudo nft -f /etc/nftables.conf             # load
sudo systemctl enable nftables
```

Other front ends you'll see: **ufw** (Ubuntu: `ufw allow 22/tcp`,
`ufw enable`, `ufw status`), **firewalld** (RHEL: `firewall-cmd
--add-service=http --permanent`, `--reload`), and plain **iptables**
(`iptables -L -n -v`, `iptables -A INPUT -p tcp --dport 22 -j ACCEPT`,
`iptables-save`).

## 7. NIC details: `ethtool`

```bash
ethtool eth0                    # speed, duplex, link detected
ethtool -i eth0                 # driver and firmware
ethtool -S eth0                 # driver statistics (errors, drops)
sudo ethtool -s eth0 speed 1000 duplex full autoneg off
```

## 8. Persistent configuration

Which system is in charge depends on the distribution:

| System | Where | Apply |
|---|---|---|
| **netplan** (Ubuntu) | `/etc/netplan/*.yaml` → renders for networkd or NetworkManager | `sudo netplan try` (auto-rollback), `sudo netplan apply` |
| **NetworkManager** (RHEL, Fedora, desktops) | `/etc/NetworkManager/system-connections/*.nmconnection` | `nmcli`, `nmtui` |
| **systemd-networkd** | `/etc/systemd/network/*.network` | `networkctl reload` |
| **ifupdown** (old Debian) | `/etc/network/interfaces` | `ifup`, `ifdown` |
| RHEL ≤ 8 legacy | `/etc/sysconfig/network-scripts/ifcfg-eth0` | `nmcli con reload` |

**netplan** example:

```yaml
network:
  version: 2
  ethernets:
    ens3:
      dhcp4: false
      addresses: [10.20.30.40/24]
      routes:
        - to: default
          via: 10.20.30.1
      nameservers:
        addresses: [10.20.0.53, 10.20.0.54]
```

**nmcli** essentials:

```bash
nmcli device status                         # interfaces and their connection
nmcli connection show                       # profiles
nmcli connection show ens3                  # all settings of one profile
sudo nmcli connection modify ens3 ipv4.method manual \
     ipv4.addresses 172.16.8.25/22 ipv4.gateway 172.16.8.1 \
     ipv4.dns "172.16.0.2 172.16.0.3"
sudo nmcli connection up ens3               # apply
sudo nmcli connection add type ethernet ifname ens4 con-name ens4 ipv4.method auto
```

**systemd-networkd** example (`/etc/systemd/network/10-ens3.network`):

```ini
[Match]
Name=ens3

[Network]
Address=10.20.30.40/24
Gateway=10.20.30.1
DNS=10.20.0.53
```

Also persistent: `/etc/hostname` (`hostnamectl set-hostname`),
`/etc/hosts`, and `/etc/resolv.conf`, which is often managed by
systemd-resolved (`resolvectl`) or NetworkManager. Don't edit it by hand
if it's a symlink.

## Cheat sheet

**`ip`**

| Command | Does |
|---|---|
| `ip link add N type dummy/bridge/veth/vlan` | create virtual interface |
| `ip link set N up` / `down` / `mtu M` | change |
| `ip link set N master BR` / `nomaster` | attach to bridge |
| `ip link del N` | delete |
| `ip addr add A/P dev N` / `del` / `flush` | addresses |
| `ip route add NET via GW` / `dev N` | route |
| `ip route replace default via GW` | default gateway |
| `ip route get IP` | which route |
| `ip -d link show N` | type and details |

**Namespaces**

| Command | Does |
|---|---|
| `ip netns add` / `del` / `list` | manage |
| `ip netns exec NS cmd` | run inside |
| `ip -n NS addr` | ip inside |
| `ip link add A type veth peer name B netns NS` | cable into NS |
| `bridge link` | bridge ports |

**tcpdump**

| Command | Does |
|---|---|
| `-ni IF` | interface, no name lookups |
| `-c N` | N packets |
| `-A` / `-X` | payload ASCII / hex |
| `-w f.pcap` / `-r f.pcap` | save / read |
| `host` / `port` / `src` / `dst` / `net` | filters |
| `tcp` / `udp` / `icmp`, `and` / `or` / `not` | combine |

**nftables**

| Command | Does |
|---|---|
| `nft list ruleset` | show all |
| `nft add table inet T` | table |
| `nft add chain inet T C '{ type filter hook input priority 0; policy accept; }'` | base chain |
| `nft add rule inet T C tcp dport P drop` | rule |
| `nft -a list chain ...` / `delete rule ... handle N` | delete a rule |
| `/etc/nftables.conf` + `nft -c -f` | persist + check |
