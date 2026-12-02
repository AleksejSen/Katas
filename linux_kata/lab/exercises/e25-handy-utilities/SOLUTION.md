# Solution: handy utilities

```bash
A=~/answers/e25
cd ~/practice/e25

basename /var/log/nginx/access.log.2.gz .gz > $A/q1                 # 1
dirname /var/log/nginx/access.log.2.gz > $A/q2                      # 2
realpath links/current > $A/q3                                      # 3
echo 'mktemp -d' > $A/q4                                            # 4: e.g. d=$(mktemp -d); trap 'rm -rf "$d"' EXIT

patch -p1 --dry-run < fix.patch && patch -p1 < fix.patch            # 5
diff -u app.conf.orig app.conf                                      # 6
diff -u app.conf.orig app.conf | grep -c '^[-+][^-+]' > $A/q6
cmp a.bin b.bin                                                     # 7: a.bin b.bin differ: byte 1501, line ...
cmp a.bin b.bin | awk '{print $5}' | tr -d , > $A/q7
comm -23 users-2023.txt users-2024.txt > $A/q8                      # 8

split -l 1000 big.log part_ && ls part_*                            # 9
dd if=firmware.bin bs=1 skip=512 count=15 status=none > $A/q10      # 10
base64 -d secret.b64 > $A/q11                                       # 11
xxd -p -l 4 mystery.bin > $A/q12                                    # 12: 1f8b0800 = gzip
file mystery.bin

numfmt --to=iec < sizes.txt > $A/q13                                # 13
iconv -f latin1 -t utf-8 cities-latin1.txt > cities-utf8.txt        # 14
APP_PORT=8080 APP_HOST=app01.example.com \
    envsubst '${APP_PORT} ${APP_HOST}' < nginx.conf.tpl > nginx.conf    # 15

timeout 2 kata-forever; echo $? > $A/q16                            # 16: 124 = killed by timeout
sha256sum photos/* | sort | uniq -w64 --all-repeated=separate       # 17
sha256sum photos/* | sort | uniq -w64 -D | awk '{print $2}' | xargs -n1 basename | sort > $A/q17
echo '*/5 * * * * flock -n /var/lock/backup.lock /usr/local/bin/backup.sh' > $A/q18   # 18

diff -rq site-old site-new > $A/q19                                 # 19
numfmt --from=iec < limits.txt > $A/q20                             # 20
```
