#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
W=$P/work

name=$(sgit config --global user.name)
email=$(sgit config --global user.email)
[[ -n $name ]] && pass "1 global user.name is set ($name)" || fail "1 global user.name is set"
[[ $email == *@* ]] && pass "1 global user.email is set ($email)" || fail "1 global user.email is set (with an @)"

editor=$(sgit config --global core.editor)
first=${editor%% *}
if [[ -n $first ]] && setpriv --reuid=student --regid=student --init-groups \
        env PATH=/usr/local/bin:/usr/bin:/bin bash -c "command -v '$first'" &>/dev/null; then
    pass "2 global core.editor is an installed editor ($editor)"
else
    fail "2 global core.editor is an installed editor"
fi

[[ $(sgit config --global alias.st) =~ ^status([[:space:]]|$) ]] \
    && pass "3 alias st runs status" || fail "3 alias st runs status"

lg=$(sgit config --global alias.lg)
[[ $lg =~ ^log && $lg == *--oneline* && $lg == *--graph* && $lg == *--all* ]] \
    && pass "4 alias lg = log --oneline --graph --all" || fail "4 alias lg = log --oneline --graph --all"

if [[ -n $(sgit config --global alias.last) && \
      $(sgit -C "$W" last) == "$(sgit -C "$W" log -1 HEAD)" ]]; then
    pass "5 git last prints the same as git log -1 HEAD"
else
    fail "5 git last prints the same as git log -1 HEAD"
fi

if [[ -n $(sgit config --global alias.root) && \
      $(sgit -C "$W/src" root) == "$W" ]]; then
    pass "6 git root prints the top folder of the repository (also from src/)"
else
    fail "6 git root prints the top folder of the repository (also from src/)"
fi

[[ $(sgit -C "$W" config --local user.email) == work@example.com ]] \
    && pass "7 work/ has the local email work@example.com" || fail "7 work/ has the local email work@example.com"
[[ $(sgit config --global user.email) != work@example.com ]] \
    && pass "7 the global email is not work@example.com" || fail "7 the global email is not work@example.com"

check_cmd q8 '\.git/config' "8 where user.email comes from inside work/"
check_output q9 lighthouse "9 the system-wide kata.secret"

if sgit config --global kata.remove-me >/dev/null; then
    fail "10 kata.remove-me is gone from your global config"
else
    pass "10 kata.remove-me is gone from your global config"
fi

check_output q11 "$(printf 'system\nglobal\nlocal')" "11 the three levels, weakest first"

finish
