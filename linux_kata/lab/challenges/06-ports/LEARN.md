# Learn: ports, sockets and who is listening

Network services wait for connections on a **port**. "What is listening on
port X?" and "why is port X already in use?" are daily questions, both when
debugging ("my app can't start: address already in use") and in security
("why is 31337 open?").

---

## 1. Concepts

- **Port**: a number from 0 to 65535 that identifies a service on a host.
  Ports **below 1024** are privileged: only root may bind them.
- **TCP**: connection-based. A server socket is in **LISTEN** state.
- **UDP**: connectionless. Listening sockets show as **UNCONN**.
- **Bind address**: where the service accepts connections from.

| Local address | Reachable from |
|---------------|----------------|
| `0.0.0.0:8080` or `*:8080` | every IPv4 interface → the network |
| `[::]:8080` | every IPv6 interface (often IPv4 too) |
| `127.0.0.1:5432` | **this machine only** (loopback) |
| `10.0.0.5:22` | only via that specific interface/IP |

Binding a database to `127.0.0.1` is a common security measure. Binding it to
`0.0.0.0` on a cloud VM may expose it to the internet.

Well-known ports: `22` ssh, `25` smtp, `53` dns, `80` http, `443` https,
`3306` mysql, `5432` postgres, `6379` redis, `8080` alt-http, `27017` mongodb.
See `/etc/services` (`grep -w 5432 /etc/services`).

---

## 2. `ss`: socket statistics (the modern tool)

```bash
ss -tln          # TCP, listening, numeric
ss -uln          # UDP
ss -tulnp        # TCP + UDP + process info (process info needs sudo for other users)
sudo ss -tulnp
ss -tn           # established TCP connections (who is connected right now)
ss -tan          # all TCP sockets, any state
ss -s            # summary counts
ss -H ...        # no header line (nice for scripts)
```

| Flag | Meaning |
|------|---------|
| `-t` / `-u` | TCP / UDP |
| `-l` | only listening sockets |
| `-a` | all (listening + connected) |
| `-n` | numeric: `22` instead of `ssh`, IPs instead of names |
| `-p` | show the process (name, PID, fd) |
| `-4` / `-6` | IPv4 / IPv6 only |
| `-H` | no header |

Output:

```
Netid State  Recv-Q Send-Q Local Address:Port  Peer Address:Port Process
tcp   LISTEN 0      128        127.0.0.1:5432       0.0.0.0:*    users:(("postgres",pid=1299,fd=3))
tcp   LISTEN 0      128          0.0.0.0:31337      0.0.0.0:*    users:(("systemd-netlogd",pid=1306,fd=3))
```

### Filters

```bash
ss -tlnp 'sport = :31337'              # source (local) port
ss -tn 'dport = :443'                  # connections to remote port 443
ss -tn state established '( sport = :22 )'   # who is SSH'd in
ss -tlnp | grep ':8080'                # quick and dirty
```

### Turning output into clean data

```bash
ss -Htln | awk '{print $4}'                       # 127.0.0.1:5432
ss -Htln | awk '{print $4}' | awk -F: '{print $NF}' | sort -nu   # just port numbers
#                                     $NF = last field: also works for [::]:22
```

---

## 3. `netstat`: the older tool

On old systems or in old docs (package `net-tools`):

```bash
sudo netstat -tulnp          # same flags as ss, nearly the same output
netstat -an | grep LISTEN
```

---

## 4. `lsof -i`: list open files (sockets are files)

```bash
sudo lsof -i :31337           # anything using port 31337
sudo lsof -i TCP:8080 -s TCP:LISTEN   # only the listener
sudo lsof -i -P -n            # all network sockets (-P numeric ports, -n no DNS)
sudo lsof -i @10.0.0.5        # connections to/from a host
sudo lsof -t -i :8080         # -t: PIDs only (for scripts: kill $(lsof -t -i :8080))
sudo lsof -p 1306             # everything process 1306 has open
sudo lsof -u nobody           # everything user nobody has open
```

## 5. `fuser`: which process uses this port/file?

```bash
sudo fuser 31337/tcp          # prints the PID
sudo fuser -v 31337/tcp       # verbose: user, PID, command
sudo fuser -k 31337/tcp       # ⚠ kill whatever uses it
sudo fuser -vm /mnt/usb       # who keeps this mount busy?
```

---

## 6. Identify the process: never trust the name

Attackers name malware after real system services (`systemd-...`, `kworker`,
`[kthreadd]`). Check where it really comes from:

```bash
ps -o pid,ppid,user,etime,comm,args -p PID   # comm = name, args = full command line
ls -l /proc/PID/exe                          # the binary actually running
cat /proc/PID/cmdline | tr '\0' ' '          # arguments (NUL separated)
ls -l /proc/PID/cwd                          # working directory
sudo ls -l /proc/PID/fd                      # open files and sockets
sudo cat /proc/PID/environ | tr '\0' '\n'    # environment
pstree -sp PID                               # its parents, up to PID 1
```

For **scripts**, `exe` points to the interpreter (`/usr/bin/python3`,
`/bin/bash`). The script path is the first argument in `cmdline`.

Red flags:
- binary in `/tmp`, `/var/tmp`, `/dev/shm` or a **hidden** directory (`.name`)
- `exe` shows `(deleted)`: the file was removed after it started
- system-looking name, but running as an odd user or from an odd path
- listening on a high, unusual port on `0.0.0.0`

---

## 7. Talking to a port: `curl` and `nc`

```bash
curl http://localhost:8080/               # GET the page, print the body
curl -s URL                               # silent: no progress bar
curl -I URL                               # only the response headers (HEAD)
curl -i URL                               # headers + body
curl -v URL                               # verbose: see the whole conversation
curl -o page.html URL                     # save to a file
curl -L URL                               # follow redirects
curl -X POST -d 'a=1' URL                 # POST form data
curl -H 'Content-Type: application/json' -d '{"a":1}' URL
curl -s -o /dev/null -w '%{http_code}\n' URL   # just the status code
curl --max-time 5 URL                     # give up after 5 s
```

Search the response:

```bash
curl -s localhost:8080 | grep -i secret
curl -s localhost:8080 | grep -oP 'word is: \K\w+'   # -P perl regex, \K = forget the part before
```

`nc` (netcat) is the Swiss army knife for raw TCP/UDP:

```bash
nc -zv localhost 5432            # is the port open? (-z scan, -v verbose)
nc -zv host 20-25                # scan a range
nc localhost 31337               # connect and see what it sends
echo "hello" | nc -u -w1 localhost 5514   # send a UDP datagram
nc -l 9000                       # listen yourself (test firewalls)
```

---

## 8. "Address already in use"

```bash
sudo ss -tlnp 'sport = :8080'    # who has it?
sudo lsof -i :8080
# then either stop that service, or start yours on another port
```

---

## 9. Investigation recipe

```bash
sudo ss -tulnp                                # 1. what listens?
sudo ss -tlnp 'sport = :31337'                # 2. focus on the odd one
PID=$(sudo lsof -t -i TCP:31337 -s TCP:LISTEN)
ps -o user,etime,args -p $PID                 # 3. who, since when, what
sudo ls -l /proc/$PID/exe /proc/$PID/cwd      # 4. where from
sudo ss -tnp | grep "pid=$PID"                # 5. is anyone connected to it?
sudo kill $PID; ss -tln | grep 31337          # 6. stop it, confirm the port closed
```

## 10. Cheat sheet

| Goal | Command |
|------|---------|
| all listeners + process | `sudo ss -tulnp` |
| who uses port N | `sudo lsof -i :N` / `sudo fuser -v N/tcp` |
| PID only | `sudo lsof -t -i :N` |
| established connections | `ss -tnp` |
| real program path | `ls -l /proc/PID/exe`, `ps -o args -p PID` |
| is a port open | `nc -zv host N` |
| fetch a page | `curl -s http://host:N/` |
| status code only | `curl -s -o /dev/null -w '%{http_code}' URL` |
