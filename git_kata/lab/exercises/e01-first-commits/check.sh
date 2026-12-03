#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
R=$P/notes

if [[ ! -d $R/.git ]]; then
    fail "1 notes/ is a git repository (git init)"
    finish
fi
pass "1 notes/ is a git repository"

check_word q2 untracked "2 what git status calls the new files"

want="Add README
Add notes
Add milk to todo
Describe the project
Keep drafts folder
Tidy up"
if [[ $(msgs "$R") == "$want" ]]; then
    pass "the six commits, in order"
else
    fail "the six commits, in order (git log --oneline shows: $(msgs "$R" | paste -sd '|'))"
fi
mapfile -t c < <(sgit -C "$R" log --reverse --format=%H)

check_git "$R" "README.md" "3 the first commit holds only README.md" ls-tree -r --name-only "${c[0]}"
check_git "$R" "A ideas.txt
A todo.txt" "4 the second commit adds todo.txt and ideas.txt" show --format= --name-status "${c[1]}"
check_git "$R" "M todo.txt" "5 the third commit changes only todo.txt" show --format= --name-status "${c[2]}"
[[ $(sgit -C "$R" show "${c[2]}:todo.txt" | tail -n1) == "buy milk" ]] \
    && pass "5 ... and adds the line 'buy milk' at the end" || fail "5 ... and adds the line 'buy milk' at the end"

check_git "$R" "M README.md" "6 the fourth commit changes README.md" show --format= --name-status "${c[3]}"
[[ -n $(sgit -C "$R" log -1 --format=%b "${c[3]}" | norm) ]] \
    && pass "6 ... and its message has a body below the subject" || fail "6 ... and its message has a body below the subject"

check_hash q7 "${c[0]}" "7 the hash of the first commit"
check_output q8 4 "8 the number of commits after task 6"

check_git "$R" "A drafts/.gitkeep" "9 the fifth commit adds drafts/.gitkeep" show --format= --name-status "${c[4]}"

check_git "$R" "R100 todo.txt TODO.md
D ideas.txt" "10 the last commit deletes ideas.txt and renames todo.txt" show --format= --name-status -M "${c[5]}"

check_output q11 "$(msgs "$R" | tac)" "11 the subjects, newest first"

[[ -z $(sgit -C "$R" status --porcelain) ]] \
    && pass "nothing left uncommitted or untracked" || fail "nothing left uncommitted or untracked (git status)"

finish
