#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

new_repo "$P/proj"
put app.py "VERSION = '0.1'"
save "Initial commit" app.py
put app.py "VERSION = '1.0'"
save "Release 1.0" app.py
git rev-parse HEAD > "$STATE/release"

git switch -q -c bugfix
put app.py "VERSION = '1.0'" "DEBUG = False"
save "Turn off debug" app.py
git switch -q main
git merge -q --ff-only bugfix

put README.md "# Project"
save "Add README" README.md
git rev-parse HEAD > "$STATE/main"

git switch -q -c spike
put spike.py "# an idea that did not work"
save "Try a new parser" spike.py
git rev-parse HEAD > "$STATE/spike"

git switch -q main
git switch -q -c feature/login
put login.py "def login(): pass"
save "Add login form" login.py
put login.py "def login(user): return user"
save "Check the user" login.py
git rev-parse HEAD > "$STATE/login"

give_to_student
