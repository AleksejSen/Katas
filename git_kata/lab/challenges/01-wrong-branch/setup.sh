#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"

fresh_dirs
ensure_identity

git init -q --bare -b main "$P/server.git"
new_repo "$P/shop"
put shop.py "print('shop')"; save "Initial commit" shop.py
put search.py "def search(q): return []"; save "Add search stub" search.py
git remote add origin "$P/server.git"
git push -q -u origin main
git rev-parse main > "$STATE/main"

git switch -q -c feature/search
put search.py "def search(q):" "    return [x for x in ITEMS if q in x]"; save "Search: filter items" search.py
git push -q -u origin feature/search
git rev-parse feature/search > "$STATE/search"
git switch -q main

# ... and then everything went onto main by mistake
put index.txt "apple" "pear"; save "Search: add index" index.txt
put cart.py "class Cart:" "    pass"; save "Cart: add Cart class" cart.py
put cart.py "class Cart:" "    def __init__(self):" "        self.items = []"; save "Cart: store items" cart.py
put cart.py "class Cart:" "    def __init__(self):" "        self.items = []" "" "    def add(self, item):" "        self.items.append(item)"
save "Cart: add items" cart.py
# unfinished work on top, not committed
put cart.py "class Cart:" "    def __init__(self):" "        self.items = []" "" "    def add(self, item):" "        self.items.append(item)" "" "    def total(self):  # WIP"

give_to_student
