#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P"
mkdir -p project/{logs/archive,src/cache,web/static/cache,scripts,conf,tmp/empty_dir,data,docs}

echo "start"               > project/logs/app.log
seq 1 5000                 > project/logs/worker.log
echo "rotated"             > project/logs/archive/app-2024-01.log
echo "rotated"             > project/logs/archive/app-2023-12.log
echo "# Project"           > project/README.md
echo "docs"                > project/docs/Readme.txt
echo "web"                 > project/web/readme
echo "x = 1"               > project/src/main.py
echo "x = 1"               > project/src/main.py.bak
echo "old"                 > project/conf/app.conf.bak
printf 'db=1\nSECRET=abc\n' > project/conf/app.conf
echo 'host=x'              > project/conf/cache.conf
echo 'SECRET_KEY=zzz'      > project/conf/legacy.conf
echo 'SECRET in a txt'     > project/conf/notes.txt
printf '#!/bin/sh\necho deploy\n' > project/scripts/deploy.sh
printf '#!/bin/sh\necho backup\n' > project/scripts/backup.sh
echo "body{}"              > project/web/static/site.css
touch project/tmp/placeholder project/data/empty.csv
head -c 3145728 /dev/zero > project/data/dump.sql          # 3 MiB
head -c 1572864 /dev/zero > project/data/images.tar        # 1.5 MiB
head -c 921600  /dev/zero > project/data/small.bin         # 900 KiB
head -c 2097152 /dev/zero > "project/data/old export.csv"  # 2 MiB
ln -s ../conf/app.conf  project/src/config.link
ln -s ../conf/gone.conf project/src/missing.link
ln -s /nonexistent/file project/logs/latest.log.link
mkdir -p project/vendor/lib project/bin
echo "all: build"          > project/Makefile
echo "import os"           > project/vendor/six.py
echo "def h(): pass"       > project/vendor/lib/helper.py
printf '#!/bin/sh\necho pong\n' > project/bin/ping-helper

# Everything 10 days old by default, then the special cases
find project -exec touch -h -d '10 days ago' {} +
touch -d '40 days ago' project/logs/archive/app-2024-01.log "project/data/old export.csv"
touch -d '90 days ago' project/logs/archive/app-2023-12.log project/conf/legacy.conf
touch -d '1 day ago'   project/logs/app.log project/src/main.py
touch -d '5 hours ago' project/logs/worker.log

give_to_student
chmod 777 project/scripts/backup.sh project/tmp
chmod 666 project/conf/cache.conf
chmod 4755 project/bin/ping-helper
chown root:root project/conf/legacy.conf project/data/dump.sql
mkdir -p project/root_only && chown root:root project/root_only && touch -d '10 days ago' project/root_only
