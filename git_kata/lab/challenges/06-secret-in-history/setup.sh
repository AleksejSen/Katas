#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"

fresh_dirs
ensure_identity

git init -q --bare -b main "$P/server.git"
new_repo "$P/api"
put app.py "from config import API_KEY" "print('api')"; save "Initial commit" app.py
put config.py 'API_KEY = "sk_live_51HxYzQ8vT2kLmN4pR7sW9"' 'TIMEOUT = 30'; save "Add config" config.py
put .env "DB_PASSWORD=correct-horse-battery-staple"; save "Add local settings" .env
put users.py "def users(): return []"; save "Add users endpoint" users.py
git branch develop
tick; git tag -a v1.0 -m "Version 1.0"
put config.py 'import os' '' 'API_KEY = os.environ["API_KEY"]' 'TIMEOUT = 30'; save "Read the API key from the environment" config.py
put orders.py "def orders(): return []"; save "Add orders endpoint" orders.py
git switch -q develop
put beta.py "BETA = True"; save "Start beta features" beta.py
git switch -q main
git remote add origin "$P/server.git"
git push -q origin main develop --tags
git branch -q -u origin/main main

give_to_student
