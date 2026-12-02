#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

if [[ $(cat "$P/done.txt" 2>/dev/null) == "shortcuts are fast" ]]; then
    pass "B1 typos fixed, done.txt is right"
else
    fail "B1 ~/practice/e00/done.txt should contain: shortcuts are fast"
fi

check_output vault 7351 "B2 vault code found in history"

pgrep -u student -fx 'sleep 4242' >/dev/null \
    && pass "B3 sleep 4242 runs in the background" \
    || fail "B3 sleep 4242 runs in the background"

as_student_i() { su - student -c "bash -ic '$1' 2>/dev/null" 2>/dev/null | tail -n1; }
[[ $(as_student_i 'echo "$HISTSIZE"') == 10000 ]] && pass "B4 HISTSIZE=10000" || fail "B4 HISTSIZE=10000 in ~/.bashrc"
[[ -n $(as_student_i 'echo "$HISTTIMEFORMAT"') ]] && pass "B4 HISTTIMEFORMAT set" || fail "B4 HISTTIMEFORMAT set in ~/.bashrc"

# Accept ctrl+a, Ctrl-A, ^A, C-a, control a ...
key() {
    tr 'A-Z' 'a-z' < "$1" | norm | head -n1 \
        | sed -e 's/[[:space:]]*[-+ ][[:space:]]*/+/g' -e 's/control/ctrl/' -e 's/^meta/alt/' \
              -e 's/^c+/ctrl+/' -e 's/^m+/alt+/' -e 's/^\^\(.\)$/ctrl+\1/'
}
quiz() {
    local f=$A/$1 label=$2; shift 2
    if [[ ! -f $f ]]; then fail "$label  (missing ~/answers/e00/$(basename "$f"))"; return; fi
    local got; got=$(key "$f")
    for want in "$@"; do [[ $got == "$want" ]] && { pass "$label"; return; }; done
    fail "$label"
}
quiz q1 "Q1 start of line"         ctrl+a
quiz q2 "Q2 delete to end of line" ctrl+k
quiz q3 "Q3 delete previous word"  ctrl+w alt+backspace
quiz q4 "Q4 paste"                 ctrl+y
quiz q5 "Q5 search history"        ctrl+r
quiz q6 "Q6 last argument"         '!$' 'alt+.'
quiz q7 "Q7 suspend"               ctrl+z
quiz q8 "Q8 EOF / logout"          ctrl+d
quiz q9 "Q9 previous command"      '!!'

finish
