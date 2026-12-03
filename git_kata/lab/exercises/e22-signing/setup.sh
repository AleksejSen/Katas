#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

new_repo "$P/signed"
put README.md "# Signed"; save "Initial commit" README.md
put notes.md "unsigned notes"; save "Add notes" notes.md

new_repo "$P/gpg"
put README.md "# GPG"; save "Initial commit" README.md

give_to_student
