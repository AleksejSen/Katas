# Hints: networking

1. `ip -4 -o addr show eth0`, then cut away the `/16`.
2. `ip route`: the line starting with `default`.
3. `grep ^nameserver /etc/resolv.conf`
4. `ip link show eth0`: after `link/ether`.
5. `ip link show eth0`: after `mtu`.
6. `sudo ss -tlnp | grep kata-web`. You need sudo because the process
   belongs to another user. Pull out the port after the last `:`.
7. `curl -s http://127.0.0.1:PORT/secret.txt`. Which of the two ports
   speaks HTTP? Try both.
8. `curl -s -o /dev/null -w '%{http_code}'`
9. `curl -sI`. Header names are case-insensitive. Strip the `\r`
   (`tr -d '\r'`).
10. `curl -s -d 'name=student' URL`
11. `nc -w 2 127.0.0.1 PORT`
12. `curl -O URL` (both files), then `sha256sum -c data.tar.gz.sha256` in
    the same directory.
13. `getent hosts db.kata.internal`. Where does the answer come from?
14. `ping -c 3 127.0.0.1`
15. `curl -I` shows the `301` and its `Location:` header. `curl -L`
    follows redirects.
16. `nc -zv HOST 9090-9100`: `-z` only connects, `-v` reports each port
    (on stderr: add `2>&1` before `grep`).
