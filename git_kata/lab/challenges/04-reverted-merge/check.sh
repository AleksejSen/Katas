#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"
R=$P/shop
g() { sgit -C "$R" "$@"; }
st() { cat "$STATE/$1"; }

g merge-base --is-ancestor "$(st main)" main && pass "main's old history is kept (nothing rewritten)" || fail "main's old history is kept (nothing rewritten)"
g merge-base --is-ancestor "$(st feature)" main && pass "the fix from feature/payments is in main" || fail "the fix from feature/payments is in main"
if g cat-file -e main:api.py && [[ $(g show main:payments.py) == "$(g show "$(st feature)":payments.py)" ]]; then
    pass "main has the whole payments feature (api.py and the fixed payments.py)"
else
    fail "main has the whole payments feature (api.py and the fixed payments.py)"
fi
check_git "$R" "def checkout(cart):
    return round(sum(cart), 2)" "main still has 'Round totals'" show main:shop.py
g log --format=%s "$(st main)..main" | grep -qE '^(Revert "Revert |Reapply ")' \
    && pass "the revert was reverted" || fail "the revert was reverted"
[[ $(sgit -C "$P/server.git" rev-parse main) == "$(g rev-parse main)" ]] && pass "main is pushed" || fail "main is pushed"
clean_tree "$R" && pass "nothing uncommitted" || fail "nothing uncommitted"

finish
