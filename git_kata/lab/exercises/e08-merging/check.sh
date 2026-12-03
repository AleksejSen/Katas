#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
rev() { sgit -C "$1" rev-parse --verify -q "$2"; }
st() { cat "$STATE/$1"; }

R=$P/ff
[[ $(rev "$R" main) == "$(st ff_a)" ]] && pass "1 ff/: main fast-forwarded to feature/a" || fail "1 ff/: main fast-forwarded to feature/a"
check_word q2 'fast-forward' "2 the word git printed for that merge"

R=$P/three
if [[ $(sgit -C "$R" log -1 --format=%P main) == "$(st three_main) $(st three_b)" ]]; then
    pass "3 three/: a merge commit with parents main and feature/b (in that order)"
else
    fail "3 three/: a merge commit with parents main and feature/b (in that order)"
fi
check_git "$R" "Merge branch 'feature/b'" "3 ... with git's default message" log -1 --format=%s main
check_output q4 2 "4 the number of parents of a merge commit"
check_output q5 "$(sgit -C "$R" log --first-parent --format=%s main)" "5 main's own history (first parent only)"

R=$P/noff
if [[ $(sgit -C "$R" log -1 --format=%P main) == "$(st noff_main) $(st noff_c)" ]]; then
    pass "6 noff/: a merge commit although fast-forward was possible"
else
    fail "6 noff/: a merge commit although fast-forward was possible"
fi

check_cmd q7 'Not possible to fast-forward' "7 what --ff-only says in diverged/"
[[ $(sgit -C "$P/diverged" log -1 --format=%s main) == "Update app" ]] \
    && pass "7 diverged/: main did not change" || fail "7 diverged/: main did not change"

R=$P/squash
if [[ $(sgit -C "$R" log -1 --format=%P main) == "$(st squash_main)" && \
      $(sgit -C "$R" log -1 --format=%s main) == "Add feature e" && \
      $(rev "$R" "main^{tree}") == "$(st squash_tree)" ]]; then
    pass "8 squash/: one normal commit 'Add feature e' with all of feature/e"
else
    fail "8 squash/: one normal commit 'Add feature e' with all of feature/e"
fi
[[ -z $(rev "$R" feature/e) ]] && pass "8 feature/e is deleted" || fail "8 feature/e is deleted"

for b in "ff feature/a" "three feature/b" "noff feature/c"; do
    set -- $b
    [[ -z $(rev "$P/$1" "$2") ]] && pass "9 $1/: $2 is deleted" || fail "9 $1/: $2 is deleted"
done

R=$P/abort
if [[ ! -e $R/.git/MERGE_HEAD && $(rev "$R" main) == "$(st abort_main)" ]] && clean_tree "$R"; then
    pass "10 abort/: the merge is aborted, main is clean and unchanged"
else
    fail "10 abort/: the merge is aborted, main is clean and unchanged"
fi
check_cmd q10 'CONFLICT' "10 the CONFLICT line git printed"

R=$P/undo
[[ $(rev "$R" main) == "$(st undo_main)" ]] && pass "11 undo/: the merge is undone" || fail "11 undo/: the merge is undone"
clean_tree "$R" && pass "11 ... and nothing is left uncommitted" || fail "11 ... and nothing is left uncommitted"

finish
