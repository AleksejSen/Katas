#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

git init -q --bare -b main "$P/server.git"
new_repo "$P/app"
put app.py "print('app')"
put README.md "# App"
save "chore: initial commit" app.py README.md
git remote add origin "$P/server.git"
git push -q -u origin main

give_to_student
