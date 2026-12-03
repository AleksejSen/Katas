#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"
R=$P/tool
g() { sgit -C "$R" "$@"; }
st() { cat "$STATE/$1"; }
names() { g show --format= --name-only "$1" | sort | paste -sd' '; }

check_git "$R" "Initial commit
Fix parser crash on empty input
Add --verbose flag
Reformat README" "the history: three focused commits instead of 'Big update'" log --reverse --format=%s main
[[ $(g rev-parse main~3) == "$(st base)" ]] && pass "... on top of the unchanged first commit" || fail "... on top of the unchanged first commit"
[[ $(g rev-parse 'main^{tree}') == "$(st tree)" ]] && pass "the final files are exactly those of 'Big update'" || fail "the final files are exactly those of 'Big update'"

d1=$(g show --format= main~2)
[[ $(names main~2) == parser.py && $d1 == *"if not text"* && $d1 != *verbose* ]] \
    && pass "'Fix parser crash on empty input': only the empty-input fix in parser.py" \
    || fail "'Fix parser crash on empty input': only the empty-input fix in parser.py"
d2=$(g show --format= main~1)
[[ $(names main~1) == "cli.py parser.py" && $d2 == *"def describe"* && $d2 == *"--verbose"* && $d2 != *"if not text"* ]] \
    && pass "'Add --verbose flag': cli.py and describe() in parser.py" \
    || fail "'Add --verbose flag': cli.py and describe() in parser.py"
[[ $(names main) == README.md ]] && pass "'Reformat README': only README.md" || fail "'Reformat README': only README.md"
clean_tree "$R" && [[ ! -d $R/.git/rebase-merge ]] && pass "nothing in progress or uncommitted" || fail "nothing in progress or uncommitted"

finish
