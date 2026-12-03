#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
st() { cat "$STATE/$1"; }
rev() { sgit -C "$1" rev-parse --verify -q "$2"; }

R=$P/pick
check_git "$R" "Release 1.0
Fix crash in parser
Fix typo in docs" "1-2 pick/: release-1.x has the two fixes, in order" log --reverse --format=%s release-1.x
[[ $(rev "$R" release-1.x~2) == "$(st pick_release)" ]] && pass "1-2 ... on top of the old release-1.x" || fail "1-2 ... on top of the old release-1.x"
for n in 1 2; do
    h=$(st pick_fix$n)
    sgit -C "$R" log -1 --format=%B "release-1.x~$((2 - n))" | grep -q "cherry picked from commit $h" \
        && pass "$n fix $n records where it came from (-x)" || fail "$n fix $n records where it came from (-x)"
done
check_output q3 "$(sgit -C "$R" cherry -v release-1.x develop | grep '^+')" "3 the develop commits not yet on release-1.x"

R=$P/range
check_git "$R" "Initial commit
Work on main
Step 1
Step 2
Step 3" "4 range/: main got Step 1-3, not Step 4" log --reverse --format=%s main

R=$P/conflict
check_git "$R" "Raise timeout to 30" "5 conflict/: the fix is on release-2.x" log -1 --format=%s release-2.x
[[ $(rev "$R" release-2.x~1) == "$(st conflict_release)" ]] && pass "5 ... as one new commit" || fail "5 ... as one new commit"
check_git "$R" "timeout = 30
retries = 5" "5 app.cfg: the new timeout, 2.x's retries, no verbose" show release-2.x:app.cfg
[[ ! -e $R/.git/CHERRY_PICK_HEAD ]] && clean_tree "$R" && pass "5 the cherry-pick is finished" || fail "5 the cherry-pick is finished"

R=$P/nocommit
check_git "$R" "Backport fixes" "6 nocommit/: one commit 'Backport fixes'" log -1 --format=%s release-3.x
[[ $(rev "$R" release-3.x~1) == "$(st nocommit_release)" ]] && pass "6 ... directly on the old release-3.x" || fail "6 ... directly on the old release-3.x"
check_git "$R" "M a.py
M b.py" "6 ... containing both fixes and nothing else" show --format= --name-status release-3.x

finish
