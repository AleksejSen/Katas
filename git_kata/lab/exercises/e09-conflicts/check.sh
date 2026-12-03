#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
st() { cat "$STATE/$1"; }

style=$(sgit config --global merge.conflictStyle)
[[ $style == zdiff3 || $style == diff3 ]] && pass "1 merge.conflictStyle shows the base ($style)" || fail "1 global merge.conflictStyle is zdiff3"

# merged <repo> <main> <feature> <label>: HEAD is a finished merge of the two
merged() {
    local r=$P/$1
    if [[ $(sgit -C "$r" log -1 --format=%P main) == "$(st "$2") $(st "$3")" && ! -e $r/.git/MERGE_HEAD ]] \
       && clean_tree "$r" && ! sgit -C "$r" grep -qE '^(<<<<<<<|>>>>>>>|=======$)' HEAD; then
        pass "$4"
    else
        fail "$4"
    fi
}

check_output q2 "Hello world" "2 the original line, from the base section"
check_word q3 HEAD "3 the label after <<<<<<<"
merged simple simple_main simple_feat "4 simple/: merged, committed, no conflict markers"
check_git "$P/simple" "Hello, world! And welcome.

This file greets visitors." "4 ... greeting.txt combines both changes" show main:greeting.txt

merged lockfile lock_main lock_feat "5 lockfile/: merged and committed"
[[ $(sgit -C "$P/lockfile" rev-parse main:deps.lock) == "$(sgit -C "$P/lockfile" rev-parse "$(st lock_feat):deps.lock")" ]] \
    && pass "5 ... deps.lock is feature/deps' version" || fail "5 ... deps.lock is feature/deps' version"
[[ $(sgit -C "$P/lockfile" rev-parse main:settings.ini) == "$(sgit -C "$P/lockfile" rev-parse "$(st lock_main):settings.ini")" ]] \
    && pass "5 ... settings.ini is main's version" || fail "5 ... settings.ini is main's version"

merged code code_main code_feat "6 code/: merged and committed"
test_py='
from mergesort import merge_sort
assert merge_sort([3, 1, 2]) == [1, 2, 3]
assert merge_sort([]) == []
assert merge_sort([3, 1, 2], reverse=True) == [3, 2, 1]
assert merge_sort(["ccc", "a", "bb"], key=len) == ["a", "bb", "ccc"]
assert merge_sort(["ccc", "a", "bb"], key=len, reverse=True) == ["ccc", "bb", "a"]
assert merge_sort([5, 2, 8, 1, 9, 3], key=lambda x: -x) == [9, 8, 5, 3, 2, 1]
'
if (cd "$P/code" && timeout 10 setpriv --reuid=student --regid=student --init-groups \
        env -i PATH=/usr/bin:/bin python3 -c "$test_py") &>/dev/null; then
    pass "6 ... merge_sort supports both key= and reverse="
else
    fail "6 ... merge_sort supports both key= and reverse= (hidden tests failed)"
fi

check_cmd q7 'deleted by us' "7 how git status describes old_api.py"
merged delete del_main del_feat "8 delete/: merged and committed"
[[ ! -e $P/delete/old_api.py && -z $(sgit -C "$P/delete" ls-tree main old_api.py) ]] \
    && pass "8 ... old_api.py stays deleted" || fail "8 ... old_api.py stays deleted"
check_git "$P/delete" "def fetch(): return 'v2, fixed'" "8 ... and api.py has the fix" show main:api.py

finish
