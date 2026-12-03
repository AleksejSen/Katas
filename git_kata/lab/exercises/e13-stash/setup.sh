#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

# work/: half-done work on a feature branch, and an urgent bug on main
new_repo "$P/work"
put app.py "def login():" "    pass"
put config.ini "[auth]" "enabled = no"
put bug.py "LIMIT = 10  # should be 100"
save "Initial commit" app.py config.ini bug.py
git switch -q -c feature/login
put app.py "def login(user):" "    return check(user)"
put config.ini "[auth]" "enabled = yes"
git add config.ini
put notes.txt "remember: hash the passwords"

# multi/: three stashes from earlier
new_repo "$P/multi"
put style.css "body { color: black; }" "h1 { color: black; }"
put junk.txt "junk"
save "Initial commit" style.css junk.txt
put junk.txt "junk, modified"; tick; git stash push -q -m "old junk"
put style.css "body { color: navy; }" "h1 { color: teal; }"; tick; git stash push -q -m "experiment colors"
put style.css "body { color: black; font-size: 18px; }" "h1 { color: black; }"; tick; git stash push -q -m "bigger font"

# branch/: a stash that no longer applies cleanly to main
new_repo "$P/branch"
put greet.py "print('hello')"; save "Initial commit" greet.py
git rev-parse HEAD > "$STATE/branch_base"
put greet.py "print('hello from the stash')"; tick; git stash push -q -m "new greeting"
put greet.py "print('hi')"; save "Change greeting on main" greet.py

# partial/: stash one file, keep working on the other
new_repo "$P/partial"
put a.py "A = 1"; put b.py "B = 1"; save "Initial commit" a.py b.py
put a.py "A = 2"; put b.py "B = 2"

give_to_student
