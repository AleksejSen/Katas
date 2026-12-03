#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

# soft/: three work-in-progress commits that belong together
new_repo "$P/soft"
put app.py "def main():" "    pass"
save "Initial commit" app.py
put search.py "def search(items, x):"
save "wip" search.py
put search.py "def search(items, x):" "    return x in items"
save "wip 2" search.py
put search.py "def search(items, x):" "    return x in items" "" "# tests: search([1, 2], 2) is True"
save "wip 3" search.py
git rev-parse HEAD^{tree} > "$STATE/soft_tree"

# mixed/: one commit that mixes a good file with one that must not be committed
new_repo "$P/mixed"
put app.py "print('app')"
save "Initial commit" app.py
put config.ini "[db]" "host = localhost"
put secrets.txt "db_password = hunter2"
save "Add config and secrets" config.ini secrets.txt

# hard/: two failed experiments and a mess on top
new_repo "$P/hard"
put game.py "score = 0"
save "Initial commit" game.py
put game.py "score = 0" "lives = 3"
save "Add lives" game.py
git rev-parse HEAD > "$STATE/hard_good"
put game.py "score = 0" "lives = 3" "gravity = -1  # experiment"
save "Try negative gravity" game.py
put game.py "score = 0" "lives = 3" "gravity = -1" "speed = 9000  # experiment"
save "Try ludicrous speed" game.py
git rev-parse HEAD > "$STATE/hard_top"
put game.py "score = 0" "lives = 3" "gravity = -1" "speed = 9000" "# half-written idea"
put junk.txt "temporary"
git add junk.txt

# revert/: published history; one commit in the middle broke the rounding
new_repo "$P/revert"
put money.py "def show(x):" "    return f'{x:.2f}'"
save "Initial commit" money.py
put README.md "# Money"
save "Add README" README.md
put money.py "def show(x):" "    return f'{x:.0f}'"
save "Change rounding" money.py
put README.md "# Money" "" "Formats amounts."
save "Describe the project" README.md
put tests.py "from money import show" "assert show(1) == '1.00'"
save "Add tests" tests.py
git rev-parse HEAD > "$STATE/revert_top"

# restore/: one file was fine three commits ago
new_repo "$P/restore"
put prices.csv "item,price" "apple,1.20" "pear,1.50" "plum,0.80"
put shop.py "print('shop')"
save "Initial commit" prices.csv shop.py
put prices.csv "item,price" "apple,1.20" "pear,1.50" "plum,0.80" "kiwi,0.60"
save "Add kiwi" prices.csv
git show HEAD:prices.csv > "$STATE/good_prices"
put prices.csv "item,price" "apple,12.0" "pear,15.0" "plum,8.0" "kiwi,6.0"
save "Convert prices" prices.csv
put shop.py "print('shop v2')"
save "Update shop" shop.py
put prices.csv "item,price" "apple,12.0" "pear,15.0" "plum,8.0" "kiwi,6.0" "fig,20.0"
save "Add fig" prices.csv
git show HEAD:shop.py > "$STATE/shop"

give_to_student
