#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
R=$P/mine
S=$P/server.git
g() { sgit -C "$R" "$@"; }

if [[ ! -d $R/.git ]]; then
    fail "1 ~/practice/e15/mine is a clone of server.git"
    finish
fi
[[ $(g remote get-url origin) == *server.git ]] && pass "1 mine/ is a clone of server.git (origin)" || fail "1 mine/ is a clone of server.git (origin)"
check_cmd q2 'origin.*server\.git.*\(fetch\)' "2 git remote -v"
grep -q 'origin/develop' "$A/q3" 2>/dev/null && grep -q 'origin/old-branch' "$A/q3" \
    && pass "3 the remote-tracking branches" || fail "3 the remote-tracking branches (missing ~/answers/e15/q3?)"
[[ $(g rev-parse --abbrev-ref develop@{upstream}) == origin/develop ]] \
    && pass "4 local develop tracks origin/develop" || fail "4 local develop tracks origin/develop"

check_git "$S" "Initial commit
Add README
Add docs
Add my feature
Grace: update docs
Add second feature
Grace: add contributors" "5-8 server main: your commits and Grace's, in this order" log --reverse --format=%s main
[[ -z $(sgit -C "$S" log --merges --format=%h main) ]] && pass "7 ... one straight line, no merge commits" || fail "7 ... one straight line, no merge commits"
check_cmd q6 'rejected' "6 the line that says the push was rejected"
check_output q8 "Grace: add contributors" "8 what git log main..origin/main showed after the fetch"
[[ $(g rev-parse main) == "$(sgit -C "$S" rev-parse main)" ]] \
    && pass "8 your main is up to date with the server" || fail "8 your main is up to date with the server"
[[ $(g rev-parse --abbrev-ref feature/grace@{upstream}) == origin/feature/grace ]] \
    && pass "9 local feature/grace tracks origin/feature/grace" || fail "9 local feature/grace tracks origin/feature/grace"

[[ -z $(sgit -C "$S" branch --list old-branch) ]] && pass "10 old-branch is deleted on the server" || fail "10 old-branch is deleted on the server"
[[ -z $(g branch -r --list origin/old-branch) ]] && pass "10 origin/old-branch is pruned from your clone" || fail "10 origin/old-branch is pruned from your clone"

[[ $(g remote get-url upstream) == *upstream.git ]] && pass "11 a remote 'upstream' for upstream.git" || fail "11 a remote 'upstream' for upstream.git"
[[ $(g log -1 --format=%s upstream/main) == "Upstream: security policy" ]] \
    && pass "11 ... fetched (upstream/main exists)" || fail "11 ... fetched (upstream/main exists)"

check_git "$S" "Mine, improved" "12-13 server feature/mine ends with 'Mine, improved'" log -1 --format=%s feature/mine
check_git "$S" "Mine, improved" "13 ... and 'Mine' (the old commit) is gone from it" log --format=%s main..feature/mine
[[ $(g rev-parse --abbrev-ref feature/mine@{upstream}) == origin/feature/mine ]] \
    && pass "12 local feature/mine tracks origin/feature/mine" || fail "12 local feature/mine tracks origin/feature/mine"

finish
