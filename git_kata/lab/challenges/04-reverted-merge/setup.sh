#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"

fresh_dirs
ensure_identity

git init -q --bare -b main "$P/server.git"
new_repo "$P/shop"
put shop.py "def checkout(cart):" "    return sum(cart)"; save "Initial commit" shop.py

git switch -q -c feature/payments
put payments.py "def pay(amount):" "    return charge(amount)" "" "def charge(amount):" "    return {'ok': True, 'amount': amount * 100}"
save "Add payments" payments.py
put api.py "from payments import pay" "" "def pay_endpoint(amount):" "    return pay(amount)"
save "Add payment endpoint" api.py
git switch -q main
put README.md "# Shop"; save "Add README" README.md
tick; git merge -q --no-ff -m "Merge branch 'feature/payments'" feature/payments
put shop.py "def checkout(cart):" "    return round(sum(cart), 2)"; save "Round totals" shop.py
merge=$(git log --format=%H --merges -1)
tick; git revert --no-edit -m 1 "$merge" >/dev/null   # production broke: charged 100x
put docs.md "Payments are temporarily disabled."; save "Document the outage" docs.md
git rev-parse main > "$STATE/main"

git switch -q feature/payments
put payments.py "def pay(amount):" "    return charge(amount)" "" "def charge(amount):" "    return {'ok': True, 'amount': amount}"
save "Fix: charge the real amount" payments.py
git rev-parse feature/payments > "$STATE/feature"
git switch -q main
git remote add origin "$P/server.git"
git push -q -u origin main feature/payments

give_to_student
