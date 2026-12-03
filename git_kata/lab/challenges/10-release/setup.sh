#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"

fresh_dirs
ensure_identity

git init -q --bare -b main "$P/server.git"
new_repo "$P/lib"
put VERSION "1.4.0"
put CHANGELOG.md "# Changelog" "" "## v1.4.0" "" "### Features" "- add JSON export"
put lib.py "def export(rows): pass"
save "chore: release v1.4.0" VERSION CHANGELOG.md lib.py
tick; git tag -a v1.4.0 -m "Version 1.4.0"
n=0
for m in "feat: add CSV export" "fix: handle empty files" "docs: explain options" \
         "feat: add --quiet flag" "chore: update CI" "fix: correct exit code on error"; do
    n=$((n + 1)); echo "change $n" >> work.log; git add work.log; commit "$m"
done
git remote add origin "$P/server.git"
git push -q -u origin main v1.4.0
git rev-parse main > "$STATE/main"

give_to_student
