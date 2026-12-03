#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

# amend/: the last commit has a typo and is missing a file
new_repo "$P/amend"
put app.py "import search"
save "Initial commit" app.py
git rev-parse HEAD > "$STATE/amend_base"
put search.py "def search(items, x):" "    return x in items"
save "Add sarch" search.py
git rev-parse HEAD > "$STATE/amend_old"
put test_search.py "from search import search" "assert search([1], 1)"

# root/: the last commit was made as root by mistake
new_repo "$P/root"
put notes.md "# Notes"
save "Initial commit" notes.md
git rev-parse HEAD > "$STATE/root_base"
author root root@localhost
put notes.md "# Notes" "- remember the milk"
save "Add a note" notes.md

# team/: Grace's last three commits have the wrong name and email
new_repo "$P/team"
author "Ada Lovelace" ada@example.com
put README.md "# Team"
save "Initial commit" README.md
git rev-parse HEAD > "$STATE/team_base"
author grace grace@laptop.local
put a.txt "a"; save "Add a" a.txt
put b.txt "b"; save "Add b" b.txt
put c.txt "c"; save "Add c" c.txt
git rev-parse HEAD^{tree} > "$STATE/team_tree"

# mailmap/: published history where people used several names
new_repo "$P/mailmap"
author "Ada Lovelace" ada@example.com
put x "1"; save "One" x
author ada ada@old-laptop.example
put x "2"; save "Two" x
author "Linus Torvalds" linus@example.com
put x "3"; save "Three" x
author "A. Lovelace" ada@example.com
put x "4"; save "Four" x
git rev-parse HEAD > "$STATE/mailmap_top"

give_to_student
