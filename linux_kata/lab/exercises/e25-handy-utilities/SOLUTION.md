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

split -l 1000 big.log part_ && ls part_*                            # 7
dd if=firmware.bin bs=1 skip=512 count=15 status=none > $A/q8       # 8
base64 -d secret.b64 > $A/q9                                        # 9
xxd -p -l 4 mystery.bin > $A/q10                                    # 10: 1f8b0800 = gzip
file mystery.bin

numfmt --to=iec < sizes.txt > $A/q11                                # 11
iconv -f latin1 -t utf-8 cities-latin1.txt > cities-utf8.txt        # 12
APP_PORT=8080 APP_HOST=app01.example.com \
    envsubst '${APP_PORT} ${APP_HOST}' < nginx.conf.tpl > nginx.conf    # 13

timeout 2 kata-forever; echo $? > $A/q14                            # 14: 124 = killed by timeout
sha256sum photos/* | sort | uniq -w64 --all-repeated=separate       # 15
sha256sum photos/* | sort | uniq -w64 -D | awk '{print $2}' | xargs -n1 basename | sort > $A/q15
echo '*/5 * * * * flock -n /var/lock/backup.lock /usr/local/bin/backup.sh' > $A/q16   # 16

numfmt --from=iec < limits.txt > $A/q17                             # 17
```
