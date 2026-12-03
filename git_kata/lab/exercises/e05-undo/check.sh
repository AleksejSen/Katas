#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

R=$P/soft
check_git "$R" "Initial commit
Add search feature" "1 soft/: the three wip commits are one commit 'Add search feature'" log --reverse --format=%s
[[ $(sgit -C "$R" rev-parse HEAD^{tree}) == "$(cat "$STATE/soft_tree")" ]] \
    && pass "1 ... with exactly the files of 'wip 3'" || fail "1 ... with exactly the files of 'wip 3'"

R=$P/mixed
check_git "$R" "Initial commit
Add config" "2 mixed/: history is 'Initial commit', 'Add config'" log --reverse --format=%s
check_git "$R" "A config.ini" "2 ... and 'Add config' holds only config.ini" show --format= --name-status HEAD
check_git "$R" "?? secrets.txt" "2 secrets.txt is still on disk, untracked" status --porcelain

R=$P/hard
check_hash q3 "$(cat "$STATE/hard_top")" "3 the hash of the commit you were on before the reset"
[[ $(sgit -C "$R" rev-parse HEAD) == "$(cat "$STATE/hard_good")" ]] \
    && pass "4 hard/: main is back at 'Add lives'" || fail "4 hard/: main is back at 'Add lives'"
check_git "$R" "" "4 ... and no changes are left (junk.txt gone too)" status --porcelain

R=$P/revert
[[ $(sgit -C "$R" rev-parse HEAD~1) == "$(cat "$STATE/revert_top")" ]] \
    && pass "5 revert/: the old history is unchanged, one new commit on top" \
    || fail "5 revert/: the old history is unchanged, one new commit on top"
check_git "$R" 'Revert "Change rounding"' "5 ... the new commit reverts 'Change rounding'" log -1 --format=%s
check_git "$R" "M money.py" "5 ... and changes only money.py" show --format= --name-status HEAD
[[ $(sgit -C "$R" show HEAD:money.py | tail -n1) == "    return f'{x:.2f}'" ]] \
    && pass "5 ... back to two decimals" || fail "5 ... back to two decimals"

R=$P/restore
check_git "$R" "Restore old prices" "6 restore/: the last commit is 'Restore old prices'" log -1 --format=%s
[[ $(sgit -C "$R" show HEAD:prices.csv) == "$(cat "$STATE/good_prices")" ]] \
    && pass "6 ... prices.csv is as it was in 'Add kiwi'" || fail "6 ... prices.csv is as it was in 'Add kiwi'"
[[ $(sgit -C "$R" show HEAD:shop.py) == "$(cat "$STATE/shop")" ]] \
    && pass "6 ... shop.py keeps its newest version" || fail "6 ... shop.py keeps its newest version"
clean_tree "$R" && pass "6 ... nothing left uncommitted" || fail "6 ... nothing left uncommitted"

check_word q7 soft "7 the reset mode that keeps the changes staged"
check_word q8 mixed "8 the default reset mode"
check_word q9 'revert|git revert' "9 the safe way to undo a pushed commit"

finish
