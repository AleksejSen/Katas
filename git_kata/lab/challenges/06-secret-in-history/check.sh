#!/usr/bin/env bash
source "$(dirname "$0")/../../exercises/lib.sh"
R=$P/api
S=$P/server.git

secret_in() { local revs; revs=$(sgit -C "$1" rev-list --all); [[ -n $revs ]] && sgit -C "$1" grep -q sk_live_ $revs; }
env_in()    { [[ -n $(sgit -C "$1" log --all --format=%h -- .env) ]]; }

secret_in "$R" && fail "no commit in your clone contains the API key" || pass "no commit in your clone contains the API key"
env_in "$R" && fail "no commit in your clone contains .env" || pass "no commit in your clone contains .env"
for ref in main develop v1.0; do
    sgit -C "$R" rev-parse -q --verify "$ref" >/dev/null && pass "$ref still exists" || fail "$ref still exists"
done
sgit -C "$R" cat-file -e develop:beta.py && sgit -C "$R" cat-file -e main:orders.py && sgit -C "$R" cat-file -e v1.0:users.py \
    && pass "the other files are still there (beta.py, orders.py, users.py)" || fail "the other files are still there (beta.py, orders.py, users.py)"
sgit -C "$R" show main:.gitignore 2>/dev/null | grep -qx '\.env' && pass ".env is in a committed .gitignore on main" || fail ".env is in a committed .gitignore on main"
[[ -f $R/.env ]] && grep -q correct-horse "$R/.env" && pass ".env is still on your disk" || fail ".env is still on your disk"

secret_in "$S" && fail "the server has no reachable commit with the key" || pass "the server has no reachable commit with the key"
env_in "$S" && fail "the server has no reachable commit with .env" || pass "the server has no reachable commit with .env"
[[ $(sgit -C "$S" rev-parse main) == "$(sgit -C "$R" rev-parse main)" && \
   $(sgit -C "$S" rev-parse develop) == "$(sgit -C "$R" rev-parse develop)" && \
   $(sgit -C "$S" rev-parse 'v1.0^{commit}') == "$(sgit -C "$R" rev-parse 'v1.0^{commit}')" ]] \
    && pass "the server has the new main, develop and v1.0" || fail "the server has the new main, develop and v1.0"

check_word q1 'rotate|revoke|rotate it|revoke it|replace it|change it' "q1: what you must do with the leaked key anyway"

finish
