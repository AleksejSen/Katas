#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P"
mkdir -p inbox/old_project/src inbox/tmp/cache/deep
for i in 1 2 3; do head -c $((i * 1000)) /dev/urandom > inbox/photo$i.jpg; done
touch inbox/diagram.png inbox/notes.md inbox/-dangerous inbox/keep.txt
echo "agenda: tidy the server" > inbox/notes.md
echo "spaces are annoying" > "inbox/my file with spaces.txt"
for m in 01 02 03 04; do echo "report $m" > inbox/report-2024-$m.txt; done
echo 'print("hi")' > inbox/old_project/src/main.py
echo "# Old project" > inbox/old_project/README.md
chmod 640 inbox/old_project/README.md
touch -d '2020-06-15 09:30' inbox/old_project/README.md inbox/old_project/src/main.py
touch inbox/tmp/a.tmp inbox/tmp/cache/b.tmp inbox/tmp/cache/deep/c.tmp
echo "the original content" > original.txt
mkdir batch
for i in 1 2 3; do echo "draft $i" > batch/draft$i.txt; done
touch batch/keep.md "batch/summer trip.png" "batch/old red car.png"
for i in 1 2 3; do touch batch/IMG_000$i.jpg; done

give_to_student
