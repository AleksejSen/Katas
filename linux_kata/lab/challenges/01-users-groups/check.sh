#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

in_group() { id -nG "$1" 2>/dev/null | tr ' ' '\n' | grep -qx "$2"; }

for g in developers ops; do
    getent group "$g" >/dev/null && pass "group $g exists" || fail "group $g exists"
done

if id alice &>/dev/null; then
    pass "user alice exists"
    [[ $(getent passwd alice | cut -d: -f7) == /bin/bash ]] && pass "alice has /bin/bash" || fail "alice has /bin/bash"
    [[ -d /home/alice ]] && pass "alice has a home directory" || fail "alice has a home directory"
    [[ $(getent passwd alice | cut -d: -f5) == "Alice Andersson"* ]] && pass "alice's full name is set" || fail "alice's full name is set (GECOS field)"
    in_group alice developers && pass "alice is in developers" || fail "alice is in developers"
    # field 3 of /etc/shadow = date of last change; 0 means "must change at next login"
    [[ $(getent shadow alice | cut -d: -f3) == 0 ]] && pass "alice must change her password at first login" || fail "alice must change her password at first login"
    [[ $(getent shadow alice | cut -d: -f2) == '$'* ]] && pass "alice has a password" || fail "alice has a password"
else
    fail "user alice exists"
fi

if id bob &>/dev/null; then
    pass "user bob exists"
    [[ -d /home/bob ]] && pass "bob has a home directory" || fail "bob has a home directory"
    [[ $(getent passwd bob | cut -d: -f7) == /bin/bash ]] && pass "bob has /bin/bash" || fail "bob has /bin/bash"
    for g in developers ops sudo; do
        in_group bob $g && pass "bob is in $g" || fail "bob is in $g"
    done
else
    fail "user bob exists"
fi

in_group carol ops && pass "carol is in ops" || fail "carol is in ops"
in_group carol support && pass "carol is still in support" || fail "carol is still in support (did you forget -a?)"

id olduser &>/dev/null && fail "olduser is deleted" || pass "olduser is deleted"
[[ -d /home/olduser ]] && fail "/home/olduser is removed" || pass "/home/olduser is removed"

if id contractor &>/dev/null; then
    pass "contractor still exists"
    [[ -f /home/contractor/work.txt ]] && pass "contractor's files are kept" || fail "contractor's files are kept"
    [[ $(passwd -S contractor | awk '{print $2}') == L ]] && pass "contractor is locked" || fail "contractor is locked"
else
    fail "contractor still exists (lock, don't delete)"
fi

getent group legacy >/dev/null && fail "group legacy is deleted" || pass "group legacy is deleted"

finish
