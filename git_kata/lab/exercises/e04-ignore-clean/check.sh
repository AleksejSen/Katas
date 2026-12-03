#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
R=$P/site
ignored() { sgit -C "$R" check-ignore -q --no-index "$1"; }
origin()  { sgit -C "$R" check-ignore -v --no-index "$1" | cut -d: -f1; }

want="Initial site
Add .gitignore
Track important.log
Stop tracking debug.log
Ignore TODO at the top only"
if [[ $(msgs "$R") == "$want" ]]; then
    pass "the four new commits, in order"
else
    fail "the four new commits, in order (git log shows: $(msgs "$R" | paste -sd '|'))"
fi

all=1
for f in build/app.min.js node_modules/left-pad/index.js app.log logs/error.log .env a.tmp src/cache.tmp; do
    ignored "$f" || { all=0; fail "1 $f is ignored"; }
done
(( all )) && pass "1 build/, node_modules/, *.log, *.tmp and .env are ignored"
[[ $(origin build/app.min.js) == .gitignore ]] && pass "1 ... by rules in .gitignore" || fail "1 ... by rules in .gitignore"
sgit -C "$R" cat-file -e HEAD:.gitignore && pass "1 .gitignore is committed" || fail "1 .gitignore is committed"

if ! ignored important.log && [[ -n $(sgit -C "$R" ls-tree HEAD important.log) ]]; then
    pass "2 important.log is not ignored and is committed"
else
    fail "2 important.log is not ignored and is committed"
fi

if [[ -z $(sgit -C "$R" ls-tree HEAD debug.log) && -f $R/debug.log ]] && ignored debug.log; then
    pass "3 debug.log is no longer tracked, still on disk, and ignored"
else
    fail "3 debug.log is no longer tracked, still on disk, and ignored"
fi

if ignored TODO && ! ignored src/TODO && [[ -n $(sgit -C "$R" ls-tree HEAD src/TODO) ]]; then
    pass "4 TODO at the top is ignored, src/TODO is committed"
else
    fail "4 TODO at the top is ignored, src/TODO is committed"
fi

[[ $(origin docs/draft.md) == .git/info/exclude ]] \
    && pass "5 docs/draft.md is ignored by .git/info/exclude" || fail "5 docs/draft.md is ignored by .git/info/exclude"

src=$(origin .index.html.swp)
if [[ -n $src && $src != .gitignore && $src != .git/info/exclude && \
      -n $(sgit config --global core.excludesFile) ]]; then
    pass "6 *.swp is ignored by your global excludes file"
else
    fail "6 *.swp is ignored by your global excludes file (core.excludesFile)"
fi

check_cmd q7 '^\.gitignore:[0-9]+:.*logs/error\.log' "7 the rule that ignores logs/error.log"
check_sorted q8 "Would remove notes.txt
Would remove scratch/" "8 what git clean -n -d would remove"

[[ ! -e $R/notes.txt && ! -e $R/scratch ]] && pass "9 notes.txt and scratch/ are deleted" || fail "9 notes.txt and scratch/ are deleted"
[[ ! -e $R/build && ! -e $R/node_modules ]] && pass "10 build/ and node_modules/ are deleted" || fail "10 build/ and node_modules/ are deleted"
[[ -f $R/.env && -f $R/app.log && -f $R/docs/draft.md && -f $R/debug.log ]] \
    && pass "10 the other ignored files (.env, app.log, draft.md, debug.log) are still there" \
    || fail "10 the other ignored files (.env, app.log, draft.md, debug.log) are still there"

check_output q11 "-X" "11 the git clean option that removes only ignored files"

check_git "$R" "" "git status shows nothing at all" status --porcelain

finish
