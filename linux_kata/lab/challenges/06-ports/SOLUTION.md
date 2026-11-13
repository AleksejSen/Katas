# Solution: ports

```bash
# Overview
sudo ss -tulnp

# 1. TCP listening ports, numbers only, sorted
ss -Htln | awk '{print $4}' | awk -F: '{print $NF}' | sort -nu > ~/answers/06-tcp-ports.txt
cat ~/answers/06-tcp-ports.txt

# 2. bound to localhost only
ss -Htln | grep '127.0.0.1' | awk '{print $4}' | cut -d: -f2 > ~/answers/06-local-port.txt

# 3. UDP 5514
sudo ss -Hulnp 'sport = :5514'
sudo ss -Hulnp 'sport = :5514' | grep -oP 'users:\(\("\K[^"]+' > ~/answers/06-udp-name.txt

# 4. who is on 31337?
sudo lsof -i :31337
sudo fuser -v 31337/tcp
PID=$(sudo lsof -t -i TCP:31337 -s TCP:LISTEN)
echo "$PID" > ~/answers/06-pid.txt
ps -o user= -p "$PID" > ~/answers/06-user.txt
ps -o pid,user,comm,args -p "$PID"
sudo cat /proc/$PID/cmdline | tr '\0' ' '; echo
sudo ls -l /proc/$PID/exe          # /usr/bin/python3: it's a script, so the path is the argument
sudo cat /proc/$PID/cmdline | tr '\0' '\n' | sed -n 2p > ~/answers/06-path.txt

# 5. secret word
curl -s http://localhost:8080/
curl -s http://localhost:8080/ | grep -oP 'secret word is: \K\w+' > ~/answers/06-secret.txt

# 6. remove the backdoor
sudo kill "$PID"
sleep 1
ss -tln | grep 31337 || echo "31337 closed"
sudo rm "$(cat ~/answers/06-path.txt)"
```

On a real compromised server you would **not** just delete it. First
isolate the machine, copy the file for analysis, and look for how it got
there: cron, systemd units, `~/.bashrc`, SSH `authorized_keys`. Challenge 08
covers cron persistence.
