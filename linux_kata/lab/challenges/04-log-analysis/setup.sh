#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

mkdir -p /var/log/nginx
python3 "$(dirname "$0")/gen_logs.py" /var/log/nginx/access.log /var/log/auth.log "$STATE"
chmod 644 /var/log/nginx/access.log /var/log/auth.log

answers_dir
