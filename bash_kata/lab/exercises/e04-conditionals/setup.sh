#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P" || exit 1

mkdir -p files/dir files/locked
echo hello > files/readable.txt
echo hidden > files/secret.txt
: > files/empty.txt
ln -s readable.txt files/link
for i in $(seq 1 10); do starter "q$i.sh" "task $i - see: kata task e4"; done

give_to_student
chmod 000 files/secret.txt
chmod 555 files/locked
