#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
st() { cat "$STATE/$1"; }
rev() { sgit -C "$1" rev-parse --verify -q "$2"; }

R=$P/basic
check_hash q1 "$(st basic_a)" "1 feature/a's hash before the rebase"
check_git "$R" "Initial commit
Add README
Add license
Add a
Improve a" "2-3 basic/: main is one straight line, feature/a's commits on top" log --reverse --format=%s main
[[ -z $(sgit -C "$R" log --merges --format=%h main) ]] && pass "3 ... with no merge commit" || fail "3 ... with no merge commit"
[[ -z $(rev "$R" feature/a) ]] && pass "3 feature/a is deleted" || fail "3 feature/a is deleted"

R=$P/conflict
check_cmd q4 'Add retries' "4 the commit named after >>>>>>>"
[[ ! -d $R/.git/rebase-merge && ! -d $R/.git/rebase-apply ]] && pass "5 conflict/: the rebase is finished" || fail "5 conflict/: the rebase is finished"
check_git "$R" "Add retries
Add docs" "5 feature/c: its two commits on top of main" log --reverse --format=%s main..feature/c
[[ $(rev "$R" feature/c~2) == "$(st conflict_main)" ]] && pass "5 ... directly on main's tip" || fail "5 ... directly on main's tip"
check_git "$R" "name: app
timeout: 30
retries: 3
log: info" "5 config.yml keeps main's timeout and adds retries" show feature/c:config.yml
[[ $(rev "$R" main) == "$(st conflict_main)" ]] && pass "5 main did not move" || fail "5 main did not move"

R=$P/onto
check_git "$R" "Add b
Tune b" "6 onto/: feature/b has only its own two commits on top of main" log --reverse --format=%s main..feature/b
[[ $(rev "$R" feature/b~2) == "$(st onto_main)" ]] && pass "6 ... directly on main's tip" || fail "6 ... directly on main's tip"
[[ ! -e $R/a.py ]] && sgit -C "$R" cat-file -e feature/b:b.py && ! sgit -C "$R" cat-file -e feature/b:a.py \
    && pass "6 ... without a.py from Experiment A" || fail "6 ... without a.py from Experiment A"

check_word q7 no "7 do rebased commits keep their hashes?"

finish
