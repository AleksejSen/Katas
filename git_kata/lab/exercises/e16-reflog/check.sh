#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
st() { cat "$STATE/$1"; }
rev() { sgit -C "$1" rev-parse --verify -q "$2"; }

check_cmd q1 'reset: moving to HEAD~2' "1 the reflog line of the reset"
[[ $(rev "$P/lost" main) == "$(st lost_top)" ]] && pass "2 lost/: main is back at 'Commit 4'" || fail "2 lost/: main is back at 'Commit 4'"
clean_tree "$P/lost" && [[ -f $P/lost/file4.txt ]] && pass "2 ... with the files in place" || fail "2 ... with the files in place"

[[ $(rev "$P/deleted" feature) == "$(st deleted_tip)" ]] && pass "3 deleted/: feature is back, at 'Finish feature'" || fail "3 deleted/: feature is back, at 'Finish feature'"

R=$P/amended
check_git "$R" "Restore defaults.ini" "4 amended/: the last commit is 'Restore defaults.ini'" log -1 --format=%s
[[ $(sgit -C "$R" show HEAD:defaults.ini) == "$(st defaults)" ]] \
    && pass "4 ... with defaults.ini exactly as it was before the amend" || fail "4 ... with defaults.ini exactly as it was before the amend"
clean_tree "$R" && pass "4 ... nothing left uncommitted" || fail "4 ... nothing left uncommitted"

[[ $(rev "$P/rebased" feature) == "$(st rebased_tip)" ]] && pass "5 rebased/: feature is back as before the rebase" || fail "5 rebased/: feature is back as before the rebase"
check_git "$P/rebased" "" "5 ... and the working tree is clean" status --porcelain

check_word q6 '90|90 days' "6 how long reflog entries of reachable commits are kept"
check_word q7 no "7 does git push send your reflog?"

finish
