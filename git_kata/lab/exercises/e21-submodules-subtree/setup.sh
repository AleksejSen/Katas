#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

# lib.git: a library with releases
new_repo "$STATE/lib"
put lib.py "VERSION = '1.0'"; save "Library 1.0" lib.py
tick; git tag -a v1.0 -m "Version 1.0"
put lib.py "VERSION = '1.1'"; save "Library 1.1" lib.py
tick; git tag -a v1.1 -m "Version 1.1"
put lib.py "VERSION = '1.2-dev'"; save "Start 1.2" lib.py
git clone -q --bare "$STATE/lib" "$P/lib.git"

# docs.git: documentation kept in its own repository
new_repo "$STATE/docs"
put guide.md "# Guide"; save "Write the guide" guide.md
git switch -q -c next
put faq.md "# FAQ"; save "Add FAQ" faq.md
git switch -q main
git clone -q --bare "$STATE/docs" "$P/docs.git"

# team-app.git: a project that already uses lib as a submodule
new_repo "$STATE/team"
put app.py "import lib"; save "Initial commit" app.py
git submodule -q add "$P/lib.git" vendor/lib
git -C vendor/lib checkout -q v1.1
git add vendor/lib && commit "Add lib 1.1"
git clone -q --bare "$STATE/team" "$P/team-app.git"
rm -rf "$STATE/lib" "$STATE/docs" "$STATE/team"

# app/: your project
new_repo "$P/app"
put app.py "print('app')"; save "Initial commit" app.py

git -C "$P/lib.git" rev-parse 'v1.0^{commit}' > "$STATE/v10"
git -C "$P/lib.git" rev-parse 'v1.1^{commit}' > "$STATE/v11"
give_to_student
