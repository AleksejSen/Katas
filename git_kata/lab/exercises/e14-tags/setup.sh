#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

git init -q --bare -b main "$P/origin.git"
new_repo "$P/proj"
put version.txt "0.9"; save "Initial commit" version.txt
git tag v0.9
put a.py "A = 1"; save "Add feature A" a.py
tick; git tag -a v1.0-rc1 -m "Release candidate"
put version.txt "1.0"; save "Release prep 1.0" version.txt
put b.py "B = 1"; save "Add feature B" b.py
put b.py "B = 2"; save "Fix bug in B" b.py
put version.txt "1.1"; save "Release prep 1.1" version.txt
put c.py "C = 1"; save "Add feature C" c.py
git remote add origin "$P/origin.git"
git push -q origin main

give_to_student
