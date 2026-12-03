#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

ada()   { author "Ada Lovelace" ada@example.com; }
grace() { author "Grace Hopper" grace@example.com; }
linus() { author "Linus Torvalds" linus@example.com; }

new_repo "$P/app"

ada
put README.md "# App" "" "A small web app that answers requests."
put notes.md "Ideas for later:" "- caching" "- metrics"
put settings.ini "[app]" "name = app" "port = 8000" "log_level = info"
put config/app.yml "env: dev" "workers: 1"
cat > server.py <<'PY'
import sys

PORT = 8000


def load_settings(path):
    with open(path) as f:
        return f.read()


def parse(request):
    return request.split()


def respond(status, body):
    return f"{status} {body}"


def handle(request):
    parts = parse(request)
    return respond(200, parts[0])


def log(message):
    print(message, file=sys.stderr)


def main():
    print(handle("GET /"))


if __name__ == "__main__":
    main()
PY
save "Initial commit" README.md notes.md settings.ini config/app.yml server.py

grace
put deploy.sh "#!/bin/sh" "rsync -a ./ server:/srv/app/"
save "Add deploy script" deploy.sh

ada
sed -i 's/^PORT = 8000$/PORT = 8000\nTIMEOUT = 30/' server.py
save "Add timeout setting" server.py

linus
sed -i 's/answers requests/answers requests./' README.md
save "Fix typo in README" README.md

grace
put config/app.yml "env: production" "workers: 4"
put settings.ini "[app]" "name = app" "port = 80" "log_level = warning"
save "Update config for production" config/app.yml settings.ini

ada
sed -i 's/^    parts = parse(request)$/    parts = parse(request)\n    if not parts:\n        return respond(400, "empty request")/' server.py
save "Fix crash on empty request" server.py

grace
printf '\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x00\x10' > logo.png
save "Add logo" logo.png

ada
put notes.md "Ideas for later:" "- caching" "- metrics" "- a health check endpoint"
save "Add health check idea" notes.md

linus
sed -i 's/^TIMEOUT = 30$/TIMEOUT = 60/' server.py
save "Raise timeout" server.py

ada
put config/app.yml "env: production" "workers: 4" "settings: settings.ini"
sed -i 's/^def load_settings(path):$/def load_settings(path="settings.ini"):/' server.py
save "Refactor config loading" config/app.yml server.py

grace
sed -i 's/^        return f.read()$/        return f.read()\n    return ""/' server.py
save "fix: handle missing settings file" server.py

# --- uncommitted changes of every kind ---
git mv notes.md docs/notes.md 2>/dev/null || { mkdir -p docs && git mv notes.md docs/notes.md; }
chmod +x deploy.sh
printf '\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x00\x20' > logo.png
sed -i 's/A small web app/A tiny web app/' README.md
sed -i 's/^port = 80$/port = 80   /; s/^log_level = warning$/  log_level = warning/' settings.ini
sed -i 's/^    return f"{status} {body}"$/    return f"HTTP {status} {body}"/' server.py

give_to_student
