#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"

fresh_dirs
ensure_identity

git init -q --bare -b main "$P/server.git"
new_repo "$P/novel"
put chapter1.md "# Chapter 1" "It was a dark and stormy night."; save "Write chapter 1" chapter1.md
git remote add origin "$P/server.git"
git push -q -u origin main

# two unpushed chapters...
put chapter2.md "# Chapter 2" "The storm did not stop."; save "Write chapter 2" chapter2.md
put chapter3.md "# Chapter 3" "Morning came at last."; save "Write chapter 3" chapter3.md
git rev-parse HEAD > "$STATE/main"

# ...an alternative ending on its own branch...
git switch -q -c alt-ending
put ending.md "# Ending" "They all lived, somehow."; save "Draft an alternative ending" ending.md
git rev-parse HEAD > "$STATE/alt"
git switch -q main

# ...and some notes put aside in a stash
put notes.txt "Character ideas:" "- a lighthouse keeper" "- a cat who knows too much"
git add notes.txt; tick; git stash push -q -m "character notes"
git show 'stash@{0}:notes.txt' > "$STATE/notes"

# Then the "cleanup":
tick; git stash drop -q
tick; git branch -q -D alt-ending
tick; git reset -q --hard origin/main

give_to_student
