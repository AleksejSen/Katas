#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"
R=$P/app
g() { sgit -C "$R" "$@"; }
st() { cat "$STATE/$1"; }

[[ $(g rev-parse main) == "$(st main)" ]] && pass "main is unchanged" || fail "main is unchanged"
check_git "$R" "Add report generator
Add report tests" "feature/report is exactly two commits on top of main" log --reverse --format=%s main..feature/report
[[ $(g rev-parse feature/report~2) == "$(st main)" ]] && pass "... starting at main's newest commit" || fail "... starting at main's newest commit"
[[ -z $(g log --merges --format=%h main..feature/report) ]] && pass "... with no merge commits" || fail "... with no merge commits"
check_git "$R" "A report.py" "'Add report generator' adds only report.py" show --format= --name-status feature/report~1
check_git "$R" "A test_report.py" "'Add report tests' adds only test_report.py" show --format= --name-status feature/report
[[ $(g show feature/report~1:report.py) == "$(st report)" ]] && pass "report.py is the final reviewed version (no DEBUG, no typo)" || fail "report.py is the final reviewed version (no DEBUG, no typo)"
[[ $(g show feature/report:test_report.py) == "$(st test)" ]] && pass "test_report.py is the final version" || fail "test_report.py is the final version"
[[ $(sgit -C "$P/server.git" rev-parse feature/report) == "$(g rev-parse feature/report)" ]] \
    && pass "the server's feature/report is updated" || fail "the server's feature/report is updated"

finish
