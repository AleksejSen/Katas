#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

# A folder of notes that is not a repository yet
mkdir -p "$P/notes"
cd "$P/notes"
put README.md "# My notes"
put todo.txt "fix the bike" "call mum"
put ideas.txt "learn git" "write a blog"

give_to_student
