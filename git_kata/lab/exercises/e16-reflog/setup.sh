#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

# lost/: a reset --hard threw away two commits
new_repo "$P/lost"
for n in 1 2 3 4; do put "file$n.txt" "$n"; save "Commit $n" "file$n.txt"; done
git rev-parse HEAD > "$STATE/lost_top"
tick; git reset -q --hard HEAD~2

# deleted/: a branch was force-deleted
new_repo "$P/deleted"
put README.md "# App"; save "Initial commit" README.md
git switch -q -c feature
put f.py "f = 1"; save "Start feature" f.py
put f.py "f = 2"; save "Finish feature" f.py
git rev-parse HEAD > "$STATE/deleted_tip"
tick; git switch -q main
tick; git branch -q -D feature

# amended/: an amend dropped a file that should have stayed
new_repo "$P/amended"
put app.py "print('app')"; save "Initial commit" app.py
put settings.ini "[app]" "theme = dark"
put defaults.ini "[defaults]" "language = en" "timezone = UTC"
save "Add config" settings.ini defaults.ini
git show HEAD:defaults.ini > "$STATE/defaults"
git rm -q defaults.ini
tick; git commit -q --amend --no-edit

# rebased/: feature was rebased, and that was a mistake
new_repo "$P/rebased"
put app.py "v = 1"; save "Initial commit" app.py
git switch -q -c feature
put x.py "x = 1"; save "Feature work 1" x.py
put x.py "x = 2"; save "Feature work 2" x.py
git rev-parse HEAD > "$STATE/rebased_tip"
git switch -q main
put app.py "v = 2  # experimental, not for feature"; save "Experimental main change" app.py
git switch -q feature
tick; git rebase -q main

give_to_student
