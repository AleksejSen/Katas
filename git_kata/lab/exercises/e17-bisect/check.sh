#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
st() { cat "$STATE/$1"; }

R=$P/manual
check_hash q1 "$(st manual_bad)" "1 manual/: the first commit with a red logo"
check_output q2 "$(sgit -C "$R" log -1 --format=%s "$(st manual_bad)")" "2 its subject"
[[ ! -e $R/.git/BISECT_LOG && $(sgit -C "$R" branch --show-current) == main ]] \
    && pass "3 the bisect is finished and you are back on main" || fail "3 the bisect is finished and you are back on main"

R=$P/auto
check_hash q4 "$(st auto_bad)" "4 auto/: the first commit where multiply is wrong"
check_output q5 "$(sgit -C "$R" log -1 --format=%s "$(sgit -C "$R" log --format=%H --grep='^Update changelog (31)$')")" \
    "5 the subject of the commit bisect had to skip"
[[ ! -e $R/.git/BISECT_LOG ]] && pass "6 no bisect in progress" || fail "6 no bisect in progress"
[[ $(sgit -C "$R" rev-parse HEAD~1) == "$(st auto_top)" ]] \
    && pass "6 one new commit on top of the old main" || fail "6 one new commit on top of the old main"
check_git "$R" "Revert \"Simplify multiply\"" "6 ... which reverts the bad commit" log -1 --format=%s
if (cd "$R" && setpriv --reuid=student --regid=student --init-groups env -i PATH=/usr/bin:/bin sh test.sh) &>/dev/null; then
    pass "6 test.sh passes again"
else
    fail "6 test.sh passes again"
fi

check_output q7 125 "7 the exit status that tells bisect run to skip a commit"

finish
