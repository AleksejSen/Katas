#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
R=$P/proj
g() { sgit -C "$R" "$@"; }
attr() { g check-attr "$1" -- "$2" | sed 's/.*: //'; }
st() { cat "$STATE/$1"; }

g cat-file -e main:.gitattributes && pass "1 .gitattributes is committed" || fail "1 .gitattributes is committed"
[[ $(attr eol script.sh) == lf ]] && pass "1 *.sh files: eol=lf" || fail "1 *.sh files: eol=lf"
[[ $(attr eol run.bat) == crlf ]] && pass "1 *.bat files: eol=crlf" || fail "1 *.bat files: eol=crlf"
c=$(g log --format=%H --grep='^Normalize line endings$' main | head -n1)
if [[ -n $c ]] && ! g show "$c:script.sh" | grep -q $'\r'; then
    pass "2 'Normalize line endings' stores script.sh without CR"
else
    fail "2 'Normalize line endings' stores script.sh without CR"
fi
[[ $(attr binary logo.png) == set || ( $(attr diff logo.png) == unset && $(attr text logo.png) == unset ) ]] \
    && pass "3 logo.png is marked binary" || fail "3 logo.png is marked binary"

[[ $(attr diff data.txt.gz) == gzip && -n $(g config diff.gzip.textconv) ]] \
    && pass "4 *.gz files use a diff driver 'gzip' with a textconv" || fail "4 *.gz files use a diff driver 'gzip' with a textconv"
check_cmd q4 '^\+second line' "4 the readable diff of data.txt.gz"

if g archive main >/dev/null && ! g archive main | tar -t | grep -q '^tests/'; then
    pass "5 git archive leaves out tests/"
else
    fail "5 git archive leaves out tests/"
fi
g archive main | tar -t | grep -qx app.sh && pass "5 ... but has app.sh" || fail "5 ... but has app.sh"

[[ $(attr merge CHANGELOG.md) == union ]] && pass "6 CHANGELOG.md uses the union merge driver" || fail "6 CHANGELOG.md uses the union merge driver"
[[ $(attr merge config/local.ini) == keepmine && $(g config merge.keepmine.driver) == true ]] \
    && pass "7 config/local.ini uses a driver 'keepmine' that runs true" || fail "7 config/local.ini uses a driver 'keepmine' that runs true"

parents=$(g log -1 --format=%P main)
if [[ $parents == *" $(st feature)" ]] && g merge-base --is-ancestor "$(st main)" main && ! [[ -e $R/.git/MERGE_HEAD ]]; then
    pass "8 feature is merged into main"
else
    fail "8 feature is merged into main"
fi
cl=$(g show main:CHANGELOG.md)
[[ $cl == *"- main: fix login"* && $cl == *"- feature: add search"* && $cl != *"<<<<<<<"* ]] \
    && pass "8 CHANGELOG.md has both new lines, no conflict markers" || fail "8 CHANGELOG.md has both new lines, no conflict markers"
[[ $(g show main:config/local.ini) == "$(st local_ini)" ]] \
    && pass "8 config/local.ini kept main's version" || fail "8 config/local.ini kept main's version"

check_cmd q9 'check-attr' "9 the command that shows a file's attributes"

finish
