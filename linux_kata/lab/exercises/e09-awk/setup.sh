#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P"

awk 'BEGIN {
    split("North South East West", rg, " ")
    split("widget gadget gizmo sprocket doohickey", pr, " ")
    split("25 40 15 60 99", price, " ")
    print "date,region,product,qty,price"
    for (i = 1; i <= 40; i++) {
        if (i == 6)  { print "2024-05-03,North,widget"; continue }
        if (i == 23) { print "2024-05-12,East,,7"; continue }
        p = (i * 3 + int(i / 7)) % 5 + 1
        q = (i == 17) ? 31 : (i * 11) % 23 + 1
        printf "2024-05-%02d,%s,%s,%d,%d\n", int(i / 2) + 1, rg[(i * 7) % 4 + 1], pr[p], q, price[p] + i % 3
    }
}' > sales.csv

cat > processes.txt <<'EOF'
USER         PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
root           1  0.0  0.1  16912  9876 ?        Ss   08:00   0:02 /sbin/init
root         412  0.3  0.4  52344 33012 ?        Ss   08:00   0:10 /usr/sbin/sshd -D
www-data     901 12.5  2.1 812344 170000 ?       Sl   08:01   5:12 php-fpm: pool www
www-data     902  9.9  2.0 812344 165000 ?       Sl   08:01   4:59 php-fpm: pool www
mysql       1033 35.2 18.0 2100000 1450000 ?     Sl   08:01  40:01 /usr/sbin/mysqld
bob         2210 99.0  0.1   7000  1200 pts/1    R+   09:12  20:00 ./crunch --forever
alice       2301  0.0  0.0   8100  3900 pts/0    Ss   09:15   0:00 -bash
root        2400 10.1  0.5  90000 40000 ?        Ss   09:20   1:00 /usr/bin/python3 backup.py
EOF

awk 'BEGIN {
    for (i = 1; i <= 500; i++) {
        if (i % 4 == 0) ip = "203.0.113.9"
        else if (i % 7 == 0) ip = "198.51.100.23"
        else if (i % 11 == 0) ip = "192.0.2.77"
        else ip = "10.2." (i % 9) "." (i % 13 + 1)
        printf "%s - - [03/May/2024:12:%02d:%02d +0000] \"GET /p/%d HTTP/1.1\" 200 %d \"-\" \"Mozilla/5.0\"\n", ip, int(i / 60) % 60, i % 60, i % 17, (i * 389) % 9000 + 100
    }
}' > access.log

cat > config.ini <<'EOF'
[web]
host = 0.0.0.0
port = 8080

[database]
host = 10.0.3.15
port   =   5432
user = shop

[cache]
port = 6379
EOF
printf 'web01\t10.0.0.11\tfront end web server\nweb02\t10.0.0.12\tfront end web server (spare)\ndb01\t10.0.3.15\tmain PostgreSQL primary\n' > hosts.tsv

give_to_student
