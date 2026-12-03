#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

new_repo "$P/obj"
put README.md "# Objects" "Everything git stores is an object."
put src/main.py "print('main')"
save "Initial commit" README.md src/main.py
git switch -q -c docs
put docs/guide.md "# Guide"
cp README.md docs/copy-of-readme.md
save "Add docs" docs/guide.md docs/copy-of-readme.md
git switch -q main
put src/util.py "def util(): pass"
save "Add util" src/util.py
tick; git merge -q --no-edit docs

give_to_student
