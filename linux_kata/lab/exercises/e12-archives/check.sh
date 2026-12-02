#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

lst() { tar -tf "$1" 2>/dev/null; }

if [[ -f project.tar ]] && file project.tar | grep -q 'tar archive' && lst project.tar | grep -q '^project/src/main.py$'; then
    pass "1 project.tar (uncompressed)"
else
    fail "1 project.tar (uncompressed, containing project/)"
fi

if file project.tar.gz 2>/dev/null | grep -q gzip; then
    l=$(lst project.tar.gz)
    grep -q '^project/src/main.py$' <<< "$l" && pass "2 project.tar.gz contains the sources" || fail "2 project.tar.gz contains the sources"
    grep -q 'project/logs' <<< "$l" && fail "2 project/logs excluded" || pass "2 project/logs excluded"
    grep -q '\.tmp$' <<< "$l" && fail "2 *.tmp excluded" || pass "2 *.tmp excluded"
else
    fail "2 project.tar.gz (gzip)"
fi

file project.tar.xz 2>/dev/null | grep -q 'XZ' && lst project.tar.xz | grep -q '^project/logs/app.log$' \
    && pass "3 project.tar.xz (xz, everything)" || fail "3 project.tar.xz (xz, everything)"

check_output q4 "$(tar -tzf received.tar.gz)"                      "4 contents of received.tar.gz"
[[ -f restore/etc/app/app.conf && $(find restore -type f | wc -l) == 1 ]] \
    && pass "5 only app.conf restored" || fail "5 only etc/app/app.conf in restore/"
[[ -f full/etc/app/version && -f full/var/www/index.html ]] && pass "6 everything extracted to full/" || fail "6 everything extracted to full/"
check_output q7 2.7.1                                              "7 version from the archive"

[[ -f big.log && -f big.log.gz ]] && gzip -t big.log.gz 2>/dev/null \
    && pass "8 big.log.gz created, original kept" || fail "8 big.log.gz created, original kept"
check_output q9 "$(zgrep -c ERROR old.log.gz)"                     "9 ERROR lines in old.log.gz"
check_output q10 b.tar.gz                                          "10 the corrupt archive"

unzip -Z1 docs.zip 2>/dev/null | grep -q 'docs/guides/install.md' \
    && pass "11 docs.zip is recursive" || fail "11 docs.zip contains docs/ recursively"
check_output q12 "$(unzip -Z1 bundle.zip | sort)"                  "12 names in bundle.zip"
[[ $(find csv -type f -name '*.csv' 2>/dev/null | wc -l) == 3 && $(find csv -type f 2>/dev/null | wc -l) == 3 ]] \
    && pass "13 only the 3 .csv files extracted to csv/" || fail "13 only the 3 .csv files extracted to csv/"
lst project.tar | grep -qx 'extra.txt' && pass "14 extra.txt appended to project.tar" || fail "14 extra.txt appended to project.tar"
[[ -d mirror/project ]] && diff -r project mirror/project &>/dev/null && [[ -z $(find mirror -maxdepth 1 -name '*.tar*') ]] \
    && pass "15 project/ copied to mirror/project/" || fail "15 project/ copied to mirror/project/ (same content)"
check_output q16 site/css/style.css                                "16 file changed since the backup"

finish
