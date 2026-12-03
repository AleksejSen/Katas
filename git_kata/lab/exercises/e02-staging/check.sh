#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
R=$P/shop

check_output q1 app.py "1 staged and also changed after staging"
check_sorted q2 "new.txt
notes.log" "2 the untracked files"
check_sorted q3 "app.py
config.ini" "3 the staged files"
check_output q4 MM "4 the two letters in front of app.py"

want="Initial version
Add calc helpers
Update README and app
Fix division by zero
Add power function
Add new.txt and config"
if [[ $(msgs "$R") == "$want" ]]; then
    pass "the four new commits, in order"
else
    fail "the four new commits, in order (git log shows: $(msgs "$R" | paste -sd '|'))"
fi
mapfile -t c < <(sgit -C "$R" log --reverse --format=%H)

check_git "$R" "M README.md
M app.py" "5-7 'Update README and app' holds README.md and app.py, not config.ini" \
    show --format= --name-status "${c[2]}"
[[ $(sgit -C "$R" show "${c[2]}:app.py" | grep -E '^(PRICE|TAX)' | paste -sd ' ') == "PRICE = 12 TAX = 0.2" ]] \
    && pass "7 ... with the staged app.py (PRICE = 12, TAX still 0.2)" \
    || fail "7 ... with the staged app.py (PRICE = 12, TAX still 0.2)"
[[ $(sgit -C "$R" diff HEAD -- app.py) == "" ]] \
    && pass "8 the unstaged TAX change to app.py is discarded" || fail "8 the unstaged TAX change to app.py is discarded"

fix=$(sgit -C "$R" show --format= "${c[3]}" -- calc.py)
if [[ $fix == *ZeroDivisionError* && $fix != *DEBUG* && $fix != *power* && \
      $(files_in "$R" "${c[3]}" | squeeze) == "M calc.py" ]]; then
    pass "9 'Fix division by zero' holds only the divide fix"
else
    fail "9 'Fix division by zero' holds only the divide fix"
fi
feat=$(sgit -C "$R" show --format= "${c[4]}" -- calc.py)
[[ $feat == *"def power"* && $feat != *DEBUG* && $feat != *ZeroDivision* ]] \
    && pass "10 'Add power function' holds only power()" || fail "10 'Add power function' holds only power()"
if [[ -z $(sgit -C "$R" diff HEAD -- calc.py) ]] && ! grep -q DEBUG "$R/calc.py"; then
    pass "10 the debug print is gone and calc.py is clean"
else
    fail "10 the debug print is gone and calc.py is clean"
fi

check_git "$R" "M config.ini
A new.txt" "11 the last commit holds config.ini and new.txt" show --format= --name-status "${c[5]}"
check_git "$R" "?? notes.log" "11 notes.log is still untracked, nothing else is left" status --porcelain

finish
