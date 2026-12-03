#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"

fresh_dirs
ensure_identity

git init -q --bare -b main "$P/server.git"
new_repo "$STATE/seed"
put checkout.py "def total(items):" "    s = 0" "    for price in items:" "        s += price" "    return s"
put README.md "# Shop"
save "Initial commit" checkout.py README.md
git push -q "$P/server.git" main

# your clone, with two commits you haven't pushed yet
git clone -q "$P/server.git" "$P/shop"
cd "$P/shop"
put discount.py "def discount(total, pct):" "    return total * (100 - pct) / 100"
save "Add discount" discount.py
put checkout.py "from discount import discount" "" "" "def total(items, pct=0):" "    s = 0" "    for price in items:" "        s += price" "    return discount(s, pct)"
save "Use discount in checkout" checkout.py

# meanwhile, the team pushed three commits
cd "$STATE/seed"
author "Grace Hopper" grace@example.com
put README.md "# Shop" "" "Run the tests with: python3 -m pytest"; save "Update README" README.md
put checkout.py "def total(items):" "    return sum(items)" "" "" "def count(items):" "    return len(items)"; save "Refactor checkout" checkout.py
put ci.yml "test: python3 -m pytest"; save "Add CI config" ci.yml
git push -q "$P/server.git" main
rm -rf "$STATE/seed"

give_to_student
