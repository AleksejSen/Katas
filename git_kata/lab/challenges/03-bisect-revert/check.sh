#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"
R=$P/pricing
g() { sgit -C "$R" "$@"; }
st() { cat "$STATE/$1"; }

check_hash q1 "$(st bad)" "q1: the commit that broke the SUMMER discount"
[[ ! -e $R/.git/BISECT_LOG ]] && pass "no bisect in progress" || fail "no bisect in progress"
[[ $(g rev-parse main~1) == "$(st top)" ]] && pass "main: the old history, plus one new commit" || fail "main: the old history, plus one new commit"
g log -1 --format=%B main | grep -q "This reverts commit $(st bad)" \
    && pass "... which reverts the culprit" || fail "... which reverts the culprit"
tmp=$(mktemp -d); g show main:price.py > "$tmp/price.py"; chown -R student "$tmp"
if (cd "$tmp" && setpriv --reuid=student --regid=student --init-groups env -i PATH=/usr/bin:/bin python3 -B -c '
from price import final_price
assert final_price(100, "SUMMER") == 80
assert final_price(100, "WINTER") == 90
assert final_price(100) == 100') &>/dev/null; then
    pass "final_price is right again on main"
else
    fail "final_price is right again on main"
fi
rm -rf "$tmp"
[[ $(sgit -C "$P/server.git" rev-parse main) == "$(g rev-parse main)" ]] && pass "the fix is pushed" || fail "the fix is pushed"

finish
