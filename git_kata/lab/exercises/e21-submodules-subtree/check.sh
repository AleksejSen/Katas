#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
R=$P/app
g() { sgit -C "$R" "$@"; }
st() { cat "$STATE/$1"; }
link() { g ls-tree "$1" vendor/lib | awk '{print $1, $2, $3}'; }

if g show HEAD:.gitmodules 2>/dev/null | grep -q 'path = vendor/lib' && \
   g show HEAD:.gitmodules | grep -q 'url = .*lib\.git'; then
    pass "1 .gitmodules registers vendor/lib from lib.git"
else
    fail "1 .gitmodules registers vendor/lib from lib.git"
fi
c=$(g log --format=%H --grep='^Pin lib to v1.0$' | head -n1)
[[ -n $c && $(link "$c") == "160000 commit $(st v10)" ]] \
    && pass "2 'Pin lib to v1.0' points vendor/lib at v1.0" || fail "2 'Pin lib to v1.0' points vendor/lib at v1.0"
check_cmd q3 'vendor/lib \(v1\.0\)' "3 git submodule status at v1.0"
[[ $(link HEAD) == "160000 commit $(st v11)" && $(g log -1 --format=%s -- vendor/lib) == "Update lib to v1.1" ]] \
    && pass "4 'Update lib to v1.1' points vendor/lib at v1.1" || fail "4 'Update lib to v1.1' points vendor/lib at v1.1"
[[ $(sgit -C "$R/vendor/lib" rev-parse HEAD) == "$(st v11)" ]] \
    && pass "4 the submodule's files are at v1.1 too" || fail "4 the submodule's files are at v1.1 too"

[[ -f $P/team-app/vendor/lib/lib.py && $(cat "$P/team-app/vendor/lib/lib.py") == "VERSION = '1.1'" ]] \
    && pass "5 team-app is cloned with its submodule filled in" || fail "5 team-app is cloned with its submodule filled in"

g cat-file -e HEAD:docs/guide.md && pass "6 docs/guide.md is part of app (subtree)" || fail "6 docs/guide.md is part of app (subtree)"
g log --format=%B | grep -q "Squashed 'docs/'" && pass "6 ... added with --squash" || fail "6 ... added with --squash"
g cat-file -e HEAD:docs/faq.md && pass "7 docs/faq.md from docs' next branch is pulled in" || fail "7 docs/faq.md from docs' next branch is pulled in"
[[ -z $(g ls-tree HEAD docs | grep 160000) && ! -e $R/docs/.git ]] \
    && pass "7 docs/ is plain files, not a submodule" || fail "7 docs/ is plain files, not a submodule"
clean_tree "$R" && pass "nothing left uncommitted in app/" || fail "nothing left uncommitted in app/"

check_word q8 'submodules?|submodule' "8 which one makes people who clone do extra steps"

finish
