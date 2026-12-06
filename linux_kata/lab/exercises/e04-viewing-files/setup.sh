#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

killall_path "$P/live.log"
fresh_dirs
cd "$P"

# 1000 deterministic log lines, one "checksum mismatch" at line 637
awk 'BEGIN {
    split("INFO INFO INFO DEBUG WARN INFO ERROR INFO", lv, " ")
    split("request served|cache hit|cache miss|user login|db query slow|healthcheck ok|upstream timeout|job queued", msg, "|")
    for (i = 1; i <= 1000; i++) {
        s = i * 7; h = 8 + int(s / 3600) % 10; m = int(s / 60) % 60; sec = s % 60
        text = (i == 637) ? "checksum mismatch in /srv/data/part-07" : msg[(i * 3) % 8 + 1]
        printf "2024-05-01 %02d:%02d:%02d %-5s [worker-%d] %s id=%d\n", h, m, sec, lv[(i * 5) % 8 + 1], i % 4, text, i
    }
}' > app.log

printf '%s\n' '[server]' 'host = 0.0.0.0' 'port = 8080' '' '[limits]' \
    "timeout	= 30" 'max_body = 10M' 'workers = 4' > config.ini

printf '%s\n' '[server]' 'host = 127.0.0.1' 'port = 8080' '' '[limits]' \
    'timeout = 30' 'max_body = 10M' 'workers = 2' > config.ini.bak

mkdir downloads
for f in app-1.2.tar.gz tools.deb manual.pdf; do head -c 20000 /dev/urandom > downloads/$f; done
(cd downloads && sha256sum app-1.2.tar.gz tools.deb manual.pdf > SHA256SUMS)
printf 'X' | dd of=downloads/tools.deb bs=1 seek=12345 conv=notrunc status=none   # corrupt one byte

{ head -c 3000 /dev/urandom | tr -d '\000-\037A-Za-z'; printf '\0\0FWVER=3.14.159\0\0'; head -c 3000 /dev/urandom | tr -d 'A-Za-z'; } > firmware.bin

mkdir logs
seq 1 120 | sed 's/^/auth event /'   > logs/auth.log
seq 1 75  | sed 's/^/web request /'  > logs/web.log
seq 1 33  | sed 's/^/mail queued /'  > logs/mail.log
echo "not a log" > logs/README

# cmp
head -c 4096 /dev/urandom > a.bin
cp a.bin b.bin
printf '\xff' | dd of=b.bin bs=1 seek=1500 conv=notrunc status=none

# comm
printf '%s\n' alice bob carol dave erin frank > users-2023.txt
printf '%s\n' alice carol dave grace heidi frank | sort > users-2024.txt

# diff -rq
mkdir -p site-old/css site-new/css
echo "<h1>home</h1>" | tee site-old/index.html > site-new/index.html
echo "body{}"        > site-old/css/style.css
echo "body{margin:0}" > site-new/css/style.css
echo "old about"     > site-old/about.html
echo "contact"       > site-new/contact.html

# live.log: a heartbeat every second, an ALERT every 5 seconds
cat > /usr/local/bin/kata-e04-writer <<'EOF'
#!/usr/bin/env bash
f=$1; : > "$f"; i=0
while :; do
    i=$((i + 1))
    echo "$(date +%T) heartbeat seq=$i" >> "$f"
    (( i % 5 == 0 )) && echo "$(date +%T) ALERT code=X9Z4 disk latency high" >> "$f"
    (( i % 300 == 0 )) && : > "$f"
    sleep 1
done
EOF
chmod 755 /usr/local/bin/kata-e04-writer
give_to_student
spawn student /usr/local/bin/kata-e04-writer "$P/live.log" >/dev/null
