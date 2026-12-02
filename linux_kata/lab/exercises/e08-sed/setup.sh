#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P"

cat > app.conf <<'EOF'
# shop-api configuration
db_host = localhost
db_port = 5432

  # cache settings
cache_host = localhost
cache_url = redis://localhost:6379/0

log_level = info
EOF
seq 1 20 | sed 's/^/line /' > lines.txt
printf '%s\n' '# export from billing' '# generated 2024-05-02' 'id,amount,currency' \
    '1,100,SEK' '2,250,EUR' '3,75,SEK' > report.csv

cat > site.conf <<'EOF'
[server]
host = 0.0.0.0
port = 8080
debug = true

[limits]
timeout = 30
EOF

printf '%s\n' 'Torvalds, Linus' 'Hopper, Grace' 'Ritchie, Dennis' 'van Rossum, Guido' > names.txt
printf '%s\n' 'root=/var/www/old/public' 'logs=/var/log/nginx' 'cache=/var/www/old/cache /var/www/old/tmp' > paths.txt
printf '#!/bin/bash\r\necho "fixed!"\r\n' > dos.sh
chmod 755 dos.sh

cat > cert.txt <<'EOF'
subject=CN = shop.example.com
issuer=CN = Example CA
-----BEGIN CERTIFICATE-----
MIIBszCCAVmgAwIBAgIUQ0FUQ0FUQ0FUQ0FUQ0FUQ0FUQ0EwCgYIKoZIzj0EAwIw
FjEUMBIGA1UEAwwLRXhhbXBsZSBDQTAeFw0yNDA1MDEwMDAwMDBaFw0yNTA1MDEw
MDAwMDBaMBsxGTAXBgNVBAMMEHNob3AuZXhhbXBsZS5jb20=
-----END CERTIFICATE-----
notAfter=May  1 00:00:00 2025 GMT
EOF

printf '%s\n' 'a,b,c,d' '1,2,3' 'x,y' 'no commas' 'p,q,r,s,t' > data.csv
printf '%s\n' 'db_host=10.0.3.15' 'db_user=shop' 'api_key=abc=def' 'log_level=debug' > env.txt

mkdir site
for p in index about contact shop blog; do
    cat > site/$p.html <<EOF
<html><body>
<a href="http://example.com/$p">$p</a>
<img src="http://cdn.example.com/$p.png"> <a href="https://already.example.com">ok</a>
</body></html>
EOF
done
echo 'see http://example.com' > site/notes.txt
mkdir -p deploy/web deploy/db/replica
for f in deploy/app.conf deploy/web/nginx.conf deploy/db/main.conf deploy/db/replica/main.conf; do
    printf 'name=%s\nversion=1\n' "$(basename "$f" .conf)" > "$f"
done
echo 'version=1 (do not touch)' > deploy/web/README.txt

give_to_student
