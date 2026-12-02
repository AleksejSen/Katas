#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
systemctl stop cron &>/dev/null || true
pkill -x cron 2>/dev/null || true
rm -f /etc/logrotate.d/kata-shop
date +%s > "$STATE/started"     # for task 17: only log lines after this count
apt-mark unhold figlet &>/dev/null || true
dpkg -s figlet &>/dev/null && apt-get remove -y -qq figlet >/dev/null 2>&1

# auth log: failed passwords from a few IPs, distinct counts
awk 'BEGIN {
    split("203.0.113.5 198.51.100.7 192.0.2.44 203.0.113.99", ip, " ")
    for (i = 1; i <= 120; i++) {
        t = sprintf("May  4 %02d:%02d:%02d", 10 + int(i / 60), i % 60, (i * 7) % 60)
        if (i % 2 == 0)       a = ip[1]
        else if (i % 3 == 0)  a = ip[2]
        else if (i % 5 == 0)  a = ip[3]
        else                  a = ""
        if (a != "")
            printf "%s cloud-vm-01 sshd[%d]: Failed password for %s from %s port %d ssh2\n", t, 1000 + i, (i % 4 ? "root" : "invalid user admin"), a, 40000 + i
        else
            printf "%s cloud-vm-01 sshd[%d]: Accepted publickey for student from 10.0.0.2 port %d ssh2\n", t, 1000 + i, 50000 + i
    }
}' > /var/log/kata-auth.log
chown root:adm /var/log/kata-auth.log
chmod 640 /var/log/kata-auth.log

# app logs, current + rotated
D=/var/log/kata-shop
rm -rf $D && mkdir -p $D
gen() {  # gen <day> <count> <error-every>
    awk -v d="$1" -v n="$2" -v e="$3" 'BEGIN { for (i = 1; i <= n; i++)
        printf "2024-05-%02d %02d:%02d:00 %s request %d\n", d, int(i / 60) % 24, i % 60, (i % e == 0 ? "ERROR payment failed" : "INFO ok"), i }'
}
gen 2 400 37 | gzip > $D/app.log.2.gz
gen 3 300 23 > $D/app.log.1
gen 4 200 51 > $D/app.log
chmod 644 $D/*

give_to_student
