# Solution: networking

```bash
A=~/answers/e14

ip -4 -o addr show eth0 | awk '{print $4}' | cut -d/ -f1      > $A/q1
ip route | awk '/^default/ {print $3}'                         > $A/q2
grep '^nameserver' /etc/resolv.conf | awk '{print $2}'         > $A/q3
ip link show eth0 | awk '/link\/ether/ {print $2}'             > $A/q4
ip link show eth0 | grep -o 'mtu [0-9]*' | cut -d' ' -f2       > $A/q5

sudo ss -tlnp | grep kata-web                                  # 127.0.0.1:8088 and 127.0.0.1:9099
sudo ss -tlnp | grep kata-web | awk '{print $4}' | awk -F: '{print $NF}' | sort -n > $A/q6

curl -s http://127.0.0.1:8088/secret.txt                       > $A/q7
curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8088/missing > $A/q8
curl -sI http://127.0.0.1:8088/ | grep -i '^x-kata-token' | awk '{print $2}' | tr -d '\r' > $A/q9
curl -s -d 'name=student' http://127.0.0.1:8088/echo           > $A/q10
nc -w 2 127.0.0.1 9099                                         > $A/q11

cd ~/practice/e14
curl -sO http://127.0.0.1:8088/files/data.tar.gz
curl -sO http://127.0.0.1:8088/files/data.tar.gz.sha256
sha256sum -c data.tar.gz.sha256                                > $A/q12

getent hosts db.kata.internal | awk '{print $1}'               > $A/q13   # from /etc/hosts
ping -c 3 127.0.0.1                                            > $A/q14
curl -sI http://127.0.0.1:8088/docs | head -n1                 # 301 Moved Permanently
curl -sL http://127.0.0.1:8088/docs                            > $A/q15
nc -zv 127.0.0.1 9090-9100 2>&1 | grep succeeded               # nc -v reports on stderr
echo 9099                                                      > $A/q16
```
