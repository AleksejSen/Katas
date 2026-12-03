#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"
R=$P/novel
g() { sgit -C "$R" "$@"; }
st() { cat "$STATE/$1"; }

[[ $(g rev-parse main) == "$(st main)" ]] && pass "main has chapters 2 and 3 again" || fail "main has chapters 2 and 3 again"
[[ $(sgit -C "$P/server.git" rev-parse main) == "$(st main)" ]] && pass "... and they are pushed" || fail "... and they are pushed"
[[ $(g rev-parse --verify -q alt-ending) == "$(st alt)" ]] && pass "alt-ending is back, at its draft commit" || fail "alt-ending is back, at its draft commit"
if [[ $(g show rescued-notes:notes.txt 2>/dev/null) == "$(st notes)" ]]; then
    pass "rescued-notes has notes.txt committed, exactly as stashed"
else
    fail "rescued-notes has notes.txt committed, exactly as stashed"
fi
[[ $(g branch --show-current) == main ]] && pass "you are on main" || fail "you are on main"
clean_tree "$R" && pass "nothing uncommitted" || fail "nothing uncommitted"

finish
