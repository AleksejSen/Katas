#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs

# A repository to try repository-level (local) settings in
new_repo "$P/work"
put README.md "# Work project"
put src/main.py 'print("hello")'
save "Initial commit" README.md src/main.py

# Something to remove from the student's global config (task 10)
sgit config --global kata.remove-me yes
# A machine-wide setting to find (task 9)
git config --system kata.secret lighthouse

give_to_student
