#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
st() { cat "$STATE/$1"; }
sha() { sgit -C "$R" log --format=%H --grep="^$1\$" main | head -n1; }

R=$P/history
check_git "$R" "Initial commit
Add parser
Add tests for parser
Add formatter
Add formatter docs
Add CLI
Add tests for CLI" "1 history/: the tidy list of commits" log --reverse --format=%s main
c=$(sha "Add parser")
[[ -n $c && $(sgit -C "$R" show "$c:parser.py" | head -n1) == "def parse(text):" ]] \
    && pass "1 'Add parser' already has the typo fix" || fail "1 'Add parser' already has the typo fix"
c=$(sha "Add formatter")
[[ -n $c ]] && sgit -C "$R" show "$c:formatter.py" | grep -q 'if not words' \
    && pass "1 'Add formatter' already handles empty input" || fail "1 'Add formatter' already handles empty input"
[[ -z $(sgit -C "$R" log --format=%h main -- debug.txt) ]] \
    && pass "1 the WIP commit (debug.txt) is gone" || fail "1 the WIP commit (debug.txt) is gone"
if [[ $(sgit -C "$R" ls-tree -r main) == "$(sgit -C "$R" ls-tree -r "$(st history_top)" | grep -v debug.txt)" ]]; then
    pass "1 the final files are the same as before (minus debug.txt)"
else
    fail "1 the final files are the same as before (minus debug.txt)"
fi

R=$P/autosquash
check_git "$R" "Initial commit
Add login
Add logout
Add profile" "2-3 autosquash/: still the same four commits" log --reverse --format=%s main
c=$(sha "Add login")
[[ -n $c ]] && sgit -C "$R" show "$c:login.py" | grep -q "return user in USERS" \
    && pass "3 'Add login' itself contains the fix (return user in USERS)" \
    || fail "3 'Add login' itself contains the fix (return user in USERS)"

R=$P/exec
check_output q4 "Document add" "4 the first commit that fails test.sh"
check_git "$R" "Add calc
Document add
Add README
Add sub" "5 exec/: still the same four commits" log --reverse --format=%s main
good=1
tmp=$(mktemp -d); chown student "$tmp"
for c in $(sgit -C "$R" rev-list main); do
    sgit -C "$R" show "$c:calc.py" > "$tmp/calc.py"
    (cd "$tmp" && setpriv --reuid=student --regid=student --init-groups env -i PATH=/usr/bin:/bin \
        python3 -B -c 'import calc; assert calc.add(2, 2) == 4') &>/dev/null || good=0
    rm -rf "$tmp/__pycache__"
done
rm -rf "$tmp"
(( good )) && pass "5 every commit passes test.sh" || fail "5 every commit passes test.sh"
[[ ! -d $R/.git/rebase-merge ]] && pass "5 no rebase in progress" || fail "5 no rebase in progress"

R=$P/split
check_git "$R" "Initial commit
Add a
Add b
Add c" "6 split/: 'Add a and b' is split in two" log --reverse --format=%s main
check_git "$R" "A a.txt" "6 'Add a' adds only a.txt" show --format= --name-status "$(sha 'Add a')"
check_git "$R" "A b.txt" "6 'Add b' adds only b.txt" show --format= --name-status "$(sha 'Add b')"

check_word q7 fixup "7 the todo command that melds a commit in and drops its message"

finish
