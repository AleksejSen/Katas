#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"
R=$P/lib
S=$P/server.git
g() { sgit -C "$R" "$@"; }

check_output q1 6 "q1: the number of commits since v1.4.0"
check_git "$R" "chore: release v1.5.0" "the last commit is 'chore: release v1.5.0'" log -1 --format=%s main
[[ $(g rev-parse main~1) == "$(cat "$STATE/main")" ]] && pass "... directly on top of the old main" || fail "... directly on top of the old main"
check_git "$R" "M CHANGELOG.md
M VERSION" "... changing CHANGELOG.md and VERSION" show --format= --name-status main
check_git "$R" "1.5.0" "VERSION is 1.5.0" show main:VERSION
check_git "$R" "# Changelog
## v1.5.0
### Features
- add CSV export
- add --quiet flag
### Fixes
- handle empty files
- correct exit code on error
## v1.4.0
### Features
- add JSON export" "CHANGELOG.md has the v1.5.0 section above v1.4.0" show main:CHANGELOG.md
if [[ $(g cat-file -t refs/tags/v1.5.0 2>/dev/null) == tag && $(g rev-parse 'v1.5.0^{commit}') == "$(g rev-parse main)" && \
      $(g tag -l --format='%(contents:subject)' v1.5.0) == "Version 1.5.0" ]]; then
    pass "v1.5.0: annotated tag 'Version 1.5.0' on the release commit"
else
    fail "v1.5.0: annotated tag 'Version 1.5.0' on the release commit"
fi
[[ $(sgit -C "$S" rev-parse main) == "$(g rev-parse main)" ]] && pass "main is pushed" || fail "main is pushed"
[[ $(sgit -C "$S" rev-parse 'v1.5.0^{commit}' 2>/dev/null) == "$(g rev-parse main)" ]] && pass "v1.5.0 is pushed" || fail "v1.5.0 is pushed"
check_output q2 v1.5.0 "q2: git describe for main"

finish
