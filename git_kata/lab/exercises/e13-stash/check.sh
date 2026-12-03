#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
st() { cat "$STATE/$1"; }

R=$P/work
check_git "$R" "Fix urgent bug" "2 work/: main has the commit 'Fix urgent bug'" log -1 --format=%s main
check_git "$R" "LIMIT = 100" "2 ... which sets LIMIT = 100" show main:bug.py
check_git "$R" "Initial commit" "2 feature/login has no new commits" log --format=%s feature/login
[[ $(sgit -C "$R" branch --show-current) == feature/login ]] && pass "3 you are back on feature/login" || fail "3 you are back on feature/login"
check_git "$R" " M app.py
M  config.ini
?? notes.txt" "3 the work is back: config.ini staged, app.py not staged, notes.txt untracked" status --porcelain
check_git "$R" "" "3 the stash list is empty again" stash list

R=$P/multi
check_output q4 "stash@{1}" "4 the stash 'experiment colors'"
[[ $(cat "$R/style.css") == $'body { color: navy; }\nh1 { color: teal; }' ]] \
    && pass "5 multi/: style.css has the experiment's colors" || fail "5 multi/: style.css has the experiment's colors"
check_git "$R" "On main: bigger font
On main: experiment colors" "5 stashes left: 'bigger font' and 'experiment colors' (old junk dropped)" stash list --format=%s
big=$(sgit -C "$R" stash list --format='%gd %s' | grep 'bigger font' | cut -d' ' -f1)
[[ -n $big ]] || big='stash@{0}'
check_output q6 "$(sgit -C "$R" stash show --name-only "$big")" "6 the files changed in 'bigger font'"

R=$P/branch
if [[ $(sgit -C "$R" rev-parse fix-from-stash~0) == "$(st branch_base)" || \
      $(sgit -C "$R" rev-parse fix-from-stash~1) == "$(st branch_base)" ]]; then
    pass "7 branch/: fix-from-stash starts where the stash was made"
else
    fail "7 branch/: fix-from-stash starts where the stash was made"
fi
[[ $(sgit -C "$R" show fix-from-stash:greet.py) == "print('hello from the stash')" || \
   ( $(sgit -C "$R" branch --show-current) == fix-from-stash && $(cat "$R/greet.py") == "print('hello from the stash')" ) ]] \
    && pass "7 ... with the stashed greeting" || fail "7 ... with the stashed greeting"
check_git "$R" "" "7 the stash is gone" stash list

R=$P/partial
check_git "$R" "b.py" "8 partial/: the stash holds only b.py" stash show --name-only
check_git "$R" " M a.py" "8 ... and a.py is still changed" status --porcelain

finish
