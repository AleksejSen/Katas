#!/usr/bin/env python3
"""Generate realistic nginx access and SSH auth logs, plus the expected answers.

usage: gen_logs.py <access.log> <auth.log> <state-dir>
"""
import collections
import datetime
import os
import random
import sys

access_path, auth_path, state = sys.argv[1:4]
rng = random.Random()

# Heavy hitters get fixed, clearly separated weights so the top 5 never ties
heavy = {
    "203.0.113.45": 900, "198.51.100.7": 720, "192.0.2.88": 560,
    "203.0.113.200": 430, "198.51.100.23": 310,
}
normal = [f"10.{rng.randint(0, 9)}.{rng.randint(0, 255)}.{rng.randint(1, 254)}" for _ in range(140)]
normal = list(dict.fromkeys(normal))
scanner = "185.220.101.34"   # scans for admin pages → mostly 404

paths = ["/", "/index.html", "/products", "/products/42", "/cart", "/checkout",
         "/api/v1/items", "/api/v1/items?page=2", "/api/v1/users/me", "/login",
         "/static/css/main.css", "/static/js/app.js", "/images/logo.png", "/about"]
path_weights = [8, 5, 9, 4, 5, 2, 9, 8, 7, 6, 11, 12, 10, 2]
scan_paths = ["/wp-admin", "/wp-login.php", "/.env", "/phpmyadmin", "/admin.php",
              "/.git/config", "/backup.zip", "/config.php"]
agents = ["Mozilla/5.0 (X11; Linux x86_64) Firefox/121.0",
          "Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120.0",
          "Mozilla/5.0 (iPhone; CPU iPhone OS 17_2) Safari/604.1",
          "curl/8.4.0", "python-requests/2.31.0"]

start = datetime.datetime(2024, 3, 14, 6, 0, 0)
events = []

def add(ip, path, status):
    t = start + datetime.timedelta(seconds=rng.randint(0, 16 * 3600))
    method = "POST" if path in ("/login", "/checkout") and rng.random() < 0.5 else "GET"
    size = 0 if status in (301, 304) else rng.randint(200, 48000)
    events.append((t, ip, method, path, status, size, rng.choice(agents)))

for ip, n in heavy.items():
    for _ in range(n):
        add(ip, rng.choices(paths, path_weights)[0], rng.choices([200, 304, 404, 500], [85, 8, 5, 2])[0])
for ip in normal:
    for _ in range(rng.randint(5, 40)):
        add(ip, rng.choices(paths, path_weights)[0], rng.choices([200, 301, 304, 404], [86, 3, 7, 4])[0])
for _ in range(260):
    add(scanner, rng.choice(scan_paths), rng.choices([404, 403], [92, 8])[0])

events.sort()
with open(access_path, "w") as f:
    for t, ip, method, path, status, size, agent in events:
        f.write(f'{ip} - - [{t:%d/%b/%Y:%H:%M:%S} +0000] "{method} {path} HTTP/1.1" '
                f'{status} {size} "-" "{agent}"\n')

# ---- auth.log: brute-force attempts ----------------------------------------
attackers = {"45.155.205.233": 57, "91.240.118.172": 34, "193.32.162.10": 21, "61.177.172.140": 12}
casual = {"10.0.4.17": 3, "10.0.7.91": 2, "172.16.5.4": 4, "10.0.2.33": 1}
users = ["root", "admin", "test", "ubuntu", "oracle", "postgres", "git", "deploy"]
auth = []
for ip, n in {**attackers, **casual}.items():
    for _ in range(n):
        t = start + datetime.timedelta(seconds=rng.randint(0, 16 * 3600))
        u = rng.choice(users)
        port = rng.randint(30000, 65000)
        if rng.random() < 0.4:
            auth.append((t, f"Failed password for invalid user {u} from {ip} port {port} ssh2"))
        else:
            auth.append((t, f"Failed password for {u} from {ip} port {port} ssh2"))
for _ in range(40):
    t = start + datetime.timedelta(seconds=rng.randint(0, 16 * 3600))
    ip = rng.choice(["10.0.4.17", "10.0.7.91", "10.0.1.5"])
    auth.append((t, f"Accepted publickey for student from {ip} port {rng.randint(30000, 65000)} ssh2: ED25519 SHA256:abc"))
    auth.append((t, "pam_unix(sshd:session): session opened for user student(uid=1000) by (uid=0)"))
auth.sort()
with open(auth_path, "w") as f:
    for i, (t, msg) in enumerate(auth):
        f.write(f"{t:%b %d %H:%M:%S} cloud-vm-01 sshd[{2000 + i}]: {msg}\n")

# ---- expected answers -------------------------------------------------------
ips = collections.Counter(e[1] for e in events)
fourofour = collections.Counter(e[1] for e in events if e[4] == 404)
urls = collections.Counter(e[3].split("?")[0] for e in events)
hour10 = sum(1 for e in events if e[0].hour == 10)
errors5xx = sum(1 for e in events if 500 <= e[4] <= 599)
fails = {**attackers, **casual}
brute = sorted((ip for ip, n in fails.items() if n >= 10), key=lambda ip: -fails[ip])

def out(name, text):
    with open(os.path.join(state, name), "w") as f:
        f.write(str(text) + "\n")

out("top5", "\n".join(ip for ip, _ in ips.most_common(5)))
out("unique", len(ips))
out("404ip", fourofour.most_common(1)[0][0])
out("topurl", urls.most_common(1)[0][0])
out("hour10", hour10)
out("5xx", errors5xx)
out("brute", "\n".join(brute))
