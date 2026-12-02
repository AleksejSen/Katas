#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P" || exit 1

mkdir out
printf '%s\n' web-01 web-02 db-01 cache-01 backup-01 > servers.txt
printf '%s\n' nginx curl vim git openssl htop > old.txt
printf '%s\n' git jq nginx ripgrep curl openssl tmux > new.txt
for i in $(seq 1 10); do starter "q$i.sh" "task $i - see: kata task e7"; done

give_to_student
