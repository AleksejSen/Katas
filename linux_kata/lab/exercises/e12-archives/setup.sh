#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P"

mkdir -p project/{src,logs,docs} docs/guides
echo 'print("shop")'   > project/src/main.py
echo 'def f(): pass'   > project/src/util.py
echo 'scratch'         > project/src/build.tmp
seq 1 2000             > project/logs/app.log
echo "# Shop"          > project/docs/README.md
echo "extra content"   > extra.txt
echo "Install guide"   > docs/guides/install.md
echo "FAQ"             > docs/faq.md

# A backup "received from another server"
mkdir -p /tmp/e12src/etc/app /tmp/e12src/var/www
echo "listen = 8080"   > /tmp/e12src/etc/app/app.conf
echo "2.7.1"           > /tmp/e12src/etc/app/version
echo "<h1>shop</h1>"   > /tmp/e12src/var/www/index.html
tar -czf received.tar.gz -C /tmp/e12src etc var
rm -rf /tmp/e12src

awk 'BEGIN { for (i = 1; i <= 50000; i++) printf "2024-05-04 line %d %s\n", i, (i % 97 == 0 ? "ERROR disk" : "INFO ok") }' > big.log
awk 'BEGIN { for (i = 1; i <= 3000; i++) printf "old %d %s\n", i, (i % 41 == 0 ? "ERROR x" : "INFO y") }' | gzip > old.log.gz

tar -czf a.tar.gz project/docs
tar -czf b.tar.gz project/logs
size=$(stat -c %s b.tar.gz); head -c $((size / 2)) b.tar.gz > b.tmp && mv b.tmp b.tar.gz   # truncated download

mkdir -p /tmp/e12zip/data /tmp/e12zip/img
echo "id,v" > /tmp/e12zip/data/q1.csv; echo "id,v" > /tmp/e12zip/data/q2.csv; echo "id" > /tmp/e12zip/top.csv
echo "notes" > /tmp/e12zip/readme.txt; head -c 500 /dev/urandom > /tmp/e12zip/img/logo.png
(cd /tmp/e12zip && zip -qr "$P/bundle.zip" .)
rm -rf /tmp/e12zip

mkdir -p site/css
echo "<h1>shop</h1>" > site/index.html
echo "body{}"        > site/css/style.css
echo "about us"      > site/about.html
touch -d '3 days ago' site/index.html site/css/style.css site/about.html
tar -cf site-backup.tar site
echo "body{color:red}" > site/css/style.css

give_to_student
