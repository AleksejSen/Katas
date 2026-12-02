#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

check_output q1 "$(sed 's/localhost/db.internal/g' app.conf)"            "1 localhost -> db.internal"
check_output q2 "$(seq 5 10 | sed 's/^/line /')"                         "2 lines 5-10"
check_output q3 "$(tail -n +4 report.csv)"                               "3 without the first 3 lines"
check_output q4 "$(grep -vE '^\s*(#|$)' app.conf)"                       "4 without comments and blank lines"

expected_site=$'[server]\nhost = 0.0.0.0\nport = 9090\n# debug = true\n\n[limits]\nmax_conn = 100\ntimeout = 30'
grep -qx 'port = 9090' site.conf && pass "5 port changed to 9090" || fail "5 port changed to 9090"
grep -qx 'port = 8080' site.conf.bak 2>/dev/null && pass "5 backup site.conf.bak" || fail "5 backup site.conf.bak (with the old port)"
grep -qx '# debug = true' site.conf && pass "6 debug line commented out" || fail "6 debug line commented out (# debug = true)"
[[ $(grep -A1 -x '\[limits\]' site.conf | tail -n1) == 'max_conn = 100' ]] && pass "7 max_conn after [limits]" || fail "7 max_conn = 100 right after [limits]"
[[ $(cat site.conf) == "$expected_site" ]] && pass "5-7 site.conf has nothing else changed" || fail "5-7 site.conf has nothing else changed"

check_output q8 $'Linus Torvalds\nGrace Hopper\nDennis Ritchie\nGuido van Rossum' "8 names swapped"
check_output q9 "$(sed 's|/var/www/old|/srv/www/new|g' paths.txt)"      "9 paths replaced"

if ! grep -q $'\r' dos.sh && [[ $(su student -c "$P/dos.sh" 2>/dev/null) == 'fixed!' ]]; then
    pass "10 dos.sh has Unix line endings and runs"
else
    fail "10 dos.sh has Unix line endings and runs"
fi

check_output q11 "$(sed -n '3,7p' cert.txt)"                             "11 certificate block"
check_output q12 $'a,b;c,d\n1,2;3\nx,y\nno commas\np,q;r,s,t'            "12 second comma -> ;"
check_output q13 $'DB_HOST=10.0.3.15\nDB_USER=shop\nAPI_KEY=abc=def\nLOG_LEVEL=debug' "13 keys upper-cased"

if ! grep -q 'http://' site/*.html && [[ $(grep -o 'https://' site/*.html | wc -l) == 15 ]]; then
    pass "14 all .html links use https"
else
    fail "14 all .html links use https"
fi
grep -q 'http://' site/notes.txt && pass "14 only .html files changed" || fail "14 only .html files changed (notes.txt too?)"
[[ -f cleanup.sed ]] && pass "15 cleanup.sed exists" || fail "15 cleanup.sed exists"
check_output q15 "$(grep -vE '^\s*(#|$)' app.conf | sed 's/localhost/db.internal/g')" "15 output of sed -f cleanup.sed"
n=$(grep -lx 'version=2' $(find deploy -name '*.conf') 2>/dev/null | wc -l)
[[ $n == 4 ]] && pass "16 all 4 .conf files have version=2" || fail "16 all 4 .conf files have version=2 ($n of 4)"
grep -q 'version=1' deploy/web/README.txt && pass "16 README.txt untouched" || fail "16 README.txt untouched"

finish
