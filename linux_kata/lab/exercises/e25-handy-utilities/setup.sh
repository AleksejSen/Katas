#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd $P

# realpath: a chain of symlinks
mkdir -p releases/v1.4.2 links
ln -s ../releases/v1.4.2 links/v1.4
ln -s v1.4 links/current

# diff / patch
cat > app.conf <<'C'
# app.conf
listen = 0.0.0.0:8080
workers = 2
log_level = debug
timeout = 30
C
cp app.conf app.conf.orig
cat > app.conf.new <<'C'
# app.conf
listen = 127.0.0.1:8080
workers = 8
log_level = info
timeout = 30
max_body = 10M
C
diff -u app.conf.orig app.conf.new | sed '1s#.*#--- a/app.conf#; 2s#.*#+++ b/app.conf#' > fix.patch
rm app.conf.new

# cmp
head -c 4096 /dev/urandom > a.bin
cp a.bin b.bin
printf '\xff' | dd of=b.bin bs=1 seek=1500 conv=notrunc status=none

# comm
printf '%s\n' alice bob carol dave erin frank > users-2023.txt
printf '%s\n' alice carol dave grace heidi frank | sort > users-2024.txt
sort -o users-2023.txt users-2023.txt

# split
seq -f 'log line %g' 1 2500 > big.log

# dd: a "firmware" with a string hidden at offset 512
head -c 2048 /dev/zero > firmware.bin
printf 'SN=KATA-7731-XQ' | dd of=firmware.bin bs=1 seek=512 conv=notrunc status=none

# base64, magic bytes
echo 'the vault code is 4-8-15-16' | base64 > secret.b64
echo hello | gzip > mystery.bin

# numfmt
printf '%s\n' 512 1536 1048576 5368709120 > sizes.txt

# iconv: a Latin-1 file
printf 'G\xf6teborg, Malm\xf6, V\xe4ster\xe5s\n' > cities-latin1.txt

# envsubst
cat > nginx.conf.tpl <<'T'
server {
    listen ${APP_PORT};
    server_name ${APP_HOST};
    root /srv/$app;
}
T

# duplicates
mkdir -p photos
head -c 3000 /dev/urandom > photos/IMG_0001.jpg
head -c 3000 /dev/urandom > photos/IMG_0002.jpg
head -c 3000 /dev/urandom > photos/IMG_0003.jpg
cp photos/IMG_0001.jpg photos/copy_of_IMG_0001.jpg
cp photos/IMG_0001.jpg photos/IMG_0001_backup.jpg
cp photos/IMG_0003.jpg photos/holiday.jpg

# diff -rq
mkdir -p site-old/css site-new/css
echo "<h1>home</h1>" | tee site-old/index.html > site-new/index.html
echo "body{}"        > site-old/css/style.css
echo "body{margin:0}" > site-new/css/style.css
echo "old about"     > site-old/about.html
echo "contact"       > site-new/contact.html

# numfmt --from
printf '%s\n' 2G 512M 10K 1 > limits.txt

# timeout
cat > /usr/local/bin/kata-forever <<'SH'
#!/bin/sh
echo "working..."
sleep 100000
SH
chmod 755 /usr/local/bin/kata-forever
give_to_student
