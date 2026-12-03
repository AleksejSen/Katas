#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

# pick/: two fixes on develop are needed on the release branch
new_repo "$P/pick"
put parser.py "def parse(s):" "    return s.split(',')"
put docs.md "Parsre splits on commas."
save "Release 1.0" parser.py docs.md
git branch release-1.x
git switch -q -c develop
put x.py "x = 1"; save "Add feature X" x.py
put parser.py "def parse(s):" "    if not s:" "        return []" "    return s.split(',')"; save "Fix crash in parser" parser.py
put y.py "y = 1"; save "Add feature Y" y.py
put docs.md "Parser splits on commas."; save "Fix typo in docs" docs.md
git rev-parse release-1.x > "$STATE/pick_release"
git log --format=%H --grep='^Fix crash in parser$' > "$STATE/pick_fix1"
git log --format=%H --grep='^Fix typo in docs$' > "$STATE/pick_fix2"
git switch -q release-1.x

# range/: three consecutive commits from feature go to main, the rest don't
new_repo "$P/range"
put README.md "# Range"; save "Initial commit" README.md
git switch -q -c feature
put a.txt "a"; save "Step 1" a.txt
put b.txt "b"; save "Step 2" b.txt
put c.txt "c"; save "Step 3" c.txt
put d.txt "d"; save "Step 4 (not ready)" d.txt
git switch -q main
put main.txt "main"; save "Work on main" main.txt
git rev-parse main > "$STATE/range_main"

# conflict/: the fix does not apply cleanly on the old branch
new_repo "$P/conflict"
put app.cfg "timeout = 10" "retries = 1"; save "Release 2.0" app.cfg
git branch release-2.x
put app.cfg "timeout = 10" "retries = 1" "verbose = no"; save "Add verbose option" app.cfg
put app.cfg "timeout = 30" "retries = 1" "verbose = no"; save "Raise timeout to 30" app.cfg
git switch -q release-2.x
put app.cfg "timeout = 10" "retries = 5"; save "More retries on 2.x" app.cfg
git rev-parse release-2.x > "$STATE/conflict_release"

# nocommit/: two fixes, backported as one commit
new_repo "$P/nocommit"
put a.py "A = 0"; put b.py "B = 0"; save "Release 3.0" a.py b.py
git branch release-3.x
put a.py "A = 1"; save "Fix A" a.py
put new.py "N = 1"; save "Add new thing" new.py
put b.py "B = 1"; save "Fix B" b.py
git switch -q release-3.x
git rev-parse release-3.x > "$STATE/nocommit_release"

give_to_student
