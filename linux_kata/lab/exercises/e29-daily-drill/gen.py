#!/usr/bin/env python3
"""Make new random practice data for e29 at each `kata start`.

Usage: gen.py <practice-dir> <log-dir> <ops-home>
Prints shell variable lines (NAME=value) that setup.sh keeps in $STATE.
"""
import gzip, io, os, random, sys, tarfile, time
from collections import Counter

P, LOG, OPS = sys.argv[1:4]
R = random.Random()
NOW = time.time()
DAY = 86400


def w(path, text, mode=0o644, mtime=None):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", newline="") as f:
        f.write(text)
    os.chmod(path, mode)
    if mtime:
        os.utime(path, (mtime, mtime))


def wb(path, data, mtime):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(data)
    os.utime(path, (mtime, mtime))


def tok(n=6):
    return "".join(R.choice("abcdef0123456789") for _ in range(n))


def old(days_min=2, days_max=20):
    return NOW - R.uniform(days_min, days_max) * DAY


# ---------------------------------------------------------------- web logs
ips = set()
while len(ips) < 14:
    ips.add(f"{R.choice([10, 172, 192, 203, 198])}.{R.randint(0, 255)}.{R.randint(0, 255)}.{R.randint(1, 254)}")
IPS = sorted(ips)
PATHS = ["/", "/index.html", "/login", "/api/users", "/api/orders", "/static/app.js",
         "/static/style.css", "/admin", "/health"]
UAS = ["Mozilla/5.0 (X11; Linux x86_64)", "curl/8.5.0", "kube-probe/1.29", "Googlebot/2.1"]

# Distinct counts in each file, so "top N" lists have no ties
counts = {d: R.sample(range(3, 90), len(IPS)) for d in ("08", "07", "06")}
total = Counter()
for d in counts:
    for ip, c in zip(IPS, counts[d]):
        total[ip] += c
(top, n1), (_, n2) = total.most_common(2)
if n1 == n2:                                    # no tie for the top IP over all files
    counts["07"][IPS.index(top)] += 1


def access(day):
    hits = [ip for ip, c in zip(IPS, counts[day]) for _ in range(c)]
    R.shuffle(hits)
    secs = sorted(R.randrange(86400) for _ in hits)
    lines = []
    for ip, s in zip(hits, secs):
        st = R.choices([200, 301, 404, 500], [70, 5, 15, 10])[0]
        size = R.randint(150, 900) if st != 200 else R.randint(1000, 60000)
        if size == 404:
            size = 405
        lines.append(f'{ip} - - [{day}/Dec/2026:{s // 3600:02}:{s // 60 % 60:02}:{s % 60:02} +0000] '
                     f'"GET {R.choice(PATHS)} HTTP/1.1" {st} {size} "-" "{R.choice(UAS)}"\n')
    return "".join(lines)


w(f"{LOG}/access.log", access("08"))
w(f"{LOG}/access.log.1", access("07"))
with gzip.open(f"{LOG}/access.log.2.gz", "wt") as f:
    f.write(access("06"))

errs = ["upstream timed out (110: Connection timed out) while reading response header",
        "connect() failed (111: Connection refused) while connecting to upstream",
        'open() "/var/www/html/favicon.ico" failed (2: No such file or directory)',
        "client intended to send too large body: 20971520 bytes"]
secs = sorted(R.randrange(8 * 3600, 13 * 3600) for _ in range(R.randint(40, 80)))
w(f"{LOG}/error.log", "".join(
    f"2026/12/08 {s // 3600:02}:{s // 60 % 60:02}:{s % 60:02} [error] {R.randint(1000, 1999)}#0: "
    f"*{i + 1} {R.choice(errs)}\n" for i, s in enumerate(secs)))

# ---------------------------------------------------------------- app log
emails = R.sample(["anna", "bjorn", "cecilia", "david", "elin", "fredrik", "greta", "hugo",
                   "ida", "johan", "karin", "lars"], 7)
emails = [f"{n}@{R.choice(['example.com', 'shop.test', 'corp.example'])}" for n in emails]
MSG = {
    "INFO": [lambda: f"user {R.choice(emails)} logged in", lambda: "request served in 12ms",
             lambda: f"cache hit ratio {R.randint(60, 99)}%", lambda: f"order {R.randint(1000, 9999)} created"],
    "DEBUG": [lambda: "pool size 8, idle 3", lambda: "config reloaded"],
    "WARN": [lambda: "slow query (2300ms)", lambda: "Timeout waiting for lock, retrying",
             lambda: "disk /data at 85%"],
    "ERROR": [lambda: "db timeout after 30s", lambda: "upstream TIMEOUT on /api/orders",
              lambda: f"payment failed for {R.choice(emails)}", lambda: "cannot write /data/spool/out.tmp"],
}
COMP = {"INFO": ["api", "auth", "cache"], "DEBUG": ["db", "cache"], "WARN": ["db", "api"],
        "ERROR": ["db", "api", "auth", "io"]}
n = R.randint(150, 250)
levels = R.choices(["INFO", "DEBUG", "WARN", "ERROR"], [60, 15, 15, 10], k=n)
for i in R.sample(range(n), 3):
    levels[i] = "ERROR"
secs = sorted(R.randrange(6 * 3600, 18 * 3600) for _ in range(n))
lines = []
for lv, s in zip(levels, secs):
    lines.append(f"2026-12-08 {s // 3600:02}:{s // 60 % 60:02}:{s % 60:02} {lv} "
                 f"[{R.choice(COMP[lv])}] {R.choice(MSG[lv])()}\n")
fat = R.randrange(10, n - 5)
lines.insert(fat, lines[fat][:20] + "FATAL [core] out of memory, shutting down workers\n")
w(f"{P}/logs/app.log", "".join(lines))

# ---------------------------------------------------------------- firewall log
attackers = set()
while len(attackers) < 8:
    attackers.add(f"{R.choice([45, 91, 185, 198, 203])}.{R.randint(0, 255)}.{R.randint(0, 255)}.{R.randint(1, 254)}")
events = []
for ip, c in zip(sorted(attackers), R.sample(range(2, 30), 8)):    # distinct counts: no ties in a top 3
    for _ in range(c):
        dst = R.choice(["10.0.0.4", "10.0.0.40", "10.0.0.5"])
        events.append(f"kernel: [UFW BLOCK] IN=eth0 OUT= SRC={ip} DST={dst} PROTO=TCP "
                      f"SPT={R.randint(1024, 65535)} DPT={R.choice([22, 23, 3389, 5432])}")
for _ in range(R.randint(20, 40)):
    events.append(f"kernel: [UFW ALLOW] IN=eth0 OUT= SRC=10.0.0.{R.randint(2, 60)} "
                  f"DST={R.choice(['10.0.0.4', '10.0.0.40'])} PROTO=TCP SPT={R.randint(1024, 65535)} DPT=443")
events += ["fwupd[311]: firmware version 2.4.1 installed", "systemd[1]: Started ufw.service",
           "chronyd[402]: Selected source 0.ubuntu.pool.ntp.org"]
events.append("kernel: [UFW ALLOW] IN=eth0 OUT= SRC=10.0.0.40 DST=10.0.0.4 PROTO=TCP SPT=50000 DPT=22")
R.shuffle(events)
secs = sorted(R.randrange(86400) for _ in events)
w(f"{P}/data/firewall.log", "".join(
    f"Dec 08 {s // 3600:02}:{s // 60 % 60:02}:{s % 60:02} fw01 {e}\n" for s, e in zip(secs, events)))

# ---------------------------------------------------------------- data
regions = ["north", "south", "east", "west", "central"]
products = ["widget", "gadget", "gizmo", "doohickey"]
qty = R.sample(range(1, 1000), 120)
days = R.sample(range(1, 31), 30)
n1 = R.randint(3, 5)
once, more = days[:n1], days[n1:]          # 3-5 dates in only one row
dates = once + more * 2
dates += R.choices(more, k=len(qty) - len(dates))
R.shuffle(dates)
w(f"{P}/data/sales.csv", "date,region,product,qty,price\n" + "".join(
    f"2026-11-{d:02},{R.choice(regions)},{R.choice(products)},{q},{R.randint(5, 200)}\n"
    for d, q in zip(dates, qty)))

hosts = [f"srv-{i:02}" for i in range(1, 16)]
down = set(R.sample(hosts, R.randint(3, 6)))
w(f"{P}/data/inventory.txt", "".join(
    f"{h} 10.0.0.{int(h[4:])} {'down' if h in down else 'up'}\n" for h in hosts))

hl = [("web02", "web02"), ("loopback", "127.0.0.1"), ("ghost", "192.168.29.99"),
      ("old-db", "192.168.29.77")]
R.shuffle(hl)
hl.insert(R.randint(1, 3), ("#retired", "10.9.9.9"))
w(f"{P}/data/hosts.txt", "# name address\n" + "".join(
    ("\n" if i == 2 else "") + f"{a} {b}\n" for i, (a, b) in enumerate(hl)))

# ---------------------------------------------------------------- configs
nloc = R.randint(2, 4)
keys = [f"workers = {R.randint(2, 16)}", f"port = {R.randint(3000, 9000)}", "log_level = info",
        f"cache_url = redis://localhost:6379/{R.randint(0, 9)}", "tls = on",
        f"max_body = {R.randint(1, 50)}m"]
keys += [f"{k} = localhost" for k in ["db_host", "smtp_host", "metrics_host", "queue_host"][:nloc - 1]]
R.shuffle(keys)
body = ["# app.conf - main settings", ""]
for i, k in enumerate(keys):
    if i % 3 == 0 and i:
        body += ["", f"# section {i // 3 + 1}"]
    body.append(k)
cr = R.choice([i for i, l in enumerate(body) if " = " in l])
w(f"{P}/config/app.conf", "".join(l + ("\r\n" if i == cr else "\n") for i, l in enumerate(body)))

site = [f"server_name shop-{tok(3)}.example.com", "listen 80", "root /var/www/shop",
        f"worker_connections {R.choice([256, 512, 1024])}", f"keepalive_timeout {R.randint(5, 30)}",
        "gzip off", f"client_max_body_size {R.randint(1, 20)}m", "access_log /var/log/kata-web/access.log"]
changes = {1: "listen 443", 3: "worker_connections 2048", 4: "keepalive_timeout 65",
           5: "gzip on", 6: "client_max_body_size 50m"}
new = list(site)
for i in R.sample(sorted(changes), 2):                   # change 2 values
    new[i] = changes[i]
new.append("add_header X-Frame-Options DENY")
w(f"{P}/config/site.conf", "\n".join(site) + "\n")
w(f"{P}/config/site.conf.new", "\n".join(new) + "\n")

w(f"{P}/config/vim-me.conf", f"""# service settings
name = shop-{tok(3)}
debug = true
url = http://shop.example.com
api = http://api.example.com/v{R.randint(1, 4)}
legacy_mode = on
timeout = {R.randint(10, 90)}
""")

# ---------------------------------------------------------------- project tree
pr = f"{P}/project"
w(f"{pr}/src/main.py", "from util import run\n\nrun()\n", mtime=old())
w(f"{pr}/src/util.py", "def run():\n    print('ok')\n", mtime=old())
w(f"{pr}/src/settings.py", f"DB_HOST = 'db.internal'\n{R.choice(['db_password', 'cache_pw'])} = 'x{tok()}'\n",
  mtime=old())
w(f"{pr}/config/app.conf", "listen = 8080\n", mtime=old())
w(f"{pr}/config/db.conf", f"user = shop\ndb_password = {tok(10)}\n", mtime=old())
w(f"{pr}/config/cache.conf", "size = 256m\n" + ("db_password = none\n" if R.random() < .5 else ""), mtime=old())
w(f"{pr}/.env", f"APP_ENV=prod\ndb_password={tok(10)}\n", mtime=old())
for d in ["index", "install", "api", "faq"][:R.randint(3, 4)]:
    w(f"{pr}/docs/{d}.md", f"# {d}\n\nText for {d}.\n" * R.randint(1, 30), mtime=old())
w(f"{pr}/bin/deploy.sh", "#!/bin/bash\necho deploying\n", mode=0o644, mtime=old())
ages = R.sample([5, 9, 14, 21, 25, 40, 55, 70, 85, 120], 6)
if all(a < 30 for a in ages) or all(a > 30 for a in ages):
    ages[0], ages[1] = 12, 60
for a in ages:
    t = NOW - a * DAY - R.randrange(3600)
    name = time.strftime("app-%Y%m%d.log", time.localtime(t))
    w(f"{pr}/logs/{name}", "log line\n" * R.randint(5, 50), mtime=t)
for i in range(R.randint(2, 3)):
    wb(f"{pr}/big/dump-{i + 1}.bin", os.urandom(R.randint(1536, 4096) * 1024), old())
wb(f"{pr}/big/thumb.bin", os.urandom(R.randint(100, 600) * 1024), old())
for i in range(R.randint(3, 6)):
    w(f"{pr}/cache/tmp-{tok(4)}", "", mtime=old())
w(f"{pr}/docs/TODO.md", "", mtime=old())
newest = R.choice(["src/util.py", "config/db.conf", "docs/install.md", "bin/deploy.sh"])
os.utime(f"{pr}/{newest}", (NOW - 3600, NOW - 3600))

# ---------------------------------------------------------------- inbox, release, ops
for name in R.sample(["report 1.txt", "meeting notes.txt", "todo.txt", "q4 plan.txt", "ideas.txt"],
                     R.randint(3, 5)):
    w(f"{P}/inbox/{name}", f"{name}\n")
w(f"{P}/inbox/keep.log", "do not rename\n")

version = f"2.{R.randint(0, 20)}.{R.randint(0, 40)}"
buf = io.BytesIO()
with tarfile.open(fileobj=buf, mode="w:gz") as tf:
    for name, data in [("release/VERSION", version + "\n"), ("release/README.md", "# Release\n"),
                       ("release/bin/app", "#!/bin/sh\necho app\n"), ("release/conf/app.conf", "port = 80\n")]:
        b = data.encode()
        ti = tarfile.TarInfo(name)
        ti.size, ti.mtime, ti.mode = len(b), int(NOW - DAY), 0o755 if "bin/" in name else 0o644
        tf.addfile(ti, io.BytesIO(b))
wb(f"{P}/archives/release.tar.gz", buf.getvalue(), NOW - DAY)

remote_tok = tok(8)
w(f"{OPS}/logs/app-web02.log", f"web02 app log\nbuild token {remote_tok}\n")
w(f"{OPS}/docs/index.md", "old index\n")
w(f"{OPS}/docs/stale.md", "this page was removed\n")
os.makedirs(f"{OPS}/uploads", exist_ok=True)

# report.sh: writes to stdout and stderr
out = [f"echo 'report: start'"]
for i in range(R.randint(2, 6)):
    out.append(f"echo 'warning: check {i + 1} ({tok(4)})' >&2")
    out.append(f"echo 'item {i + 1}: ok'")
out.append("echo 'report: done'")
w(f"{P}/bin/report.sh", "#!/bin/bash\n" + "\n".join(out) + "\n", mode=0o755)
w(f"{P}/bin/healthcheck.sh", "#!/bin/bash\ncurl -fsS http://127.0.0.1:${PORT:-80}/status >/dev/null\n",
  mode=0o755)

print(f"VERSION={version}")
print(f"REMOTE_TOK={remote_tok}")
