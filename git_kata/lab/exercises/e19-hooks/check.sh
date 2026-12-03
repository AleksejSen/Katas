#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
R=$P/app

hp=$(sgit -C "$R" config core.hooksPath)
if [[ $hp == .githooks || $hp == "$R/.githooks" ]]; then
    pass "1 core.hooksPath points to .githooks"
else
    fail "1 core.hooksPath points to .githooks"
fi
for h in pre-commit commit-msg pre-push; do
    [[ -x $R/.githooks/$h ]] && sgit -C "$R" cat-file -e "HEAD:.githooks/$h" \
        && pass "5 .githooks/$h is executable and committed" || fail "5 .githooks/$h is executable and committed"
done
check_git "$R" "chore: add git hooks" "5 the hooks were committed as 'chore: add git hooks'" log -1 --format=%s

# Try the hooks in a throwaway copy, with a throwaway remote
T=$(mktemp -d)
cp -a "$R" "$T/r"
git init -q --bare -b main "$T/remote.git"
chown -R student:student "$T"
tg() { sgit -C "$T/r" "$@"; }
tg remote add test "$T/remote.git"
tg config core.hooksPath .githooks

printf 'print("DEBUG", 1)\n' > "$T/r/dbg.py"; chown student "$T/r/dbg.py"
tg add dbg.py
tg commit -q -m "feat: add dbg" && fail "2 pre-commit blocks a .py file containing DEBUG" \
                                || pass "2 pre-commit blocks a .py file containing DEBUG"
printf 'print("ok")\n' > "$T/r/dbg.py"
tg add dbg.py
tg commit -q -m "feat: add dbg" && pass "2 pre-commit allows a clean .py file" \
                                || fail "2 pre-commit allows a clean .py file"
printf 'DEBUG notes are fine here\n' > "$T/r/notes.txt"; chown student "$T/r/notes.txt"
tg add notes.txt
tg commit -q -m "docs: add notes" && pass "2 pre-commit ignores DEBUG in files that are not .py" \
                                  || fail "2 pre-commit ignores DEBUG in files that are not .py"

printf 'y\n' > "$T/r/y.txt"; chown student "$T/r/y.txt"
tg add y.txt
tg commit -q -m "add y" && fail "3 commit-msg rejects 'add y'" || pass "3 commit-msg rejects 'add y'"
tg commit -q -m "feature: add y" && fail "3 commit-msg rejects 'feature: add y'" || pass "3 commit-msg rejects 'feature: add y'"
tg commit -q -m "fix: add y" && pass "3 commit-msg accepts 'fix: add y'" || fail "3 commit-msg accepts 'fix: add y'"

printf 'w\n' > "$T/r/w.txt"; chown student "$T/r/w.txt"
tg add w.txt
tg commit -q -m "feat: WIP half done"
tg push -q test HEAD:main && fail "4 pre-push refuses a push that contains a WIP commit" \
                          || pass "4 pre-push refuses a push that contains a WIP commit"
tg commit -q --amend -m "feat: all done"
tg push -q test HEAD:main && pass "4 pre-push allows the push without WIP" \
                          || fail "4 pre-push allows the push without WIP"
rm -rf "$T"

check_word q6 '--no-verify|-n' "6 the commit option that skips pre-commit and commit-msg"
check_word q7 'pre-receive' "7 the hook that runs on the server before it accepts a push"

finish
