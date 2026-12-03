#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

# base <dir>: a repo with two commits on main
base() {
    new_repo "$P/$1"
    put README.md "# $1"
    save "Initial commit" README.md
    put app.py "print('app')"
    save "Add app" app.py
}
# work <branch> <file> <n>: n commits on a new branch from main
work() {
    git switch -q -c "$1" main
    local i
    for ((i = 1; i <= $3; i++)); do
        echo "line $i" >> "$2"
        save "$1: step $i" "$2"
    done
    git switch -q main
}

# ff/: feature/a is simply ahead of main
base ff
work feature/a a.txt 2
git rev-parse feature/a > "$STATE/ff_a"

# three/: main and feature/b both moved on, different files
base three
work feature/b b.txt 2
put app.py "print('app v2')"
save "Update app" app.py
git rev-parse main > "$STATE/three_main"
git rev-parse feature/b > "$STATE/three_b"

# noff/: ahead like ff/, but the history should show the feature
base noff
work feature/c c.txt 3
git rev-parse main > "$STATE/noff_main"
git rev-parse feature/c > "$STATE/noff_c"

# diverged/: for --ff-only
base diverged
work feature/d d.txt 1
put app.py "print('app v3')"
save "Update app" app.py

# squash/: three messy commits that should land as one
base squash
work feature/e e.txt 3
git rev-parse main > "$STATE/squash_main"
git rev-parse "feature/e^{tree}" > "$STATE/squash_tree"

# abort/: this merge will conflict
base abort
git switch -q -c feature/x
put app.py "print('feature x')"
save "Change app on feature/x" app.py
git switch -q main
put app.py "print('main change')"
save "Change app on main" app.py
git rev-parse main > "$STATE/abort_main"

# undo/: a merge that should not have happened (not pushed)
base undo
work oops oops.txt 2
put app.py "print('app v4')"
save "Update app" app.py
git rev-parse main > "$STATE/undo_main"
tick; git merge -q --no-edit oops

give_to_student
