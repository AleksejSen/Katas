#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

rm -rf /etc/app /opt/legacy /usr/local/lib/.updater
find /usr/local /opt -perm -4000 -type f -delete 2>/dev/null || true

C=/etc/app
mkdir -p $C/{services,services/payments,services/users,database,cache,logging,features}
conf() { # conf <path> <lines...>
    local f=$1; shift
    printf '%s\n' "# managed by config-team" "$@" > "$f"
}
conf $C/app.conf             "name=shop" "debug=false" "workers=4"
conf $C/services/api.conf    "port=8081" "debug=true" "timeout=30"
conf $C/services/web.conf    "port=8080" "debug=false" "gzip=on"
conf $C/services/payments/stripe.conf "endpoint=https://api.example.com" "debug=true" "retries=3"
conf $C/services/payments/ledger.conf "batch=500" "debug=false"
conf $C/services/users/auth.conf "session_ttl=3600" "debug=true" "mfa=required"
conf $C/services/users/profile.conf "avatars=/srv/app/uploads" "debug=false"
conf $C/database/primary.conf "host=10.0.3.10" "port=5432" "user=shop"
conf $C/database/replica.conf "host=10.0.3.11" "port=5432" "user=shop" \
     "db_password=Pr0d-Sh0p-2024!" "debug=true"
conf $C/database/pool.conf   "min=5" "max=50" "debug=false"
conf $C/cache/redis.conf     "host=127.0.0.1" "port=6379" "debug=true"
conf $C/logging/logging.conf "level=info" "debug=false" "format=json"
conf $C/features/flags.conf  "new_checkout=true" "dark_mode=false" "debug_toolbar=true"
conf $C/services/api.conf.example "port=8081" "debug=true" "# db_password=changeme"
conf $C/database/primary.conf.example "host=localhost" "db_password=" "debug=true"

# Everything old, except two recently changed files
find $C -type f -exec touch -d "40 days ago" {} +
touch -d "3 hours ago" $C/database/replica.conf
touch -d "20 hours ago" $C/features/flags.conf
find $C -type f -mmin -1440 | sort > "$STATE/recent"

grep -rl --include='*.conf' 'debug=true' $C | sort > "$STATE/debugfiles"
for f in $(cat "$STATE/debugfiles"); do
    sed 's/^debug=true$/debug=false/' "$f" | md5sum | cut -d' ' -f1
done > "$STATE/debugsums"
md5sum $C/*/*.example > "$STATE/examples"

# Planted SUID copy of a shell-capable binary, hidden in a dot directory
mkdir -p /usr/local/lib/.updater
cp /usr/bin/find /usr/local/lib/.updater/sync-helper
chmod 4755 /usr/local/lib/.updater/sync-helper
echo /usr/local/lib/.updater/sync-helper > "$STATE/suid"

# Orphaned files: UIDs with no account
mkdir -p /opt/legacy/{data,scripts}
for i in $(seq 1 7); do echo "row $i" > /opt/legacy/data/export$i.csv; done
for i in 1 2 3; do echo "#!/bin/sh" > /opt/legacy/scripts/job$i.sh; done
echo "readme" > /opt/legacy/README
chown 4242:4242 /opt/legacy/data/export{1,2,3,4,5}.csv /opt/legacy/scripts/job{1,2}.sh
chown 4343 /opt/legacy/scripts/job3.sh
find /opt/legacy -nouser | wc -l > "$STATE/nouser"
find /opt/legacy -nouser > "$STATE/nouserfiles"

answers_dir
