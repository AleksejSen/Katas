# Learn: networking from the command line

Work through problems **bottom-up**: does the interface have an address?
Is there a route? Does the name resolve? Is the port open and listening?
Does the application answer?

---

## 1. Interfaces and addresses: `ip`

`ip` (package iproute2) replaced `ifconfig`, `route` and `arp`.

```bash
ip addr                    # all interfaces and addresses   (short: ip a)
ip -br addr                # one line per interface: name, state, addresses
ip -4 addr show eth0       # only IPv4 on eth0
ip -4 -o addr show eth0 | awk '{print $4}' | cut -d/ -f1   # just the address
ip link                    # interfaces: state, MTU, MAC address   (ip l)
ip link show eth0          # ... "link/ether 02:42:ac:11:00:02" is the MAC
ip -s link show eth0       # with packet/error counters
hostname -I                # all IP addresses of this host, on one line
```

```
2: eth0@if7: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP
    link/ether 02:42:ac:11:00:02 brd ff:ff:ff:ff:ff:ff
    inet 172.17.0.2/16 brd 172.17.255.255 scope global eth0
```

`172.17.0.2/16`: the address and the prefix length (the network part).
`lo` (127.0.0.1) is the loopback interface. It is always there.

Private ranges: `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`.

## 2. Routes: `ip route`

```bash
ip route                   # routing table   (ip r)
ip route | awk '/^default/ {print $3}'    # the default gateway
ip route get 8.8.8.8       # which route/interface/source IP would be used
ip neigh                   # ARP/neighbour table: IP -> MAC on the local network
```

`default via 172.17.0.1 dev eth0`: everything not on a local network goes
to 172.17.0.1.

## 3. Name resolution (DNS)

How a name becomes an address is controlled by `/etc/nsswitch.conf`
(`hosts: files dns`): first **`/etc/hosts`**, then **DNS** servers from
**`/etc/resolv.conf`**.

```bash
cat /etc/hosts                       # static names (checked first)
cat /etc/resolv.conf                 # nameserver lines = DNS servers
grep ^nameserver /etc/resolv.conf | awk '{print $2}'
getent hosts db.kata.internal        # resolve like applications do (hosts file + DNS)
getent ahosts example.com            # all addresses
dig example.com                      # ask DNS directly (not /etc/hosts!)
dig +short example.com               # only the answer
dig +short MX example.com            # other record types: A AAAA MX NS TXT CNAME
dig @1.1.1.1 example.com             # ask a specific server
dig -x 8.8.8.8                       # reverse lookup
host example.com / nslookup example.com   # older, simpler tools
resolvectl status                    # systemd-resolved hosts: the real upstream servers
```

`dig` and `host` bypass `/etc/hosts`. When "ping works but dig doesn't" (or
the other way round), suspect `/etc/hosts`.

## 4. Reachability

```bash
ping -c 3 10.0.0.1           # 3 ICMP echo requests (without -c it runs until Ctrl+C)
ping -c 3 -W 1 host          # 1-second timeout
traceroute host / tracepath host   # every router on the way
mtr host                     # live traceroute (if installed)
```

Many firewalls drop ICMP. "No ping" does not prove "host down": try the
actual port with `nc -zv host 443` or `curl`.

## 5. Ports and sockets: `ss`

```bash
ss -tulpn          # TCP+UDP, Listening, Process, Numeric: the most useful line
ss -tlnp           # TCP listeners only
ss -tn             # established TCP connections
ss -tnp state established '( dport = :443 )'
ss -s              # summary
sudo ss -tlnp      # root is needed to see the process of OTHER users' sockets
netstat -tulpn     # the older equivalent (net-tools)
lsof -i :8080      # who has port 8080 open
fuser 8080/tcp     # PID using the port
```

```
State   Recv-Q Send-Q  Local Address:Port   Peer Address:Port  Process
LISTEN  0      128           0.0.0.0:22          0.0.0.0:*      users:(("sshd",pid=1,fd=3))
LISTEN  0      5           127.0.0.1:9099        0.0.0.0:*      users:(("kata-web",pid=88,fd=4))
```

`0.0.0.0` / `[::]`: listening on all interfaces (reachable from outside).
`127.0.0.1`: only from this machine. That difference is behind many "works
locally, not from my laptop" tickets.

Well-known ports: 22 ssh, 25 smtp, 53 dns, 80 http, 443 https, 3306 mysql,
5432 postgres, 6379 redis, 8080 alt-http. Look them up with
`getent services 5432` or `/etc/services`.

## 6. Talking HTTP: `curl`

```bash
curl http://localhost:8088/                    # GET, print the body
curl -s URL                                    # silent (no progress bar)
curl -i URL                                    # include response headers
curl -I URL                                    # HEAD request: headers only
curl -v URL                                    # verbose: the whole conversation (TLS, headers)
curl -o file URL / curl -O URL                 # save to a name / with the remote name
curl -L URL                                    # follow redirects
curl -s -o /dev/null -w '%{http_code}\n' URL   # just the status code
curl -s -w '%{time_total}\n' -o /dev/null URL  # how long did it take
curl -X POST -d 'name=student' URL             # form POST (-d implies POST)
curl -H 'Content-Type: application/json' -d '{"a":1}' URL   # JSON
curl -u user:pass URL                          # basic auth
curl -k https://...                            # ignore TLS certificate errors (testing only)
curl --resolve shop.example.com:443:10.0.0.5 https://shop.example.com/   # test a host before DNS exists
curl -fsS URL                                  # fail on HTTP errors, quiet but show errors (scripts)
```

Status codes: **2xx** OK, **3xx** redirect, **4xx** client error (404 not
found, 403 forbidden, 401 unauthorised), **5xx** server error (500, 502 bad
gateway, 503 unavailable).

`wget URL` downloads to a file by default. `wget -qO- URL` prints to stdout.

## 7. Raw TCP: `nc` (netcat)

```bash
nc -zv host 22             # is the port open? (-z: just scan, -v: tell me)
nc -zv host 20-25          # a range
nc -w 2 127.0.0.1 9099     # connect, print what the server sends, 2 s timeout
echo "PING" | nc -q1 host 6379   # send a line, wait 1 s for the reply, quit
nc -l 9000                 # listen (a test server)  → nc host 9000 from elsewhere
printf 'GET / HTTP/1.0\r\n\r\n' | nc localhost 80   # hand-made HTTP
```

## 8. Checksums for downloads

```bash
sha256sum file                    # print the hash
sha256sum -c file.sha256          # verify: "file: OK" (the .sha256 holds "hash  filename")
echo "abc123...  file" | sha256sum -c
md5sum / sha1sum                  # older algorithms, same usage
```

## 9. Remote access and copying

```bash
ssh user@host                         # log in
ssh -p 2222 user@host                 # other port
ssh user@host 'df -h'                 # run one command
ssh -i ~/.ssh/key user@host
ssh-keygen -t ed25519                 # make a key pair
ssh-copy-id user@host                 # install your public key on the host
scp file user@host:/tmp/              # copy to
scp user@host:/var/log/syslog .       # copy from
rsync -avz dir/ user@host:/backup/dir/    # sync efficiently (only changes)
ssh -L 8080:localhost:80 user@host    # tunnel: your localhost:8080 -> host's port 80
```

## 10. Firewalls (to recognise)

```bash
sudo ufw status verbose       # Ubuntu's simple firewall
sudo iptables -L -n -v        # classic rules
sudo nft list ruleset         # nftables (modern)
sudo firewall-cmd --list-all  # RHEL/Fedora firewalld
```

## Troubleshooting checklist

1. `ip -br a`: does the interface have an address, and is it UP?
2. `ip r`: is there a default route? `ping` the gateway.
3. `getent hosts NAME` / `dig NAME`: does the name resolve, and to the right IP?
4. `nc -zv HOST PORT`: is the port reachable?
5. On the server: `ss -tlnp`: is it listening, and on `0.0.0.0` or `127.0.0.1`?
6. `curl -v`: what does the application actually answer?
7. Firewall rules, security groups (cloud), and the logs.

## Cheat sheet

**Interfaces and routes**

| Command | Does |
|---|---|
| `ip -br a` | addresses, short |
| `ip -4 a show eth0` | IPv4 of one interface |
| `ip link` | MAC, MTU, state |
| `ip r` | routing table |
| `ip route get IP` | route used for IP |
| `ip neigh` | ARP table |
| `hostname -I` | all my IPs |

**DNS**

| Command | Does |
|---|---|
| `/etc/hosts` | local names |
| `/etc/resolv.conf` | DNS servers |
| `getent hosts N` | resolve like programs do |
| `dig +short N` | address only |
| `dig N @srv MX` | ask a server, record type |
| `host N` / `nslookup N` | simple lookups |

**Connectivity and ports**

| Command | Does |
|---|---|
| `ping -c N host` | N pings |
| `traceroute` / `tracepath` | path to host |
| `ss -tulpn` | listening ports (`sudo` for process names) |
| `lsof -i :P` | who uses port P |
| `fuser P/tcp` | PID on port P |
| `nc -zv H P` | is port open |
| `nc -w2 H P` | connect, 2s timeout |
| `nc -l P` | listen on port P |

**HTTP with `curl`**

| Command | Does |
|---|---|
| `curl -s URL` | quiet |
| `-i` / `-I` | with headers / headers only |
| `-v` | verbose |
| `-o f` / `-O` | save as f / with remote name |
| `-L` | follow redirects |
| `-w '%{http_code}'` | print status code |
| `-X POST -d 'data'` | POST data |
| `-H 'K: V'` | header |
| `-u user:pw` | basic auth |
| `-k` | ignore TLS errors |
| `-f` | fail on HTTP errors |
| `wget -qO- URL` | print page |

**Transfer**

| Command | Does |
|---|---|
| `sha256sum -c f.sha256` | verify download |
| `ssh host` | log in |
| `scp f host:dir` | copy file |
| `rsync -avz src host:dst` | sync |
| `ssh -L 8080:localhost:80 host` | port forward |
