#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"
R=$P/shop
S=$P/server.git

check_git "$S" "Initial commit
Update README
Refactor checkout
Add CI config
Add discount
Use discount in checkout" "the server's main: the team's commits, then yours" log --reverse --format=%s main
[[ -z $(sgit -C "$S" log --merges --format=%h main) ]] && pass "... one straight line, no merge commits" || fail "... one straight line, no merge commits"
tmp=$(mktemp -d)
sgit -C "$S" show main:checkout.py > "$tmp/checkout.py"
sgit -C "$S" show main:discount.py > "$tmp/discount.py"
chown -R student "$tmp"
if (cd "$tmp" && setpriv --reuid=student --regid=student --init-groups env -i PATH=/usr/bin:/bin python3 -B -c '
from checkout import total, count
assert total([10, 20]) == 30
assert total([100], 10) == 90
assert total([50, 50], pct=50) == 50
assert count([1, 2, 3]) == 3') &>/dev/null; then
    pass "checkout.py has the team's refactoring (sum, count) and your discount"
else
    fail "checkout.py has the team's refactoring (sum, count) and your discount"
fi
rm -rf "$tmp"
grep -q 'for price in items' <(sgit -C "$S" show main:checkout.py) && fail "... and no old loop" || pass "... and no old loop"
[[ $(sgit -C "$R" rev-parse main) == "$(sgit -C "$S" rev-parse main)" ]] && pass "your main is the same as the server's" || fail "your main is the same as the server's"
[[ ! -d $R/.git/rebase-merge && ! -e $R/.git/MERGE_HEAD ]] && clean_tree "$R" && pass "nothing in progress, nothing uncommitted" || fail "nothing in progress, nothing uncommitted"

finish
