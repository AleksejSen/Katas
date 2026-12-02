#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1

check_output q1 "$(./noisy.sh 2>/dev/null)"                "1 stdout only"
check_output q2 "$(./noisy.sh 2>&1 >/dev/null)"            "2 stderr only"
check_output q3 "$(./noisy.sh 2>&1)"                       "3 both, in order"
check_output q4 "$(./noisy.sh 2>/dev/null; ./noisy.sh 2>/dev/null)" "4 stdout appended twice"
check_output q5 37                                         "5 number of stderr lines"

check_output q6 "$(./report.sh)" "6 report saved to q6"
if [[ $(tail -n "$(./report.sh | wc -l)" all-reports.log) == "$(./report.sh)" && $(head -n1 all-reports.log) == "# old reports" ]]; then
    pass "6 report appended to all-reports.log"
else
    fail "6 report appended to all-reports.log (old content kept)"
fi

if [[ $(head -n2 /etc/kata-e06.conf) == $'# kata e06 config\nmode=test' ]] && grep -qx 'enabled=yes' /etc/kata-e06.conf; then
    pass "7 enabled=yes appended to /etc/kata-e06.conf"
else
    fail "7 enabled=yes appended to /etc/kata-e06.conf (old lines kept)"
fi

gone=0; for f in "a.tmp" "b.tmp" "c.tmp" "old report.txt" "draft 2.doc"; do [[ -e junk/$f ]] || gone=$((gone + 1)); done
[[ $gone == 5 ]] && pass "8 listed files deleted" || fail "8 listed files deleted ($gone of 5)"
[[ -e junk/keep.me && -e "junk/keep this.txt" ]] && pass "8 other files kept" || fail "8 other files kept"

[[ $(cat banner.txt 2>/dev/null) == $'Welcome to cloud-vm-01\nYour files live in $HOME\nBe nice.' ]] \
    && pass "9 banner.txt with a literal \$HOME" || fail "9 banner.txt with a literal \$HOME"

check_output q10 "$(diff <(ls dirA) <(ls dirB))"           "10 diff of the two listings"
check_output q11 $'0\n1'                                   "11 exit status without / with pipefail"
check_output q12 1048576                                   "12 2^20 via a here-string"
check_output q13 10,8,6,4,2,0                              "13 seq counting down, comma-separated"
[[ $(ls gen 2>/dev/null) == "$(printf 'server%02d.log\n' {1..12})" ]] \
    && pass "14 gen/server01.log ... server12.log" || fail "14 gen/server01.log ... server12.log (exactly these 12 files)"
check_output q14 31375                                     "14 sum of 1..250"
check_output q15 $'mia\nsara\ntom'                            "15 names in both lists"
[[ $(ls saved 2>/dev/null | tr '\n' ' ') == "main.c util.c util.h " ]] \
    && pass "16 listed files copied to saved/" || fail "16 exactly main.c, util.c, util.h in saved/"

finish
