#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

bash "$(dirname "$0")/cleanup.sh"
for ns in red blue green; do ip netns del $ns 2>/dev/null; done
for l in kata0 br-kata veth-red veth-blue veth-green; do ip link del $l 2>/dev/null; done
nft delete table inet kata 2>/dev/null
[[ -f /etc/nftables.conf.orig ]] || cp /etc/nftables.conf /etc/nftables.conf.orig
cp /etc/nftables.conf.orig /etc/nftables.conf
fresh_dirs

# "green": a namespace with a chatty process, connected to this host by a veth pair
ip netns add green
ip link add veth-green type veth peer name eth0 netns green
ip addr add 192.168.99.1/24 dev veth-green
ip link set veth-green up
ip -n green addr add 192.168.99.2/24 dev eth0
ip -n green link set eth0 up
ip -n green link set lo up

L=/usr/local/lib/kata-e19
mkdir -p $L
cat > $L/telemetry <<'PY'
#!/usr/bin/env python3
# Sends a UDP datagram every second
import socket, time
open("/proc/self/comm", "w").write("telemetry")
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
while True:
    s.sendto(b"KATA-SECRET=orange-42\n", ("192.168.99.1", 7531))
    time.sleep(1)
PY
cat > $L/listener <<'PY'
#!/usr/bin/env python3
# Accepts TCP connections on the ports given as arguments, says hello
import socket, sys, threading
open("/proc/self/comm", "w").write("kata-listener")
def serve(port):
    s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    s.bind(("0.0.0.0", port)); s.listen(5)
    while True:
        c, _ = s.accept(); c.sendall(f"hello from port {port}\n".encode()); c.close()
for p in sys.argv[1:]:
    threading.Thread(target=serve, args=(int(p),), daemon=True).start()
threading.Event().wait()
PY
chmod 755 $L/telemetry $L/listener
setsid ip netns exec green $L/telemetry </dev/null &>/dev/null &
setsid $L/listener 9100 9200 </dev/null &>/dev/null &

# Config files from other machines, to read
cat > $P/01-netcfg.yaml <<'YAML'
# /etc/netplan/01-netcfg.yaml on web-03 (Ubuntu)
network:
  version: 2
  renderer: networkd
  ethernets:
    ens3:
      dhcp4: false
      addresses:
        - 10.20.30.40/24
      routes:
        - to: default
          via: 10.20.30.1
      nameservers:
        addresses: [10.20.0.53, 10.20.0.54]
        search: [corp.example]
    ens4:
      dhcp4: true
YAML
cat > $P/ens3.nmconnection <<'INI'
# /etc/NetworkManager/system-connections/ens3.nmconnection on db-07 (RHEL)
[connection]
id=ens3
type=ethernet
interface-name=ens3
autoconnect=true

[ipv4]
method=manual
address1=172.16.8.25/22,172.16.8.1
dns=172.16.0.2;172.16.0.3;
dns-search=db.example;

[ipv6]
method=ignore
INI
give_to_student
sleep 1
