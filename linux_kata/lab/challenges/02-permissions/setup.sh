#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

rm -rf /srv/app /srv/shared
getent group webteam >/dev/null || groupadd webteam
for u in dev1 dev2; do ensure_user $u; usermod -aG webteam $u; done

mkdir -p /srv/shared /srv/app/{uploads/avatars,uploads/docs,config,bin,tmp,public/css,public/js,logs}
echo "team notes" > /srv/shared/README.txt

for i in $(seq 1 8); do echo "avatar $i" > /srv/app/uploads/avatars/user$i.png; done
for i in $(seq 1 5); do echo "doc $i" > /srv/app/uploads/docs/report$i.pdf; done

cat > /srv/app/config/secrets.env <<'EOF'
DB_PASSWORD=sup3r-s3cret
API_KEY=ak_live_8f7d6c5b4a
EOF
echo "port=8080" > /srv/app/config/app.conf

cat > /srv/app/bin/deploy.sh <<'EOF'
#!/bin/bash
echo "Deploying app..."
EOF
echo "<h1>Hello</h1>" > /srv/app/public/index.html
echo "body{}" > /srv/app/public/css/style.css
echo "console.log(1)" > /srv/app/public/js/app.js
echo "log line" > /srv/app/logs/app.log

chown -R root:root /srv/app /srv/shared
chmod -R u=rwX,go=rX /srv/app /srv/shared
chmod 644 /srv/app/config/secrets.env /srv/app/bin/deploy.sh
chmod 755 /srv/app/tmp

# The planted problems: world-writable files with different base modes
chmod 666 /srv/app/public/index.html /srv/app/config/app.conf /srv/app/logs/app.log
chmod 777 /srv/app/public/js/app.js
chmod 646 /srv/app/uploads/docs/report3.pdf

# Remember the modes so the checker can confirm only o-w was removed
for f in /srv/app/public/index.html /srv/app/config/app.conf /srv/app/logs/app.log \
         /srv/app/public/js/app.js /srv/app/uploads/docs/report3.pdf; do
    echo "$f $(stat -c %a "$f")" >> "$STATE/ww"
done

answers_dir
