#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P" || exit 1

cat > app.log <<'EOF'
2024-03-01 12:00:01 INFO api: started
2024-03-01 12:00:05 WARN db: slow query (812 ms)
2024-03-01 12:01:10 ERROR api: upstream timeout
2024-03-01 12:01:11 INFO api: retry 1
2024-03-01 12:01:12 ERROR api: upstream timeout
2024-03-01 12:02:00 INFO cache: Warning threshold reached
2024-03-01 12:03:30 ERRORS api: this is not an ERROR line by level
2024-03-01 12:04:00 warn worker: queue backlog
2024-03-01 12:05:00 ERROR db: connection refused
2024-03-01 12:01:10 ERROR api: duplicate timestamp
2024-03-01 12:06:00 INFO api: stopped
EOF
cat > people.csv <<'EOF'
name,age,city,salary
Alice,34,Berlin,5200
Bob,28,Paris,4100
Carol,45,Berlin,6100
Dave,31,Madrid,3900
Eve,30,Paris,4700
Frank,52,Oslo,7000
Grace,29,Madrid,4300
EOF
cat > app.conf <<'EOF'
# app config
host = localhost

port = 5432
# old: host = 127.0.0.1
cache_host = localhost
timeout = 30
EOF
python3 - <<'EOF'
import random
random.seed(8)
ips = ["10.0.0.5"]*41 + ["192.168.1.20"]*27 + ["10.0.0.9"]*19 + ["172.16.0.3"]*8 + ["10.0.0.77"]*5
codes = [200]*70 + [404]*15 + [500]*6 + [301]*9
random.shuffle(ips)
with open("access.log", "w") as f:
    for i, ip in enumerate(ips):
        path = random.choice(["/", "/login", "/api/v1/items", "/static/app.js", "/health"])
        f.write(f'{ip} - - [01/Mar/2024:12:{i//60:02d}:{i%60:02d} +0000] "GET {path} HTTP/1.1" {codes[i]} {random.randint(100,9000)}\n')
EOF
for i in $(seq 1 12); do starter "q$i.sh" "task $i - see: kata task e8"; done

give_to_student
