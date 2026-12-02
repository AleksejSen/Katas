# Network configuration: interfaces, namespaces, tcpdump, nftables

**Scenario:** e14 was about *looking* at the network. Now you change it.
Create interfaces, set addresses and routes, build a small network of two
"hosts" connected by a switch (all inside this machine, using **network
namespaces**), capture the traffic of a suspicious process with
**tcpdump**, and close a port with **nftables**.

Practice files: `~/practice/e19/` · Answers: `~/answers/e19/` · All of this
needs root: use `sudo`.

Changes made with `ip` are **not permanent**: they're gone after a reboot
(or `./lab.sh reset`). The last part shows where permanent config lives.

---

## Interfaces and routes

1. Create a **dummy** interface called `kata0` (a virtual NIC that is
   always "connected"), give it the address `10.50.0.1/24` and bring it
   **up**.
2. Set the **MTU** of `kata0` to **1400**.
3. Add a **route** to the network `10.60.0.0/16` via the interface `kata0`.
   Then ask the kernel which interface it would use for `10.60.1.1` and
   save just the interface name → `q3`.

## A network in a box

Build this. The bridge acts as a switch, and each veth pair is a cable
with one end in a namespace and the other end plugged into the bridge.

```
   namespace red                                     namespace blue
  192.168.77.10/24                                  192.168.77.20/24
     [eth0]                                             [eth0]
       │ veth pair                                         │ veth pair
   [veth-red] ────────── br-kata (bridge) ────────── [veth-blue]
                         192.168.77.1/24
                      (this machine, the "host")
```

4. Create the bridge `br-kata` with `192.168.77.1/24`, the namespaces `red`
   and `blue`, and the veth pairs. Inside each namespace the interface is
   called `eth0`, and on the host side it is `veth-red` / `veth-blue`,
   attached to the bridge. Bring **everything** up, including `lo` inside
   the namespaces.
5. `red` must be able to **ping** `blue`.
6. Give `red` a **default route** via `192.168.77.1`. Then `red` can reach
   `192.168.99.1`, another address of this host on a different network.

## Watch the wire: tcpdump

The setup created a third namespace, `green` (`192.168.99.2`), connected to
this host through the interface `veth-green`. A process in it keeps
sending **UDP** packets somewhere.

7. Capture them with `tcpdump` on `veth-green`. To which **destination
   port** are they sent? → `q7`.
8. What do the packets **contain** (the text payload)? → `q8`.
14. Record **5** of those packets into the file
    `~/practice/e19/telemetry.pcap` (`tcpdump` can write raw packets to a
    file and stop by itself after N packets). Then read the file back with
    `tcpdump`, without root and without the live interface. This is how
    you capture on a server and analyse on your laptop (or in Wireshark).

## Firewall: nftables

A process listens on TCP ports **9100** and **9200** on all addresses.

9. In a new table **`inet kata`** with an **input** chain, **block TCP port
   9200**. Port 9100 must stay reachable. Test from `green`:
   `sudo ip netns exec green nc -zv 192.168.99.1 9200`.
10. Make the rules survive a reboot: save the complete ruleset to
    `/etc/nftables.conf` (that file is loaded at boot by `nftables.service`).

## Reading other machines' config

11. The **link speed** `ethtool` reports for `veth-green` (e.g. `1000Mb/s`) → `q11`.
12. `~/practice/e19/01-netcfg.yaml` is a **netplan** file. For `ens3`, save
    the address (with prefix), the gateway and the DNS servers, one per
    line in that order → `q12`.
13. `~/practice/e19/ens3.nmconnection` is a **NetworkManager** profile. The
    same four facts: address/prefix, gateway, DNS servers → `q13`.

When you are done: `kata check e19`. Stuck? `kata hint e19`.
