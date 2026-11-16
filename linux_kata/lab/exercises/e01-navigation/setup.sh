#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P"

# An application tree with a few dead ends
mkdir -p srv/app/releases/{v1,v2,v3}/{assets/{img,css,js},bin,lib} \
         srv/app/shared/{config,logs,uploads} \
         srv/app/releases/v1/assets/img/{old,new,thumbs} \
         srv/app/releases/v2/assets/img/{old,new} \
         project/{src,docs} data
echo "You found it!" > srv/app/releases/v1/assets/img/old/treasure.txt
echo "not here"      > srv/app/releases/v2/assets/img/old/README
ln -s releases/v3 srv/app/current
for v in v1 v2 v3; do
    echo "#!/bin/sh"          > srv/app/releases/$v/bin/start
    echo "version=$v"         > srv/app/releases/$v/VERSION
    echo "body{}"             > srv/app/releases/$v/assets/css/site.css
    echo "console.log(1)"     > srv/app/releases/$v/assets/js/app.js
done
echo "db_host=10.0.0.5"   > srv/app/shared/config/app.conf
echo "secret=hunter2"     > srv/app/shared/config/.env
touch srv/app/shared/uploads/.keep

# Logs with distinct modification times
for f in access.log error.log app.log worker.log cron.log; do echo "$f" > srv/app/shared/logs/$f; done
touch -d '2024-03-01 10:00' srv/app/shared/logs/access.log
touch -d '2024-03-05 08:00' srv/app/shared/logs/error.log
touch -d '2024-03-07 23:59' srv/app/shared/logs/worker.log
touch -d '2024-03-02 12:00' srv/app/shared/logs/app.log
touch -d '2024-02-28 00:00' srv/app/shared/logs/cron.log

# project/ with hidden entries
touch project/README.md project/Makefile project/.gitignore project/.env.example
mkdir project/.git

# data/ with distinct sizes
head -c 2000   /dev/zero > data/small.dat
head -c 900000 /dev/zero > data/big.dat
head -c 50000  /dev/zero > data/medium.dat
head -c 300000 /dev/zero > data/large.dat
echo "hidden"           > data/.cache

give_to_student
