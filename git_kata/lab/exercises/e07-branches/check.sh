#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
R=$P/proj
rev() { sgit -C "$R" rev-parse --verify -q "$1"; }
strip() { sed 's/^[*+ ]*//' "$1" 2>/dev/null | norm | sort; }

check_output q1 feature/login "1 the branch you were on"
if [[ -f $A/q2 && $(strip "$A/q2") == "$(printf 'bugfix\nmain')" ]]; then
    pass "2 the branches merged into main"
else
    fail "2 the branches merged into main"
fi
check_output q3 2 "3 commits on feature/login that are not on main"

if [[ $(sgit -C "$R" log -1 --format=%s feature/search) == "Add search" && \
      $(rev feature/search~1) == "$(cat "$STATE/main")" ]]; then
    pass "4 feature/search: 'Add search' on top of main"
else
    fail "4 feature/search: 'Add search' on top of main"
fi
[[ $(rev hotfix) == "$(cat "$STATE/release")" ]] && pass "5 hotfix points to 'Release 1.0'" || fail "5 hotfix points to 'Release 1.0'"
[[ -z $(rev feature/login) && $(rev feature/auth) == "$(cat "$STATE/login")" ]] \
    && pass "6 feature/login is renamed to feature/auth" || fail "6 feature/login is renamed to feature/auth"
[[ -z $(rev bugfix) ]] && pass "7 bugfix is deleted" || fail "7 bugfix is deleted"
check_hash q8 "$(cat "$STATE/spike")" "8 the hash of spike's last commit"
[[ -z $(rev spike) ]] && pass "9 spike is deleted" || fail "9 spike is deleted"

check_cmd q10 'HEAD detached at' "10 what git status says in detached HEAD"
if [[ $(sgit -C "$R" log -1 --format=%s experiment-1.0) == "Experiment on 1.0" && \
      $(rev experiment-1.0~1) == "$(cat "$STATE/release")" ]]; then
    pass "11 experiment-1.0: 'Experiment on 1.0' on top of 'Release 1.0'"
else
    fail "11 experiment-1.0: 'Experiment on 1.0' on top of 'Release 1.0'"
fi
[[ $(sgit -C "$R" symbolic-ref -q --short HEAD) == main ]] && pass "12 you are on main again" || fail "12 you are on main again"
[[ $(rev main) == "$(cat "$STATE/main")" ]] && pass "12 main itself did not move" || fail "12 main itself did not move"

check_git "$R" "experiment-1.0
feature/auth
feature/search
hotfix
main" "the branches are exactly: experiment-1.0 feature/auth feature/search hotfix main" \
    branch --format='%(refname:short)'

finish
