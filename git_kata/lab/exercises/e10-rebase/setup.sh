#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

# basic/: feature/a started from an older main
new_repo "$P/basic"
put app.py "print('app')"; save "Initial commit" app.py
git switch -q -c feature/a
put a.py "a = 1"; save "Add a" a.py
put a.py "a = 2"; save "Improve a" a.py
git rev-parse HEAD > "$STATE/basic_a"
git switch -q main
put README.md "# App"; save "Add README" README.md
put LICENSE "MIT"; save "Add license" LICENSE
git rev-parse main > "$STATE/basic_main"

# conflict/: one of feature/c's commits clashes with main
new_repo "$P/conflict"
put config.yml "name: app" "timeout: 10" "log: info"; save "Initial commit" config.yml
git switch -q -c feature/c
put config.yml "name: app" "timeout: 20" "retries: 3" "log: info"; save "Add retries" config.yml
put docs.md "# Docs"; save "Add docs" docs.md
git switch -q main
put config.yml "name: app" "timeout: 30" "log: info"; save "Raise timeout" config.yml
git rev-parse main > "$STATE/conflict_main"

# onto/: feature/b was started on top of feature/a, which will never be merged
new_repo "$P/onto"
put app.py "print('app')"; save "Initial commit" app.py
git switch -q -c feature/a
put a.py "experimental"; save "Experiment A" a.py
git switch -q -c feature/b
put b.py "b = 1"; save "Add b" b.py
put b.py "b = 2"; save "Tune b" b.py
git switch -q main
put README.md "# App"; save "Add README" README.md
git rev-parse main > "$STATE/onto_main"

give_to_student
