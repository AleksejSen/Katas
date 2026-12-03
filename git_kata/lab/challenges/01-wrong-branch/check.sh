#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"
R=$P/shop
g() { sgit -C "$R" "$@"; }
st() { cat "$STATE/$1"; }

[[ $(g rev-parse main) == "$(st main)" ]] && pass "main is back where origin/main is" || fail "main is back where origin/main is"
[[ $(sgit -C "$P/server.git" rev-parse main) == "$(st main)" ]] && pass "nothing wrong was pushed to the server's main" || fail "nothing wrong was pushed to the server's main"

check_git "$R" "Cart: add Cart class
Cart: store items
Cart: add items" "feature/cart has the three cart commits, in order" log --reverse --format=%s main..feature/cart
[[ $(g rev-parse feature/cart~3) == "$(st main)" ]] && pass "feature/cart starts at main" || fail "feature/cart starts at main"
[[ -z $(g log --format=%h main..feature/cart -- index.txt) ]] && pass "feature/cart has no search commit" || fail "feature/cart has no search commit"

check_git "$R" "Search: add index" "feature/search ends with 'Search: add index'" log -1 --format=%s feature/search
[[ $(g rev-parse feature/search~1) == "$(st search)" ]] && pass "... directly on top of its old commit" || fail "... directly on top of its old commit"
[[ -z $(g log --format=%h feature/search -- cart.py) ]] && pass "feature/search has no cart commits" || fail "feature/search has no cart commits"
[[ $(sgit -C "$P/server.git" rev-parse feature/search) == "$(g rev-parse feature/search)" ]] \
    && pass "feature/search is pushed" || fail "feature/search is pushed"

[[ $(g branch --show-current) == feature/cart ]] && pass "you are on feature/cart" || fail "you are on feature/cart"
check_git "$R" " M cart.py" "the unfinished total() is still uncommitted in cart.py" status --porcelain
grep -q 'def total(self):  # WIP' "$R/cart.py" && pass "... with its content intact" || fail "... with its content intact"

finish
