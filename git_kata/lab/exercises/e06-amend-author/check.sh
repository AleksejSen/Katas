#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
me="$(sgit config user.name) <$(sgit config user.email)>"

R=$P/amend
check_hash q1 "$(cat "$STATE/amend_old")" "1 the hash of 'Add sarch' before you changed it"
check_git "$R" "Initial commit
Add search" "2 amend/: the last commit is now called 'Add search'" log --reverse --format=%s
check_git "$R" "A search.py
A test_search.py" "3 ... and contains search.py and test_search.py" show --format= --name-status HEAD
[[ $(sgit -C "$R" rev-parse HEAD~1) == "$(cat "$STATE/amend_base")" ]] \
    && pass "3 ... on top of the unchanged first commit" || fail "3 ... on top of the unchanged first commit"

R=$P/root
check_git "$R" "$me" "4 root/: the last commit's author is you ($me)" log -1 --format='%an <%ae>'
check_git "$R" "Add a note" "4 ... with the same message" log -1 --format=%s
[[ $(sgit -C "$R" rev-parse HEAD~1) == "$(cat "$STATE/root_base")" ]] \
    && pass "4 ... on top of the unchanged first commit" || fail "4 ... on top of the unchanged first commit"

R=$P/team
check_git "$R" "Ada Lovelace <ada@example.com> Initial commit
Grace Hopper <grace@example.com> Add a
Grace Hopper <grace@example.com> Add b
Grace Hopper <grace@example.com> Add c" "5 team/: Grace's three commits have her proper name and email" \
    log --reverse --format='%an <%ae> %s'
[[ $(sgit -C "$R" rev-parse HEAD^{tree}) == "$(cat "$STATE/team_tree")" && \
   $(sgit -C "$R" rev-parse HEAD~3) == "$(cat "$STATE/team_base")" ]] \
    && pass "5 ... same files, first commit untouched" || fail "5 ... same files, first commit untouched"

R=$P/mailmap
[[ $(sgit -C "$R" rev-parse HEAD~1) == "$(cat "$STATE/mailmap_top")" ]] \
    && pass "6 mailmap/: the old history is not rewritten" || fail "6 mailmap/: the old history is not rewritten"
check_git "$R" "Add .mailmap
A .mailmap" "6 ... one new commit 'Add .mailmap' that adds only .mailmap" show --format=%s --name-status HEAD
check_git "$R" "3 Ada Lovelace <ada@example.com>
1 Linus Torvalds <linus@example.com>" "6 git shortlog -sne shows Ada once, with 3 commits" shortlog -sne HEAD~1

check_word q7 'no' "7 does amend keep the commit's hash?"

finish
