#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

rm -rf /srv/website /srv/incoming /backup /tmp/restore
W=/srv/website
mkdir -p $W/{css,js,img,config,logs,cache/pages,cache/img} /srv/incoming /backup/mirror

echo "<h1>Welcome</h1>" > $W/index.html
echo "<h1>About</h1>" > $W/about.html
echo "<h1>Contact</h1>" > $W/contact.html
echo "body { margin: 0 }" > $W/css/main.css
echo "h1 { color: navy }" > $W/css/theme.css
echo "console.log('hi')" > $W/js/app.js
for i in 1 2 3 4; do head -c 2048 /dev/urandom > $W/img/photo$i.jpg; done
printf 'version=2.3.0\ndebug=false\n' > $W/config/app.conf
for i in $(seq 1 30); do echo "<cached $i>" > $W/cache/pages/p$i.html; done
for i in 1 2 3; do head -c 1024 /dev/urandom > $W/cache/img/c$i.bin; done
echo "error line" > $W/logs/error.log

python3 - <<'EOF'
import random
r = random.Random()
with open("/srv/website/logs/access.log", "w") as f:
    for i in range(20000):
        m = r.choices(["GET", "POST", "HEAD"], [80, 15, 5])[0]
        f.write(f'10.0.0.{r.randint(1, 254)} - - [14/Mar/2024:10:00:00 +0000] "{m} /p{r.randint(1, 50)} HTTP/1.1" 200 {r.randint(100, 9000)}\n')
EOF
grep -c POST $W/logs/access.log > "$STATE/posts"

# Release tarball with a top-level directory
R=$(mktemp -d)/release-2.4.1
mkdir -p "$R"/{config,bin,static/css,static/js,docs}
ver="2.4.$((RANDOM % 9 + 1))"
printf 'version=%s\ndebug=false\nworkers=4\n' "$ver" > "$R/config/app.conf"
echo "port=8080" > "$R/config/server.conf"
echo '#!/bin/sh' > "$R/bin/start.sh"
echo '#!/bin/sh' > "$R/bin/migrate.sh"
for i in $(seq 1 $((RANDOM % 6 + 5))); do echo "css $i" > "$R/static/css/s$i.css"; done
for i in $(seq 1 $((RANDOM % 6 + 3))); do echo "js $i" > "$R/static/js/m$i.js"; done
echo "# Release notes" > "$R/docs/CHANGELOG.md"
tar -czf /srv/incoming/release-2.4.1.tar.gz -C "$(dirname "$R")" release-2.4.1
find "$R" -type f | wc -l > "$STATE/count"
echo "$ver" > "$STATE/version"
rm -rf "$(dirname "$R")"

# Out-of-date mirror
echo "<h1>Old</h1>" > /backup/mirror/old-page.html
echo "<h1>Welcome (old)</h1>" > /backup/mirror/index.html

chown -R student:student /srv/website /srv/incoming /backup
answers_dir
