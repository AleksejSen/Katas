# Solution: log analysis

```bash
LOG=/var/log/nginx/access.log

# 1. top 5 IPs
awk '{print $1}' $LOG | sort | uniq -c | sort -rn | head -5
awk '{print $1}' $LOG | sort | uniq -c | sort -rn | head -5 | awk '{print $2}' > ~/answers/04-top-ips.txt

# 2. unique IPs
awk '{print $1}' $LOG | sort -u | wc -l > ~/answers/04-unique-ips.txt

# 3. IP with most 404s
awk '$9 == 404 {print $1}' $LOG | sort | uniq -c | sort -rn | head -1 | awk '{print $2}' > ~/answers/04-404-ip.txt

# 4. most requested path, query string removed
awk '{print $7}' $LOG | cut -d'?' -f1 | sort | uniq -c | sort -rn | head -1 | awk '{print $2}' > ~/answers/04-top-url.txt

# 5. requests in the 10 o'clock hour
grep -c ':10:[0-9][0-9]:[0-9][0-9] ' $LOG > ~/answers/04-hour10.txt
#    awk alternative: split the timestamp on ':'
#    awk '{split($4, t, ":"); if (t[2] == "10") n++} END {print n}' $LOG

# 6. 5xx errors
awk '$9 >= 500 && $9 <= 599' $LOG | wc -l > ~/answers/04-5xx.txt
#    or: awk '$9 ~ /^5/' $LOG | wc -l

# 7. SSH brute-force (≥ 10 failures), most attempts first
grep 'Failed password' /var/log/auth.log \
    | grep -oE 'from [0-9.]+' | awk '{print $2}' \
    | sort | uniq -c | sort -rn \
    | awk '$1 >= 10 {print $2}' > ~/answers/04-bruteforce.txt

# Bonus: generate firewall rules
awk '{print "iptables -A INPUT -s " $1 " -j DROP"}' ~/answers/04-bruteforce.txt
```

**One awk instead of the sort/uniq pipeline** (useful on huge files, no sorting needed):

```bash
awk '{c[$1]++} END {for (ip in c) print c[ip], ip}' $LOG | sort -rn | head -5
```
